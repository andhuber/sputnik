package Cinema::Site::Homepage;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Domain::NewsletterOptinEntry;
use Cinema::Utils::Validators;
use Cinema::Service::SearchService;
use Cinema::Service::NewsService;

has searchService => sub {
	new Cinema::Service::SearchService( dbi => shift->app->dbi );
};

has newsService => sub {
	new Cinema::Service::NewsService( dbi => shift->app->dbi );
};


# This action will render the main index page
sub index {
	my $self = shift;
	my $page = $self->app->config->{'cms'}->{'page_start'};

	if ( defined $page ) {
		my $haspage = $self->app->pagesService->getByUrl($page);
		if ( defined $haspage ) {
			if ( $haspage->{'editable'} ) {
				$page = '/show'.$page;
			}
			return $self->redirect_to($page);
		}
	}

	# Fallback - Render template "homepage/index.html.ep" with message
	$self->stash( msg => '<h2>Willkommen im Sputnik!</h2><p>Zur ersten Konfiguration bitte als <a href="/members">Admin einloggen</a> und die Seiten konfigurieren' );
	return $self->render();
}

sub search {
	my $self = shift;
	my $param = $self->req->query_params->param('search');
	my $moviesList = $self->searchService->list_movies($param);
	$self->stash( list => $moviesList );
	return $self->render(template => 'program/view_current_movies');
}

# This action will render the impressum page
sub impressum {
	my $self = shift;
	my $page = $self->app->config->{'cms'}->{'page_impressum'};

	if ( defined $page ) {
		my $haspage = $self->app->pagesService->getByUrl($page);
		if ( defined $haspage ) {
			if ( $haspage->{'editable'} ) {
				$page = '/show'.$page;
			}
			return $self->redirect_to($page);
		}
	}

	# Fallback - Render template "homepage/impressum.html.ep"
	$self->render();
}


sub send_contact {
	my $self = shift;
	# params needed: c_name, c_fname, c_email, c_message - either form-encoded or json
	my $form_params = $self->_get_params_form_or_json;

	# data validation
	$self->app->log->info( 'request from contact form received' );
	my $vc = Cinema::Utils::Validators::get_validator();
	my $rules = $vc->create_rule;
	$rules->require('c_name')->check(
		'trim_uni_collapse',
		['not_blank' => 'Name ist leer'],
	    [{length => [1, 40]} => 'Name ist zu lang (<40 Zeichen)']
	);
	$rules->optional('c_fname')->check(
		'trim_uni_collapse',
		[{length => [1, 40]} => 'Name ist zu lang (<40 Zeichen)']
		)->default('');
	$rules->require('c_email')->message('E-Mail muss angegeben werden (max 100 Zeichen)')
		->check( 'trim', 'email', {length => [1, 100]} );
	$rules->require('c_message')->check(
		['not_blank' => 'Nachricht ist leer'],
	    [{length => [1, 1000]} => 'Nachricht ist zu lang (<1000 Zeichen)']
	);
	my $vresult = $vc->validate($form_params, $rules);

	if ( $vresult->is_ok ) {
		$self->stash( message => $vresult->data->{c_message} );
		$self->stash( fullname => $vresult->data->{c_fname} . ' ' . $vresult->data->{c_name} );
		$self->stash( email => $vresult->data->{c_email} );

		$self->render_mail();

		my $app_conf = $self->app->config;
		my $mail_conf = { to => $app_conf->{'contact'}->{'mail_to'},
			subject => $app_conf->{'contact'}->{'mail_subject'} };

		# let mail proggie just answer to the contact user
		if ( $app_conf->{'contact'}->{'set_reply_to'} ) {
			$mail_conf->{reply_to} = $vresult->data->{c_email};
		}

		$self->app->log->info( 'contact request successful validated - sending mail with '
			. $app_conf->{'mail'}->{'mailer'} . '[from=' . $mail_conf->{reply_to} . ", name="
			. $self->stash('fullname') .']' );

		my $mail = $self->mail( %{$mail_conf} );

		$self->render( json => 'ok' );
	}
	else {
		$self->app->log->debug( 'contact request validation failed for '.
				join(':', keys(%{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
}


# function called after user enters its email address into the website form.
# this function sends and mail with a newly generated rfc 4122 v1 uuid to the user
# for double-opt-in.
sub newsletter_subscribe {
	my $self = shift;
	# params needed: n_email - either form-encoded or json
	my $form_params = $self->_get_params_form_or_json;
	my $vresult = $self->_validate_email_param($form_params);
	# data validation
	$self->app->log->info( 'request from newsletter subscribe form received' );
	if ( $vresult->is_ok ) {
		# generate new v1 uuid and store email with uuid in db for check after when user confirms registration
		my $entry = Cinema::Domain::NewsletterOptinEntry->new({email => $vresult->data->{n_email}});
		my $url = $self->req->url;
		$url->path('optin')->query(email => $entry->email, id => $entry->uuid);

		# store it, render mail template on success
		my $app_conf = $self->app->config;

		$self->newsService->newsletter_purge_old($app_conf->{'contact'}->{'optin_request_max_age'});
		my $count = $self->newsService->newsletter_insert($entry);
		if ($count > 0) {
			$self->stash(email => $entry->email);
			$self->stash(link => $url->to_abs->to_string);
			$self->render_mail();

			my $mail_conf = {
				to      => $entry->email,
				from    => $app_conf->{'contact'}->{'mail_to'},
				subject => $app_conf->{'contact'}->{'newsletter_optin_subject'}
			};

			# and send it....
			$self->app->log->info('newsletter subscribe successful validated - sending opt-in mail with '
				. $app_conf->{'mail'}->{'mailer'} . '[for=' . $entry->email . ']');
			my $mail = $self->mail(%{$mail_conf});
			$self->render(json => 'ok');
		}
		else {
			$self->render(json => { messages => 'store failed'}, status => 400);
		}
	}
	else {
		$self->app->log->debug( 'newsletter subscribe validation failed for '.
			join(':', keys( %{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
}


# this function is called from the link in opt-in email send to the user.
# it checks the given uuid for validity and send a mail to sputnik kino to insert this address
# into he newsletter
sub newsletter_subscribe_optin {
	my $self = shift;
	# params needed: n_email - either form-encoded or json
	my $form_params = {
		n_email => $self->req->param('email'),
		uuid => $self->req->param('id')
	};

	my $vemail = $self->_validate_email_param($form_params);
	my $vuuid = $self->_validate_uuid_param($form_params);
	# data validation
	$self->app->log->info( 'request from newsletter subscribe form received' );
	if ( $vemail->is_ok && $vuuid->is_ok) {
		my $entry = Cinema::Domain::NewsletterOptinEntry->new({
			email => $vemail->data->{n_email},
			uuid => $vuuid->data->{'uuid'}
		});
		my $hasEntry = $self->newsService->newsletter_get($entry);
		if ($hasEntry) {
			my $now = DateTime->now->set_time_zone('Europe/Berlin');
			# entry found in db, send mail to cinema and delete from db
			$self->newsService->newsletter_delete($entry->email);
			$self->stash( email => $entry->email );
			$self->stash( optin_date => $now->ymd('-') . ' ' . $now->hms(':') );
			$self->stash( optin_link => $self->req->url->to_abs->to_string );
			$self->stash( optin_browser => $self->req->headers->user_agent );

			$self->render_mail();

			my $app_conf = $self->app->config;
			my $mail_conf = {
				to => $app_conf->{'contact'}->{'mail_to'},
				subject => $app_conf->{'contact'}->{'newsletter_subject'}
			};

			$self->app->log->info( 'newsletter subscribe successful validated - sending mail with '
				. $app_conf->{'mail'}->{'mailer'} . '[for=' . $entry->email .']' );
			my $mail = $self->mail( %{$mail_conf} );
			$self->stash( registerSuccess => 1 );
		}
		else {
			$self->app->log->debug( 'newsletter subscribe validation failed, no optin entry found for '.
				$entry->email ) if $self->app->log->is_level('debug');
			$self->stash( registerSuccess => 0 );
		}

	}
	else {
		$self->app->log->debug( 'newsletter subscribe validation failed for '.
				join(':', keys( %{$vemail->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->stash( registerSuccess => 0 );
	}
	$self->render(template => 'homepage/newsletter_subscribe_optin');
}


sub newsletter_unsubscribe {
	my $self = shift;
	# params needed: n_email - either form-encoded or json
	my $form_params = $self->_get_params_form_or_json;
	my $vresult = $self->_validate_email_param($form_params);
	# data validation
	$self->app->log->info( 'request from newsletter unsubscribe form received' );
	if ( $vresult->is_ok ) {
		$self->stash( email => $vresult->data->{n_email} );
		$self->render_mail();

		my $app_conf = $self->app->config;
		my $mail_conf = { to => $app_conf->{'contact'}->{'mail_to'},
			subject => $app_conf->{'contact'}->{'newsletter_subject'} };

		$self->app->log->info( 'newsletter unsubscribe successful validated - sending mail with '
			. $app_conf->{'mail'}->{'mailer'} . '[for=' . $self->stash('email') .']' );
		my $mail = $self->mail( %{$mail_conf} );
		$self->render( json => 'ok' );
	}
	else {
		$self->app->log->debug( 'newsletter unsubscribe validation failed for '.
				join(':', keys(%{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
}


sub _validate_email_param {
	my $self = shift;
	my $form_params = shift;

	my $vc = Cinema::Utils::Validators::get_validator();
	my $rules = $vc->create_rule;
	$rules->require('n_email')->message('E-Mail muss angegeben werden (max 200 Zeichen)')
		->check( 'trim', 'email', {length => [1, 200]} )
		->message('Bitte eine gültige E-Mail angegeben (max 200 Zeichen)');
	return $vc->validate($form_params, $rules);
}

sub _validate_uuid_param {
	my $self = shift;
	my $form_params = shift;

	my $vc = Cinema::Utils::Validators::get_validator();
	my $rules = $vc->create_rule;
	$rules->require('uuid')->check( 'trim', 'uuid' )->message('Keine gültige ID angegeben');
	return $vc->validate($form_params, $rules);
}

sub _get_params_form_or_json {
	my $self = shift;
	if ( defined $self->req->headers->content_type &&
			CORE::index($self->req->headers->content_type, 'application/json') != -1 ) {
		return $self->req->json;
	}
	else {
		return $self->req->body_params->to_hash;
	}

}
1;

#

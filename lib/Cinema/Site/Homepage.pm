package Cinema::Site::Homepage;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Utils::Validators;
use Cinema::Service::SearchService;

has searchService => sub {
	new Cinema::Service::SearchService( dbi => shift->app->dbi );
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


sub newsletter_subscribe {
	my $self = shift;
	# params needed: n_email - either form-encoded or json
	my $form_params = $self->_get_params_form_or_json;
	my $vresult = $self->_validate_email_param($form_params);
	# data validation
	$self->app->log->info( 'request from newsletter subscribe form received' );
	if ( $vresult->is_ok ) {
		$self->stash( email => $vresult->data->{n_email} );
		$self->render_mail();
		
		my $app_conf = $self->app->config;
		my $mail_conf = { to => $app_conf->{'contact'}->{'mail_to'},
			subject => $app_conf->{'contact'}->{'newsletter_subject'} };
		
		$self->app->log->info( 'newsletter subscribe successful validated - sending mail with ' 
			. $app_conf->{'mail'}->{'mailer'} . '[for=' . $self->stash('email') .']' );
		my $mail = $self->mail( %{$mail_conf} );
		$self->render( json => 'ok' );
	}
	else {
		$self->app->log->debug( 'newsletter subscribe validation failed for '. 
				join(':', keys( %{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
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
	$rules->require('n_email')->message('E-Mail muss angegeben werden (max 100 Zeichen)')
		->check( 'trim', 'email', {length => [1, 100]} );
	return $vc->validate($form_params, $rules);
}

sub _get_params_form_or_json {
	my $self = shift;
	if ( CORE::index($self->req->headers->content_type, 'application/json') != -1 ) {
		return $self->req->json;
	}
	else {
		return $self->req->body_params->to_hash;
	}
	
}
1;

#

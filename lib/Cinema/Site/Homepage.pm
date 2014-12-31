package Cinema::Site::Homepage;
use Mojo::Base 'Mojolicious::Controller';
use Validator::Custom;
use Cinema::Utils::Validators;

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
	my $form_params;
	
	if ( index($self->req->headers->content_type, 'application/json') != -1 ) {
		$form_params = $self->req->json;
	}
	else {
		$form_params = $self->req->body_params->to_hash;
	}
	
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
		
		# default mailer is local sendmail - reconfigure if config sets "smtp"
		if ( $app_conf->{'mail'}->{'mailer'} eq 'smtp' ) {

			$self->app->log->info( 'contact request successful validated - sending mail with smtp[from='
					. $mail_conf->{reply_to} . ", name=" . $self->stash('fullname') );

			$mail_conf->{how} = 'smtp';
			$mail_conf->{howargs} = [ $app_conf->{'mail'}->{'smtp-server'},
					AuthUser => $app_conf->{'mail'}->{'smtp-user'},
					AuthPass => $app_conf->{'mail'}->{'smtp-pass'} ];
			pop @{$mail_conf->{'howargs'}}, $app_conf->{'mail'}->{'smtp-port'} if (defined $app_conf->{'mail'}->{'smtp-port'});
		}
		else {
			$self->app->log->info( 'contact request successful validated - sending mail with local[from='
					. $mail_conf->{reply_to} . ", name=" . $self->stash('fullname') );
		}
		my $mail = $self->mail( %{$mail_conf} );
		
		$self->render( json => 'ok' );
	}
	else {
		$self->app->log->debug( 'contact request validation failed for '. join(':', keys($vresult->messages_to_hash)) );
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
}


1;

#

package Cinema::Site::Admin;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Service::UserService;

sub updateDB {
	my $self = shift;

	my $output;

	# call python /tools/cinetixx/main.py here
	# todo: update path to script later on to be included in web-app
	open( EXEC, '-|',
		"python " . $self->app->home . "/../../../tools/cinetixx/main.py" )
	  or $output = "can't execute script: $!";

	while ( my $line = <EXEC> ) {
		$output .= $line;
	}
	$self->render( json => $output );
}

sub imageupload {
	my $self = shift;
	$self->render( template => 'admin/upload' );
}

# user login formular
sub login {
	my $self = shift;
	my $name = $self->param('name');
	my $pass = $self->param('pass');
	my $from = $self->param('from');
	$from = url_for('/') unless defined $from;

	# Render template "homepage/login.html.ep" with message
	# send login flash (later)
	unless ( defined $name ) {
		$self->stash( from_url => $from );
		$self->render();
		return;
	}
	$self->app->log->info("login called with $name / $pass");

	# now try to auth...
	#unless ( defined $self->app->userService ) {
	#	my $srv = new Cinema::Service::UserService( dbi => $self->app->dbi );
	#	$self->app->userService( $srv );
	#}
	#my $user = $self->app->userService->auth_login( $name, $pass );
	my $auth_ok = $self->authenticate( $name, $pass );
	$self->app->log->info("login auth user: $auth_ok");

	unless ($auth_ok) {
		# send popup to notify user and return to login form
		$self->notify( warn => 'Password or User does not match' );
		$self->stash( from_url => $from );
		$self->render();
		return;
	}

	# store user in session and send back to "from" if set
	$self->notify(success => 'Welcome ' . $self->current_user->fullname . '!');

	#$self->session->{id} = $user->user_id;
	#$self->session->{login} = $user->login;
	#$self->session->{user} = $user;

	$self->app->log->info("login auth ok - shall redirect? $from");
	$from = '/' unless defined $from;
	$self->redirect_to($from);
}

sub logout {
	my $self = shift;
	$self->session( expires => 1 );
	$self->notify( success => 'Goodbye' );
	$self->redirect_to('/');
}

1;

#

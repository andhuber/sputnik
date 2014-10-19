package Cinema::Site::Admin;
use Mojo::Base 'Mojolicious::Controller';

sub updateDB {
	my $self = shift;

	# call python /tools/cinetixx/main.py here
	# read path to script from config
	my $output;
	my $interpreter = $self->app->config->{'movie-import'}->{'interpreter'};
	my $script = $self->app->config->{'movie-import'}->{'script'};
	my $config = $self->app->config->{'movie-import'}->{'config-param'};
	if ( defined $config && length($config) > 0 )  {
		$config .= " " . $self->app->config_file;
	}
	open(EXEC, '-|', 
		$interpreter ." " . $self->app->home . "/" . $script ." ". $config ." 10")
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
	my $auth_ok = $self->authenticate( $name, $pass );

	unless ($auth_ok) {
		$self->app->log->warn("login auth user $name failed");
		# send popup to notify user and return to login form
		$self->notify( warn => 'Password or User does not match' );
		$self->stash( from_url => $from );
		$self->render();
		return;
	}

	# user i stored in session and send back to "from" if set
	$self->app->log->info("login auth user $name success");
	$self->notify(success => 'Welcome ' . $self->current_user->fullname . '!');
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

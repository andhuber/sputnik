package Cinema::Site::Homepage;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Service::UserService;


# This action will render the main index page
sub index {
  my $self = shift;

  # Render template "homepage/index.html.ep" with message
  $self->stash( msg => 'Willkommen im Sputnik!' );
  $self->render();
}


# This action will render the impressum page
sub impressum {
  my $self = shift;
  # Render template "homepage/impressum.html.ep" with message
  $self->render();
}


# This action will render the "about cinema" page
sub cinema {
  my $self = shift;
  # Render template "homepage/cinema.html.ep" with message
  $self->render();
}


# This action will render the maps page
sub maps {
  my $self = shift;
  # Render template "homepage/maps.html.ep" with message
  $self->render();
}


# This action will render the prices page
sub prices {
  my $self = shift;
  # Render template "homepage/prices.html.ep" with message
  $self->render();
}

sub operations {
  my $self = shift;
  $self->render();
}

sub updateDB {
  my $self = shift;
 
 my $output;
  # call python /tools/cinetixx/main.py here
  open (EXEC, '-|',  
  	"python " .  $self->app->home . "/../../../tools/cinetixx/main.py")
  	or $output = "can't execute script: $!";
  
  while(my $line = <EXEC>) {
  	$output .= $line;
  }
  $self->render(json => $output);
}


# user login formular
sub login {
  my $self = shift;
  my $name = $self->param('name');
  my $pass = $self->param('pass');
  my $from = $self->param('from');

  # Render template "homepage/login.html.ep" with message
  # send login flash (later)
  unless ( defined $name ) {
  	$self->render();
  	return;
  }
  $self->app->log->info("login called with $name / $pass" );
  
  # now try to auth...
  #unless ( defined $self->app->userService ) {
  #	my $srv = new Cinema::Service::UserService( dbi => $self->app->dbi );
  #	$self->app->userService( $srv ); 
  #}
  #my $user = $self->app->userService->auth_login( $name, $pass );
  my $auth_ok = $self->authenticate($name, $pass);
  $self->app->log->info("login auth user: $auth_ok");
  
  unless ( $auth_ok ) {
  	# send popup to notify user and return to login form
    $self->notify(warn => 'Password or User does not match' );
  	$self->render();
  	return;
  }
  
  # store user in session and send back to "from" if set
  $self->notify(success => 'Welcome '.$self->user->fullname.'!' );
  #$self->session->{id} = $user->user_id;
  #$self->session->{login} = $user->login;
  #$self->session->{user} = $user;
  
  $self->app->log->info("login auth ok - shall redirect? $from" );
  $from = '/' unless defined $from;
  $self->redirect_to( $from );
}


sub logout {
  my $self = shift;
  $self->session( expires => 1 );
  $self->notify(success => 'Goodbye' );
  $self->redirect_to( $self->home_page );
}


1;
#
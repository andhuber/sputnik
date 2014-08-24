package Cinema::Site;
use Mojo::Base 'Mojolicious';
use Mojolicious::Plugin::Authentication;
use Mojolicious::Plugin::Notifications::Humane;

use File::Basename 'dirname';
use File::Spec::Functions 'catdir';
use File::ShareDir 'dist_dir';

use Cinema::Service::DbHelper;
use Cinema::Service::UserService;
use strict;
use warnings;

# Every CPAN module needs a version
our $VERSION = '0.1';

# ====== class variables =========
# database handle - initialized on startup
has 'dbi';
has 'userService';


# This method will run once at server start
sub startup {
  my $self = shift;

  
  # Switch to installable home directory
  print "Basedir: ".catdir(dirname(__FILE__), 'Site')."\n";
  $self->home->parse(catdir(dirname(__FILE__), 'Site'));

  # Switch to installable "public" directory
  my $public = $self->home->rel_dir('files/public');
  $self->static->paths->[0] = -d $public ? $public : catdir(dist_dir('Cinema-Site'), 'public');

  # Switch to installable "templates" directory
  my $templates = $self->home->rel_dir('files/templates');
  $self->renderer->paths->[0] = -d $templates ? $templates : catdir(dist_dir('Cinema-Site'), 'templates');
      

  # get db handle for service use...
  my $dbi = Cinema::Service::DbHelper::get_db_handle;
  $self->dbi($dbi);
  
  
  # Authentication - uses UserService to check/load user
  # lazy load UserService
  $self->plugin('authentication' => {
    'autoload_user' => 1,
    'session_key' => 'dfDRrterweerewrffw',
    'load_user' => sub { 
    	my ($ctl, $uid) = @_;
    	unless ( $self->userService ) {
    		my $srv = new Cinema::Service::UserService( dbi => $self->dbi );
    		$self->userService( $srv );
    	}
    	my $user = $self->userService->get( user_id=>$uid );
    	return $user; },
    'validate_user' => sub { 
		my ($ctl, $username, $password, $extradata) = @_;
    	unless ( $self->userService ) {
    		my $srv = new Cinema::Service::UserService( dbi => $self->dbi );
    		$self->userService( $srv );
    	}
		my $user = $self->userService->auth_login( $username, $password );
		return $user->user_id if defined $user;
		return undef; },
    'current_user_fn' => 'user', # compatibility with old code
  });
  
  # Documentation browser under "/perldoc"
  $self->plugin('PODRenderer');
  $self->plugin('Notifications' => {'Humane' => {base_class => 'libnotify'}} );

  # Router
  # public routes
  my $r = $self->routes;
  
  # private routes - auth needed
  my $members_only = $r->route('/members')->to(cb => sub {
    my $self = shift;
    $self->app->log->info('protected ressource called, user has auth: ' 
    		.$self->is_user_authenticated );
    $self->redirect_to('/login') and return 0 unless($self->is_user_authenticated);
    return 1;
  });
 
  # default test route - to be deleted
  $r->get('/welcome')->to('example#welcome');
  
  # Normal route to controller
  $r->get('/')->to('homepage#index');
  $r->get('/contact')->to('homepage#impressum');
  $r->get('/cinema')->to('homepage#cinema');
  $r->get('/maps')->to('homepage#maps');
  $r->get('/prices')->to('homepage#prices');
  $r->route('/login')->via('GET','POST')->to('homepage#login');
  $r->route('/admin')->to('homepage#admin');
  $r->route('/admin/update')->to('homepage#updateDB');
  
  # news system - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/news')->to('news#viewLatest');
  $r->get('/news/edit')->to('news#edit');
  $r->get('/news/edit/:id')->to('news#editGet');
  $r->post('/news/edit/:id')->to('news#editPost');
  $r->post('/news/create')->to('news#create');
  $r->route('/news/delete/:id')->to('news#delete');
  $r->route('/news/publish/:id')->to('news#publish');

  $members_only->route('/news/edit')->to('news#edit');
  $members_only->route('/news/create')->to('news#create');
  $members_only->route('/news/delete/:id')->to('news#delete');
  
  # program - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/program')->to('program#viewCurrentWeek');
}

1;

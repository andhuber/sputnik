package Cinema::Site;
use Mojo::Base 'Mojolicious';
use Mojolicious::Plugin::Authentication;
use Mojolicious::Plugin::Notifications::Humane;

use File::Basename 'dirname';
use File::Spec::Functions 'catdir';
use File::ShareDir 'dist_dir';

use Cinema::Service::DbHelper;
use Cinema::Service::UserService;
use Cinema::Service::PagesService;
use strict;
use warnings;

# Every CPAN module needs a version
our $VERSION = '0.1';

# ====== class variables =========
# database handle - initialized on startup
has 'dbi';
has 'userService';
has 'pagesService';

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
  
 $self->pagesService( new Cinema::Service::PagesService(dbi => $dbi));

  # Authentication - uses UserService to check/load user
  # lazy load UserService
  $self->plugin('authentication' => {
    'autoload_user' => 1,
    'session_key' => 'dfDRrterweerewrffw',
    'load_user' => sub { 
    	my ($ctl, $uid) = @_;
    	unless ( $ctl->app->userService ) {
    		my $srv = new Cinema::Service::UserService( dbi => $ctl->app->dbi );
    		$ctl->app->userService( $srv );
    	}
    	my $user = $ctl->app->userService->get( user_id=>$uid );
    	return $user; },
    'validate_user' => sub { 
		my ($ctl, $username, $password, $extradata) = @_;
    	unless ( $ctl->app->userService ) {
    		my $srv = new Cinema::Service::UserService( dbi => $ctl->app->dbi );
    		$ctl->app->userService( $srv );
    	}
		my $user = $ctl->app->userService->auth_login( $username, $password );
		return $user->user_id if defined $user;
		return undef; }
  });
  
  # Documentation browser under "/perldoc"
#  $self->plugin('PODRenderer');
  $self->plugin('Notifications' => {'Humane' => {base_class => 'libnotify'}} );
  $self->plugin( 'Memorize' );

  # Router
  # =========================================
  # public routes
  my $r = $self->routes;
  
  # private routes - auth needed
  my $auth_bridge = $r->bridge('/members')->to(cb => sub {
    my $self = shift;
    $self->app->log->info('protected ressource called, user has auth: ' 
    		.$self->is_user_authenticated );
    $self->redirect_to('/login') and return 0 unless($self->is_user_authenticated);
    return 1;
  });

  # Normal route to controller
  $r->get('/')->to('homepage#index');
  #$r->get('/contact')->to('homepage#impressum');
  $r->get('/cinema')->to('homepage#cinema');
  $r->get('/maps')->to('homepage#maps');
  $r->get('/prices')->to('homepage#prices');
  $r->get('/logout')->to('admin#logout');
  $r->route('/login')->via('GET','POST')->to('admin#login');

  $r->get('/show/:url')->to('pages#show');

  $r->get('/admin')->to('admin#admin');
  $r->get('/admin/updatedb')->to('admin#updateDB');

  
  # load bianry images from our db
  $r->get('/m-image/:id')->to('program#get_image');
  
  # news system - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/news')->to('news#viewLatest');
  $r->get('/news/edit')->to('news#edit');
  $r->get('/news/edit/:id')->to('news#get_item');
  $r->post('/news/edit/:id')->to('news#edit_item');
  $r->post('/news/create')->to('news#create');
  $r->delete('/news/delete/:id')->to('news#delete_item');
  $r->post('/news/publish/:id')->to('news#publish');

  # setup all news route with auth for RESTful service
  $auth_bridge->get('news')->to('news#edit');
  $auth_bridge->get('news/:id')->to('news#get_item');
  $auth_bridge->post('news/:id')->to('news#edit_item');
  $auth_bridge->delete('news/:id')->to('news#delete_item');
  $auth_bridge->route('news/create')->via('POST','PUT')->to('news#create');
  $auth_bridge->get('/news/:id/publish/:publish')->to('news#publish');
  
  $r->get('/pages/edit')->to('pages#edit');
  $r->post('/pages/move/:id')->to('pages#move');
  $r->get('/pages/edit/:id')->to('pages#get_item');
  $r->post('/pages/edit/:id')->to('pages#edit_item');
  $r->post('/pages/create')->to('pages#create');
  $r->route('/pages/delete/:id')->to('pages#delete_item');
  $r->post('/pages/publish/:id')->to('pages#publish');
  
  $auth_bridge->get('/program/edit')->to('program#edit');
  
  # program - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/program')->to('program#viewCurrentWeek');
  $r->get('/program/show/:id')->to('program#view_show');
  $r->get('/program/movie/:id')->to('program#view_movie');

}


#$ENV{MOJO_BASE_DEBUG} = 1;

1;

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
use Cinema::Service::CMSImageService;
use strict;
use warnings;
use utf8;

# Every CPAN module needs a version
our $VERSION = '0.1';

# ====== class variables =========
# database handle - initialized on startup
has 'dbi';
has 'userService';
has 'pagesService';
has 'cmsImageService';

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
      
  # check if upload dir exists, if not make it
  if ( !-d $self->home->rel_dir('files/upload/') ) {
   	mkdir($self->home->rel_dir('files/upload/'))
  }

  # get db handle for service use...
  my $dbi = Cinema::Service::DbHelper::get_db_handle;
  $self->dbi($dbi);
  
 $self->pagesService( new Cinema::Service::PagesService(dbi => $dbi));
 $self->cmsImageService( new Cinema::Service::CMSImageService(dbi => $dbi));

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

  # overwrite existing json render content-type, add utf-8 charset explicit
  # needed for firefox (and other?)
  $self->types->type(json => 'application/json; charset=utf-8'); 
     
  # Documentation browser under "/perldoc"
  #$self->plugin('PODRenderer');
  $self->plugin('Notifications' => {'Humane' => {base_class => 'libnotify'}} );
  $self->plugin('Memorize');

  # Router
  # =========================================
  # public routes
  my $r = $self->routes;
  
  # private routes - auth needed
  my $auth_bridge = $r->bridge('/members')->to(cb => sub {
    my $self = shift;
    $self->app->log->info('protected ressource called, user has auth: ' 
    		.$self->is_user_authenticated );
    $self->redirect_to('/login?from='.$self->req->url) and return 0 unless($self->is_user_authenticated);
    return 1;
  });

  # Normal route to controller
  $r->get('/')->to('homepage#index');
  $r->get('/contact')->to('homepage#impressum');
  $r->get('/logout')->to('admin#logout');
  $r->route('/login')->via('GET','POST')->to('admin#login');

  $r->get('/show/:url')->to('pages#show');

  $auth_bridge->get('/admin')->to('admin#admin');
  $auth_bridge->get('/admin/updatedb')->to('admin#updateDB');
  $auth_bridge->get('/admin/imageupload')->to('admin#imageupload');

  # load binary images from our db
  $r->get('/m-image/:id')->to('program#get_image');
  $r->get('/m-thumb/:id')->to('program#get_image_thumb');
  $r->get('/image/:id')->to('pages#get_image');
  $r->get('/thumb/:id')->to('pages#get_image_thumb');
  
  # news system - view
  $r->get('/news')->to('news#view_published');

  # setup all news route with auth for RESTful service
  $auth_bridge->get('/news')->to('news#edit');
  $auth_bridge->get('/news/:id')->to('news#get_item');
  $auth_bridge->post('/news/:id')->to('news#edit_item');
  $auth_bridge->delete('/news/:id')->to('news#delete_item');
  $auth_bridge->post('/news')->to('news#create');
  $auth_bridge->get('/news/:id/publish/:publish')->to('news#publish');
 
  # user management
  $auth_bridge->get('users')->to('useradmin#list_user');
  $auth_bridge->post('users')->to('useradmin#create_user');
  $auth_bridge->get('users/:id')->to('useradmin#get_user');
  $auth_bridge->post('users/:id')->to('useradmin#edit_user');
  $auth_bridge->delete('users/:id')->to('useradmin#delete_user');
  $auth_bridge->post('users/:id/password')->to('useradmin#edit_password');
  
  $auth_bridge->get('/pages')->to('pages#edit');
  $auth_bridge->get('/pages/:id/move/:dir')->to('pages#move');
  $auth_bridge->get('/pages/:id')->to('pages#get_item');
  $auth_bridge->post('/pages/:id')->to('pages#edit_item');
  $auth_bridge->post('/pages')->to('pages#create');
  $auth_bridge->delete('/pages/:id/delete')->to('pages#delete_item');
  $auth_bridge->get('/pages/:id/publish/:publish')->to('pages#publish');
  
  $auth_bridge->post('/cms/images/:id')->to('pages#save');
  $auth_bridge->delete('/cms/images/:id')->to('pages#delete');
  
  $auth_bridge->get('/movies')->to('program#showMovies');
  $auth_bridge->get('/movies/:id')->to('program#edit_movie');
  $auth_bridge->post('/movies/:id')->to('program#save_movie');
  $auth_bridge->post('/movies/images/:id')->to('program#save_image');
  $auth_bridge->delete('/movies/images/:id')->to('program#delete_image');
  $auth_bridge->post('/movies/images/upload/:id')->to('program#upload_image');
  $auth_bridge->get('/program/preview/list')->to('program#preview_week');
  $auth_bridge->get('/program/preview/details')->to('program#preview_details');
  
  # program - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/program')->to('program#viewCurrentWeek');
  $r->get('/program/show/:id')->to('program#view_show');
  $r->get('/program/movie/:id')->to('program#view_movie');
  $r->get('/program_long')->to('program#program_of_week_long');

}


#$ENV{MOJO_BASE_DEBUG} = 1;
#$ENV{DBIX_CUSTOM_DEBUG} = 1;

1;

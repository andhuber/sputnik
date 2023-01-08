package Cinema::Site;
use Mojo::Base 'Mojolicious';
use Mojolicious::Plugin::Authentication;
use Mojolicious::Plugin::Notifications::Humane;
use Mojolicious::Plugin::Mail;

use File::Basename 'dirname';
use File::Spec::Functions qw'catdir rel2abs';
use File::ShareDir 'dist_dir';
use Cwd;

use Cinema::Utils::DbHelper;
use Cinema::Utils::ConfigHelper;
use Cinema::Service::UserService;
use Cinema::Service::PagesService;
use Cinema::Service::CMSImageService;
use Cinema::Service::ProgramService;
use strict;
use warnings;
use utf8;

# Every CPAN module needs a version
our $VERSION = '0.2';

# ====== class variables =========
# base working dir, without lib directory etc.: .../sputnik-website/
has home_path => sub {
	my $path = $ENV{CINEMA_HOME} || getcwd;
	return File::Spec->rel2abs($path);
};

# config file, defaults to 'config.json' or name set from default mojolicious
# MOJO_CONFIG environment variable
has config_file => sub {
	my $self = shift;
	return $ENV{MOJO_CONFIG} if $ENV{MOJO_CONFIG};
	my $file = rel2abs( 'config.json', $self->home_path );
	return $file if  -e $file;
	return rel2abs( 'config.json', dirname(__FILE__) );
};

# database handle - initialized on startup
has dbi => sub {
	my $self = shift;
	Cinema::Utils::DbHelper::get_db_handle( $self->config );
};

has userService => sub {
	Cinema::Service::UserService->new( dbi => shift->dbi );
};

has pagesService => sub {
	Cinema::Service::PagesService->new( dbi => shift->dbi );
};

has cmsImageService => sub {
	Cinema::Service::CMSImageService->new( dbi => shift->dbi );
};

has programService => sub {
	Cinema::Service::ProgramService->new( dbi => shift->dbi );
};

# This method will run once at server start
sub startup {
	my $self = shift;

	$self->init_app_dirs();
	$self->load_config;
	$self->init_logging();

	# Authentication - uses UserService to check/load user
	# lazy load UserService
	$self->plugin(
		'authentication' => {
			'autoload_user' => 1,
			'session_key'   => 'dfDRrterweerewrffw',
			'load_user'     => sub {
				my ( $ctl, $uid ) = @_;
				my $user = $ctl->app->userService->get( user_id => $uid );
				return $user;
			},
			'validate_user' => sub {
				my ( $ctl, $username, $password, $extradata ) = @_;
				my $user =
				  $ctl->app->userService->auth_login( $username, $password );
				return $user->user_id if defined $user;
				return undef;
			  }
		}
	);

	# overwrite existing json render content-type, add utf-8 charset explicit
	# needed for firefox (and other?)
	$self->types->type( json => 'application/json; charset=utf-8' );

	# Documentation browser under "/perldoc"
	#$self->plugin('PODRenderer');
	$self->plugin(
		'Notifications' => { 'Humane' => { base_class => 'jackedup' } }
	);
	$self->plugin('Memorize');
	$self->configure_mail_plugin();

	# for production: limit memory used before task is replaced by new one
	if ($ENV{HYPNOTOAD_APP}) {
		if ($ENV{HYPNOTOAD_SIZELIMIT}) {
			#use Mojolicious::Plugin::SizeLimit;
			#$self->app->log->info("using max-size plugin with $ENV{HYPNOTOAD_SIZELIMIT}");
			#$self->plugin('SizeLimit', max_unshared_size => $ENV{HYPNOTOAD_SIZELIMIT});
			#1;
		}
		# alternativ way to configure some hypnotoad settings like number of worker threads
		if ($ENV{HYPNOTOAD_WORKERS}) {
			$self->app->log->info( "setting hypnotoad workers to $ENV{HYPNOTOAD_WORKERS}" );
			$self->config->{hypnotoad}->{workers} = $ENV{HYPNOTOAD_WORKERS};
		}
		if ($ENV{HYPNOTOAD_ACCEPTS}) {
			$self->app->log->info( "setting hypnotoad accepts to $ENV{HYPNOTOAD_ACCEPTS}" );
			$self->config->{hypnotoad}->{accepts} = $ENV{HYPNOTOAD_ACCEPTS};
		}
	}

	$self->sessions->cookie_name('mojo')->default_expiration(3600);

	# Router
	# =========================================
	# public routes
	my $r = $self->routes;

	# private routes - auth needed, role does not matter (user/admin)
	my $auth_bridge = $r->under('/members' => sub {
			my $self = shift;
			$self->app->log->debug( 'protected ressource called, user has auth: '
				  . $self->is_user_authenticated );

			if ($self->req->is_secure) {
				$self->session(secure => 1);
			}
			$self->redirect_to( '/login?from=' . $self->req->url ) and return 0
			  unless ( $self->is_user_authenticated );
			return 1;
		}
	);
	# private routes - auth needed as admin
	my $admin_bridge = $r->under('/members' => sub {
			my $self = shift;
			$self->app->log->debug( 'protected admin ressource called, user has auth: '
				  . $self->current_user->is_admin() );

			if ($self->req->is_secure) {
				$self->session(secure => 1);
			}
			if ( $self->is_user_authenticated ) {
				if (!$self->current_user->is_admin()) {
					$self->render(template => 'error403', status => 403);
					return 0;
				}
			}
			else {
				$self->redirect_to( '/login?from=' . $self->req->url );
				return 0;
			}
			return 1;
		}
	);

	# Normal route to controller
	$r->get('/')->to('homepage#index');
	$r->get('/contact')->to('homepage#impressum');
	$r->post('/contact')->to('homepage#send_contact');
	$r->get('/logout')->to('admin#logout');
	$r->get('/login')->to('admin#login');
	$r->post('/login')->to('admin#login');

	$r->get('/search')->to('homepage#search');

	$r->get('/show/:url')->to('pages#show');

	$r->get('/members')->to( cb => sub { shift->redirect_to('/members/admin') });
	$auth_bridge->get('/admin')->to('admin#admin');
	$auth_bridge->get('/admin/updatedb')->to('admin#updateDB');
	$auth_bridge->get('/admin/imageupload')->to('admin#imageupload');
	$auth_bridge->get('/admin/export/next_week.pdf')->to('admin#export_program_pdf');
	$auth_bridge->get('/admin/export/next_week_flyer')->to('admin#export_program_flyer');
	$auth_bridge->get('/admin/flyerupload')->to('admin#flyerupload');
	$auth_bridge->get('/admin/flyerdisplay')->to('admin#get_uploaded_flyers');
	$auth_bridge->post('/admin/flyers_all_in_one')->to('admin#flyers_all_in_one');
	$auth_bridge->get('/admin/im-export')->to('admin#im_export');
	$auth_bridge->get('/admin/defaultpage')->to('admin#list_default_pages');
	$auth_bridge->post('/admin/defaultpage')->to('admin#edit_default_page');

	# load binary images from our db
	$r->get('/m-image/:id')->to('program#get_image');
	$r->get('/m-thumb/:id')->to('program#get_image_thumb');
	$r->get('/image/:id')->to('pages#get_image');
	$r->get('/thumb/:id')->to('pages#get_image_thumb');

	# news system - view
	$r->get('/news')->to('news#view_published');

	# newsletter with management
	$r->post('newsletter/subscribe')->to('homepage#newsletter_subscribe');
	$r->get('newsletter/optin')->to('homepage#newsletter_subscribe_optin');
	$r->post('newsletter/unsubscribe')->to('homepage#newsletter_unsubscribe');

	# setup all news route with auth for RESTful service
	$auth_bridge->get('/news')->to('news#list_shortened');
	$auth_bridge->get('/news/:id')->to('news#get');
	$auth_bridge->post('/news/:id')->to('news#edit');
	$auth_bridge->delete('/news/:id')->to('news#delete');
	$auth_bridge->post('/news')->to('news#create');
	$auth_bridge->get('/news/:id/publish/:publish')->to('news#publish');

	# user management
	$admin_bridge->get('users')->to('useradmin#list_user');
	$admin_bridge->post('users')->to('useradmin#create_user');
	$admin_bridge->get('users/:id')->to('useradmin#get_user');
	$admin_bridge->post('users/:id')->to('useradmin#edit_user');
	$admin_bridge->delete('users/:id')->to('useradmin#delete_user');
	$auth_bridge->post('users/:id/password')->to('useradmin#edit_password');

	# cms - pages and images
	$auth_bridge->get('/menu/order')->to('pages#edit_menu');
	$auth_bridge->put('/menu/main')->to('pages#save_menu_main');
	$auth_bridge->put('/menu/footer')->to('pages#save_menu_footer');

	$auth_bridge->get('/pages')->to('pages#edit');
	$auth_bridge->get('/pages/:id/move/:dir')->to('pages#move');
	$auth_bridge->get('/pages/:id')->to('pages#get_item');
	$auth_bridge->post('/pages/:id')->to('pages#edit_item');
	$auth_bridge->post('/pages')->to('pages#create');
	$auth_bridge->delete('/pages/:id/delete')->to('pages#delete_item');
	$auth_bridge->get('/pages/:id/publish/:publish')->to('pages#publish');

	$auth_bridge->get('/cms/images')->to('pages#getAllIds');
	$auth_bridge->post('/cms/images')->to('pages#save_image');
	$auth_bridge->delete('/cms/images/:id')->to('pages#delete');
	$auth_bridge->post('/cms/flyer')->to('admin#save_flyer');

	# movie edits
	$auth_bridge->get('/movies')->to('program#list_movies');
	$auth_bridge->get('/movies/:id')->to('program#edit_movie');
	$auth_bridge->post('/movies/:id')->to('program#save_movie');
	$auth_bridge->get('/movies/:id/images')->to('program#get_movie_images');
	$auth_bridge->get('/events/:id/images')->to('program_event#get_event_images');
	$auth_bridge->post('/movies/:mid/images')->to('program#save_image');
	$auth_bridge->post('/events/:eid/images')->to('program#save_image');
	$auth_bridge->delete('/movies/:mid/images')->to('program#delete_image');
	$auth_bridge->delete('/movies/:mid/images/:iid')->to('program#delete_image');
	$auth_bridge->delete('/events/:eid/images')->to('program#delete_image');
	$auth_bridge->delete('/events/:eid/images/:iid')->to('program#delete_image');
	$auth_bridge->post('/movies/:mid/images/upload')->to('program#upload_image');
	$auth_bridge->post('/events/:eid/images/upload')->to('program#upload_image');
	$auth_bridge->put('/movies/:id/featured/:featured')->to(controller => 'program', action => 'movie_set_featured' );

	$auth_bridge->get('/program/preview/list-movies')->to('program#preview_week_movies');
	$auth_bridge->get('/program/preview/details')->to('program#preview_details');
	$auth_bridge->get('/program/preview/list-shows')->to('program#preview_week_shows');

	$auth_bridge->get('/program/events')->to(controller => 'program_event', action => 'list_events');
	$auth_bridge->get('/program/events/:id')->to(controller => 'program_event', action => 'get_event');
	$auth_bridge->put('/program/events/:id')->to(controller => 'program_event', action => 'save_event');
	$auth_bridge->put('/program/events/:id/publish/:publish')->to(controller => 'program_event', action => 'publish_event' );

	# this is for file-upload plugin - it issues an get request on init
	$auth_bridge->get('/movies/images' => sub { $self->render( json => [] ) } );

	# movie preview edit
	$auth_bridge->get('/program/coming-soon')->to('program#list_movie_comingsoon');
	$auth_bridge->post('/program/coming-soon')->to('program#create_movie_comingsoon');
	$auth_bridge->post('/program/coming-soon/order')->to('program#order_movie_comingsoon');
	$auth_bridge->get('/program/coming-soon/:id')->to('program#get_movie_comingsoon');
	$auth_bridge->put('/program/coming-soon/:id')->to('program#edit_movie_comingsoon');
	$auth_bridge->delete('/program/coming-soon/:id')->to('program#delete_movie_comingsoon');
	$auth_bridge->put('/program/coming-soon/:id/publish/:publish')->to('program#publish_movie_comingsoon');

	# program - view
	#   for admins: list-all / edit / create / delete n stuff
	$r->get('/program')->to('program#view_current_week');
	$r->get('/program/tickets')->to('program#tickets');
	$r->get('/program/tickets/:showid')->to('program#tickets');
	$r->get('/program/movies')->to(controller => 'program', action => 'view_current_movies',
			movies => 'all', show_events => 'true' );
	$r->get('/program/movies/week')->to(controller => 'program', action => 'view_current_movies');
	$r->get('/program/show/:id')->to('program#view_show');
	$r->post('/program/movies')->to('program#view_filtered_movies');
	$r->get('/program/movie/:id')->to('program#view_movie');
	$r->get('/program/long')->to('program#program_of_week_long');
	$r->get('/program/short')->to('program#program_of_week_short');
	$r->get('/program/coming-soon')->to('program#view_coming_soon');

	$r->get('/program/featured')->to(controller => 'program_event', action => 'view_featured');
	# new route - only static event page from cms
	$r->get('/program/events')->to(controller => 'program_event', action => 'view_static_events');
	# alternative route - events from movies if avail, cms page otherwise
	#$r->get('/program/events')->to(controller => 'program_event', action => 'view_coming_events');
	$r->get('/program/event/:id')->to(controller => 'program_event', action => 'view_event');

	$r->get('/error-403')->to('error-403')
}


sub configure_mail_plugin {
	my $self = shift;
	my $mail_conf = {
		from => $self->config->{'contact'}->{'mail_from'},
		type => 'text/plain',
		charset => 'utf-8',
		encoding => 'quoted-printable'
	};

	# default mailer is local sendmail - reconfigure if config sets "smtp"
	if ( $self->config->{'mail'}->{'mailer'} eq 'smtp' ) {

		$self->log->info( 'configure external smtp server' );
		$mail_conf->{how} = 'smtp';
		$mail_conf->{howargs} = [ $self->config->{'mail'}->{'smtp_server'},
				AuthUser => $self->config->{'mail'}->{'smtp_user'},
				AuthPass => $self->config->{'mail'}->{'smtp_pass'} ];
		if ($self->config->{'mail'}->{'smtp-port'}) {
			push @{$mail_conf->{howargs}}, 'Port';
			push @{$mail_conf->{howargs}}, $self->config->{'mail'}->{'smtp-port'};
		}
	}
	# email sending via templates
	$self->plugin('mail' => $mail_conf);
}


sub init_app_dirs {
	my $self = shift;

	# all folders are now directly within the project dir (same level as script or lib folder)
	print "Basedir: " . $self->home->detect('Cinema::Site') . "\n";

	# <project_dir>/files/public if exists, otherwise lib/Cinema/Site/files/public
	my $public = $self->home->rel_file('files/public');
	$self->static->paths->[0] =
	  -d $public ? $public : catdir(dirname(__FILE__), 'Site', 'files', 'public');

	#"templates" dir same as public one
	my $templates = $self->home->rel_file('files/templates');
	$self->renderer->paths->[0] =
	  -d $templates ? $templates : catdir(dirname(__FILE__), 'Site', 'files', 'templates' );

	# check if upload dir exists, if not make it
	$self->home->rel_file('files/upload/')->make_path;
}

sub load_config {
	my $app = shift;
	print "load config file " . $app->config_file . "\n";
	$app->plugin( JSONConfig => {
		file    => $app->config_file,
		default => Cinema::Utils::ConfigHelper::get_default_config(),
	});

	# add the files directories to array of static content folders
	# TODO don't repeat
	foreach my $dir ( @{ $app->config->{extra_static_paths} } ) {

		# convert relative paths to relative one (to home dir)
		$dir = $app->_to_abs($dir);
		push @{ $app->static->paths }, $dir if -d $dir;
	}

	# normalize and make helper for upload directory
	my $upload;
	if ( my $dir = $app->config->{upload_path} ) {
		$upload = $app->_to_abs($dir);
	}
	if ( -d $upload ) {
		push @{ $app->static->paths }, $upload;
		$app->config->{upload_path} = $upload;
		$app->helper( upload_path => sub { $upload } );
	}
	else {
		$app->helper( upload_path => sub { 0 } );
	}

	if ( my $secrets = $app->config->{secrets} ) {
		$app->secrets($secrets) if @$secrets;
	}
}

# configue log file and level if set
sub init_logging {
	my $self = shift;
	if ($self->config->{'logging'}) {
		my $file = $self->config->{'logging'}->{'file'} || undef;
		my $level = $self->config->{'logging'}->{'level'} || 'info';

		if ($file) {
			$self->app->log(Mojo::Log->new(path => $file, level => $level));
		}
	}
}

# convert relative path name to absolut base on working director ($self->home_dir)
sub _to_abs {
  my ($self, $dir) = @_;
  unless ( File::Spec->file_name_is_absolute( $dir ) ) {
    $dir = $self->home->rel_file( $dir );
  }
  return $dir;
}

# TUE, WED -> next Thursday, all other days -> last Thursday
sub _get_closest_thursday {
	my $self = shift;
	my $shift_day = shift // 2;
	my $date = DateTime->today();

	my $current_day = $date->day_of_week();
	my $thursday = 4;

	# current day is before shift day: modify index in order for algorithm to work correctly
	if ( $current_day < $shift_day ) {
		$current_day += 7;
	}
	# go forward / back to closest Thursday
	if ( $current_day != $thursday ) {
		my $difference = $thursday - $current_day;
		$date->add( days => ( $difference ) );
	}
	return $date;
}

#$ENV{MOJO_BASE_DEBUG} = 1;
#$ENV{DBIX_CUSTOM_DEBUG} = 1;

1;

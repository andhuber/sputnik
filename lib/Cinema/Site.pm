package Cinema::Site;
use Mojo::Base 'Mojolicious';

use File::Basename 'dirname';
use File::Spec::Functions 'catdir';
use File::ShareDir 'dist_dir';

# Every CPAN module needs a version
our $VERSION = '1.0';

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
      

  # Documentation browser under "/perldoc"
  $self->plugin('PODRenderer');


  # Router
  my $r = $self->routes;

  # default test route - to be deleted
  $r->get('/welcome')->to('example#welcome');
  
  # Normal route to controller
  $r->get('/')->to('homepage#index');
  $r->get('/contact')->to('homepage#impressum');
  $r->get('/cinema')->to('homepage#cinema');
  $r->get('/maps')->to('homepage#maps');
  $r->get('/prices')->to('homepage#prices');
  
  # news system - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/news')->to('news#viewPublic');
  
  # program - view
  #   for admins: list-all / edit / create / delete n stuff
  $r->get('/program')->to('program#viewCurrentWeek');
}

1;

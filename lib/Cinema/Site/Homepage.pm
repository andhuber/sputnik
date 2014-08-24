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

1;
#
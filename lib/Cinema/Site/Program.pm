package Cinema::Site::Program;
use Mojo::Base 'Mojolicious::Controller';

# This action will render a template
sub viewCurrentWeek {
  my $self = shift;

  # Render template "program/viewCurrentWeek.html.ep" with message
  $self->render();
}

1;

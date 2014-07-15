package Cinema::Site::News;
use Mojo::Base 'Mojolicious::Controller';

# This action will render a template
sub viewLatest {
  my $self = shift;

  # Render template "news/viewLatest.html.ep" with message
  $self->render();
}

1;

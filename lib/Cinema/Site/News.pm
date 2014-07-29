package Cinema::Site::News;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Service::NewsService;


# This action will render a template
sub viewLatest {
  my $self = shift;

  my @newsList = Cinema::Service::NewsService->list(10);
  # Render template "news/viewLatest.html.ep" with message
  $self->stash( list => \@newsList );
  $self->render();
}


sub edit {
  my $self = shift;
  $self->render();
}


sub create {
  my $self = shift;
  $self->render();
}


sub delete {
  my $self = shift;
  $self->render();
}



1;

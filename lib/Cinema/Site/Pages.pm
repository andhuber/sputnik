package Cinema::Site::Pages;
use Mojo::Base 'Mojolicious::Controller';

sub show {
	my $self = shift;
	my $url = $self->param('url');
	my @data = $self->app->pagesService->get($url);
	$self->stash( page => $data[0] );
	$self->render();
}


1;
#
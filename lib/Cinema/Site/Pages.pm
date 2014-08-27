package Cinema::Site::Pages;
use Mojo::Base 'Mojolicious::Controller';

sub show {
	my $self = shift;
	my $url = $self->param('url');
	my @data = $self->app->pagesService->getByUrl($url);
	$self->stash( page => $data[0] );
	$self->render();
}

sub edit {
	my $self = shift;
	my @list = $self->app->pagesService->sortedList();
	$self->app->log->info("pages/edit called, rendering pages list for /pages/edit");
	$self->stash( list => \@list );
	$self->render();
}


1;
#
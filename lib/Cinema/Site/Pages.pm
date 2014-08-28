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

sub move {
	my $self = shift;
	my $id = $self->param('id');
	my $jsondata = $self->req->json;
	my $mode = $jsondata->{"mode"};
	$self->app->log->info("pages/move called, id: " + $id + ", mode: " + $mode);
	if($mode == "down") {
		$self->app->pagesService->moveDown($id);
	}
	$self->render(json => 'ok');
}


1;
#
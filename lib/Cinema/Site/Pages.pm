package Cinema::Site::Pages;
use Mojo::Base 'Mojolicious::Controller';
use Scalar::Util qw(looks_like_number);

sub show {
	my $self = shift;
	my $url = $self->param('url');
	$self->render(text => "item not found", status => 404) unless defined ($url);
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
	$self->render(text => "item not found", status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	my $mode = $jsondata->{"mode"};
	$self->app->log->info("pages/move called, id: " + $id + ", mode: " + $mode);
	
	if($mode eq 'down') {
		$self->app->pagesService->moveDown($id);
	} elsif($mode eq 'up') {
		$self->app->pagesService->moveUp($id);
	} elsif(looks_like_number($mode)) {
		$self->app->pagesService->moveToPos($id, $mode);
	}
	$self->render(json => 'ok');
}


1;
#
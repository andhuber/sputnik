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

sub create {
	my $self = shift;
	my $jsondata = $self->req->json;
	
	$self->app->log->info("create called, creating new page");
	
	my $last = $self->app->pagesService->insert($jsondata);
	
	if($last != -1) {
		$self->app->memorize->expire('nav_menu');
		$self->render(json => 'ok');
	} else {
		$self->render(text => "duplicate key entry", status => 409);
	}
}

sub edit {
	my $self = shift;
	my @list = $self->app->pagesService->sortedList();
	$self->app->log->info("pages/edit called, rendering pages list for /pages/edit");
	$self->stash( list => \@list );
	$self->render();
}

# render json data
sub get_item {
	my $self = shift;
	my $id = $self->param('id');
	$self->render(text => "item not found", status => 404) unless defined ($id);
	
	my @list = $self->app->pagesService->getById($id);
	my $page = $list[0];
	
	$self->app->log->info("editGet called, rendering entry with id " . $id);
	$self->render(json => $page );
}

sub edit_item {
	my $self = shift;
	my $id = $self->param('id');
	$self->render(text => "item not found", status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	
	$self->app->log->info("editPost called, updating entry with id " . $id);
	$self->app->pagesService->update($id, $jsondata);
	$self->app->memorize->expire('nav_menu');
	$self->render(json => 'ok');
}

sub move {
	my $self = shift;
	my $id = $self->param('id');
	$self->render(text => "item not found", status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	my $mode = $self->param('dir');
	$self->app->log->info("pages/move called, id: " + $id + ", mode: " + $mode);
	
	if($mode eq 'down') {
		$self->app->pagesService->moveDown($id);
	} elsif($mode eq 'up') {
		$self->app->pagesService->moveUp($id);
	} elsif(looks_like_number($mode)) {
		$self->app->pagesService->moveToPos($id, $mode);
	}
	$self->app->memorize->expire('nav_menu');
	$self->render(json => 'ok');
}

sub publish {
	my $self = shift;
	my $id = $self->param('id');
	my $doPublish = 0;
	
    if ( defined $self->param('publish') ) {
    	$doPublish = 1 if ( lc($self->param('publish')) == 1 );
    }
    else {
		my $jsondata = $self->req->json;
		$doPublish = $jsondata-> {'publish'};
    }
  
	if($doPublish == 1) {
  		$self->app->log->info("pubishing page with id " . $id);
  		$self->app->pagesService->publish($id);
	} else {
		$self->app->log->info("unpubishing page with id " . $id);
		$self->app->pagesService->unpublish($id);
	}
  	$self->app->memorize->expire('nav_menu');
	$self->render(json => 'ok');
}

sub delete_item {
	my $self = shift;
	my $id = $self->param('id');
  
	$self->app->log->info("delete called, deleting page with id " . $id);
	$self->app->pagesService->delete_item($id);
	$self->app->memorize->expire('nav_menu');
	$self->render(json => 'ok');
}

1;
#
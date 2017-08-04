package Cinema::Site::Pages;
use Mojo::Base 'Mojolicious::Controller';
use Scalar::Util qw(looks_like_number);
use TryCatch;
use Cinema::Utils::FormatHelper qw(get_image_type);


sub show {
	my $self = shift;
	my $url = $self->param('url');
	return $self->render( template => 'error404', status => 404) unless defined ($url);
	my $data = $self->app->pagesService->getByUrl($url);
	return $self->render( template => 'error404', status => 404) unless defined $data;
	if ( $data->{'editable'} ) {
		$self->stash( page => $data );
		$self->render();
	}
	else {
		# use url as is, nix cms - redirect
		$self->redirect_to($data->{'url'});
	}
}

sub create {
	my $self = shift;
	my $jsondata = $self->req->json;
	
	$self->app->log->info("create called, creating new page");
	
	my $last = $self->app->pagesService->insert($jsondata);
	
	if($last != -1) {
		$self->app->memorize->expire('nav_menu_main');
		$self->app->memorize->expire('nav_footer');
		$self->render(json => 'ok');
	} else {
		$self->render(text => "duplicate key entry", status => 409);
	}
}

sub edit {
	my $self = shift;
	my @list = $self->app->pagesService->sortedList($self->app->pagesService->menu_all);
	$self->app->log->info("pages/edit called, rendering pages list for /pages/edit");
	$self->stash( list => \@list );
	$self->render();
}

# render json data
sub get_item {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($id);
	
	my @list = $self->app->pagesService->getById($id);
	my $page = $list[0];
	
	$self->app->log->info("editGet called, rendering entry with id " . $id);
	$self->render(json => $page );
}

sub edit_item {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	
	$self->app->log->info("editPost called, updating entry with id " . $id);
	
	my $updatedRow = $self->app->pagesService->update($id, $jsondata);
	if($updatedRow != -1) {
		$self->app->memorize->expire('nav_menu_main');
		$self->app->memorize->expire('nav_footer');
		$self->render(json => 'ok');
	} else {
		$self->render(text => "duplicate key entry", status => 409);
	}
}


sub edit_menu {
	my $self = shift;
	
	# get booth lists
	my $pSvc = $self->app->pagesService;
	my @footer_active_pages = $pSvc->sortedList( $pSvc->menu_footer );
	my @all_pages = $pSvc->sortedList( $pSvc->menu_all );
	my @footer_inactive_pages;
	
	# and now add all to inactive list when not active
	for my $page (@all_pages) {
		if ($page->{'published'}) {
			if (!defined $page->{'order_footer'} || $page->{'order_footer'} == 0) {
				push @footer_inactive_pages, $page;
			}
		}
	}
	
	$self->stash(footer_active_pages => \@footer_active_pages, 
				 footer_inactive_pages => \@footer_inactive_pages);
	$self->render();
}


sub move {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	my $mode = $self->param('dir');
	$self->app->log->info("pages/move called, id: " + $id + ", mode: " + $mode);
	
	if($mode eq 'down') {
		$self->app->pagesService->moveDown($id, $self->app->pagesService->menu_main);
	} elsif($mode eq 'up') {
		$self->app->pagesService->moveUp($id, $self->app->pagesService->menu_main);
	} elsif(looks_like_number($mode)) {
		$self->app->pagesService->moveToPos($id, $self->app->pagesService->menu_main, $mode);
	}
	$self->app->memorize->expire('nav_menu_main');
	$self->app->memorize->expire('nav_footer');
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
  	$self->app->memorize->expire('nav_menu_main');
	$self->app->memorize->expire('nav_footer');
	$self->render(json => 'ok');
}

sub delete_item {
	my $self = shift;
	my $id = $self->param('id');
  
	$self->app->log->info("delete called, deleting page with id " . $id);
	$self->app->pagesService->delete_item($id);
	$self->app->memorize->expire('nav_menu_main');
	$self->app->memorize->expire('nav_footer');
	$self->render(json => 'ok');
}

# store the structure of the different menues
sub save_menu_footer {
	my $self = shift;
	my $jsondata = $self->req->json;
	# empty footer not allowed
	$self->render(text => "nothing to save", status => 400) 
		unless defined ($jsondata && $jsondata->{'list'});
	
	# this is an array - extract all ids and their position
	my @new_ids;
	for my $page_id (@{$jsondata->{'list'}}) {
		$page_id =~ s/\D+//;
		push @new_ids, $page_id;
	}
	
	$self->app->memorize->expire('nav_footer');
	if ($self->app->pagesService->set_menu_footer(@new_ids)) {
		$self->render(json => 'ok');
	}
	else {
		$self->render(json => 'save failed', status => 500);
	}
}


# CMSImage
sub get_image {
	my $self = shift;
	my $id  = $self->param('id');
	my $image = $self->app->cmsImageService->get($id);
	return $self->render(text => "item not found", status => 404) unless defined ($image);
	
	my $max_age = $self->app->config->{'cms'}->{'image_cache_max_age'};
	$self->res->headers->cache_control('max-age=' . $max_age);
	$self->res->headers->content_type( $image->mimetype );
	$self->render( data => $image->image );
}

# CMSImage
sub get_image_thumb {
	my $self = shift;
	my $id  = $self->param('id');
	my $image = $self->app->cmsImageService->get($id);
	return $self->render(text => "item not found", status => 404) unless defined ($image);
	$image->scale(200, 200);
	
	# send to browser
	my $max_age = $self->app->config->{'cms'}->{'image_cache_max_age'};
	$self->res->headers->cache_control('max-age=' . $max_age);
	$self->res->headers->content_type( $image->mimetype );
	$self->render( data => $image->image );
}

#CMSImage
sub delete {
	my $self = shift;
	my $id = $self->param('id');
	
	my $pages = $self->app->cmsImageService->delete($id);
	
	if ($pages == 1) {
		$self->render(json => 'ok');
	}
	else {
		# render titles in which image is used 
		my $text = 'Löschen nicht erlaubt. Bild wird in folgenden Seiten genutzt: ';
		
		foreach(@$pages) {
			my $elem = $_;
		  	$text .= '"' . $elem->{'source'} . ': ' . $elem->{'title'} . '" ';
		}
		$self->render(text => $text, status => 409);
	}
}

# CMSImage
sub getAllIds {
	my $self = shift;
	my @ids = $self->app->cmsImageService->getAllIds();
	$self->render( json => \@ids);
}

# CMSImage
sub save_image {
	my $self = shift;
	my $id = $self->param('id');
	
	my $upload = $self->req->upload('files');
	my $name = $upload->{'filename'};
	my $size = $upload->size;

	# small images are served in-memory as content
	# large ones are saved to disc
	my $type;
	my $file = $upload->{'asset'}->{'content'};
	if ( ! defined $file ) {
		$upload->{'asset'}->{'cleanup'} = 1;
		my $file_disc = $upload->{'asset'}->{'path'};
		$self->render( json => "upload error", status => 500) unless ( defined $file_disc );
		
		# now read into our $file var
		open IMAGE, "<", $file_disc;
		binmode IMAGE;
		my $size_read = 0;
		my ($buf, $data, $n); 
		while (($n = read IMAGE, $data, 512) != 0) {
			$file .= $data;
			$size_read += $n;
		}
		close IMAGE;
		$self->app->log->info( "image upload read bytes: $size_read, uploaded size: $size");
		
		$type = get_image_type($file_disc);
	} 
	else {
		# image in-memory, need file to get type
		my $tmpPath = $self->app->home->rel_file('files/upload/' . $name);
		$upload->move_to($tmpPath);
		$type = get_image_type($tmpPath);
		system "rm -rf $tmpPath";
	}	
	
	if ( ! defined $type ) {
		$self->render(text => 'unsupported image type', status => 406);
		return;
	}
	
	# do not use absolute urls to prevent problems with reverse proxies, return
	# relative instead (fine for jquery file upload)
	my $image_id = $self->app->cmsImageService->insert($file, $type);
	if ( defined $image_id ) {
		# return complex json for file_upload widget
		$self->render(json => {'files' => [
			{ "url" => $self->url_for('/image/' . $image_id),
			  "thumbnailUrl" => $self->url_for('/thumb/' . $image_id),
			  "name" => $name,
			  "type" => $type,
			  "size" => $size,
			  "deleteUrl" => $self->url_for('/members/cms/images/' . $image_id),
			  "deleteType" => "DELETE" }
			]});
	}
	else {
		$self->render(json => 'error', status => 400);
	}
}

1;
#
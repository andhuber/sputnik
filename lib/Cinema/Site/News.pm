package Cinema::Site::News;
use Mojo::Base 'Mojolicious::Controller';
use Data::Dumper;
use Mojo::Message::Request;
use HTML::Restrict;
use DateTime;

use Cinema::Service::NewsService;

has newsService => sub {
	my $self = shift;
	new Cinema::Service::NewsService( dbi => $self->app->dbi );
};



# This action will render a template
sub view_published {
	my $self = shift;
	my $maxCount = $self->app->config->{'news'}->{'max_published'};
	my @newsList = $self->newsService->list(max=>$maxCount, published=>1);
	# Render template "news/view_published.html.ep" with message
	$self->app->log->debug("view_published called,") if $self->app->log->is_level('debug');
	
	my $format = $self->stash->{'format'};
	if ( defined $format && $format eq 'json' ) {
		$self->render( json => {title => "latest news - sputnik",
  								list => \@newsList} );
	}
	else {
		$self->stash( list => \@newsList );
		$self->stash( current_date => DateTime->today() );
		$self->render();
	}
}


sub list_json {
	my $self = shift;
	$self->app->log->debug("news list called");
	my @newsList = $self->newsService->list();
	
	$self->render( json => {title => "latest news - sputnik",
							list => \@newsList} );
}


sub list_shortened {
	my $self = shift;
	$self->app->log->info('edit news called - listing all news') if $self->app->log->is_level('debug');
	my @newsList = $self->newsService->list();
	
	# iterate over list and shorten entries
	my $cropAt = 30;
	foreach my $element ( @newsList ) {
	  	my $strippedBody = HTML::Restrict->new()->process($element->{'body'});
	  	if(length($strippedBody) > $cropAt) {
		  	my $pos = index($strippedBody, " ", $cropAt);
		  	my $shortenedBody = substr($strippedBody, 0, $pos);
	  		$element->{'body'} = $shortenedBody . ' ...';
		} else {
			$element->{'body'} = $strippedBody;
		} 
		
		$element->{'created_time'} = $element->{'modified_time'} // $element->{'created_time'};
	}
	
	$self->stash(list => \@newsList);
	$self->app->log->info("edit called, rendering news list for /news/edit");
	$self->render();
}

# render json data
sub get {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($id);
	
	my @list = $self->newsService->show($id);
	my $pieceOfNews = $list[0];
	
	$self->app->log->info("editGet called, rendering entry with id " . $id);
	$self->render(json => $pieceOfNews );
}


sub edit {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($id);
	
	my $jsondata = $self->req->json;
	if(defined $self->current_user) {
		$jsondata->{"author"} = $self->current_user->fullname;
	}
	else {
		$jsondata->{"author"} = 'Admin';
	}
	
	$self->app->log->info("editPost called, updating entry with id " . $id);
	my $count = $self->newsService->update($id, $jsondata);
	if ( $count > 0 ) {
		my $base = $self->req->url->to_abs->base;
		$self->render(json => {'news' => [
			{ "url" => $base . '/members/news/' . $id,
			  "deleteUrl" => $base . '/members/news/' . $id,
			  "deleteType" => "DELETE" }
			]});
	}
	else {
		$self->render(json => "save failed", status => 500);
	}
}


sub create {
	my $self = shift;
	my $jsondata = $self->req->json;
	if(defined $self->current_user) {
		$jsondata->{"author"} = $self->current_user->fullname;
	}
	else {
		$jsondata->{"author"} = 'Cheffe';
	}
	
	$self->app->log->info("create called, creating new entry");
	my $newid = $self->newsService->insert($jsondata);
	if ( $newid > 0 ) {
		my $base = $self->req->url->to_abs->base;
		$self->render(json => {'news' => [
			{ "url" => $base . '/members/news/' . $newid,
			  "deleteUrl" => $base . '/members/news/' . $newid,
			  "deleteType" => "DELETE" }
			]});
	}
	else {
		$self->render(json => "save failed", status => 500);
	}
}


sub delete {
	my $self = shift;
	my $id = $self->param('id');
  
	$self->app->log->info("delete called, deleting entry with id " . $id);
	my $count = $self->newsService->delete($id);
	if ( $count == 0 ) {
		$self->render(json => "item not found", status => 404)
	}
	else {
		$self->render(json => 'ok');
	}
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
  		$self->app->log->info("pubishing entry with id " . $id);
  		$self->newsService->publish($id);
	} else {
		$self->app->log->info("unpubishing entry with id " . $id);
		$self->newsService->unpublish($id);
	}
  
	$self->render(json => 'ok');
}


1;

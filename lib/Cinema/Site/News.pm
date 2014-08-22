package Cinema::Site::News;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Service::NewsService;
use Data::Dumper;
use Mojo::Message::Request;
use Mojo::JSON qw(decode_json);
use HTML::Restrict;

# This action will render a template
sub viewLatest {
  my $self = shift;
  my $srv = new Cinema::Service::NewsService();
  my @newsList = $srv->list(10);
  # Render template "news/viewLatest.html.ep" with message
  $self->app->log->info("viewLatest called, rendering news list for /news/viewLatest");
  $self->stash( list => \@newsList );
  $self->render();
}

# render edit.html.ep
sub edit {
	my $self = shift;
	my $srv = new Cinema::Service::NewsService();
	my @newsList = $srv->list();
	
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

sub editGet {
	my $self = shift;
	my $id = $self->param('id');
	my $srv = new Cinema::Service::NewsService();
	my @list = $srv->show($id);
	my $pieceOfNews = $list[0];
	
	$self->app->log->info("editGet called, rendering entry with id " . $id);
	$self->render(json => $pieceOfNews);
}

# render json data
sub editPost {
	my $self = shift;
	my $id = $self->param('id');
	
	my $jsondata = $self->req->json;
	if(defined $self->user) {
		$jsondata->{"author"} = $self->user->fullname;
	}
	else {
		$jsondata->{"author"} = 'Cheffe';
	}
	
	$self->app->log->info("editPost called, updating entry with id " . $id);
	
	my $srv = new Cinema::Service::NewsService();
	$srv->update($id, $jsondata);
	$self->render(json => 'ok');
}

sub create {
  my $self = shift;
  my $srv = new Cinema::Service::NewsService();
  
  my $jsondata = $self->req->json;
  if(defined $self->user) {
	$jsondata->{"author"} = $self->user->fullname;
  }
  else {
	$jsondata->{"author"} = 'Cheffe';
  }
  $self->app->log->info("create called, creating new entry");
  $srv->insert($jsondata);
  $self->render(json => 'ok');
}

sub delete {
  my $self = shift;
  my $id = $self->param('id');
  my $srv = new Cinema::Service::NewsService();
  
  $self->app->log->info("delete called, deleting entry with id " . $id);
  $srv->delete($id);
  $self->render(json => 'ok');
}

sub publish {
  my $self = shift;
  my $id = $self->param('id');
  
  my $jsondata = $self->req->json;
  my $doPublish = $jsondata-> {'publish'};
  my $srv = new Cinema::Service::NewsService();
  
  if($doPublish == 1) {
  	$self->app->log->info("pubishing entry with id " . $id);
  	$srv->publish($id);
  } else {
  	$self->app->log->info("unpubishing entry with id " . $id);
  	$srv->unpublish($id);
  }
  
  $self->render(json => 'ok');
}


1;

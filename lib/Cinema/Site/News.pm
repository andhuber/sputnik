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
	  		$element->{'body'} = $shortenedBody.' ...';
		} else {
			$element->{'body'} = $strippedBody;
		} 
		
		$element->{'created_time'} = $element->{'modified_time'} // $element->{'created_time'};
	}
	
  	# Render template "news/viewLatest.html.ep" with message
  	$self->stash(list => \@newsList);
	$self->render();
}

sub editGet {
	my $self = shift;
	my $id = $self->param('id');
	my $srv = new Cinema::Service::NewsService();
	my @list = $srv->show($id);
	my $pieceOfNews = $list[0];
	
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
  $srv->insert($jsondata);
  $self->render(json => 'ok');
}

sub delete {
  my $self = shift;
  my $id = $self->param('id');
  my $srv = new Cinema::Service::NewsService();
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
  	$srv->publish($id);
  } else {
  	$srv->unpublish($id);
  }
  
  $self->render(json => 'ok');
}


1;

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
			$element->{'body'} = $strippedBody
		} 
		
		$element->{'created_time'} = $element->{'modified_time'} // $element->{'created_time'};
	}
	
	my @list = $srv->show(1);
	my $pieceOfNews = $list[0];
	
  	# Render template "news/viewLatest.html.ep" with message
  	$self->stash(list => \@newsList, news => $pieceOfNews);
	$self->render();
}

# render json data
sub editPost {
	my $self = shift;
	
	my $jsondata = $self->req->json;
	if(defined $self->user) {
		$jsondata->{"author"} = $self->user->fullname;
	}
	else {
		$jsondata->{"author"} = 'Cheffe';
	}
	
	# check doku -> get news id from session
	my $session = $self->session;
	my $id = 1;
	
	my $srv = new Cinema::Service::NewsService();
	$srv->update($id, $jsondata);
	
	$self->render(json => 'ok');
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

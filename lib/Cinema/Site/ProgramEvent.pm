package Cinema::Site::ProgramEvent;

use Mojo::Base 'Mojolicious::Controller';
use namespace::autoclean;
use utf8;

use Cinema::Domain::Movies::Event;
use Cinema::Domain::Movies::MoviePreview;
use Cinema::Service::ProgramService;
use Cinema::Service::ProgramEventService;


has eventService => sub {
	new Cinema::Service::ProgramEventService( dbi => shift->app->dbi );
};

has programService => sub {
	new Cinema::Service::ProgramService( dbi => shift->app->dbi );
};


# this method lists all events beginning with today where start is in the
# future and end is not
sub view_coming_events {
	my $self = shift;

	my $date_now = DateTime->today(); #->add( days => -3 );
	$self->app->log->debug('show events from ' . $date_now );
	my @eventlist = $self->eventService->list_public( $date_now );
	
	# using program/view_current_week.json.ep does not work - encoding to utf-8 gets
	# screwed up - must use render(json=>..)
	if ( $self->stash->{'format'} && $self->stash->{'format'} eq 'json' ) {
		$self->render( json => {title => "coming events - sputnik cinema",
  								list => \@eventlist} );
	}
	else {
		$self->stash( list => \@eventlist );
		$self->stash( current_date => $date_now );
		$self->render()
  	}
}

sub view_event {
	my $self = shift;
	my $id = $self->param('id');
	
	$self->app->log->debug( 'event details for event ' . $id );
	my $event = $self->eventService->get($id);
	return $self->render( template => 'error404', status => 404 ) unless ( defined $event );
	
	my @shows = $self->programService->shows_for_event($id);
	my @movies = $self->programService->movies_for_event($id);

	$event->add_images_from_movies(@movies);
	
	$self->stash( event => $event );
	$self->stash( shows => \@shows );
	$self->stash( movies => \@movies );
	$self->stash( shopUrl => $self->app->config->{'tickets'}->{'shopUrl'} );
	$self->render();
}


sub view_featured {
	my $self = shift;
	my $count = $self->app->config->{'program'}->{'max_featured_movies'} // 6;
	$self->app->log->debug( 'show featured shows: ' . $count );
	
	my @show_list = $self->programService->shows_featured($count);
	my @reslist;
	
	for my $show (@show_list) {
		my $page;
		if ($show->event_id) {
			my $event = $self->eventService->get($show->event_id);
			$page = new Cinema::Domain::Movies::MoviePreview(title => $event->title);
			$page->link_url( $self->url_for('/program/event/'.$show->event_id)->to_string );
		}
		else {
			$page = new Cinema::Domain::Movies::MoviePreview(title => $show->movie->title);
			$page->link_url( $self->url_for('/program/movie/'.$show->movie_id)->to_string );
		}
		my @versions = $self->programService->get_versions_for_movie($show->movie_id, {distinct => 1});
		$page->lang( $self->_get_version_string(@versions) );   # todo - D/E etc in Wort uebersetzen
		# manually choosen movies may have featured image, new randomly choosen not...
		if ( $show->movie->featured_image_url ) {
			$page->image_url( $show->movie->featured_image_url);
		}
		else {
			$page->image_url( pop $show->movie->image_url);
		}
		push @reslist, $page;
	}
	$self->stash( list => \@reslist );
	$self->render();	
}


sub _get_version_string {
	my $self = shift;
	my $ret = '';
	foreach my $lang (sort @_) {
		if ( 'D' eq $lang ) {
			$ret .= ' und Deutsch';
		}
		elsif ( 'E' eq $lang ) {
			$ret .= ' und Englisch';
		}
		else {
			$ret .= ' und ' . $lang;
		}
	}
	return substr($ret, 5);
}

1;
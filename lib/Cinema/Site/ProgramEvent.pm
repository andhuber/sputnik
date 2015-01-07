package Cinema::Site::ProgramEvent;

use Mojo::Base 'Mojolicious::Controller';
use namespace::autoclean;
use utf8;

use Cinema::Domain::Movies::Event;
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

1;
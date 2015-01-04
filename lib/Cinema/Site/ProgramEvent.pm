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

	my ($date_now, $date_end) = $self->_get_dates_of_current_week();
	$self->app->log->debug(
		'show program from ' . $date_now . ' to ' . $date_end );
	my @showlist = $self->programService->list( $date_now, $date_end );
	my @reslist = reformat_week_list(@showlist);
	
	# Render template "program/view_current_week.html.ep" with message
	# program/view_current_week.rss.ep
	# using program/view_current_week.json.ep does not work - encoding to utf-8 gets
	# screwed up - must use render(json=>..)
	if ( $self->stash->{'format'} && $self->stash->{'format'} eq 'json' ) {
		$self->render( json => {title => "program of week - sputnik",
  								list => \@reslist} );
	}
	else {
		$self->stash( list => \@reslist );
		$self->stash( current_date => $date_now );
		$self->render()
  	}
}

sub view_event {
	my $self = shift;
	my $id = $self->param('id');
	
	$self->app->log->debug( 'event details for event ' . $id );
	my $event = $self->eventService->get($id);
	return $self->render( status => 404 ) unless ( defined $event );
	
	$self->stash( event => $event );
	my @shows = $self->programService->shows_for_event($id);
	my @movies = $self->programService->movies_for_event($id);
	
	$self->stash( shows => \@shows );
	$self->stash( movies => \@movies );
	$self->render();
	
}

1;
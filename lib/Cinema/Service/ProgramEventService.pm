package Cinema::Service::ProgramEventService;

use Moose;
use namespace::autoclean;
use utf8;
use DBIx::Custom;

use Cinema::Domain::Movies::Event;


has dbi => ( is => 'rw', isa => 'Item', required => 1 );
has timezone => ( is => 'ro', isa => 'Item', 
				default => sub { DateTime::TimeZone->new( name => 'CET' ) } );


sub list_events {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @eventList;
	
	my $where = $self->dbi->where();
	
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'event.startTime <= :startDate', 'event.endTime <= :endDate', 'event.endTime >= :startDate'] );
	$where->param( $param );
	my $event_model = $self->dbi->model('events');
	my $result = $event_model->select( 
			column => $event_model->columns_event_list,
			where => $where,
			append => ' order by event.startTime asc' );
			
	my $row;
	while ($row = $result->fetch_hash) {
		push @eventList, new Cinema::Domain::Movies::Event($row);
	}
	return @eventList;
}

sub get {
	my $self = shift;
	my $id = shift;
	my $event;
	
	my $event_model = $self->dbi->model('events');
	my $result = $event_model->select( 
			column => $event_model->columns_event_list,
			where => {'event.id' => $id});
			
	my $hash = $result->fetch_hash_one;
	if ( defined $hash ) {
		$event = new Cinema::Domain::Movies::Event($hash);
			
		my $movies = $event_model->select( 
				column => $event_model->columns_event_movies,
				where => {'movies_for_event.event_id' => $id});
		
		my $row;		
		while ( $row = $movies->fetch_hash ) {
			push $event->movies, $row->{'movies_for_event.movie_id'};
		}		
	}			
	return $event;
}


__PACKAGE__->meta->make_immutable;
1;
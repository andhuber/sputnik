package Cinema::Service::ProgramEventService;

use Moose;
use namespace::autoclean;
use utf8;
use DBIx::Custom;
use DateTime;
use DateTime::TimeZone;

use Cinema::Domain::Movies::Event;
use Cinema::Domain::Movies::Show;


has dbi => ( is => 'rw', isa => 'Item', required => 1 );
has timezone => ( is => 'ro', isa => 'Item', 
				default => sub { DateTime::TimeZone->new( name => 'CET' ) } );


sub list_public {
	my $self = shift;
	my $start_date = shift;
	$start_date = (DateTime->today()->add(days => -14)) unless defined $start_date;
	my @eventList;
	
	my $param = { 
		startDate => [$start_date, $start_date, $start_date] // $self->dbi->not_exists,
    };
	# this does not sort on show.starttime - its sorted on event.starttime :-((
	#my $where = $self->dbi->where();
	#$where->clause( ['and', 
	#		'event.public = 1', 
	#		[ 'or', ['and', 'event.startTime >= :startDate', 'event.endTime is null'], 'event.endTime > :startDate'] ] );
	#$where->param( $param );
	#
	#my $event_model = $self->dbi->model('events');
	#my $result = $event_model->select( 
	#		column => $event_model->columns_event_show_list,
	#		where => $where,
	#		append => ' order by event.startTime asc' );
	
	# select all future events (does not matter if show is terminated or not) and order by show.starttime asc
	my $sql = 'SELECT event.*, event.id as "event.id", show.id as "show.id", show.startTime as "show.startTime", show.movie_id as "show.movie_id", '
		. ' show.external_id as "show.external_id", show.version as "show.version" FROM event LEFT OUTER JOIN '
		. '(SELECT s.id, s.movie_id, s.external_id, s.version, s.event_id, s.starttime FROM `show` s '
		. ' WHERE s.event_id is not null AND s.starttime> :startDate) AS `show` ON event.id=show.event_id '
		. 'WHERE event.public=1 AND ((event.starttime> :startDate and event.endTime is null) OR event.endtime> :startDate) '
		. 'ORDER BY show.starttime asc, event.starttime asc';
	my $result = $self->dbi->execute( $sql, $param );
				
	my $row;
	my $event;
	while ($row = $result->fetch_hash) {
		if ( ! defined $event ) {
			$event = new Cinema::Domain::Movies::Event($row);
			push @eventList, $event;
		}
		elsif ( $event->id != $row->{'event.id'} ) {
			# now sorted on show, not event starttime - events mixed up now, must lookup in list
			$event = undef;
			foreach (@eventList) {
				if ( $_->id == $row->{'event.id'}) {
					$event = $_;
					last;
				}
			}
			unless (defined $event) {
				$event = new Cinema::Domain::Movies::Event($row); 
				push @eventList, $event;
			}
		}
		my $show = new Cinema::Domain::Movies::Show(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'},
				event_id => $row->{'event.id'},
				startTime => $row->{'show.startTime'},
				external_id => $row->{'show.external_id'},
				version => $row->{'show.version'},
				timezone => $self->timezone );
		push $event->shows, $show;
	}
	return @eventList;
}


sub list {
	my $self = shift;
	my $start_date = shift;
	$start_date = (DateTime->today()->add(days => -14)) unless defined $start_date;
	my @eventList;
	
	my $where = $self->dbi->where();
	my $param = { 
		startDate => [$start_date, $start_date] // $self->dbi->not_exists,
    };
	$where->clause( [ 'or', ['and', 'event.startTime >= :startDate', 'event.endTime is null'], 'event.endTime > :startDate'] );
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
	my $eid = shift;
	my $event;
	
	my $event_model = $self->dbi->model('events');
	my $result = $event_model->select( 
			column => $event_model->columns_event_list,
			where => {'event.id' => $eid});
			
	my $hash = $result->fetch_hash_one;
	if ( defined $hash ) {
		$event = new Cinema::Domain::Movies::Event($hash);
		$event->timezone($self->timezone);
		
		my $movies = $event_model->select( 
				column => $event_model->columns_event_movies,
				where => {'movies_for_event.event_id' => $eid});
		
		my $row;		
		while ( $row = $movies->fetch_hash ) {
			push $event->movies, $row->{'movies_for_event.movie_id'};
		}		
	}			
	return $event;
}

sub update {
	my $self = shift;
	my $id = shift;
	my $event_cols = shift;;
	
	my $event_model = $self->dbi->model('events');
	my $result = $event_model->update( 
			$event_cols, where => {'id' => $id});
			
	return $result;
}

sub modify {
	my $self = shift;
	my $id = shift;
	my $modify = shift;
	
	my $sql;
	my $params;
	my $result;
	for my $action (keys $modify) {
		if ( $action eq 'publish' ) {
			$sql = 'update event set public = :VALUE where id= :ID';
			$params = { VALUE => $modify->{$action}, ID => $id };
		}
		$result = $self->dbi->execute( $sql, $params );
	} 
	return $result;
}

__PACKAGE__->meta->make_immutable;
1;
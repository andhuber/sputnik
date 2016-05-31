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
				default => sub { DateTime::TimeZone->new( name => 'Europe/Berlin' ) } );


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
	my $sql = 'SELECT program_events.*, program_events.id as "program_events.id", shows.id as "shows.id", '
		. ' shows.start_time as "shows.start_time", shows.movie_id as "shows.movie_id", shows.external_id as "shows.external_id" '
		. ' FROM program_events INNER JOIN '
		. '(SELECT s.id, s.movie_id, s.external_id, s.event_id, s.start_time, s.cancelled FROM shows s '
		. ' WHERE s.event_id is not null AND s.start_time> :startDate) AS `shows` ON program_events.id=shows.event_id '
		. 'WHERE program_events.public=1 AND shows.cancelled = 0 AND ' 
		. '((program_events.start_time> :startDate and program_events.end_time is null) OR program_events.end_time> :startDate) '
		. 'ORDER BY shows.start_time asc, program_events.start_time asc';
	my $result = $self->dbi->execute( $sql, $param );
				
	my $row;
	my $event;
	while ($row = $result->fetch_hash) {
		if ( ! defined $event ) {
			$event = new Cinema::Domain::Movies::Event($row);
			push @eventList, $event;
		}
		elsif ( $event->id != $row->{'program_events.id'} ) {
			# now sorted on show, not event starttime - events mixed up now, must lookup in list
			$event = undef;
			foreach (@eventList) {
				if ( $_->id == $row->{'program_events.id'}) {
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
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'program_events.id'},
				start_time => $row->{'shows.start_time'},
				external_id => $row->{'shows.external_id'},
				version => $row->{'version'},
				timezone => $self->timezone );
		push @{$event->shows}, $show;
		
		$self->_get_images_for_event( $event );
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
	$where->clause( [ 'or', ['and', 'program_events.start_time >= :startDate', 'shows.cancelled = 0' , 
			'program_events.end_time is null'], 'program_events.end_time > :startDate'] );
	$where->param( $param );

	my $event_model = $self->dbi->model('events');
	my $result = $event_model->select( 
			column => $event_model->columns_event_list,
			where => $where,
			append => ' order by program_events.start_time asc' );
			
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
			where => {'program_events.id' => $eid});
			
	my $hash = $result->fetch_hash_one;
	if ( defined $hash ) {
		$event = new Cinema::Domain::Movies::Event($hash);
		$event->timezone($self->timezone);
		
		my $movies = $event_model->select( 
				column => $event_model->columns_event_movies,
				where => {'movies_for_event.event_id' => $eid});
		
		my $row;		
		while ( $row = $movies->fetch_hash ) {
			push @{$event->movies}, $row->{'movies_for_event.movie_id'};
		}	
		
		$self->_get_images_for_event( $event );
	}		
	return $event;
}
sub _get_images_for_event {
	my $self = shift;
	my $event = shift;
	my $image_model = $self->dbi->model('movie_image');
		my $resImg = $image_model->select(
			column => $image_model->columns_image_for_event,
			where => {'movie_images.event_id' => $event->id, 'movie_images.is_deleted' => 0});
	
		my $rowImg;
		while ( $rowImg = $resImg->fetch_hash ) {
			foreach (keys %{$rowImg}) {
				my $val = delete $rowImg->{$_};
				$_ =~ s/^movie_images\.//;
				$rowImg->{$_} = $val;
			}
			delete $rowImg->{'event_id'};
			push @{$event->images}, $rowImg;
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
	for my $action (keys %{$modify}) {
		if ( $action eq 'publish' ) {
			$sql = 'update program_events set public = :VALUE where id= :ID';
			$params = { VALUE => $modify->{$action}, ID => $id };
		}
		$result = $self->dbi->execute( $sql, $params );
	} 
	return $result;
}

sub get_event_images {
	my $self = shift;
	my $id = shift;
	
	my $image_model = $self->dbi->model('movie_image');
	my $resImg = $image_model->select(
			column => $image_model->columns_image_for_event,
			where => {'movie_images.event_id' => $id, 'movie_images.is_deleted' => 0} );
	
	my $ret = {
		images => []
	};
	
	my $rowImg;
	while ( $rowImg = $resImg->fetch_hash ) {
		foreach (keys %{$rowImg}) {
			my $val = delete $rowImg->{$_};
			$_ =~ s/^movie_images\.//;
			$rowImg->{$_} = $val;
		}
		delete $rowImg->{'event_id'};
		push @{$ret->{images}}, $rowImg;
	}
	return $ret;
}

__PACKAGE__->meta->make_immutable;
1;
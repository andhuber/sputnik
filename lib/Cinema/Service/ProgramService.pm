package Cinema::Service::ProgramService;

use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

use Cinema::Service::DbHelper;
use Cinema::Domain::Movies::Show;
use Cinema::Domain::Movies::Movie;
use namespace::autoclean; 


has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() } );
has timezone => ( is => 'ro', isa => 'Item', 
				default => sub { DateTime::TimeZone->new( name => 'CET' ) } );


sub __get_db_handle() {
	my $self = shift;
	if ( ! defined $self->dbi ) {
		$self->dbi( Cinema::Service::DbHelper::get_db_handle() );
	}
	return $self->dbi;
}


sub list() {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @showList;
	
	my $where = $self->dbi->where();
	# the // operator test if left-hand side is defined, otherwise returns right-hand side
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->list_column,
			where => $where,
			append => ' order by show.startTime asc, auditorium.name desc' );
	
	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		$movie->set_database_hash( $row );
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @showList, $show;
	}
	return @showList;
} 


sub item_show() {
	my $self = shift;
	my $sid = shift;
	return undef unless (defined $sid);
		
	my $where = $self->dbi->where();
	my $param = { 
		showid => $sid
    };
	$where->clause( ['and', 'show.id >= :showid', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->detail_column,
			where => $where );
	
	# get result as an hash
	my $show;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		$movie->set_database_hash( $row );
		
		$show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
	}
	return $show;
}


sub item_movie() {
	my $self = shift;
	my $mid = shift;
	return undef unless (defined $mid);
		
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select(
			where => {'movie.id' => $mid } );
	
	my $movie;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		$movie = Cinema::Domain::Movies::Movie->new($row);
	}
	
	$row = undef;
	$result = undef;
	if ( defined $movie ) {
		$result = $movie_model->select(
				column => $movie_model->image_column,
				where => {'movie.id' => $mid } );
		while ( $row = $result->fetch_hash ) {
			my $url = $row->{'image.linkUrl'};
			my $mime = $row->{'image.mimetype'};
			my $logo = $row->{'image.isLogo'};
			
			if ( defined $url && length($url) > 0 ) {
				if ( $logo ) {
					$movie->logo_url( $url );
				}
				else {
					push $movie->image_url, $url;
				}
			}
		}
	}
	return $movie;
}


sub shows_for_movie() {
	my $self = shift;
	my $mid = shift;
	
	return undef;
}


$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
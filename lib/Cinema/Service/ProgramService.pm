package Cinema::Service::ProgramService;

use TryCatch;
use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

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
		$self->dbi( DBIx::Custom->connect(
			dsn => "dbi:mysql:dbname=sputnik",
			user => 'sputnik',
			password => 'GGhhJJkk',
			option => {mysql_enable_utf8 => 1} ));
		my $dbiopt = $self->dbi->default_option;
		$dbiopt->{'PrintError'} = 1;
		$dbiopt->{'RaiseError'} = 0;
		
		$self->dbi->dbi_option( $dbiopt );
		$self->dbi->include_model('DbModel');
		#$self->dbi->include_model('Cinema::DbModel');
	}
	return $self->dbi;
}


sub list {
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
				title => $row->{'movie.title'},
				director => $row->{'movie.director'},
				cast => $row->{'movie.cast'},
				country => $row->{'movie.country'},
				year => $row->{'movie.year'}
		);
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				start_time => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @showList, $show;
	}
	return @showList;
} 


$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
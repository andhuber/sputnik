package Cinema::Service::ProgramService;

use TryCatch;
use Moose; #does use strict; use warnings; for you
use DBIx::Custom;
use DbModel::showlist;
use Cinema::Domain::Movies::Show;
use Cinema::Domain::Movies::Movie;
use namespace::autoclean; 


has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() }, );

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
	my $param = { starttime => [
      $start_date // $self->dbi->not_exists,
      $end_date // $self->dbi->not_exists
    ]};
	$where->clause( ['and', ':starttime{>=}', ':starttime{<=}', 'cancelled is null'] );
	$where->param($param);	
	
	my $show_model = $self->dbi->model('showlist');
	my $result = $show_model->select( 
			where => $where,
			order => 'starttime' );
	
	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		#print "ID $row->{'id'}: $row->{'title'} / $row->{'author'}\n";
		#print "  Time: $row->{'created_time'} / $row->{'modified_time'}\n";
		#print "  $row->{'body'}\n\n";
		#my $movie = Cinema::Domain::Movies::Movie->new($row);
		my $show = Cinema::Domain::Movies::Show->new($row, movie => undef);
		push @showList, $show;
	}
	return @showList;
} 


$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
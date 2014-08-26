package Cinema::Service::PagesService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

use Cinema::Service::DbHelper;
use Cinema::Domain::NewsEntry;
use namespace::autoclean; 
use DateTime;

has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() }, );

sub __get_db_handle() {
	my $self = shift;
	if ( ! defined $self->dbi ) {
		$self->dbi( Cinema::Service::DbHelper::get_db_handle() );
	}
	return $self->dbi;
}

sub get {
	my $self = shift;
	my $url = shift;
	my $where = $self->dbi->where;
	$where->clause("url='/" . $url ."'");
	
	my $result = $self->dbi->model('pages')->select(where => $where);
	my $row = $result->fetch_hash_one;

	return $row;
}

sub list {
	my $self = shift;
	my $maxCount = ~0;
	if ( (scalar @_) == 2 ) {
		$maxCount = $_[1] + 1;
	}
	my $result = $self->dbi->model('pages')->select();
	my @pagesList;
	
	# get result as an hash
	my $row;
	while ( (--$maxCount > 0) && ($row = $result->fetch_hash) ) {
		
		push @pagesList, $row;
	}
	
	return @pagesList;
} 

$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
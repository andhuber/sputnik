package Cinema::Domain::NewsEntry;

use Moose; #does use strict; use warnings; for you
use Time::Piece;
use POSIX qw(mktime);
use DateTime qw(strftime);
use Cinema::Service::FormatHelper qw(iso8601_time);
use utf8;


has id => ( is => 'rw', isa => 'Int', required => 1 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has body  => ( is => 'rw', isa => 'Str', required => 1 );
has author => ( is => 'rw', isa => 'Str', required => 1 );
has is_active => ( is => 'rw', isa => 'Bool', default => 1 );

# the following two are unix timestamps
# seconds are enough: '2014-07-31 12:50:00'
has created_time => ( is => 'rw', isa => 'Int', 
		default => sub { return time; } );
has modified_time => ( is => 'rw', isa => 'Int', 
		default => sub { return time; } );


sub get_created_db_timestamp {
	my $self = shift;
	return localtime($self->created_time)->strftime('%F %T'); 	
}

sub set_created_db_timestamp {
	my $self = shift;
	my $dbTime = shift;
	$self->created_time(
		mktime( POSIX::strptime($dbTime, "%Y-%m-%d %H:%M:%s") )
	);
}

sub get_modified_db_timestamp {
	my $self = shift;
	return localtime($self->modified_time)->strftime('%F %T'); 	
}

sub set_modified_db_timestamp {
	my $self = shift;
	my $dbTime = shift;
	$self->modified_time(
		mktime( POSIX::strptime($dbTime, "%Y-%m-%d %H:%M:%s") )
	);
}

sub iso8601 {
	my $self = shift;
	return iso8601_time( $self->created_time );
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;
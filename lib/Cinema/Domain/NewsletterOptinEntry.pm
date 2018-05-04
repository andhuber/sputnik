package Cinema::Domain::NewsletterOptinEntry;

use Moose; #does use strict; use warnings; for you
use Time::Piece;
use POSIX qw(mktime);
use DateTime qw(strftime);
use Cinema::Utils::FormatHelper qw(iso8601_time);
use UUID::Tiny ':std';
use utf8;


has email => ( is => 'rw', isa => 'Str', required => 1 );
has uuid  => ( is => 'rw', isa => 'Str', required => 0, default => sub { create_uuid_as_string(UUID_V1) }  );

# the following are unix timestamps
# seconds are enough: '2014-07-31 12:50:00'
has created_time => ( is => 'rw', isa => 'Int',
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

sub iso8601 {
	my $self = shift;
	return iso8601_time( $self->created_time );
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;

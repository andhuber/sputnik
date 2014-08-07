package Cinema::Domain::Movies::Show;

use Moose; #does use strict; use warnings; for you
use Time::Piece;
use POSIX qw(strftime);


has id => ( is => 'rw', isa => 'Int', required => 1 );
has movie_id => ( is => 'rw', isa => 'Int', required => 1 );
has start_time => ( is => 'rw', isa =>'DateTime', required => 1 );
has movie => ( is => 'rw', isa => 'Item', required => 1 );
has version => ( is => 'rw', isa => 'Str', required => 1 );
has kino => ( is => 'rw', isa => 'Str' );

sub get_day {
	my $self = shift;
	return localtime($self->start_time)->strftime('%d.%m.%Y'); 	
}

sub get_time {
	my $self = shift;
	return localtime($self->start_time)->strftime('%02H:%02M'); 	
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;
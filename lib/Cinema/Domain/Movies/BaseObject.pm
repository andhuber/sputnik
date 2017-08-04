package Cinema::Domain::Movies::BaseObject;

use strict;
use warnings;
use Moose::Role;

has id => ( is => 'rw', isa => 'Int', required => 0 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has description => ( is => 'rw', isa => 'Str', required => 0 );
has is_featured => ( is => 'rw', isa => 'Int', required => 0, default => 0 );
has version => ( is => 'rw', isa => 'Maybe[Str]' );

sub get_title {
	my $self = shift;
	return $self->title;
}

sub get_description {
	my $self = shift;
	return $self->description ? $self->description : "";
}


1;
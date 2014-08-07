package Cinema::Domain::Movies::Movie;

use Moose; #does use strict; use warnings; for you


has id => ( is => 'rw', isa => 'Int', required => 1 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has director  => ( is => 'rw', isa => 'Str' );
has cast => ( is => 'rw', isa => 'Str' );
has country => ( is => 'rw', isa => 'Str' );
has year => ( is => 'rw', isa => 'Str' );
has shortDesc => ( is => 'rw', isa => 'Str' );
has longDesc => ( is => 'rw', isa => 'Str' );
has rating => ( is => 'rw', isa => 'Str' );
has duration => ( is => 'rw', isa => 'Int' );
has genre => ( is => 'rw', isa => 'Str' );
has trailer => ( is => 'rw', isa => 'Str' );
has website => ( is => 'rw', isa => 'Str' );


no Moose;
__PACKAGE__->meta->make_immutable;
1;
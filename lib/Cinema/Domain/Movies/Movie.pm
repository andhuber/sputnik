package Cinema::Domain::Movies::Movie;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;
use utf8;

has id => ( is => 'rw', isa => 'Int', required => 1 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has title_original => ( is => 'rw', isa => 'Maybe[Str]', init_arg => 'originalTitle' );
has director  => ( is => 'rw', isa => 'Str' );
has cast => ( is => 'rw', isa => 'Str' );
has country => ( is => 'rw', isa => 'Maybe[Str]' );
has year => ( is => 'rw', isa => 'Str' );
has shortDesc => ( is => 'rw', isa => 'Maybe[Str]', init_arg => 'descriptionShort' );
has longDesc => ( is => 'rw', isa => 'Str', init_arg => 'descriptionLong' );
has rating => ( is => 'rw', isa => 'Str' );
has duration => ( is => 'rw', isa => 'Int', init_arg => 'durationMinutes' );
has genre => ( is => 'rw', isa => 'Maybe[Str]' );
has trailer => ( is => 'rw', isa => 'Maybe[Str]', init_arg => 'trailerLink' );
has website => ( is => 'rw', isa => 'Maybe[Str]' );
has producer  => ( is => 'rw', isa => 'Maybe[Str]' );
has distributor  => ( is => 'rw', isa => 'Maybe[Str]' );
has logo_url  => ( is => 'rw', isa => 'Str' );
has image_url  => ( is => 'rw', isa => 'ArrayRef[Str]', default => sub { [] } );
has featured_image_url  => ( is => 'rw', isa => 'Maybe[Str]' );
has language => ( is => 'rw', isa => 'Maybe[Str]' );


around BUILDARGS => sub {
	my $orig  = shift;
	my $class = shift;
	my $args = $class->$orig(@_);
	
	if ( my $testkey = each $args ) {
		# either all are from db or nothing - no need to loop here
		if ( CORE::index($testkey, '.') < 0 ) {
			return $args;
		}		
	}
	# allow database hash with table name as prefix	
	for my $key (keys $args) {
		if ( $key =~ /^movie\./ ) {
			my $val = delete $args->{$key};
			$key =~ s/^movie\.//;
			$args->{$key} = $val;
		}
	}
	return $args;
};

# the parameter is an hash-ref from database select where the keys are 'table.column'
# due to "select .. join ..." queries

sub set_database_hash {
	my $self = shift;
	my $row = shift;
	foreach (keys $row) {
		if ( $_ eq 'movie.director' ) {
			$self->director( $row->{$_} );
		}
		elsif ( $_ eq 'movie.descriptionLong' ) {
			$self->longDesc( $row->{$_} );
		}
		elsif ( $_ eq 'movie.descriptionShort' ) {
			$self->shortDesc( $row->{$_} );
		}
		elsif ( $_ eq 'movie.durationMinutes' ) {
			$self->duration( $row->{$_} );
		}
		elsif ( $_ eq 'movie.cast' ) {
			$self->cast( $row->{$_} );
		}
		elsif ( $_ eq 'movie.country' ) {
			$self->country( $row->{$_} );
		}
		elsif ( $_ eq 'movie.year' ) {
			$self->year( $row->{$_} );
		}
		elsif ( $_ eq 'movie.genre' ) {
			$self->genre( $row->{$_} );
		}
		elsif ( $_ eq 'movie.website' ) {
			$self->website( $row->{$_} );
		}
		elsif ( $_ eq 'movie.trailerLink' ) {
			$self->trailer( $row->{$_} );
		}
		elsif ( $_ eq 'movie.producer' ) {
			$self->producer( $row->{$_} );
		}
		elsif ( $_ eq 'movie.rating' ) {
			$self->rating( $row->{$_} );
		}
		elsif ( $_ eq 'movie.distributor' ) {
			$self->distributor( $row->{$_} );
		}
		elsif ( $_ eq 'movie.originalTitle' ) {
			$self->title_original( $row->{$_} );
		}
	}
} 


sub TO_JSON {
	my $self = shift;	
	return {'title' => $self->title,
		'director' => $self->director,
		'cast' => $self->cast,
		'country' => $self->country,
		'longDesc' => $self->longDesc,
		'shortDesc' => $self->shortDesc,
		'year' => $self->year,
		'duration' => $self->duration,
		'genre' => $self->genre,
		'trailer' => $self->trailer,
		'website' => $self->website,
		'logo' => $self->logo_url,
		'images' => $self->image_url,
		'featured' => $self->featured_image_url
	};
}

sub TO_JSON_SHORTLIST {
	my $self = shift;	
	my $data = { title => $self->title };
	if ( $self->director ) {
		$self->{director} = $self->director;
	}
	if ( $self->cast ) {
		$self->{cast} = $self->cast;
	}
	if ( $self->country ) {
		$self->{country} = $self->country;
	}
	if ( $self->year ) {
		$self->{year} = $self->year;
	}
	return $data;
}


__PACKAGE__->meta->make_immutable;

1;
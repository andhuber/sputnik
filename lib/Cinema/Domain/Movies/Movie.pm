package Cinema::Domain::Movies::Movie;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;
use utf8;

with 'Cinema::Domain::Movies::BaseObject';

my $_check_youtube_link = sub {
	my ($self, $link, $old_link ) = @_;
	my $changed = 0;
	# remove feature=youtu.be parameter from url
	if (defined $link && $link =~ /feature=youtu.be/) {
		$link =~ s/&?feature=youtu\.be//;
		$changed = 1;
	}
	# change youtube links from http://youtu.be/... to http://www.youtube.com/watch?...
	if (defined $link && $link =~ /\/\/youtu.be/) {
		$link =~ s/youtu.be\//www.youtube.com\/watch\?v=/;
		$changed = 1;
	}
	$self->trailer($link) if ($changed);
};

has '+id' => ( required => 1 );
has title_original => ( is => 'rw', isa => 'Maybe[Str]' );
has title_version => ( is => 'rw', isa => 'Maybe[Str]' );
has director  => ( is => 'rw', isa => 'Str' );
has cast => ( is => 'rw', isa => 'Str' );
has country => ( is => 'rw', isa => 'Maybe[Str]' );
has year => ( is => 'rw', isa => 'Str' );
has desc_short => ( is => 'rw', isa => 'Maybe[Str]' );
has desc_long => ( is => 'rw', isa => 'Str', init_arg => 'desc' );
has desc_version_short => ( is => 'rw', isa => 'Maybe[Str]' );
has desc_version_long => ( is => 'rw', isa => 'Maybe[Str]', init_arg => 'desc_version' );
has rating => ( is => 'rw', isa => 'Str' );
has duration => ( is => 'rw', isa => 'Int' );
has duration_version => ( is => 'rw', isa => 'Maybe[Int]' );
has genre => ( is => 'rw', isa => 'Maybe[Str]' );
has trailer => ( is => 'rw', isa => 'Maybe[Str]', trigger => $_check_youtube_link );
has website => ( is => 'rw', isa => 'Maybe[Str]' );
has producer  => ( is => 'rw', isa => 'Maybe[Str]' );
has distributor  => ( is => 'rw', isa => 'Maybe[Str]' );
has logo_url  => ( is => 'rw', isa => 'Str' );
has image_url  => ( is => 'rw', isa => 'ArrayRef[Str]', default => sub { [] } );
has image_featured_url  => ( is => 'rw', isa => 'Maybe[Str]' );
has image_version_url  => ( is => 'rw', isa => 'Maybe[Str]' );
has language => ( is => 'rw', isa => 'Str', lazy => 1, default => '' );
has base_movie_id => ( is => 'rw', isa => 'Int', required => 0 );
has is_linkable => ( is => 'rw', isa => 'Int', default => 1 );

# for json return - be able to add object with image-mata infos
has images  => ( is => 'rw', isa => 'ArrayRef[Item]', default => sub { [] } );


# do not fix db hashes here because data are from movies, movie_versions or view_movies
# init min object from db and set all data via set_database_hash!
around BUILDARGS => sub {
	my $orig  = shift;
	my $class = shift;
	my $args = $class->$orig(@_);

	#if ( my $testkey = each $args ) {
	#	# either all are from db or nothing - no need to loop here
	#	if ( CORE::index($testkey, '.') < 0 ) {
	#		return $args;
	#	}
	#}
	# allow database hash with table name as prefix
	#for my $key (keys $args) {
	#	if ( $key =~ /^movie\./ ) {
	#		my $val = delete $args->{$key};
	#		$key =~ s/^movie\.//;
	#		$args->{$key} = $val;
	#	}
	#}

	# allow passing of long name for trailer as param
	if ( exists $args->{trailer_link} && ! exists $args->{trailer} ) {
		my $v = delete $args->{trailer_link};
		$args->{trailer} = $v;
	}
	return $args;
};


# this method returns the version title if set, the field "title" otherwise
sub get_title {
	my $self = shift;
	return $self->title_version if ( $self->title_version );
	return $self->title;
}

# this method returns the version description if set, the field "desc_long" otherwise
sub get_description {
	my $self = shift;
	return $self->desc_version_long if ( $self->desc_version_long );
	return $self->desc_long ? $self->desc_long : "";
}

# this method returns the version short description if set, the field "short_desc" otherwise
sub get_short_description {
	my $self = shift;
	return $self->desc_version_short if ( $self->desc_version_short );
	return $self->desc_short ? $self->desc_short : "";
}

# this method returns the version duration if set, the field "duration" otherwise
sub get_duration {
	my $self = shift;
	return $self->duration_version if ( $self->duration_version );
	return $self->duration;
}

sub get_image_for_version  {
	my $self = shift;
	my $len = scalar @{$self->image_url};
	my $version = lc($self->version);

	# first check if special image for this version is set
	if ($self->image_version_url && length($self->image_version_url) > 0) {
		return $self->image_version_url;
	}
	# fallback second for engl/omu etc.pp. or first for all other
	if ( $len > 1 ) {
		if ( $version =~ /engl/ || $version =~ /omu/ || $version =~ /ov/ ) {
			return $self->image_url->[1];
		}
	}
	return $self->image_url->[0] if ( $self->image_url );
	return '';
}

# the parameter is an hash-ref from database select where the keys are 'table.column'
# due to "select .. join ..." queries
sub set_database_hash {
	my $self = shift;
	my $row = shift;
	foreach (keys %{$row}) {

		# fix key if coming from view_movies
		my $key_check = $_;
		$key_check =~ s/^view_movies\.(.*)/$1/;
		if ( $key_check eq 'movies__director' ) {
			$self->director( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__title' ) {
			$self->title_version( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__description' ) {
			$self->desc_long( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__description_short' ) {
			$self->desc_short( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__duration_minutes' ) {
			$self->duration( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__description' ) {
			$self->desc_version_long( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__description_short' ) {
			$self->desc_version_short( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__duration_minutes' ) {
			$self->duration_version( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__cast' ) {
			$self->cast( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__country' ) {
			$self->country( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__year' ) {
			$self->year( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__genre' ) {
			$self->genre( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__website' ) {
			$self->website( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__trailer_link' ) {
			$self->trailer( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__producer' ) {
			$self->producer( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__rating' ) {
			$self->rating( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__distributor' ) {
			$self->distributor( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__original_title' ) {
			$self->title_original( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__language' ) {
			$self->language( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__version' ) {
			$self->version( $row->{$_} );
		}
		elsif ( $key_check eq 'movies__id' ) {
			$self->base_movie_id( $row->{$_} );
		}
		elsif ( $key_check eq 'movie_versions__is_featured' ) {
			$self->is_featured( $row->{$_} );
		}
	}
}


sub TO_JSON {
	my $self = shift;
	return {'title' => $self->get_title,
		'director' => $self->director,
		'cast' => $self->cast,
		'country' => $self->country,
		'desc' => $self->get_description,
		'desc_short' => $self->get_short_description,
		'year' => $self->year,
		'rating' => $self->rating,
		'duration' => $self->get_duration,
		'genre' => $self->genre,
		'trailer' => $self->trailer,
		'website' => $self->website,
		'logo' => $self->logo_url,
		'images' => $self->image_url,
	};
}

sub TO_JSON_LONG {
	my $self = shift;
	my $data = {'title' => $self->title,
		'title_version' => $self->title_version,
		'title_original' => $self->title_original,
		'director' => $self->director,
		'cast' => $self->cast,
		'country' => $self->country,
		'desc' => $self->desc_long,
		'desc_short' => $self->desc_short,
		'desc_version' => $self->desc_version_long,
		'desc_version_short' => $self->desc_version_short,
		'year' => $self->year,
		'rating' => $self->rating,
		'duration' => $self->duration,
		'duration_version' => $self->duration_version,
		'genre' => $self->genre,
		'trailer' => $self->trailer,
		'website' => $self->website,
		'language' => $self->language,
		'version' => $self->version,
		'is_featured' => $self->is_featured
	};
	if ( scalar(@{$self->image_url}) > 0 ) {
		$data->{'image.artwork'} = $self->logo_url;
		$data->{'images'} = $self->image_url;
		$data->{'image.featured'} = $self->image_featured_url;
		$data->{'image.version'} = $self->image_version_url;
	};
	if ( scalar(@{$self->images}) > 0 ) {
		$data->{'images'} = $self->images;
	};
	return $data;
}

sub TO_JSON_SHORTLIST {
	my $self = shift;
	my $data = { title => $self->get_title };
	if ( $self->director ) {
		$data->{director} = $self->director;
	}
	if ( $self->cast ) {
		$data->{cast} = $self->cast;
	}
	if ( $self->country ) {
		$data->{country} = $self->country;
	}
	if ( $self->year ) {
		$data->{year} = $self->year;
	}
	return $data;
}


__PACKAGE__->meta->make_immutable;

1;

package Cinema::Service::BaseMovieService;

use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

use Cinema::Domain::Movies::Movie;
use namespace::autoclean;
use utf8;

has dbi => ( is => 'rw', isa => 'Item', required => 1 );
has timezone => ( is => 'ro', isa => 'Item',
				default => sub { DateTime::TimeZone->new( name => 'Europe/Berlin' ) } );
has queries => ( is => 'ro', isa => 'HashRef[Item]', default => sub{ {} } );

sub _load_images_for_movie {
	my $self = shift;
	my $movie = shift;
	return unless (defined $movie);

	my $rowImg;
	my $movie_model = $self->dbi->model('movie_versions');
	my $resImg = $movie_model->select(
			column => $movie_model->columns_image,
			where => {'movie_versions.id' => $movie->id, 'movie_images.is_deleted' => 0},
			reuse => $self->queries );

	while ( $rowImg = $resImg->fetch_hash ) {
		my $url = $rowImg->{'movie_images.link_url'};
		my $logo = $rowImg->{'movie_images.is_artwork'};
		my $feat = $rowImg->{'movie_images.is_featured'};
		my $verImg = $rowImg->{'movie_versions.version_image_id'};

		if ( defined $url && length($url) > 0 ) {
			if ($logo) {
				$movie->logo_url( $url );
			}
			else {
				push @{$movie->image_url}, $url;
			}
			# non-exclusive extra flags
			if ($feat) {
				$movie->image_featured_url( $url );
			}
			if ($verImg > 0 && $verImg == $rowImg->{'movie_images.id'}) {
				$movie->image_version_url( $url );
			}
		}
	}
}

__PACKAGE__->meta->make_immutable;
no Moose;
1;

#package Cinema::DbModel::news;
package DbModel::movie_image;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movie_images';
has primary_key => 'id';

has join => sub { [ 'join movie_versions on movie_images.movie_id = movie_versions.movie_id'] };

has columns_image =>  sub { [ {movie_images => [ 'movie_id', 'is_artwork', 'is_featured', 'link_url', 'mimetype' ]} ]};

has columns_image_for_event =>  sub { [ {movie_images => [ 'event_id', 'link_url', 'mimetype' ]} ]};

has columns_image_binary =>  sub { [ {movie_images => [ 'movie_id', 'image', 'mimetype', 'original_name' ]} ]};

has columns_image_binary_for_event =>  sub { [ {movie_images => [ 'event_id', 'image', 'mimetype', 'original_name' ]} ]};

has columns_image_logo => sub { [ {movie_images => [ 'id', 'movie_id', 'is_artwork', 'is_featured', 'is_imported' ]} ]};

1;

#package Cinema::DbModel::news;
package DbModel::movies;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movies';
has primary_key => 'id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join movie_images on movies.id = movie_images.movie_id' ] };

has columns_image =>  sub { [ {movie_images => [ 'movie_id', 'is_artwork', 'is_featured', 'link_url', 'mimetype' ]} ]};

has columns_image_binary =>  sub { [ {movie_images => [ 'movie_id', 'image', 'mimetype' ]} ]};

has columns_movie_list => sub { [ {movies => [ 'id', 'description', 'title', 'original_title', 'rating', 'duration_minutes', 
	'genre', 'country', 'year', 'director', 'cast' ]} ]};
	
has columns_movies_title => sub { [ {movies => [ 'id', 'title' ]} ]};

1;

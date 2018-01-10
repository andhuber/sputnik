#package Cinema::DbModel::news;
package DbModel::movie_versions;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movie_versions';
has primary_key => 'id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join movies on movies.id = movie_versions.movie_id',
	'left outer join movie_images on movies.id = movie_images.movie_id'
	 ] };

has columns_image =>  sub { [ {movie_versions => [ 'version_image_id' ]},
		{movie_images => [ 'id', 'movie_id', 'is_artwork', 'is_featured', 'link_url', 'mimetype' ]} ]};

has columns_image_binary =>  sub { [ {movie_images => [ 'movie_id', 'image', 'mimetype' ]} ]};

has columns_movie_list => sub { [ {movie_versions => [ 'id', 'description', 'title', 'rating', 'duration_minutes',
	'version', 'language' ]} ]};

has columns_movies_title => sub { [ {movie_versions => [ 'id', 'title' ]} ]};

1;

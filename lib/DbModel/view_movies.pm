#package Cinema::DbModel::news;
package DbModel::view_movies;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'view_movies';
has primary_key => 'movie_versions-id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join movie_images on view_movies.movies__id = movie_images.movie_id',
	'left outer join `shows` on view_movies.movie_versions__id = shows.movie_id',
	'left outer join auditorium on shows.auditorium_id = auditorium.id',
	 ] };

has columns_image =>  sub { [ {movie_images => ['id', 'movie_id', 'is_artwork', 'is_featured', 'link_url', 'mimetype']} ]};

has columns_image_binary =>  sub { [ {movie_images => ['movie_id', 'image', 'mimetype']} ]};

has columns_image_binary_event =>  sub { [ {movie_images => ['event_id', 'image', 'mimetype']} ]};

has columns_show_list => sub { [ {view_movies => ['movie_versions__id', 'movie_versions__version']},
		{auditorium => [ 'name' ]},
		{shows => ['id', 'movie_id', 'start_time']} ]};

has columns_show_list_short => sub { [ {view_movies => ['movie_versions__id', 'movie_versions__title', 'movie_versions__version' ]},
		{shows => ['id', 'movie_id', 'event_id', 'start_time']} ]};

has columns_movie_list => sub { [ {view_movies => ['movie_versions__id', 'movie_versions__description', 'movies__description',
	'movie_versions__title', 'movies__title', 'movies__rating', 'movies__duration_minutes', 'movie_versions__duration_minutes',
	'movies__genre', 'movies__country', 'movies__year', 'movies__director', 'movies__cast', 'movies__website', 'movies__trailer_link',
	'movie_versions__version', 'movie_versions__language', 'movie_versions__is_featured', 'movie_versions__version_image_id']} ]};

has columns_movies_title => sub { [ {view_movies => [ 'movie_versions__id', 'movie_versions__title', 'movie_versions__is_featured' ]} ]};

has columns_distinct_movie_list => sub { [ {view_movies => [ 'movie_versions__id', 'movie_versions__description', 'movies__description',
	'movies__title', 'movie_versions__title', 'movies__rating', 'movie_versions__duration_minutes', 'movies__duration_minutes',
	'movies__genre', 'movies__country', 'movies__year', 'movies__director', 'movie_versions__version', 'movie_versions__is_featured',
	'movie_versions__language'
	]},
	{shows => [ 'id', 'movie_id']} ]};
1;

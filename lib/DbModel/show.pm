#package Cinema::DbModel::news;
package DbModel::show;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'shows';

# all keys in this table
has primary_key => 'id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join auditorium on shows.auditorium_id = auditorium.id',
	'left outer join view_movies on shows.movie_id = view_movies.movie_versions__id',
	'left outer join movie_versions on shows.movie_id = movie_versions.id',
	'left outer join program_events on shows.event_id = program_events.id' ] };

# this array-hashref lists all columns needed for a show listing
# this can be used with $model->select( column => $model->list_column )
has list_column => sub { [ {shows => ['id', 'movie_id', 'event_id', 'start_time']},
		{auditorium => ['name']},
		{view_movies => ['movie_versions__title', 'movies__title', 'movies__director', 'movies__cast', 
			'movies__country', 'movies__year', 'movie_versions__version', 'movie_versions__is_featured', 'movies__id']} ] };

has detail_column =>  sub { [ {shows => ['id', 'movie_id', 'event_id', 'start_time', 'bookable', 'external_id']},
		{auditorium => ['name']},
		{program_events => ['version']},
		{view_movies => ['movies__id', 'movie_versions__title', 'movies__title', 'movies__original_title', 'movies__director', 'movies__cast', 
			'movies__country', 'movies__year', 'movie_versions__description_short', 'movies__description_short', 
			'movie_versions__description', 'movies__description', 'movies__rating', 'movie_versions__duration_minutes', 
			'movies__duration_minutes', 'movies__genre', 'movies__producer', 'movies__distributor', 'movie_versions__version', 
			'movies__trailer_link', 'movies__website', 'movie_versions__language', 'movie_versions__is_featured']} ] };

# check performance - use table movie_verisons or view?
has ticket_column => sub {[ {shows => ['id', 'movie_id', 'event_id', 'start_time', 'bookable', 'external_id']},
		{movie_versions => ['version']} ]};
		
has column_featured_page => sub { [ {shows => ['id', 'movie_id', 'event_id', 'start_time', 'external_id']},
		{view_movies => ['movie_versions__id', 'movie_versions__is_featured', 'movie_versions__version', 
			'movie_versions__title', 'movies__title', 'movies__id']}]};

has columns_show_list_short => sub { [ {shows => ['id', 'movie_id', 'event_id', 'start_time']},
		{view_movies => ['movie_versions__id', 'movie_versions__title', 'movie_versions__version',
			'movie_versions__is_featured', 'movies__id' ]},
		{program_events => ['id', 'title', 'version']} ]};
	
has columns_show_list => sub { [ {shows => ['id', 'movie_id', 'event_id', 'start_time']},
		{auditorium => ['name']},
		{view_movies => ['movie_versions__title', 'movies__title', 'movies__director', 'movies__cast', 
			'movies__country', 'movies__year', 'movie_versions__version', 'movie_versions__is_featured', 'movies__id']},
		{program_events => ['id', 'title', 'version']} ] };


1;

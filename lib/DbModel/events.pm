#package Cinema::DbModel::news;
package DbModel::events;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'program_events';
has primary_key => 'id';

has join => sub {['join movies_for_event on program_events.id=movies_for_event.event_id',
				  'join shows on program_events.id=shows.event_id',
				  'join view_movies on movies_for_event.movie_id=view_movies.movie_versions__id']};

has columns_event_list => sub { [ { program_events => ['id', 'start_time', 'end_time', 'duration_minutes', 'title',
		'description', 'public', 'external_id', 'updatable'] } ] };
		
has columns_event_movies => sub { [ { movies_for_event => ['movie_id', 'event_id'] } ] };

has columns_event_show_list => sub { [ {program_events => ['id', 'start_time', 'end_time', 'duration_minutes', 'title',
		'description', 'public', 'external_id', 'updatable', 'version']},
		{shows => ['id', 'start_time', 'movie_id', 'external_id', 'version']} ] };
		
1;

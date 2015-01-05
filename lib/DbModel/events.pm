#package Cinema::DbModel::news;
package DbModel::events;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'event';
has primary_key => 'id';

has join => sub {["join movies_for_event on event.id=movies_for_event.event_id",
				  "join `show` on event.id=show.event_id"]};

has columns_event_list => sub { [ { event => ['id', 'startTime', 'endTime', 'durationMinutes', 'title',
		'description', 'public', 'external_id', 'updatable'] } ] };
		
has columns_event_movies => sub { [ { movies_for_event => ['movie_id', 'event_id'] } ] };

has columns_event_show_list => sub { [ { event => ['id', 'startTime', 'endTime', 'durationMinutes', 'title',
		'description', 'public', 'external_id', 'updatable']},
		{show => ['id', 'startTime', 'movie_id', 'external_id', 'version'] } ] };
		
1;

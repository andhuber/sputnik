#package Cinema::DbModel::news;
package DbModel::show;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'show';

# all keys in this table
has primary_key => 'id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join auditorium on show.auditorium_id = auditorium.id',
	'left outer join movie on show.movie_id = movie.id' ] };

# this array-hashref lists all columns needed for a show listing
# this can be used with $model->select( column => $model->list_column )
has list_column => sub { [ { show => [ 'id', 'movie_id', 'event_id', 'starttime', 'version']},
		{auditorium => [ 'name' ]},
		{movie => [ 'title', 'director', 'cast', 'country', 'year']} ] };

has detail_column =>  sub { [ { show => [ 'id', 'movie_id', 'event_id', 'starttime', 'version', 'external_id']},
		{auditorium => [ 'name' ]},
		{movie => [ 'title', 'originalTitle', 'director', 'cast', 'country', 'year', 'descriptionShort', 
			'descriptionLong', 'rating', 'durationMinutes', 'genre', 'producer', 'distributor', 
			'trailerLink', 'website' ]} ] };

has ticket_column => sub {[ 'id', 'movie_id', 'event_id', 'startTime', 'version', 'bookable', 'external_id']};
	
1;

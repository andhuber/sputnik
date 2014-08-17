#package Cinema::DbModel::news;
package DbModel::show;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'show';

# all fields in this table
has primary_key => 'id';
has movie_id => 'movie_id';
has startTime => 'starttime';
has version => 'version';
has kino_id => 'auditorium_id';
#has title => 'title';
#has director => 'director';
#has cast => 'cast';
#has country => 'country';
#has year => 'year';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join auditorium on show.auditorium_id = auditorium.id',
	'left outer join movie on show.movie_id = movie.id' ] };

# this array-hashref lists all columns needed for a show listing
# this can be used with $model->select( column => $model->list_column )
has list_column => sub { [ { show => [ 'id', 'movie_id', 'starttime', 'version']},
		{auditorium => [ 'name' ]},
		{movie => [ 'title', 'director', 'cast', 'country', 'year']} ] };
    
1;

#package Cinema::DbModel::news;
package DbModel::showlist;
use DbModel -base;
#use Cinema::DbModel -base;

has table => sub { ['auditorium', 'movie', 'show'] };

has primary_key => 'id';
has movie_id => 'movie_id';
has startTime => 'starttime';
has version => 'version';
has kinoname => 'name';
has title => 'title';
has director => 'director';
has cast => 'cast';
has country => 'country';
has year => 'year';

has join => sub { [ 'left outer join auditorium on show.auditorium_id = auditorium.id',
	'left outer join movie on show.movie_id = movie.id' ] };
    
1;

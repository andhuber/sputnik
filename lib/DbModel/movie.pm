#package Cinema::DbModel::news;
package DbModel::movie;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movie';
has primary_key => 'id';

# join to get all data from related tables with column list below
has join => sub { [ 'left outer join image on movie.id = image.movie_id',
	'left outer join `show` on movie.id = show.movie_id',
	'left outer join auditorium on show.auditorium_id = auditorium.id',
	 ] };

has image_column =>  sub { [ {image => [ 'movie_id', 'isLogo', 'linkUrl', 'mimetype' ]} ]};

has image_column_binary =>  sub { [ {image => [ 'movie_id', 'image', 'mimetype' ]} ]};

has show_list_column => sub { [ {movie => [ 'id' ]},
		{auditorium => [ 'name' ]},
		{show => [ 'id', 'movie_id', 'starttime', 'version']} ]};
		
has movieList_column => sub { [ {movie => [ 'id', 'descriptionLong', 'title', 'rating', 'durationMinutes', 
	'genre', 'country', 'year', 'director', 'cast' ]} ]};
	
has moviesShort_column => sub { [ {movie => [ 'id', 'title' ]} ]};

1;

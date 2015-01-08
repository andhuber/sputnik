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

has columns_image =>  sub { [ {image => [ 'movie_id', 'isLogo', 'isFeatured', 'linkUrl', 'mimetype' ]} ]};

has columns_image_binary =>  sub { [ {image => [ 'movie_id', 'image', 'mimetype' ]} ]};

has columns_show_list => sub { [ {movie => [ 'id' ]},
		{auditorium => [ 'name' ]},
		{show => [ 'id', 'movie_id', 'starttime', 'version']} ]};
		
has columns_show_list_short => sub { [ {movie => [ 'id', 'title' ]},
		{show => [ 'id', 'movie_id', 'starttime', 'version']} ]};
	
has columns_movie_list => sub { [ {movie => [ 'id', 'descriptionLong', 'title', 'rating', 'durationMinutes', 
	'genre', 'country', 'year', 'director', 'cast' ]} ]};
	
has columns_movies_title => sub { [ {movie => [ 'id', 'title' ]} ]};

has columns_distinct_movie_list => sub { [ {movie => [ 'id', 'descriptionLong', 'title', 'rating', 'durationMinutes', 
	'genre', 'country', 'year', 'director']},
		{show => [ 'id', 'movie_id', 'version']} ]};
1;

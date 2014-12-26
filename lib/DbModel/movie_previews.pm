#package Cinema::DbModel::news;
package DbModel::movie_previews;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movie_previews';
has primary_key => 'id';

has columns =>  sub { [ {movie_previews => [ 
	'id', 'image_id', 'enabled', 'title', 'lang', 'date_from', 'description' ]} ]};

1;

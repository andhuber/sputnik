#package Cinema::DbModel::news;
package DbModel::movie_image;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'image';
has primary_key => 'id';

has image_column =>  sub { [ {image => [ 'movie_id', 'isLogo', 'linkUrl', 'mimetype' ]} ]};

has image_column_binary =>  sub { [ {image => [ 'movie_id', 'image', 'mimetype', 'original_name' ]} ]};

has image_column_logo => sub { [ {image => [ 'id', 'movie_id', 'isLogo' ]} ]};

1;

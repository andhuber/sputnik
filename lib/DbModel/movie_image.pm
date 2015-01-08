#package Cinema::DbModel::news;
package DbModel::movie_image;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'image';
has primary_key => 'id';

has columns_image =>  sub { [ {image => [ 'movie_id', 'isLogo', 'isFeatured', 'linkUrl', 'mimetype' ]} ]};

has columns_image_binary =>  sub { [ {image => [ 'movie_id', 'image', 'mimetype', 'original_name' ]} ]};

has columns_image_logo => sub { [ {image => [ 'id', 'movie_id', 'isLogo', 'isFeatured' ]} ]};

1;

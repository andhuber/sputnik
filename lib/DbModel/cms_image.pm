
#package Cinema::DbModel::news;
package DbModel::cms_image;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'cms_image';
has primary_key => 'id';

has image_column =>  sub { [ {cms_image => [ 'id', 'mimetype', 'image' ]} ]};


1;
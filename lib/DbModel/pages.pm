#package Cinema::DbModel::news;
package DbModel::movie;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'pages';

has primary_key => 'id';
has url => 'url';
has title => 'title';
has display_order => 'display_order';
has body => 'body';
has body_markup => 'body_markup';
  
1;

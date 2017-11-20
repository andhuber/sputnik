#package Cinema::DbModel::news;
package DbModel::news;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'news';

has primary_key => 'id';
has ctime => 'created_time';
has mtime => 'modified_time';
has title => 'title';
has author => 'author';
has text => 'body';
  
1;

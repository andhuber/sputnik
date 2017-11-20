#package Cinema::DbModel::news;
package DbModel::dbix_versions;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'dbix_versions';

has primary_key => 'id';
has version => 'version';
  
1;

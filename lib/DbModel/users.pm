#package Cinema::DbModel::news;
package DbModel::users;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'site_users';

has primary_key => 'user_id';
has login => 'login';
has fullname => 'fullname';
has password => 'password';
has author => 'is_author';
has admin => 'is_admin';
  
1;

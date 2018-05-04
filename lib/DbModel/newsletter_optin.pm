#package Cinema::DbModel::news;
package DbModel::newsletter_optin;

use strict;
use warnings;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'newsletter_optin';

has ctime => 'created_time';
has email => 'email';
has uuid => 'uuid';
1;

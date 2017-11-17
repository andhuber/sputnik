package DbModel::displayorder;

use strict;
use warnings;
use DbModel -base;

has table => 'displayorder';
has primary_key => 'displayorder';

has join => sub { [ 'join pages on pages.id = displayorder.page_id' ] };
has all_join => sub { [ 'right outer join pages on pages.id = displayorder.page_id' ] };

1;

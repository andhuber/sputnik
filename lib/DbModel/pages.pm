package DbModel::pages;

use strict;
use warnings;
use DbModel -base;

has table => 'pages';


has primary_key => 'id';
has url => 'url';
has published => 'published';
has title => 'title';
has body => 'body';
has body_markup => 'body_markup';
has editable => 'editable';
  
1;

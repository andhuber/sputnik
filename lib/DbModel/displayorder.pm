package DbModel::displayorder;
use DbModel -base;

has table => 'displayorder';
has primary_key => 'displayorder';

has join => sub { [ 'join pages on pages.id = displayorder.page_id'	 ] };

1;

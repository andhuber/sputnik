use Test::More tests => 13;
use config_helper;

# 1. use 
use_ok( 'Cinema::Service::PagesService' );

# 2.+ service
my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::PagesService( dbi => $dbi );
ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");
 
my $id1;
my $id2; 
my $item;
my $page;

# 4.+ create
$page = { "title" => "Home", "url" => '/home', "body" => "<div>home sweet home</div>", "body_markdown" => "**home sweet home**"};
my $entries = scalar $srv->sortedList();
$id1 = $srv->insert($page);
$item = $srv->getById($id1);
my $newEntries = scalar $srv->sortedList();
is($entries + 1, $newEntries, 'new entry has been created');
is( $item->{'title'}, "Home", 'get item by url works correctly');

# insert 3 more pages
$page = { "title" => "Aktuell", "url" => '/news', "body" => "<div>brandneu</div>", "body_markdown" => "**brandneu**"};
$srv->insert($page);
$page = { "title" => "Preise", "url" => '/prices', "body" => "<div>alles super billig</div>", "body_markdown" => "**alles super billig**"};
$srv->insert($page);
$page = { "title" => "Impressum", "url" => '/contact', "body" => "<div>soll ich dir meine Adresse verraten?</div>", "body_markdown" => "**soll ich dir meine Adresse verraten?**"};
$srv->insert($page);

# 6. update
$id1 = $item->{'id'};
$page = { "title" => "Sweet Home", "url" => "myHome", "body" => "<div>my home is my castle</div>", "body_markdown" => "**my home is my castle**"};
$srv->update($id1, $page);
$item = $srv->getById($id1);
is( $item->{'title'}, "Sweet Home", 'entry with given id has been updated correctly');

# 7.+ publish / unpublish
$srv->publish($id1);
$item = $srv->getById($id1);
is($item->{"published"}, 1, 'item has been published successfully');

$srv->unpublish($id1);
$item = $srv->getById($id1);
is($item->{"published"}, 0, 'item has been unpublished successfully');

# 9. get item id by order
my $order = $srv->findOrderById($id1);
$id2 = $srv->findIdByOrder($order);
is($id1, $id2, 'returns correct id for order');

# 10.+ move down
my $id3 = $srv->findIdByOrder(3);
my $id4 = $srv->findIdByOrder(4);
$srv->moveDown($id3);
 
is($id3, $srv->findIdByOrder(4), 'moves down from 3 to 4');
is($id4, $srv->findIdByOrder(3), 'moves up from 4 to 3');

# 12.+ delete first item and check if deleted
$id1 = $srv->findIdByOrder(1); 
$id2 = $srv->findIdByOrder(2); 
$srv->delete_item($id1);
$res = $srv->getById($id1);
is( $res, undef, 'entry with given id has been successfully deleted');
# check if second item is now on first position
$res = $srv->findIdByOrder(1);
is( $res, $id2, 'second entry has moved to first position');

done_testing();

use Test::More tests => 15;

use_ok( 'Cinema::Service::PagesService' );

my $srv = new Cinema::Service::PagesService();
ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");
 
my $id1 = $srv->findIdByOrder(1);
my $id2 = $srv->findIdByOrder(2);

# 5. get item by url
my $item = $srv->getByUrl("bloedsinn");
is($item->{"id"}, 5, 'returns correct item for url');

# insert
my $page = { "title" => "mjam", "url" => "mjam", "body" => "<div>mjam mjam</div>", "body_markdown" => "**mjam mjam**"};
$srv->insert($page);
$item = $srv->getByUrl("lala");
is( $item->{'title'}, "toller Titel", 'new entry has been created');


# update
$page = { "title" => "toller Titel", "url" => "lala", "body" => "<div>blubb blubb</div>", "body_markdown" => "**blubb blubb**"};
$srv->update($id1, $page);
$item = $srv->getById($id1);
is( $item->{'title'}, "mjam", 'entry with given id has been updated correctly');

# publish / unpublish
$srv->publish($id1);
$item = $srv->getById($id1);
is($item->{"published"}, 1, 'item has been published successfully');

$srv->unpublish($id1);
$item = $srv->getById($id1);
is($item->{"published"}, 0, 'item has been unpublished successfully');

# delete first item and check if deleted
$srv->delete($id1);
$res = $srv->getById($id1);
is( $res, undef, 'entry with given id has been successfully deleted');
# check if second item is now on first position
$res = $srv->findIdByOrder(1);
is( $res, $id2, 'second entry has moved to first position');

# 4. get item by id
$item = $srv->getById(1);
is($item->{"url"}, "/contact", 'returns correct item for id');

# 6. get item id by order
my $id = $srv->findIdByOrder(1);
$item = $srv->getById($id);
is($item->{"url"}, "/home", 'returns correct item for order');

# 7. get order by item id
my $order = $srv->findOrderById(1);
is($order, 2, 'returns correct order for item id');

# 8. update order
$srv->updateOrder(4, 5);
$id = $srv->findIdByOrder(5);
is($id, 4, 'updates order correctly');

# reverse update, not to mess up db
$srv->updateOrder(4, 1);

# 9.+ move down
my $id3 = $srv->findIdByOrder(3);
my $id4 = $srv->findIdByOrder(4);
$srv->moveDown($id3);
 
is($id3, $srv->findIdByOrder(4), 'moves down from 3 to 4');
is($id4, $srv->findIdByOrder(3), 'moves up from 4 to 3');

$srv->moveDown($id3);
is($id3, $srv->findIdByOrder(1), 'moves "down" to first position if on last');
is($id4, $srv->findIdByOrder(4), 'moves rest down');

done_testing();

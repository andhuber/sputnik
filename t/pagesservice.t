use Test::More tests => 15;

use_ok( 'Cinema::Service::PagesService' );

my $srv = new Cinema::Service::PagesService();
ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");

# 4. get item by id
my $item = $srv->getById(1);
is($item->{"url"}, "/contact", 'returns correct item for id');

# 5. get item by url
$item = $srv->getByUrl("contact");
is($item->{"id"}, 1, 'returns correct item for url');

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

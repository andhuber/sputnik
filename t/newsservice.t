use Test::More tests => 11;

# 1. generic service test
use_ok( 'Cinema::Service::NewsService' );

# 2. new service
my $srv = new Cinema::Service::NewsService();
ok( $srv, 'new service object created');

# 3+. list
my @result = $srv->list();
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );

# 5+. list with limit
@result = $srv->list(max=>1);
isnt( @result, undef, 'result defined' );
ok( (scalar @result) == 1, 'result set size must be 1' );

# 7+. insert
my $news = { "title" => "Titel", "author" => "ICH", "body" => "tiefsinniger text mit viel sinn"};
my $id = $srv->insert($news);
$res = $srv->show($id);
ok( $res, "show method works" );
is( $res->{'id'}, $id, 'new news entry has been created');

# 9. update
$news = { "title" => "neuerTitel", "author" => "neuerAutor", "body" => "neuerBody"};
$srv->update($id, $news);
$res = $srv->show($id);
is( $res->{'title'}, "neuerTitel", 'entry with given id has been updated correctly');

# 10. publish
$srv->publish($id);
$res = $srv->show($id);
is( $res->{'published'}, 1, 'entry successfully published');

# 11. delete
$srv->delete($id);
$res = $srv->show($id);
is( $res, undef, 'entry with given id has been successfully deleted');

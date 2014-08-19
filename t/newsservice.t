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

# 5+. insert
my $news = { "title" => "titel", "author" => "autor", "body" => "body"};
$srv->insert($news);
$res = $srv->show(4);
is( $res->{'id'}, "10", 'new news entry has been created');
is( $res->{'title'}, "titel", 'news entry has correct title property');

# 7+. show
my $res = $srv->show(12);
ok( $res, "show method works" );
is( $res->{'id'}, "12", 'news id returns correct value');

# 9. update
$news = { "title" => "neuerTitel", "author" => "neuerAutor", "body" => "neuerBody"};
$srv->update(10, $news);
$res = $srv->show(10);
is( $res->{'title'}, "neuerTitel", 'entry with given id has been updated correctly');

# 10. delete
$srv->delete(11);
$res = $srv->show(11);
is( $res, undef, 'entry with given id has been successfully deleted');

# 11. publish
$srv->publish(1);
$res = $srv->show(1);
is( $res->{'published'}, 1, 'entry successfully published');
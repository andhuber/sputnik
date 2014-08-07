use Test::More tests => 9;

# 1. generic service test
use_ok( 'Cinema::Service::NewsService' );

# 2. - 3. list
my @result = Cinema::Service::NewsService->list();
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );

# 4. - 5. insert
my $news = { "title" => "titel", "author" => "autor", "body" => "body"};
Cinema::Service::NewsService->insert($news);
$res = Cinema::Service::NewsService->show(4);
is( $res->{'id'}, "10", 'new news entry has been created');
is( $res->{'title'}, "titel", 'news entry has correct title property');

# 6. - 7. show
my $res = Cinema::Service::NewsService->show(10);
ok( $res, "show method works" );
is( $res->{'id'}, "10", 'news id returns correct value');

# 8. update
$news = { "title" => "neuerTitel", "author" => "neuerAutor", "body" => "neuerBody"};
Cinema::Service::NewsService->update(10, $news);
$res = Cinema::Service::NewsService->show(10);
is( $res->{'title'}, "neuerTitel", 'entry with given id has been updated correctly');

# 9. delete
Cinema::Service::NewsService->delete(11);
$res = Cinema::Service::NewsService->show(11);
is( $res, undef, 'entry with given id has been successfully deleted');
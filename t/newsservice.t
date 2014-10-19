use Test::More tests => 14;
use config_helper; 

# 1+. generic service test, read db config
use_ok( 'Cinema::Service::NewsService' );
use_ok( 'Cinema::Service::DbHelper' );

my $config = config_helper::get_config();
ok( $config, 'new config object created');
my $dbi = config_helper::get_dbi( $config );
ok( $dbi, 'new dbi handle created');
 
# 6. new service
my $srv = new Cinema::Service::NewsService( dbi => $dbi );
ok( $srv, 'new service object created');

# 7+. list
my @result = $srv->list();
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );

# 9+. list with limit
@result = $srv->list(max=>1);
isnt( @result, undef, 'result defined' );
ok( (scalar @result) == 1, 'result set size must be 1' );

# 11+. insert
my $news = { "title" => "Titel", "author" => "ICH", "body" => "tiefsinniger text mit viel sinn"};
my $id = $srv->insert($news);
$res = $srv->show($id);
ok( $res, "show method works" );
is( $res->{'id'}, $id, 'new news entry has been created');

# 13. update
$news = { "title" => "neuerTitel", "author" => "neuerAutor", "body" => "neuerBody"};
$srv->update($id, $news);
$res = $srv->show($id);
is( $res->{'title'}, "neuerTitel", 'entry with given id has been updated correctly');

# 14. publish
$srv->publish($id);
$res = $srv->show($id);
is( $res->{'published'}, 1, 'entry successfully published');

# 15. delete
$srv->delete($id);
$res = $srv->show($id);
is( $res, undef, 'entry with given id has been successfully deleted');

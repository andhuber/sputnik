use Test::More tests => 3;
use config_helper;

# 1. use 
use_ok( 'Cinema::Service::PagesService' );

# 2.+ service
my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::PagesService( dbi => $dbi );
ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");
 
$srv->delete_item_from_menu_order(2);

done_testing();

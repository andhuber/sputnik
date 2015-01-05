use Test::More tests => 12;
use Cinema::Domain::Movies::Event;
use config_helper;
use DateTime;

# initially 3 images in db, for last test
# 1. use 
use_ok( 'Cinema::Service::ProgramEventService' );

# 2.+ service
my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::ProgramEventService(dbi => $dbi);

ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");

# get all
my $date = DateTime->today();
my @ids_all = $srv->list_public();
ok(scalar @ids_all >= 1, "number of all events correct, date auto-set");

@ids_all = $srv->list_public( $date );
ok(scalar @ids_all >= 1, "number of all events correct, date explicit set");

# get last event for single getter tests
my $event_ok = $ids_all[(scalar @ids_all) - 1];
my $id1 = $event_ok->id;

# get
my $event1 = $srv->get($id1);
is($event1->id, $id1, "returns correct id");
is($event1->title, $event_ok->title, "returns correct title");
is($event1->public, $event_ok->public, "returns correct enabled flag");
is($event1->start_time, $event_ok->start_time, "returns correct start date");
is($event1->end_time, $event_ok->end_time, "returns correct end date");
is($event1->description, $event_ok->description, "returns correct description");

$g_image2 = $srv->get(undef);
is($g_image2, undef, 'return undef on missing/wrong id');

done_testing();
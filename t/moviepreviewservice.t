use Test::More tests => 21;
use Cinema::Domain::Movies::MoviePreview;
use config_helper;

# initially 3 images in db, for last test
# 1. use 
use_ok( 'Cinema::Service::MoviePreviewService' );

# 2.+ service
my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::MoviePreviewService(dbi => $dbi);

ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");
 
# insert 2 (one enabled, one not)
my $image1 = new Cinema::Domain::Movies::MoviePreview(
	{enabled=>1, title=>'Test 1', lang=>'deutsch', date=>'Bald', description=>'Blah Blah'});
is($image1->date_from, 'Bald', 'check BUILD_ARG date mangling');
my $id1 = $srv->insert($image1);
isnt($id1, undef, "ID is " . $id1);

my $image2 = new Cinema::Domain::Movies::MoviePreview(
	{enabled=>0, title=>'Test 2', lang=>'english', date_from=>'irgendwann', description=>'Blubber-Blub'});
is($image2->date_from, 'irgendwann', 'check BUILD_ARG date mangling');
my $id2 = $srv->insert($image2);
isnt($id2, undef, "ID is " . $id2);

# get
my $g_image1 = $srv->get($id1);
is($g_image1->id, $id1, "returns correct id");
is($g_image1->title, $image1->title, "returns correct title");
is($g_image1->enabled, $image1->enabled, "returns correct enabled flag");
is($g_image1->date_from, $image1->date_from, "returns correct date");
is($g_image1->description, $image1->description, "returns correct description");
is($g_image1->image_id, $image1->image_id, "returns correct image id");

my $g_image2 = $srv->get($id2);
is($g_image2->id, $id2, "returns correct id");
is($g_image2->date_from, $image2->date_from, "returns correct date");

$g_image2 = $srv->get(undef);
is($g_image2, undef, 'return undef on missing/wrong id');

# get all
my @ids_all = $srv->list();
ok(scalar @ids_all >= 2, "number of all previews correct");

# get all
my @ids_pub = $srv->list_published();
ok(scalar @ids_pub >= 1, "number of published previews correct");
ok(scalar @ids_all > scalar @ids_pub, 'more previews than published ones');

# delete
$srv->delete($id1) if defined $id1;
is($srv->get($id1), undef, "id does not exist after deleting");
$srv->delete($id2) if defined $id2;
is($srv->get($id2), undef, "id does not exist after deleting");

done_testing();
use Test::More tests => 12;
use Cinema::Domain::CMSImage;
use config_helper;
use Imager;

# initially 3 images in db, for last test
# 1. use 
use_ok( 'Cinema::Service::CMSImageService' );

# 2.+ service
my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::CMSImageService(dbi => $dbi);

ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");
 
# scale
my $file;
my $file_disc = 'images/test.JPG';
open IMAGE, "<", $file_disc;
binmode IMAGE;
my $size_read = 0;
my ($buf, $data, $n); 
while (($n = read IMAGE, $data, 512) != 0) {
	$file .= $data;
	$size_read += $n;
}
close IMAGE;

my $image1 = new Cinema::Domain::CMSImage({id=>1, mimetype=>'image/jpeg', image=>$file});
$image1->scale(200, 200);
my $thumb = Imager->new(data => $image1->image, type => 'jpeg' );
ok($thumb->getheight() <= 200, "scaled height is " . $thumb->getheight());
ok($thumb->getwidth() <= 200, "scaled width is " . $thumb->getwidth());

# scale small image, should not scale
$file = undef;
$file_disc = 'images/test_s.JPG';
open IMAGE, "<", $file_disc;
binmode IMAGE;
while (($n = read IMAGE, $data, 512) != 0) {
	$file .= $data;
	$size_read += $n;
}
close IMAGE;

my $image2 = new Cinema::Domain::CMSImage(id=>2, mimetype=>'image/jpeg', image=>$file);
my $cmp = Imager->new(data => $image2->image,done_testing(), type => 'jpeg' );
my $h = $cmp->getheight();
my $w = $cmp->getwidth();
$image2->scale(200, 200);
$thumb = Imager->new(data => $image2->image, type => 'jpeg' );
is($thumb->getheight(), $h, "scaled heigth is " . $thumb->getheight());
is($thumb->getwidth(), $w, "scaled width is " . $thumb->getwidth());

# insert
my $id = $srv->insert($image1->image, $image1->mimetype);
isnt($id, undef, "ID is " . $id);

# get
$image2 = $srv->get($id);
is($image2->image, $image1->image, "returns correct binary data");
is($image2->mimetype, $image1->mimetype, "returns correct mimetype");

# delete
$srv->delete($id);
is($srv->get($id), undef, "id does not exist after deleting");

# getAll
my @ids = $srv->getAllIds();
is(scalar @ids, 3, "number of images correct");

done_testing();
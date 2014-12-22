use Test::More tests => 2;
use Cinema::Utils::FormatHelper;

my $url = 'http://blah.de/blub/id={showId}';
my $url_ok = 'http://blah.de/blub/id=123';
my $params = { showId => '123' };

my $url_new = Cinema::Utils::FormatHelper::create_url($url, $params);
is( $url_new, $url_ok, 'url replacement test');

$url_new = Cinema::Utils::FormatHelper::create_url($url, { showId => '123' });
is( $url_new, $url_ok, 'url replacement test');

done_testing();

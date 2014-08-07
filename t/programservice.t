use Test::More tests => 6;

use_ok( 'Cinema::Service::ProgramService' );
use_ok( 'Cinema::Domain::Movies::Movie' );
use_ok( 'Cinema::Domain::Movies::Show' );

my $srv = new Cinema::Service::ProgramService();
ok( $srv, 'new program service created');

my @result = $srv->list();
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );

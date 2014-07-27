use Test::More tests => 3;

require_ok( 'Cinema::Service::NewsService' );

my @result = Cinema::Service::NewsService->list();

isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );
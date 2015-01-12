use Test::More tests => 23;
use config_helper;
use DateTime;

use_ok( 'Cinema::Service::ProgramService' );
use_ok( 'Cinema::Domain::Movies::Movie' );
use_ok( 'Cinema::Domain::Movies::Show' );

my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::ProgramService(dbi => $dbi);
ok( $srv, 'new program service created');

# list all
# list all from today

# list from today for next X days
my @result = $srv->list( DateTime->today(), DateTime->today()->add(days=>4) );
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );

# list from today for next x days with movies only indirectly referenced in shows throw events
@result = $srv->list_movies_for_all_events( DateTime->today() );
isnt( @result, undef, 'result defined' );
ok( (scalar @result) > 0, 'no empty result set' );


my $movie = $srv->item_movie(7);
ok( $movie, 'get movie 7');
is( $movie->id, 7, 'get movie id 50 ok');
isnt( $movie->title, undef, 'get movie title ok');
isnt( $movie->duration, undef, 'get show duration ok');

my $show = $srv->item_show(25);
ok( $show, 'get show 25');
is( $show->id, 25, 'get show id 25 ok');
isnt( $show->start_time, undef, 'get show start time ok');
isnt( $show->movie->title, undef, 'get show title ok');
isnt( $show->movie->duration, undef, 'get show duration ok');
isnt( $show->kino, undef, 'get kino name ok');

my @show_list = $srv->shows_for_movie(7);
ok( @show_list, 'get all shows for an movie');

my $count = 5;
my @show_list = $srv->shows_featured($count);
is( (scalar @show_list), $count, 'get exact number of movies');

my $movie_id = 50;
my $url = 'http://blah.de';
my $iid = $srv->save_image($movie_id, $url);
ok( $iid, 'got new image id ' . $iid);

my $movie_img = $srv->get_base_movie_details($movie_id);
my $found = 0;
for my $img (@{$movie_img->{images}}) {
	if ($img->{'movie_images.link_url'} eq $url) {
		$found = 1;
		last;
	}
}
ok( $found, 'new movie image found');
$srv->delete_image( movie_id => $movie_id, url => $url );
$movie_img = $srv->get_base_movie_details($movie_id);
$found = 0;
for my $img (@{$movie_img->{images}}) {
	if ($img->{'movie_images.link_url'} eq $url) {
		$found = 1;
		last;
	}
}
is( $found, 0, 'delete movie image not found anymore');


done_testing();

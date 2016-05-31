package Cinema::Utils::RoutingHelper;

use parent ("Exporter");
#use PDF::WebKit;
our @EXPORT_OK = ('create_link');

sub create_link {
	my $movie = shift;
	my $controller = shift;
	
	my $link;
	my $type = ref $movie;
	if( $type eq "Cinema::Domain::Movies::Movie" ) {
		$link = "/program/movie/" . $movie->id;
	} elsif( $type eq "Cinema::Domain::Movies::Event" ) {
		$link = "/program/event/" . $movie->id;
	}
	return $controller->url_for( $link );
}

1;
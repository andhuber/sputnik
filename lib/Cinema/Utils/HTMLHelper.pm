package Cinema::Utils::HTMLHelper;

use parent ("Exporter");
#use PDF::WebKit;
our @EXPORT_OK = ('create_program_download_link', 'create_html_video_tag');

sub create_html_video_tag {
	my $url = shift;
	# convert normal youtube links to version with "erweiterter Datenschutz"
	$url =~ s/(.*)\.youtube\.(.*)/$1.youtube-nocookie.$2/; 
	if ( $url =~ /http.*www\.youtube.*\/embed\/.*$/ ) {
		# create alternative watch url for non-iframes
		my $mid = $url;
		$mid =~ s/.*embed\/(\w+)\/?.*/$1/;
		return qq(
<iframe type="text/html" style="width:100%;min-height:250px;" allowfullscreen="" src="$url?controls=2&modestbranding=1&fs=1&rel=0&theme=dark" frameborder="0">
<p><a href="https://www.youtube-nocookie.com/watch?v=$mid" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a></p>	
</iframe>);
	}
	if ( $url =~ /http.*www\.youtube.*watch\?v=.*$/ ) {
		# watch url not allowed in iframe - reformat
		my $mid = $url;
		$mid =~ s/.*v=(\w+).*/$1/;
		return qq(
<iframe type="text/html" style="width:100%;min-height:250px;" allowfullscreen="" src="https://www.youtube-nocookie.com/embed/$mid?controls=2&modestbranding=1&fs=1&rel=0&theme=dark" frameborder="0">
<p><a href="$url" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a></p>	
</iframe>);
	}
	else {
  		return qq(<a href="$url" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a>);
	}
}

sub create_program_download_link {
	my $c = shift;
	my $html;
	my $abs_dir = $c->app->home->rel_dir($c->app->config->{'flyer'}->{'upload_path'});
	my $file = $abs_dir . '/sputnik_programmflyer.pdf';
	if( -e $file ) {
		$html = qq(<div id="flyer_download"><i class="fi-download"></i>\n) .
		qq(<a href=') . $c->url_for('/flyer/sputnik_programmflyer.pdf') . qq(' download>Programmflyer</a></div>);
	} else {
		$html = '';
	}
	return $html;
}

1;
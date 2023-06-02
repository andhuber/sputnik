package Cinema::Utils::HTMLHelper;

use parent ("Exporter");
use strict;
use warnings;
#use PDF::WebKit;
use HTML::Escape qw/escape_html/;
our @EXPORT_OK = ('create_program_download_link', 'create_html_video_tag', 'schemaorg_split', 'schemaorg_span');

sub create_html_video_tag {
	my $url = shift;
	my $title = escape_html(shift || 'Video mit Filmtrailer');
	# convert normal youtube links to version with "erweiterter Datenschutz"
	$url =~ s/(.*)\.youtube\.(.*)/$1.youtube-nocookie.$2/;
	if ( $url =~ /http.*www\.youtube.*\/embed\/.*$/ ) {
		# create alternative watch url for non-iframes
		my $mid = $url;
		$mid =~ s/.*embed\/([\w-]+)\/?.*/$1/;
		return qq(
<iframe type="text/html" style="width:100%;min-height:250px;border:0" allowfullscreen="" title="$title"
src="$url?controls=2&modestbranding=1&fs=1&rel=0&theme=dark">
<p><a href="https://www.youtube-nocookie.com/watch?v=$mid" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a></p>
</iframe>);
	}
	if ( $url =~ /http.*www\.youtube.*watch\?v=.*$/ ) {
		# watch url not allowed in iframe - reformat
		my $mid = $url;
		$mid =~ s/.*v=([\w-]+).*/$1/;
		return qq(
<iframe type="text/html" style="width:100%;min-height:250px;border:0" allowfullscreen="" title="$title"
src="https://www.youtube-nocookie.com/embed/$mid?controls=2&modestbranding=1&fs=1&rel=0&theme=dark">
<p><a href="$url" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a></p>
</iframe>);
	}
	if ( $url =~ /https?:\/\/youtu\.be\/[\w-]+$/ ) {
		# youtu.be short urls - reformat for iframe
		my $mid = $url;
		$mid =~ s/.*\.be\/([\w-]+)/$1/;
		return qq(
<iframe type="text/html" style="width:100%;min-height:250px;border:0" allowfullscreen="" src="https://www.youtube-nocookie.com/embed/$mid?controls=2&modestbranding=1&fs=1&rel=0&theme=dark">
<p><a href="$url" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a></p>
</iframe>);
	}
	else {
  		return qq(<a href="$url" target="_blank">Link zum Filmtrailer &gt;&gt;&gt;</a>);
	}
}

sub create_program_download_link {
	my $c = shift;
	my $abs_dir = $c->app->home->rel_file($c->app->config->{'flyer'}->{'upload_path'});
	my $html = '';

	# calculate closest Thursday - depending on current day of week
	my $shift_day = 2; # Tuesday is shift day
	my $start_date = $c->app->_get_closest_thursday( $shift_day )->set_time_zone( 'Europe/Berlin' );

	# check if a flyer for current week exists
	my $flyer_name = $start_date->strftime("%Y-%m-%d") . ".pdf";
	my $flyer_path = $abs_dir . "/" . $flyer_name;

	if( -e $flyer_path ) {
		$html = Cinema::Utils::HTMLHelper::_generate_flyer_download_html( $c, $flyer_name );
	}
	# or the week before
	else {
		$start_date->add( days => -7);
		$flyer_name = $start_date->strftime("%Y-%m-%d") . ".pdf";
		$flyer_path = $abs_dir . "/" . $flyer_name;
		if ( -e $flyer_path ) {
			$html = Cinema::Utils::HTMLHelper::_generate_flyer_download_html( $c, $flyer_name );
		}
	}
	return $html;
}


sub schemaorg_split {
	my $schema = shift;
	return join(', ', map { "<span itemprop=\"$schema\">".escape_html($_).'</span>' } split(/,/, shift));
}

sub schemaorg_span {
	my $schema = shift;
	return "<span itemprop=\"$schema\">".escape_html(shift).'</span>';
}

sub _generate_flyer_download_html {
	my $c = shift;
	my $filename = shift;
	my $flyer_url =  $c->url_for("/flyer/$filename");
	my $html = qq(<div id="flyer_download"><a href=') . $flyer_url . qq(' download><i class="fi-download"></i>&nbsp;Programmflyer</a></div>);
	return $html;
}

1;

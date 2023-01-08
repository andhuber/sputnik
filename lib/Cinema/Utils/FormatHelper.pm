package Cinema::Utils::FormatHelper;

use POSIX qw(strftime);
use DateTime;
use parent ("Exporter");
use Image::Info qw(image_type);
use PDF::FromHTML;
#use PDF::WebKit;
our @EXPORT_OK = ('iso8601_time', 'get_image_type', 'reformat_week_list', 'html_to_pdf' , 'create_url');

sub iso8601_time {
	my $date = shift;
	# We need to munge the timezone indicator to add a colon between the hour and minute part
	my $tz = strftime("%z", localtime());
	$tz =~ s/(\d{2})(\d{2})/$1:$2/;
	return DateTime::strftime("%Y-%m-%dT%H:%M:%S", $date) . $tz;
}

sub get_image_type {
	my $imgPath = shift; # this is a ref, convert for image_type

	# convert type to format image/jpeg, image/gif, image/png
	my $type = lc image_type(${$imgPath})->{file_type};
	if(($type eq 'jpeg') or ($type eq 'jpg') or ($type eq 'jpe')) {
		$type = 'image/jpeg';
	} elsif($type eq 'png') {
		$type = 'image/png';
	} elsif($type eq 'gif') {
		$type = 'image/gif';
	}
	else {
		$type = undef;
	}
	return $type
}

sub reformat_week_list {
	my @showlist = @_;

	# reformat list to:
	# {day:'friday',movies:[m1, m2,...], day:'saturday', movies:[...]}
	my @reslist;
	my $cur_day = '';
	my $a_day   = {};
	for my $show (@showlist) {
		if ( !defined $a_day->{'day'} ) {
			$a_day->{'day'} = $show->datetime->day_name . " " . $show->get_day;
			$a_day->{'date'} = $show->get_day;
			$a_day->{'movies'} = [];
			$cur_day = $show->datetime->day_name;
		}
		else {
			my $movie_day = $show->datetime->day_name;
			if ( $cur_day ne $movie_day ) {

				# start a new day, save the last to our result set
				push @reslist, $a_day;
				$a_day = {};
				$a_day->{'day'} = $show->datetime->day_name . " " . $show->get_day;
				$a_day->{'date'} = $show->get_day;
				$a_day->{'movies'} = [];
				$cur_day = $show->datetime->day_name;
			}
		}
		push @{$a_day->{'movies'}}, $show;
	}

	# and push last one
	push(@reslist, $a_day) if (defined $a_day->{'day'});
	return @reslist;
}

sub html_to_pdf {
	my $html = shift;
	return html_to_pdf_module_fromhtml($html);
	#return html_to_pdf_module_webkit($html);
}


sub html_to_pdf_module_fromhtml {
	# simple pdf converter with basic features (no ccs support)
	my $input = shift;
	my $pdf = PDF::FromHTML->new( encoding => 'utf-8' );

	# load from a scalar reference:
	$pdf->load_file(\$input);
	# Perform the actual conversion:
	$pdf->convert(
		FontUnicode => 'Arial',
	    Font        => 'Arial',
	    PageSize    => 'A4',
	    LineHeight  => 11,
	    Landscape   => 0,
	);

	# write to a scalar reference:
	my $output;
	return $pdf->write_file(\$output);
}

sub html_to_pdf_module_webkit {
	# web does look much better than fromHtml, supports css, but needs
	# native executable with dependencies to QT5 libs and XServer
	my $input = shift;
	my $pdf = PDF::WebKit->new( \$input,
			page_size => 'A4',
			orientation => 'Portrait',
			encoding => 'utf-8' );
	my $output = $pdf->to_pdf;
	return $output;
}

sub create_url {
	my ($url, $placeholder) = @_;
	for my $name (keys %$placeholder) {
		$url =~ s/\{$name\}/$placeholder->{$name}/g;
	}
	return $url;
}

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
	my $abs_dir = $c->app->home->rel_file($c->app->config->{'flyer'}->{'upload_path'});
	my $file = $abs_dir . '/sputnik_programmflyer.pdf';
	if( -e $file ) {
		$html = qq(<div id="flyer_download"><i class="fi-download"></i>\n) .
		qq(<a href=') . $c->url_for('/flyer/sputnik_programmflyer.pdf') . qq(' download>Programmflyer</a></div>);
	} else {
		$html = '';
	}
	return $html;
}

sub convert_to_youtube_embeded_url {
	my $url = shift;
	if ( $url =~ /^http.*www\.youtube[\.\-]/ ) {
		if ( $url =~ /\/embed\/.*$/ ) {
			# already right version - just check for nocookie domain ("erweiterter Datenschutz")
			$url =~ s/(.*)\.youtube\.(.*)/$1.youtube-nocookie.$2/;
		}
		elsif ( $url =~ /http.*www\.youtube.*watch\?v=.*$/ ) {
			# make sure youtube-nocookie is used as domain
			$url =~ s/^(http.*www\.youtube)[\-\w]*(\.[a-zA-Z\.]+).*v=(\w+).*/$1-nocookie$2\/embed\/$3/;
		}
		return (1, $url);
	}
	else {
		# is no youtube, return unchanged
		return (0, $url);
	}
};

sub convert_to_youtube_watch_url {
	my $url = shift;
	if ( $url =~ /^http.*www\.youtube[\.\-]/ ) {
		if ( $url =~ /\/embed\/.*$/ ) {
			# remove nocookie if needed, convert movie id to watch
			$url =~ s/^(.*)\/embed\/(.*)/$1\/watch?v=$2/;
			$url =~ s/(.*)-nocookie(.*)/$1$2/ if $url =~ /nocookie/;
		}
		elsif ( $url =~ /http.*www\.youtube.*watch\?v=.*$/ ) {
			# already right version - just check for not using nocookie domain ("erweiterter Datenschutz")
			$url =~ s/(.*)-nocookie(.*)/$1$2/ if $url =~ /nocookie/;
		}
		return (1, $url);
	}
	else {
		# is no youtube, return unchanged
		return (0, $url);
	}
};

sub end_of_cinema_week {
	my $self = shift;
	my $day = DateTime->now();
	my $day_of_week = $day->day_of_week;

	# monday
	if ( $day_of_week eq 1 ) {
		$day->add(days => 4 - $day_of_week);
	}
	# tuesday, wednesday or thursday
	elsif ( $day_of_week ge 2 and $day_of_week le 4) {
		$day->add(days => 4 - $day_of_week + 7);
	}
	# friday, saturday or sunday
	else {
		$day->add(days => 7 - ($day_of_week - 4));
	}
	# quick fix - preview two weeks into future (add one additional week here)
	if ($self->app->config->{'program'}->{'nav_add_extra_week'}) {
		$day->add(days => 7);
	}
	return $day;
}


1;

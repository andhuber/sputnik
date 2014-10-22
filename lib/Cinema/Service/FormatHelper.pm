package Cinema::Service::FormatHelper;

use DateTime qw(strftime);
use parent ("Exporter");
use Image::Info qw(image_type);
our @EXPORT_OK = ("iso8601_time", "get_image_type", "reformat_week_list");

sub iso8601_time {
	my $date = shift;
	# We need to munge the timezone indicator to add a colon between the hour and minute part
	my $tz = DateTime::strftime("%z", localtime());
	$tz =~ s/(\d{2})(\d{2})/$1:$2/;
	return DateTime::strftime("%Y-%m-%dT%H:%M:%S", $date) . $tz;
}

sub get_image_type {
	my $imgPath = shift;
	
	# convert type to format image/jpeg, image/gif, image/png
	my $type = lc image_type($imgPath)->{file_type};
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
	my $self = shift;
	my @showlist = @_;
	
	# reformat list to: 
	# {day:'friday',movies:[m1, m2,...], day:'saturday', movies:[...]}
	my @reslist;
	my $cur_day = '';
	my $a_day   = {};
	for my $show (@showlist) {
		if ( !defined $a_day->{'day'} ) {
			$a_day->{'day'} = $show->datetime->day_name . " " . $show->get_day;
			$a_day->{'movies'} = [];
			$cur_day = $show->datetime->day_name;
		}
		else {
			my $movie_day = $show->datetime->day_name;
			if ( $cur_day ne $movie_day ) {

				# start a new day, save the last to our result set
				push @reslist, $a_day;
				$a_day = {};
				$a_day->{'day'} =
				  $show->datetime->day_name . " " . $show->get_day;
				$a_day->{'movies'} = [];
				$cur_day = $show->datetime->day_name;
			}
		}
		push $a_day->{'movies'}, $show;
	}

	# and push last one
	push @reslist, $a_day;
	return @reslist;	
}

1;
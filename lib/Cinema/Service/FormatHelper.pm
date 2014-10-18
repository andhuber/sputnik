package Cinema::Service::FormatHelper;

use DateTime qw(strftime);
use parent ("Exporter");
use Image::Info qw(image_type);
our @EXPORT_OK = ("iso8601_time", "get_image_type");

sub iso8601_time {
	my $date = shift;
	# We need to munge the timezone indicator to add a colon between the hour and minute part
	my $tz = DateTime::strftime("%z", localtime());
	$tz =~ s/(\d{2})(\d{2})/$1:$2/;
	return DateTime::strftime("%Y-%m-%dT%H:%M:%S", $date) . $tz;
}

sub get_image_type {
	my $self = shift;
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

1;
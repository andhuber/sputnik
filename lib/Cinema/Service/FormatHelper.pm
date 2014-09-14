package Cinema::Service::FormatHelper;

use DateTime qw(strftime);
use parent ("Exporter");
our @EXPORT_OK = ("iso8601_time");

sub iso8601_time {
	my $date = shift;
	# We need to munge the timezone indicator to add a colon between the hour and minute part
	my $tz = DateTime::strftime("%z", localtime());
	$tz =~ s/(\d{2})(\d{2})/$1:$2/;
	return DateTime::strftime("%Y-%m-%dT%H:%M:%S", $date) . $tz;
}


1;
package Cinema::Domain::Movies::Show;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;
use Mojo::JSON qw(decode_json);
use Mojo::ByteStream 'b';
use Encode;
use DateTime::Format::DateParse;
use DateTime::Locale;
use POSIX 'strftime';
use Cinema::Utils::FormatHelper qw(iso8601_time);
use utf8;

has id => ( is => 'rw', isa => 'Int', required => 1 );
has movie_id => ( is => 'rw', isa => 'Maybe[Int]', required => 0, default => 0 );
has event_id => ( is => 'rw', isa => 'Maybe[Int]', required => 0, default => 0 );
has start_time => ( is => 'rw', isa =>'Item', required => 1 );
has movie => ( is => 'rw', isa => 'Item' );
has event => ( is => 'rw', isa => 'Item' );
has version => ( is => 'rw', isa => 'Str', required => 1, default => 'OV' );
has kino => ( is => 'rw', isa => 'Str' );
has datetime => (is => 'ro', isa=>'Item', lazy => 1,
				builder => '_build_datetime', init_arg => undef );
has timezone => ( is => 'rw', isa => 'Item', required => 0 );
has bookable => ( is => 'rw', isa => 'Maybe[Int]' );
has external_id => ( is => 'rw', isa => 'Maybe[Str]' );


sub get_day {
	my $self = shift;
	return $self->datetime->dmy('.');
}

sub _build_datetime {
	my $self = shift;
	my $dt = DateTime::Format::DateParse->parse_datetime( $self->start_time, 'UTC' );
	# this second call to set timezone converts values from utc into local time
	$dt->set_time_zone( $self->timezone->name() );
	# TODO - konfigurierbar
	$dt->set_locale('de_DE');
	return $dt;
}

sub iso8601 {
	my $self = shift;
	return iso8601_time($self->datetime);
}

sub get_time {
	my $self = shift;
	return sprintf("%02d:%02d", $self->datetime->hour, $self->datetime->minute);
}

sub get_date_short {
	my $self = shift;
	return sprintf("%d.%d.", $self->datetime->day, $self->datetime->month);
}

sub get_day_of_week {
	my $self = shift;
	# perl 'de' locale include '.' at the end (e.g. 'Fr.')
	# used in dt->day_abbr() dt->strftime('%a') and dt->format_cldr('eee')
	# must use own array or remove dot from auto-formatted...
	my $days = ['So', 'Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
	return $days->[$self->datetime->day_of_week()];
}

sub get_title {
	my $self = shift;
	return $self->event->title if ( $self->event );
	return $self->movie->get_title if ( $self->movie );
	return undef;
}

sub get_title_without_version {
	my $self = shift;
	my $version = shift;
    my $title = $self->get_title;
    $title =~ s/(.+)\s*\($version\)\s*$/$1/;
    return $title;
}


sub TO_JSON {
	my $self = shift;
	my %data = (day => $self->get_day,
		start_time => $self->get_time);
	if ( $self->movie_id ) {
		$data{movie_id} = $self->movie_id;
	}
	else {
		$data{movie_id} = 'e'.$self->event_id;
	}
	if ( $self->kino ) {
		$data{kino} = $self->kino;
	}
	if ( $self->version ) {
		$data{version} = $self->version;
	}
	%data = ( %data, %{$self->movie->TO_JSON_SHORTLIST} );
	return \%data;
}

sub TO_JSON_LONG {
	my $self = shift;
	my $data = {day => $self->get_day,
		start_time => $self->get_time,
		movie_id=> $self->movie_id,
		kino => $self->kino,
		movie => $self->movie->TO_JSON};
	return $data;
}


__PACKAGE__->meta->make_immutable;

1;

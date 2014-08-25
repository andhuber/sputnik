package Cinema::Domain::Movies::Show;

use Moose; #does use strict; use warnings; for you
use DateTime::Format::DateParse;
use DateTime::Locale;


has id => ( is => 'rw', isa => 'Int', required => 1 );
has movie_id => ( is => 'rw', isa => 'Int', required => 1 );
has start_time => ( is => 'rw', isa =>'Item', required => 1, init_arg => 'startTime' );
has movie => ( is => 'rw', isa => 'Item', required => 1 );
has version => ( is => 'rw', isa => 'Str', required => 1 );
has kino => ( is => 'rw', isa => 'Str' );
has datetime => (is => 'ro', isa=>'Item', lazy => 1, 
				builder => '_build_datetime', init_arg => undef );
has timezone => ( is => 'rw', isa => 'Item', required => 0 );


sub get_day {
	my $self = shift;
	return $self->datetime->dmy('.'); 	
}

sub _build_datetime {
	my $self = shift;
	my $dt = DateTime::Format::DateParse->parse_datetime( $self->start_time, $self->timezone->name() );	
	# TODO - konfigurierbar
	$dt->set_locale('de_DE');
	return $dt;
}

sub get_time {
	my $self = shift;
	return sprintf("%02d:%02d", $self->datetime->hour, $self->datetime->minute);
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;
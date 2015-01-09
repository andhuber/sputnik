package Cinema::Domain::Movies::Event;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;
use DateTime::Format::DateParse;
use DateTime::Locale;
use Cinema::Utils::FormatHelper qw(iso8601_time);
use utf8;

has id => ( is => 'rw', isa => 'Int', required => 0 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has description => ( is => 'rw', isa => 'Str', required => 0 );
has start_time => ( is => 'rw', isa =>'Item', required => 0 );
has datetime_start => (is => 'ro', isa=>'Item', lazy => 1, 
				builder => '_build_datetime_start', init_arg => undef );
has end_time => ( is => 'rw', isa =>'Item', required => 0 );
has datetime_end => (is => 'ro', isa=>'Item', lazy => 1, 
				builder => '_build_datetime_end', init_arg => undef );
has duration_minutes => ( is => 'rw', isa => 'Int', required => 0, default => 0 );
has public => ( is => 'rw', isa => 'Bool', default => 0 );
has updatable => ( is => 'rw', isa => 'Bool', default => 0 );
has external_id => ( is => 'rw', isa => 'Maybe[Str]' );
has primary_image => ( is => 'rw', isa => 'Int', required => 0 );
has timezone => ( is => 'rw', isa => 'Item', required => 0);

# liste mit allen zugeordneten Movies:
has movies => ( is => 'rw', isa => 'ArrayRef[Int]', required => 0, default => sub {[]} );
has shows => ( is => 'rw', isa => 'ArrayRef[Item]', required => 0, default => sub {[]} );
has movie_images => ( is => 'rw', isa => 'ArrayRef[Str]', required => 0, default => sub {[]} );
has movie_logos => ( is => 'rw', isa => 'ArrayRef[Str]', required => 0, default => sub {[]} );


around BUILDARGS => sub {
	my $orig  = shift;
	my $class = shift;
	my $args = $class->$orig(@_);
	my $rename = 1;
	
	if ( my $testkey = each $args ) {
		# either all are from db or nothing - no need to loop here
		if ( CORE::index($testkey, '.') < 0 ) {
			$rename = 0;
		}		
	}
	# allow database hash with table name as prefix
	if ( $rename ) {
		for my $key (keys $args) {
			if ( $key =~ /^event\./ ) {
				my $val = delete $args->{$key};
				$key =~ s/^event\.//;
				$args->{$key} = $val;
			}
		}
	}
	# allow passing of camel case version of 'start_time' and 'duration_minutes' as param
	if ( exists $args->{startTime} && ! exists $args->{start_time} ) {
		my $dt = delete $args->{startTime};
		$args->{start_time} = $dt;
	}
	if ( exists $args->{endTime} && ! exists $args->{end_time} ) {
		my $dt = delete $args->{endTime};
		$args->{end_time} = $dt;
	}
	if ( exists $args->{durationMinutes} && ! exists $args->{duration_minutes} ) {
		my $dt = delete $args->{durationMinutes};
		$args->{duration_minutes} = $dt;
	}
	return $args;
};


sub _build_datetime_start {
	my $self = shift;
	my $dt = DateTime::Format::DateParse->parse_datetime( $self->start_time, $self->timezone->name() );	
	# TODO - konfigurierbar
	$dt->set_locale('de_DE') if (defined $dt);
	return $dt;
}

sub _build_datetime_end {
	my $self = shift;
	my $dt = DateTime::Format::DateParse->parse_datetime( $self->end_time, $self->timezone->name() );	
	# TODO - konfigurierbar
	$dt->set_locale('de_DE') if (defined $dt);
	return $dt;
}

sub iso8601 {
	my $self = shift;
	return iso8601_time($self->datetime_start);
}

sub iso8601_end {
	my $self = shift;
	return iso8601_time($self->datetime_end);
}


sub add_images_from_movies {
	my $self = shift;
	foreach (@_) {
		if ( $_->logo_url ) {
			push $self->movie_logos, $_->logo_url;
		}
		for my $url ( $_->image_url ) {
			push $self->movie_images, $url;
		} 
	};
}


sub TO_JSON {
	my $self = shift;	
	my $json = {'id' => $self->id, 'title' => $self->title,
		'start_time' => $self->iso8601(), 'end_time' => $self->iso8601_end(),
		'duration'=> $self->duration_minutes, 'description' => $self->description,
		'primary_image' => $self->primary_image, 'external_id' => $self->external_id, 
		'public'=> $self->public};
	return $json;
}


sub _to_db_hash {
	my $self = shift;	
	return {'title' => $self->title, 'startTime' => $self->iso8601(),
		'description' => $self->description, 'durationMinutes' => $self->duration_minutes,
		'primary_image' => $self->primary_image, 'public'=> $self->public};
}

sub _to_movies_db_array_hash {
	my $self = shift;
	my @list;
	for my $movie (@{$self->movies}) {
		push @list, {event_id => $self->id, movie_id => $movie};
	}
	return @list;
}


__PACKAGE__->meta->make_immutable;
1;
package Cinema::Domain::Movies::MoviePreview;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;

has id => ( is => 'rw', isa => 'Int', required => 0 );
has image_id => ( is => 'rw', isa => 'Int', required => 0, default => 0 );
has image_url => ( is => 'rw', isa => 'Maybe[Str]', required => 0 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has date_from  => ( is => 'rw', isa => 'Str', required => 0 );
has lang => ( is => 'rw', isa => 'Str', required => 0 );
has description => ( is => 'rw', isa => 'Str', required => 0 );
has published => ( is => 'rw', isa => 'Bool', default => 0 );
has link_url => ( is => 'rw', isa => 'Str', required => 0 );

# helper for clients - not stored in db
has image_thumb => ( is => 'rw', isa => 'Str', required => 0, default => '' );


around BUILDARGS => sub {
	# allow passing of 'date' as param for date_from too and 'imageurl' for 'image_url'
	my $orig  = shift;
	my $class = shift;
	my $args = shift;
	
	if ( exists $args->{date} && ! exists $args->{date_from} ) {
		my $dt = delete $args->{date};
		$args->{date_from} = $dt;
	}
	return $class->$orig($args);
};

sub TO_JSON {
	my $self = shift;	
	my $json = {'id' => $self->id, 'image_id' => $self->image_id,
		'title' => $self->title, 'date' => $self->date_from,
		'lang'=> $self->lang, 'description' => $self->description,
		'image_url' => $self->image_url, 'link_url' => $self->link_url, 
		'published'=> $self->published};
	$json->{image_thumb} = $self->image_thumb if ( $self->image_thumb );
	return $json;
}


sub _to_db_hash {
	my $self = shift;	
	return {'image_id' => $self->image_id,
		'title' => $self->title, 'date_from' => $self->date_from,
		'lang'=> $self->lang, 'description' => $self->description,
		'image_url' => $self->image_url, 'link_url' => $self->link_url, 
		'published'=> $self->published};
}


__PACKAGE__->meta->make_immutable;
1;
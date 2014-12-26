package Cinema::Domain::Movies::MoviePreview;

use Moose; #does use strict; use warnings; for you

has id => ( is => 'rw', isa => 'Int', required => 0 );
has image_id => ( is => 'rw', isa => 'Int', required => 0 );
has title => ( is => 'rw', isa => 'Str', required => 1 );
has date_from  => ( is => 'rw', isa => 'Str', init_arg => 'date'  );
has lang => ( is => 'rw', isa => 'Str' );
has description => ( is => 'rw', isa => 'Str' );
has enabled => ( is => 'rw', isa => 'Bool', default => 0 );


sub TO_JSON {
	my $self = shift;	
	return {'id' => $self->id, 'image_id' => $self->image_id,
		'title' => $self->title, 'date' => $self->date_from,
		'lang'=> $self->lang, 'description' => $self->description,
		'enabled'=> $self->enabled};
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;
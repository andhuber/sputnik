package Cinema::Service::MoviePreviewService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you

use Cinema::Domain::Movies::MoviePreview;
use Cinema::Utils::DbHelper;
use namespace::autoclean; 
use TryCatch;

has dbi => ( is => 'rw', isa => 'Item', required => 1 );

sub list {
	my $self = shift;
	my $result = $self->dbi->model('movie_previews')->select(append => 'order by title asc');
	my $row;
	my @list;
	while( $row = $result->fetch_hash ) {
		push @list, Cinema::Domain::Movies::MoviePreview->new($row); 
	}
	return @list;
}

sub list_published {
	my $ self = shift;
	my $result = $self->dbi->model('movie_previews')->select(where => "enabled=1");
	my $row;
	my @list;
	while( $row = $result->fetch_hash ) {
		push @list, Cinema::Domain::Movies::MoviePreview->new($row); 
	}
	return @list;
}

sub get {
	my $self = shift;
	my $id = shift;
	my $where = $self->dbi->where;
	$where->clause("id=$id");
	
	my $result = $self->dbi->model('cms_image')->select(where => $where);
	my $row = $result->fetch_hash_one;
	if (defined $row) {
		return new Cinema::Domain::CMSImage($row);
	}
	return undef;
};

sub insert {
	my $self = shift;
	my $data = shift;
	my $type = shift;
	
	my $last_id;
	
	try {
		$self->dbi->insert({image => $data, mimetype => $type}, 
			table => 'cms_image');
		$last_id = $self->dbi->select('last_insert_id()')->value;
	} 
	catch ($err) {
		warn "caught error: $err";
	}
	return $last_id;
}

sub delete {
	my $self = shift;
	my $id = shift;
	
	my $where = $self->dbi->where(
	    clause => ['and', ':body{like}'],
	    param  => {body => "%/image/$id%"}
    );
	my $result = $self->dbi->model('pages')->select( 
			column => 'title',
			where =>  $where
	);
	my @list;
	my $row;
	while ($row = $result->fetch_hash) {
		push @list, $row;
	}
	# check if url of image in body
	if(scalar @list == 0) {
		my $count = $self->dbi->delete(
	    	table => 'cms_image',
	    	where => {id => $id},
		);
		return $count;
	}
	return \@list;
}

__PACKAGE__->meta->make_immutable;
no Moose;

1;
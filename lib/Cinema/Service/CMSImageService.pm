package Cinema::Service::CMSImageService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you

use Cinema::Domain::CMSImage;
use Cinema::Utils::DbHelper;
use namespace::autoclean; 
use TryCatch;

has dbi => ( is => 'rw', isa => 'Item', required => 1 );

sub get {
	my $self = shift;
	my $id = shift;
	return undef unless defined $id;
	
	my $where = $self->dbi->where;
	$where->clause("id=$id");
	
	my $result = $self->dbi->model('cms_image')->select(where => $where);
	my $row = $result->fetch_hash_one;
	if (defined $row) {
		return new Cinema::Domain::CMSImage($row);
	}
	return undef;
};

sub getAllIds {
	my $self = shift;
	my $result = $self->dbi->model('cms_image')->select('id');
	my $row;
	my @list;
	while ($row = $result->fetch_hash) {
		push @list, $row->{'id'};
	}
	return @list;
}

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
	
	# adds empty element through method call ?!
	my $listPages = $self->checkPages($id);
	
	# check if url of image in body
	if(scalar @{$listPages} == 0) {
		# check if image is used on coming-soon page
		my $listComingSoon = $self->checkComingSoon($id);
		if(scalar @{$listComingSoon} == 0) {
			my $count = $self->dbi->delete(
	    		table => 'cms_image',
	    		where => {id => $id},
			);
			return $count;
		}
		return $listComingSoon;	
	}
	return $listPages;	
}

sub checkPages {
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
		$row->{'source'} = 'CMS';
		push @list, $row;
	}
	return \@list;
}

sub checkComingSoon {
	my $self = shift;
	my $id = shift;
	
	my $where = $self->dbi->where;
	$where->clause("image_id=$id");
	my $result = $self->dbi->model('movie_previews')->select( 
			column => 'title',
			where =>  $where
	);
	my @list;
	my $row;
	while ($row = $result->fetch_hash) {
		$row->{'source'} = 'Demnaechst';
		push @list, $row;
	}
	return \@list;
}

__PACKAGE__->meta->make_immutable;

1;
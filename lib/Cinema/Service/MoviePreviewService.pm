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
	my $result = $self->dbi->model('movie_previews')->select(append => 'order by view_order asc, title asc');
	my $row;
	my @list;
	while( $row = $result->fetch_hash ) {
		push @list, new Cinema::Domain::Movies::MoviePreview($row);
	}
	return @list;
}

sub list_published {
	my $ self = shift;
	my $result = $self->dbi->model('movie_previews')->select(
			where => { published => 1 },
			append => 'order by view_order asc, title asc');
	my $row;
	my @list;
	while( $row = $result->fetch_hash ) {
		push @list, new Cinema::Domain::Movies::MoviePreview($row);
	}
	return @list;
}

sub get {
	my $self = shift;
	my $id = shift;
	return undef unless defined $id;

	my $result = $self->dbi->model('movie_previews')->select(
		where => { $self->dbi->model('movie_previews')->primary_key => $id }
	);
	my $row = $result->fetch_hash_one;
	if (defined $row) {
		return new Cinema::Domain::Movies::MoviePreview($row);
	}
	return undef;
};

sub insert {
	my $self = shift;
	my $data = shift;
	my $last_id;

	try {
		$self->dbi->model('movie_previews')->insert($data->_to_db_hash);
		$last_id = $self->dbi->select('last_insert_id()')->value;
	}
	catch ($err) {
		warn "caught error: $err";
	}
	return $last_id;
}

sub edit {
	my $self = shift;
	my $data = shift;
	my $count = 0;

	try {
		$count = $self->dbi->model('movie_previews')->update(
			$data->_to_db_hash,
			where => { $self->dbi->model('movie_previews')->primary_key => $data->id }
		);
	}
	catch ($err) {
		warn "caught error: $err";
	}
	return $count;
}

sub delete {
	my $self = shift;
	my $id = shift;
	my $count = 0;

	try {
		$count = $self->dbi->model('movie_previews')->delete(
			where => { $self->dbi->model('movie_previews')->primary_key => $id }
		);
	}
	catch ($err) {
		warn "caught error: $err";
	}
	return $count;
}

sub reorder {
	my $self = shift;
	my $table = $self->dbi->model('movie_previews');
	my $idx = 1;
	try {
		foreach (@_) {
			$table->update({view_order => $idx}, id => $_);
			++$idx;
		}
	}
	catch ($err) {
		warn "caught error: $err";
		return 0;
	}
	return 1;
}

sub publish {
	my $self = shift;
	return $self->_toggle_publish_flag(shift, 1);
}


sub unpublish {
	my $self = shift;
	return $self->_toggle_publish_flag(shift, 0);
}

sub _toggle_publish_flag {
	my $self = shift;
	my $id = shift;
	my $publish = shift;
	my $count = $self->dbi->model('movie_previews')->update(
		{published => $publish},
	    where => {$self->dbi->model('movie_previews')->primary_key => $id},
	);
	return $count;
}


__PACKAGE__->meta->make_immutable;
no Moose;

1;

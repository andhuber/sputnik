package Cinema::Service::NewsService;

use Moose; #does use strict; use warnings; for you

use Cinema::Domain::NewsEntry;
use namespace::autoclean;
use DateTime;
use TryCatch;

has dbi => ( is => 'rw', isa => 'Item', required => 1 );


sub show {
	my $self = shift;
	my $id = shift;

	my $result = $self->dbi->model('news')->select(
		where => {$self->dbi->model('news')->primary_key => $id}
	);
	my $row = $result->fetch_hash_one;

	return $row;
};


sub insert {
	my $self = shift;
	# TODO  piecoOfNews als NewsEntry object - Whoever wrote this and what does it mean?!
	my $pieceOfNews = shift;
	my $title = $pieceOfNews->{"title"};
	my $author = $pieceOfNews->{"author"};
	my $body = $pieceOfNews->{"body"};
	my $body_markdown = $pieceOfNews->{"body_markdown"};
	my $last_id = 0;

	try {
		$self->dbi->model('news')->insert(
			{title => $title, author => $author, body => $body, body_markdown => $body_markdown}
		);
		$last_id = $self->dbi->select('last_insert_id()')->value;
	}
	catch ($err){
		warn "caught error: $err";
	}
	return $last_id;
}


sub update {
	my $self = shift;
	# all parameters in NewsEntry object
	my $id = shift;
	my $pieceOfNews = shift;
	my $title = $pieceOfNews->{"title"};
	my $author = $pieceOfNews->{"author"};
	my $body = $pieceOfNews->{"body"};
	my $body_markdown = $pieceOfNews->{"body_markdown"};
	my $timestamp = DateTime->now(time_zone=>'local');

	my $table = $self->dbi->model('news');
	my $count = $table->update(
		{title => $title, author => $author, body => $body, , body_markdown => $body_markdown, modified_time => $timestamp},
	    where => {$table->primary_key => $id},
	);
	return $count;
}


sub delete {
	my $self = shift;
	my $id = shift;
	my $table = $self->dbi->model('news');
	my $count = $table->delete( where => {$table->primary_key => $id} );
	return $count;
}


sub publish {
	my $self = shift;
	return $self->_toggle_publish_flag(shift, 1);
}


sub unpublish {
	my $self = shift;
	return $self->_toggle_publish_flag(shift, 0);
}


sub list {
	my $self = shift;
	my %args = @_;

	my $limit = '';
	my $where;

	if ( defined $args{'max'} ) {
		$limit = ' limit ' . $args{'max'};
	}
	if ( defined $args{'published'} ) {
		$where = $self->dbi->where();
		$where->clause('published = :ispub');
		$where->param( {ispub => $args{'published'}} );
	}

	my $news_model = $self->dbi->model('news');
	my $result = $news_model->select( where => $where, append => $limit);
	my @newsList;

	# get result as an array
	#while (my $row = $result->fetch) {
	#	print "$row[0]: $row[1] / $row[2] / $row[3] / $row[4]\n";
	#}

	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		# need conversion from db time <-> string
		#my $news = new Cinema::Domain::NewsEntry($row);
		#push @newsList, $news;

		push @newsList, $row;
	}

	@newsList = sort { fetch_timestamp($b) cmp fetch_timestamp($a) } @newsList;
	return @newsList;
}


sub fetch_timestamp {
	my $obj = shift;
	my $timestamp = $obj->{'modified_time'} // $obj->{'created_time'};
	return $timestamp;
}


sub newsletter_get {
	my $self = shift;
	my $entryIn = shift;

	my $table = $self->dbi->model('newsletter_optin');
	my $where = $self->dbi->where();
	$where->clause('email = :email AND uuid = :uuid');
	$where->param({email => $entryIn->email, uuid => $entryIn->uuid});

	my $result = $table->select(where => $where);
	if (my $row = $result->fetch_hash_one) {
		return $row;
	}
	return 0;
}


sub newsletter_insert {
	my $self = shift;
	my $optinEntry = shift;

	try {
		my $table = $self->dbi->model('newsletter_optin');
		$table->insert({
			email => $optinEntry->email,
			uuid  => $optinEntry->uuid,
			created_time => $optinEntry->created_time
		});
	}
	catch {
		warn "caught error: $@";
		return 0;
	}
	return 1;
}

sub newsletter_delete {
	my $self = shift;
	my $email = shift;
	my $table = $self->dbi->model('newsletter_optin');
	my $count = $table->delete( where => {email => $email} );
	return $count;
}

sub newsletter_purge_old {
	my $self = shift;
	my $max_age = shift;

	my $table = $self->dbi->model('newsletter_optin');
	$self->dbi->execute('DELETE FROM ' . $table->table . ' WHERE ' .
		$table->ctime . ' <= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL ' . $max_age . ' SECOND)');
}


sub _toggle_publish_flag {
	my $self = shift;
	my $id = shift;
	my $publish = shift;

	my $table = $self->dbi->model('news');
	my $count = $table->update( {published => $publish}, where => {$table->primary_key => $id} );
	return $count;
}

__PACKAGE__->meta->make_immutable;
no Moose;

1;

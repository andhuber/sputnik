package Cinema::Service::NewsService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you

use Cinema::Service::DbHelper;
use Cinema::Domain::NewsEntry;
use namespace::autoclean; 
use DateTime;
use TryCatch;

has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() }, );

sub __get_db_handle() {
	my $self = shift;
	if ( ! defined $self->dbi ) {
		$self->dbi( Cinema::Service::DbHelper::get_db_handle() );
	}
	return $self->dbi;
}


sub show {
	my $self = shift;
	my $id = shift;
	my $where = $self->dbi->where;
	$where->clause("id=$id");
	
	my $result = $self->dbi->model('news')->select(where => $where);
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
		$self->dbi->insert({title => $title, author => $author, body => $body, body_markdown => $body_markdown}, 
			table => 'news');
		$last_id = $self->dbi->select('last_insert_id()')->value;
	} 
	catch ($err) {
		# error in $_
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
	
	$self->dbi->update({title => $title, author => $author, body => $body, , body_markdown => $body_markdown, modified_time => $timestamp},
	    table => 'news',
	    where => {id => $id},
	);
}


sub delete {
	my $self = shift;
	my $id = shift;
	$self->dbi->delete(
    	table => 'news',
    	where => {id => $id},
  );
}

sub publish {
	my $self = shift;
	my $id = shift;
	$self->dbi->update({published => 1},
	    table => 'news',
	    where => {id => $id},
	);
}

sub unpublish {
	my $self = shift;
	my $id = shift;
	$self->dbi->update({published => 0},
	    table => 'news',
	    where => {id => $id},
	);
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


__PACKAGE__->meta->make_immutable;
no Moose;

1;
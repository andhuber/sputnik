package Cinema::Service::NewsService;
#use Cinema::DbModel::news;
use DbModel::news;
use DBIx::Custom;

sub __get_db_handle() {
	my $dbi = DBIx::Custom->connect(
			dsn => "dbi:mysql:dbname=sputnik",
			user => 'root',
			password => 'toor',
			option => {mysql_enable_utf8 => 1} );
	return $dbi;
}

sub show() {
	my $self = shift;
	my $id = shift;
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	my $where = $dbi->where;
	$where->clause("id=$id");
	
	my $result = $dbi->model('news')->select(where => $where);
	my $row = $result->fetch_hash_one;
	
	return $row;
};

sub insert {
	my $self = shift;
	my $pieceOfNews = shift;
	my $title = $pieceOfNews->{"title"};
	my $author = $pieceOfNews->{"author"};
	my $body = $pieceOfNews->{"body"};
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	$dbi->insert({title => $title, author => $author, body => $body}, 
			table => 'news');
}

sub update {
	my $self = shift;
	my $id = shift;
	my $pieceOfNews = shift;
	my $title = $pieceOfNews->{"title"};
	my $author = $pieceOfNews->{"author"};
	my $body = $pieceOfNews->{"body"};
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	$dbi->update({title => $title, author => $author, body => $body},
	    table => 'news',
	    where => {id => $id},
	  	);
}

sub delete {
	my $self = shift;
	my $id = shift;
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	$dbi->delete(
    	table => 'news',
    	where => {id => $id},
  );
}


sub list {
	my $maxCount = ~0;
	if ( (scalar @_) == 2 ) {
		$maxCount = $_[1] + 1;
	}
	my $dbi = __get_db_handle();
	
	#$dbi->include_model('Cinema::DbModel');
	$dbi->include_model('DbModel');
	$result = $dbi->model('news')->select();
	my @newsList;
	
	# get result as an array
	#while (my $row = $result->fetch) {
	#	print "$row[0]: $row[1] / $row[2] / $row[3] / $row[4]\n";
	#}
	
	# get result as an hash
	my $row;
	while ( (--$maxCount > 0) && ($row = $result->fetch_hash) ) {
		#print "ID $row->{'id'}: $row->{'title'} / $row->{'author'}\n";
		#print "  Time: $row->{'created_time'} / $row->{'modified_time'}\n";
		#print "  $row->{'body'}\n\n";
		push @newsList, $row;
	}
	return @newsList;
} 


$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
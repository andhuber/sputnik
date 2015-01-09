package Cinema::Service::ProgramService;

use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

use Cinema::Domain::Movies::Show;
use Cinema::Domain::Movies::Movie;
use namespace::autoclean; 
use TryCatch;
use utf8;
use Mojo::Upload;


has dbi => ( is => 'rw', isa => 'Item', required => 1 );
has timezone => ( is => 'ro', isa => 'Item', 
				default => sub { DateTime::TimeZone->new( name => 'CET' ) } );
has queries => ( is => 'ro', isa => 'HashRef[Item]', default => sub{ {} } );

sub list_movies {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;
	
	my $where = $self->dbi->where();
	
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select( 
			column => $movie_model->columns_movies_title,
			where => $where,
			append => ' group by movie.id order by movie.title asc' );
			
	my $row;
	while ($row = $result->fetch_hash) {
		push @movieList, $row;
	}
	return @movieList;
}

sub list_movies_short {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;
	
	my $where = $self->dbi->where();
	
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select( 
			column => $movie_model->columns_show_list_short,
			where => $where,
			append => ' order by show.startTime asc' );
			
	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @movieList, $show;
	}
	return @movieList;
}

sub list_movies_long {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @showList;
	
	my $where = $self->dbi->where();
	# the // operator test if left-hand side is defined, otherwise returns right-hand side
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $movie_model = $self->dbi->model('movie');
	my $result = $show_model->select( 
			column => $show_model->detail_column,
			where => $where,
			append => ' order by show.startTime asc, auditorium.name desc' );
	
	# get result as an hash
	# save all movies in an local hash to not load them multiple times
	# (especially the images)
	my $row;
	my %movie_cache;
	while ( $row = $result->fetch_hash ) {
		
		my $movie = $movie_cache{$row->{'show.movie_id'}};
		if ( !defined $movie ) {
			$movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'},
			);
			$movie->set_database_hash( $row );
			$self->_load_images_for_movie($movie);			

			# and store in cache
			$movie_cache{$row->{'show.movie_id'}} = $movie;
		}
		
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @showList, $show;
	}
	return @showList;
}

sub list_distinct_movies_long {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;
	
	my $where = $self->dbi->where();
	# the // operator test if left-hand side is defined, otherwise returns right-hand side
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select( 
			column => $movie_model->columns_distinct_movie_list,
			where => $where,
			append => ' group by movie.id, show.version order by movie.title asc' );
	
	# get result as an hash
	# save all movies in an local hash to not load them multiple times
	# (especially the images)
	my $row;
	while ( $row = $result->fetch_hash ) {
			my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'},
				language => $row->{'show.version'}
			);
			$movie->set_database_hash( $row );
			$self->_load_images_for_movie($movie);			

			push @movieList, $movie;
	}
	return @movieList;
}

sub getMovieDetails {
	my $self = shift;
	my $id = shift;
	
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select( 
			column => $movie_model->columns_movie_list,
			where => {'movie.id' => $id});
			
	my $movie = $result->fetch_hash_one;
	$movie->{'images'} = [];
			
	my $images = $movie_model->select( 
			column => $movie_model->columns_image,
			where => {'movie.id' => $id, 'image.isDeleted' => 0});
	
	my $row;		
	while ( $row = $images->fetch_hash ) {
			push($movie->{'images'}, $row);
	}		
			
	return $movie;
}

sub updateMovieDetails {
	my $self = shift;
	my $id = shift;
	my $movie = shift;
	
	my $title = $movie->{'movie.title'};
	my $descriptionLong = $movie->{'movie.descriptionLong'};
	my $rating = $movie->{'movie.rating'};
	my $durationMinutes = $movie->{'movie.durationMinutes'};
	my $genre = $movie->{'movie.genre'};
	my $country = $movie->{'movie.country'};
	my $year = $movie->{'movie.year'};
	my $director = $movie->{'movie.director'};
	my $cast = $movie->{'movie.cast'};
	
	$self->dbi->update({title => $title, descriptionLong => $descriptionLong, rating => $rating, 
		genre => $genre, country => $country, year => $year,
		director => $director, cast => $cast, durationMinutes => $durationMinutes,
		updatable => 0},
	    table => 'movie',
	    where => {id => $id}
	);
	
	my $imageUrl = $movie->{'image.linkUrl'};
	$self->update_image($id, $imageUrl);
}

sub save_image_as_blob {
	my $self = shift;
	my $movie_id = shift;
	my $file = shift;
	my $name = shift;
	my $type = shift;
	my $base_url = shift;
	
	my $last_id;
	
	try {
		$self->dbi->insert({image => $file, movie_id => $movie_id, original_name => $name, mimetype => $type}, 
			table => 'image');
		$last_id = $self->dbi->select('last_insert_id()')->value;
		
		if ( $base_url =~ /.*\/$/ ) {
			$base_url .= $last_id;
		}
		else {
			$base_url .= '/' . $last_id;
		}
		$self->dbi->update({linkUrl => $base_url},
	    table => 'image',
	    where => {id => $last_id}
	);
	} 
	catch ($err) {
		warn "caught error: $err";
	}
	return $last_id;
}


sub update_image {
	my $self = shift;
	my $movie_id = shift;
	my $imageUrl = shift;
	
	$self->dbi->update({isLogo => 0},
	    table => 'image',
	    where => {movie_id => $movie_id, isLogo => 1}
	);
	
	$self->dbi->update({isLogo => 1, movie_id => $movie_id},
	    table => 'image',
	    where => {linkUrl => $imageUrl}
	);
}

sub save_image {
	my $self = shift;
	my $movie_id = shift;
	my $imageUrl = shift;
	my $last_id;
	
	try {
		$self->dbi->insert({linkUrl => $imageUrl, movie_id => $movie_id}, 
			table => 'image');
		$last_id = $self->dbi->select('last_insert_id()')->value;
	} 
	catch ($err) {
		warn "caught error: $err";
	}
	return $last_id;
}


sub delete_image {
	my $self = shift;
	my (%args) = @_;
	
	try {
		my $image_model = $self->dbi->model('movie_image');
		
		my $params = {};
		if ( $args{id} ) {
			$params->{id} = $args{id};
		}
		else {
			$params->{movie_id} = $args{movie_id};
			$params->{linkUrl} = $args{url};
		}
		my $result = $image_model->select(
				column => $image_model->columns_image_logo,
				where => $params );
		my $row = $result->fetch_hash_one;
		
		if ( defined $row ) {
			# delte does not work, will be reimported nex time from external server
			#$image_model->delete( where => \%args );
			# update instead (and delete blob data)
			$image_model->update({isDeleted => 1, isLogo => 0, isFeatured => 0, image => undef}, id => $row->{'image.id'} );
			
			# if no logo anymore, set first as logo
			if ( $row->{'image.isLogo'} == 1 ) {
				my $result =$image_model->select(
					column => ['min(id)'],
					where => { 'image.movie_id' => $row->{'image.movie_id'}, isDeleted => 0 } );
				my $row2 = $result->fetch_one;
				if ( defined $row2 ) {
					$image_model->update( {isLogo => 1}, id => $row2->[0] );
				}
			}
		}
	}
	catch ($err) {
		warn "caught error: $err";
	}
}


sub list {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @showList;
	
	my $where = $self->dbi->where();
	# the // operator test if left-hand side is defined, otherwise returns right-hand side
	my $param = { 
		startDate => $start_date // $self->dbi->not_exists,
    	endDate => $end_date // $self->dbi->not_exists
    };
	$where->clause( ['and', 'show.startTime >= :startDate', 'show.startTime <= :endDate', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->list_column,
			where => $where,
			append => ' order by show.startTime asc, auditorium.name desc' );
	
	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		$movie->set_database_hash( $row );
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @showList, $show;
	}
	return @showList;
} 


sub item_show {
	my $self = shift;
	my $sid = shift;
	return undef unless (defined $sid);
		
	my $where = $self->dbi->where();
	my $param = { 
		showid => $sid
    };
	$where->clause( ['and', 'show.id = :showid', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->detail_column,
			where => $where,
			reuse => $self->queries );
	
	# get result as a hash
	my $show;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		$movie->set_database_hash( $row );
		
		$show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				event_id => $row->{'show.event_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
	}
	return $show;
}


sub item_movie {
	my $self = shift;
	my $mid = shift;
	return undef unless (defined $mid);
		
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select(
			where => {'movie.id' => $mid },
			reuse => $self->queries );
	
	my $movie;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		$movie = Cinema::Domain::Movies::Movie->new($row);
	}
	
	$self->_load_images_for_movie( $movie ) if ( defined $movie );
	return $movie;
}

sub item_image {
	my $self = shift;
	my $mid = shift;
	return undef unless (defined $mid);
		
	my $movie_model = $self->dbi->model('movie');
	my $result = $movie_model->select(
			column => $movie_model->columns_image_binary,
			where => {'image.id' => $mid },
			reuse => $self->queries );
	
	my %image;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		if ( defined $row->{'image.image'} ) {
			$image{'data'} = $row->{'image.image'};
			$image{'mime'} = $row->{'image.mimetype'};
			return \%image;
		}
	}
	return undef;
}


sub shows_for_movie {
	my $self = shift;
	my $mid = shift;
	
	my $where = $self->dbi->where();
	my $param = { 
		movieId => $mid
    };
	$where->clause( ['and', 'show.movie_id = :movieId', 'show.cancelled is null',
			'show.startTime > current_timestamp'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->ticket_column,
			where => $where,
			append => ' order by show.startTime asc, show.auditorium_id asc' );
	
	# get result as an hash
	my @show_list;
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $show = Cinema::Domain::Movies::Show->new($row);
		$show->timezone( $self->timezone );
		push @show_list, $show;
	}
	return @show_list;
}

sub shows_for_event {
	my $self = shift;
	my $eid = shift;
	return undef unless (defined $eid);

	my @showList;
	my $where = $self->dbi->where();
	my $param = { 
		eventid => $eid
    };
	$where->clause( ['and', 'show.event_id = :eventid', 'show.cancelled is null'] );
	$where->param( $param );	
	
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select( 
			column => $show_model->detail_column,
			where => $where );
	
	# get result as a hash
	my $show;
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'show.movie_id'},
				title => $row->{'movie.title'}
		);
		$movie->set_database_hash( $row );
		
		$show = Cinema::Domain::Movies::Show->new(
				id => $row->{'show.id'},
				movie_id => $row->{'show.movie_id'}, 
				event_id => $row->{'show.event_id'}, 
				startTime => $row->{'show.starttime'},
				version => $row->{'show.version'},
				kino => $row->{'auditorium.name'},
				external_id => $row->{'show.external_id'},
				movie => $movie
		);
		$show->timezone( $self->timezone );
		push @showList, $show
	}
	return @showList;
}


sub movies_for_event {
	my $self = shift;
	my $eid = shift;
	return undef unless (defined $eid);
		
	my $movie_model = $self->dbi->model('movie');
	my $result = $self->dbi->select(
			column => $movie_model->columns_movie_list,
			table => 'movies_for_event',
			join => 'join movie on movie.id=movies_for_event.movie_id',
			where => {'movies_for_event.event_id' => $eid } );
	
	my @movieList;
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new($row);
		$self->_load_images_for_movie( $movie ) if ( defined $movie );
		push @movieList, $movie;
	}
	
	return @movieList;
}


sub shows_featured {
	my $self = shift;
	my $max = shift;
	$max = 6 unless defined $max;
	
	my $needed = $max;
	my %shows;

	# step 1: get all with flag "featured"
	
	# step 2: get random movie if to short
	# fetch shows here to have link to movie or event as needed
	if ( $needed > 0 ) {
		
		my $sql_min_max = 'SELECT MIN(s.id), MAX(s.id) FROM `show`s WHERE s.startTime>current_timestamp';
		my $sql_select = 'SELECT id, movie_id FROM `show` WHERE id >= :RND AND startTime>current_timestamp ORDER BY id ASC LIMIT 1';
		
		my $result = $self->dbi->execute($sql_min_max);
		my $min_max = $result->fetch_one;
	
		while ( $needed > 0 ) {
			my $random = (rand() * ($min_max->[1] - $min_max->[0])) + $min_max->[0];
			$result = $self->dbi->execute( $sql_select, {RND => $random, reuse => $self->queries} );
			
			if ( my $row = $result->fetch_one ) {
				# ok - get data, check movie_id, not id as many shows may have same movie!
				if ( ! defined $shows{$row->[1]} ) {
					my $show = $self->item_show( $row->[0] );
					$self->_load_images_for_movie($show->movie);
					$shows{$show->movie_id} = $show;
					$needed--;
				}
			}
		}
	}	
	
	return values %shows;	
}


sub get_versions_for_movie {
	my $self = shift;
	my $mid = shift;
	my $args = shift;
	
	my $sql;
	my @versions;
	if ( $args->{'distinct'} ) {
		$sql = 'select distinct(s.version) from `show` s where s.movie_id= :MOVIE and s.startTime>current_timestamp'; 
	}
	else {
		$sql = 'select s.version, s.startTime from `show` s where s.movie_id= :MOVIE and s.startTime>current_timestamp'; 
	}
	my $result = $self->dbi->execute($sql, {MOVIE => $mid, reuse => $self->queries});
	my $row = [];
	while ( $row = $result->fetch ) {
		if ( $args->{'distinct'} ) {
			push @versions, $row->[0];
		}
		else {
			push @versions, { version => $row->[0], datetime => $row->[1] };
		}
	}
	return @versions;
}


sub _load_images_for_movie {
	my $self = shift;
	my $movie = shift;

	my $rowImg;
	my $movie_model = $self->dbi->model('movie');
	my $resImg = $movie_model->select(
			column => $movie_model->columns_image,
			where => {'movie.id' => $movie->id, 'image.isDeleted' => 0},
			reuse => $self->queries );
	
	while ( $rowImg = $resImg->fetch_hash ) {
		my $url = $rowImg->{'image.linkUrl'};
		my $logo = $rowImg->{'image.isLogo'};
		my $feat = $rowImg->{'image.isFeatured'};
	
		if ( defined $url && length($url) > 0 ) {
			if ( $logo ) {
				$movie->logo_url( $url );
			}
			else {
				push $movie->image_url, $url;
			}
			# non-exclusive extra flag
			if ( $feat ) {
				$movie->featured_image_url( $url );
			}
		}
	}
}


__PACKAGE__->meta->make_immutable;
no Moose;
1;
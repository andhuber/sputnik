package Cinema::Service::ProgramService;

use Moose; #does use strict; use warnings; for you

use Cinema::Domain::Movies::Show;
use Cinema::Domain::Movies::Event;
use namespace::autoclean;
use TryCatch;
use Mojo::Upload;
extends 'Cinema::Service::BaseMovieService';

sub list_movies {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $movie_model->select(
			column => $movie_model->columns_movies_title,
			where => $where,
			append => ' group by view_movies.movie_versions__id order by view_movies.movie_versions__title asc' );

	my $row;
	while ($row = $result->fetch_hash) {
		push @movieList, Cinema::Domain::Movies::Movie->new(
				id => $row->{'view_movies.movie_versions__id'},
				title => $row->{'view_movies.movie_versions__title'},
				is_featured => $row->{'view_movies.movie_versions__is_featured'}
			);
	}
	return @movieList;
}

sub list_movies_short {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $movie_model->select(
			column => $movie_model->columns_show_list_short,
			where => $where,
			append => ' order by shows.start_time asc' );

	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $version;
		my $movie;
		if ( $row->{'shows.movie_id'} ) {
			$movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'shows.movie_id'},
				title => $row->{'view_movies.movie_versions__title'}
			);
			$movie->set_database_hash( $row );
			$version = $movie->version;
		}
		else {
			$version = $row->{'shows.movie_id'};
			$version = "" unless (defined $version);
		}
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				start_time => $row->{'shows.start_time'},
				version => $version,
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

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#   # the // operator test if left-hand side is defined, otherwise returns right-hand side
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $show_model->detail_column,
			where => $where,
			append => ' order by shows.start_time asc, auditorium.name desc' );

	# get result as an hash
	# save all movies in an local hash to not load them multiple times
	# (especially the images)
	my $row;
	my %movie_cache;
	while ( $row = $result->fetch_hash ) {
		my $version;
		my $movie = $movie_cache{$row->{'shows.movie_id'}};
		if ( !defined $movie ) {
			if ( $row->{'shows.movie_id'} ) {
				$movie = Cinema::Domain::Movies::Movie->new(
					id => $row->{'shows.movie_id'},
					title => $row->{'view_movies.movies__title'},
				);
				$movie->set_database_hash( $row );
				$self->_load_images_for_movie($movie);
				$version = $movie->version;

				# and store in cache
				$movie_cache{$row->{'shows.movie_id'}} = $movie;
			}
			else {
				# get first movie from the event associated and put it into the show to display
				$movie = $movie_cache{ 'e'.$row->{'shows.event_id'}};

				unless ( defined $movie ) {
					my @movies = $self->movies_for_event($row->{'shows.event_id'}, 1);

					# skip if no movie...
					if ( scalar(@movies) == 0) {
						next;
					}
					$movie = $movies[0];
				}
				# set version
				$version = $row->{'program_event.version'};
				$version = "" unless (defined $version);
			}
		}
		else {
			$version = $movie->version;
		}
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'shows.event_id'},
				start_time => $row->{'shows.start_time'},
				version => $version,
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

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $movie_model->select(
			column => $movie_model->columns_distinct_movie_list,
			where => $where,
			append => ' group by view_movies.movie_versions__id order by view_movies.movie_versions__title asc' );

	# get result as a hash
	# save all movies in a local hash to not load them multiple times
	# (especially the images)
	my $row;
	while ( $row = $result->fetch_hash ) {
			my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'shows.movie_id'},
				title => $row->{'view_movies.movies__title'}
			);

			$movie->set_database_hash( $row );
			$self->_load_images_for_movie($movie);

			push @movieList, $movie;
	}
	return @movieList;
}

sub list_filtered_movies_long {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );
	my $result = $self->dbi->select(
			column => 'distinct(movie_id)',
			table => 'shows',
			where => $where);
	my $movie_ids = $result->fetch_all;
	my @movieList;

	foreach(@$movie_ids) {
		push (@movieList, $_->[0]);
	}
	return @movieList;
}

sub list_movies_for_all_events {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @movieList;

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );
	my $movie_model = $self->dbi->model('view_movies');
	my $result = $self->dbi->select(
			column => $movie_model->columns_movies_title,
			table => 'view_movies',
			join => ['JOIN movies_for_event ON view_movies.movie_versions__id=movies_for_event.movie_id',
					'JOIN shows ON movies_for_event.event_id=shows.event_id'],
			where => $where,
			append => ' group by view_movies.movie_versions__id order by view_movies.movie_versions__title asc' );

	my $row;
	while ($row = $result->fetch_hash) {
		push @movieList, new Cinema::Domain::Movies::Movie(
				id => $row->{'view_movies.movie_versions__id'},
				title => $row->{'view_movies.movie_versions__title'},
				is_featured => $row->{'view_movies.movie_versions__is_featured'}
			);
	}
	return @movieList;
}

sub list_shows_medium {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my $show_model = $self->dbi->model('show');
	return $self->_list_shows($start_date, $end_date, $show_model->columns_show_list);
}

sub list_shows_short {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my $show_model = $self->dbi->model('show');
	return $self->_list_shows($start_date, $end_date, $show_model->columns_show_list_short);
}

sub _list_shows {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my $columns = shift;
	my @movieList;

	my $where = $self->dbi->where();

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
# needs fixed DBIx-Custom 0.42 for mariadb
#	my $param = {
#		startDate => $start_date // $self->dbi->not_exists,
#		endDate => $end_date // $self->dbi->not_exists
#	};

	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $columns,
			where => $where,
			append => ' order by shows.start_time asc' );

	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		my ($version, $movie, $event);

		if ( $row->{'shows.movie_id'} ) {
			$movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'shows.movie_id'},
				title => $row->{'view_movies.movie_versions__title'}
			);
			$movie->set_database_hash( $row );
			$version = $movie->version;
		}
		else {
			$event = new Cinema::Domain::Movies::Event(
				id => $row->{'shows.event_id'},
				title => $row->{'program_events.title'}
			);
			$version = $row->{'program_events.version'};
			$version = "" unless (defined $version);
		}
		my $show = Cinema::Domain::Movies::Show->new(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'shows.event_id'},
				start_time => $row->{'shows.start_time'},
				version => $version,
				event => $event,
				movie => $movie
		);
		$show->kino( $row->{'auditorium.name'} ) if ( defined $row->{'auditorium.name'} );
		$show->timezone( $self->timezone );
		push @movieList, $show;
	}
	return @movieList;
}


sub get_movie_details {
	my $self = shift;
	my $id = shift;

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $movie_model->select(
			column => $movie_model->columns_movie_list,
			where => {'view_movies.movie_versions__id' => $id});

	my $row = $result->fetch_hash_one;
	return undef unless (defined $row);

	my $movie = new Cinema::Domain::Movies::Movie(
			id => $row->{'view_movies.movie_versions__id'},
			title => $row->{'view_movies.movies__title'}
		);
	$movie->set_database_hash($row);
	# cannot use _load_images_for_movie here as it returns the url only!
	# we need everything
	#$self->_load_images_for_movie($movie);

	my $resImg = $movie_model->select(
			column => $movie_model->columns_image,
			where => {'view_movies.movie_versions__id' => $movie->id, 'movie_images.is_deleted' => 0},
			reuse => $self->queries );

	my $rowImg;
	while ( $rowImg = $resImg->fetch_hash ) {
		foreach (keys %{$rowImg}) {
			my $val = delete $rowImg->{$_};
			$_ =~ s/^movie_images\.//;
			$rowImg->{$_} = $val;
		}
		# add flag if this one is the version_image
		if ($row->{'view_movies.movie_versions__version_image_id'} == $rowImg->{'id'}) {
			$movie->image_version_url($rowImg->{'link_url'});
			$rowImg->{'is_version_image'} = 1;
		}
		else {
			$rowImg->{'is_version_image'} = 0;
		}
		delete $rowImg->{'movie_id'};
		delete $rowImg->{'id'};
		push @{$movie->images}, $rowImg;
	}

	return $movie;
}

sub get_image_id {
	my $self = shift;
	my $movie = shift;
	return 0 unless defined $movie->{url} && length($movie->{url}) > 0;

	my $movie_model = $self->dbi->model('movie_image');
	my $resImg = $movie_model->select(
		column => ['id'],
		where => {'link_url' => $movie->{url}},
		reuse => $self->queries );

	my $row;
	if ($row = $resImg->fetch_one) {
		return $row->[0];
	}
	return 0;
}

sub get_movie_images {
	my $self = shift;
	my $id = shift;

	my $movie_model = $self->dbi->model('view_movies');
	my $resImg = $movie_model->select(
			column => $movie_model->columns_image,
			where => {'view_movies.movie_versions__id' => $id, 'movie_images.is_deleted' => 0},
			reuse => $self->queries );

	my $ret = {
		images => []
	};

	my $rowImg;
	while ( $rowImg = $resImg->fetch_hash ) {
		foreach (keys %{$rowImg}) {
			my $val = delete $rowImg->{$_};
			$_ =~ s/^movie_images\.//;
			$rowImg->{$_} = $val;
		}
		delete $rowImg->{'movie_id'};
		push @{$ret->{images}}, $rowImg;
	}

	return $ret;
}

# this method fetches the base movie only, no special version
sub get_base_movie_details {
	my $self = shift;
	my $id = shift;

	my $movie_model = $self->dbi->model('movies');
	my $result = $movie_model->select(
			column => $movie_model->columns_movie_list,
			where => {'id' => $id});

	my $movie = $result->fetch_hash_one;
	$movie->{'images'} = [];

	my $images = $movie_model->select(
			column => $movie_model->columns_image,
			where => {'movies.id' => $id, 'movie_images.is_deleted' => 0});

	my $row;
	while ( $row = $images->fetch_hash ) {
			push @{$movie->{'images'}}, $row;
	}

	return $movie;
}

# this method fetches the base movie only, no special version
sub get_movie_id_for_movie_version {
	my $self = shift;
	my $id = shift;

	my $movie_model = $self->dbi->model('movie_versions');
	my $result = $movie_model->select(
			column => ['movie_versions.movie_id'],
			where => {'movie_versions.id' => $id});

	my $movie_id = $result->fetch_one;
	return $movie_id->[0] if ( $movie_id );
	return undef;
}

sub updateMovieDetails {
	my $self = shift;
	my $id = shift;
	my $movie = shift;

	# refactor if validated to Movie object
	my $title = $movie->{'movie.title'};
	my $desc_long = $movie->{'movie.desc'};
	my $title_version = $movie->{'movie.title_version'};
	my $desc_version_long = $movie->{'movie.desc_version'};
	my $rating = $movie->{'movie.rating'};
	my $duration = $movie->{'movie.duration'};
	my $genre = $movie->{'movie.genre'};
	my $country = $movie->{'movie.country'};
	my $year = $movie->{'movie.year'};
	my $director = $movie->{'movie.director'};
	my $cast = $movie->{'movie.cast'};
	my $is_featured = $movie->{'movie.featured'} // 0;
	my $version = $movie->{'movie.version'};
	my $language = $movie->{'movie.language'};
	my $website = $movie->{'movie.website'};
	my $trailer = $movie->{'movie.trailer'};
	my $artwork_url = $movie->{'image.artwork'};
	my $featured_url = $movie->{'image.featured'};
	my $version_img_url = $movie->{'image.version'};

	# convert given url to the id of this image...
	$movie->{'movie.version_image_id'} = $self->get_image_id({url => $version_img_url});

	# now get old values and check if anything changed.
	my $movie_old = $self->get_movie_details($id);

	# only save if there are changes
	my $is_different = $self->is_different($movie, $movie_old);
	if ($is_different) {
		# version table first
		my $params = {
			duration_minutes => $duration,
			updatable => 0,
			is_featured => $is_featured,
			version_image_id => $movie->{'movie.version_image_id'}
		};
		# todo - fix title handling
		if (defined $title_version) {
			$params->{title} = $title_version;
		}
		else {
			$params->{title} = $title;
		}
		$params->{description} = $desc_long; # later: $desc_version_long;
		$params->{language} = $language if ($language);
		$params->{version} = $version if ($version);

		$self->dbi->update( $params, table => 'movie_versions', where => {id => $id} );

		# get movie id for base table and images
		my $mid = $self->get_movie_id_for_movie_version($id);

		# movie base table afterwards
		# not updated by now: title => $title, description => $desc_long
		$self->dbi->update( { rating => $rating, genre => $genre, country => $country, year => $year,
					director => $director, trailer_link => $trailer, website => $website,
					cast => $cast, duration_minutes => $duration, updatable => 0},
		    table => 'movies',
		    where => {'id' => $mid}
		);

		# set new artwork/logo
		# check for (unlikely case if both are the same too
		if ($artwork_url && $featured_url && $artwork_url eq $featured_url) {
			$self->update_image(movie_id => $mid, url => $artwork_url, artwork => 1, featured => 1);
		}
		else {
			$self->update_image(movie_id => $mid, url => $artwork_url, artwork => 1);
			$self->update_image(movie_id => $mid, url => $featured_url, featured => 1);
		}
	}
}

sub is_different {
	my $self = shift;
	my $new_movie = shift;
	my $old_movie = shift;

	my $different = 0;

	my $newtitle = $new_movie->{'movie.title'};
	my $oldtitle = $old_movie->{'title_version'};
	my $newdesc = $new_movie->{'movie.desc'};
	my $olddesc = $old_movie->{'desc_version_long'};

	if ($newtitle ne $oldtitle) {
		$different = 1;
	}
	elsif ($newdesc ne $olddesc) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.rating'} ne $old_movie->{'rating'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.duration'} ne $old_movie->{'duration'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.genre'} ne $old_movie->{'genre'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.country'} ne $old_movie->{'country'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.year'} ne $old_movie->{'year'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.director'} ne $old_movie->{'director'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.cast'} ne $old_movie->{'cast'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.featured'} ne $old_movie->{'is_featured'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.version'} ne $old_movie->{'version'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.version_image_id'} ne $old_movie->{'version_image_id'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.language'} ne $old_movie->{'language'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.website'} ne $old_movie->{'website'}) {
		$different = 1;
	}
	elsif ($new_movie->{'movie.trailer'} ne $old_movie->{'trailer'}) {
		$different = 1;
	}
	return $different;
}

sub save_image_as_blob {
	my $self = shift;
	my (%args) = @_;

	my $last_id;
	my $params = {
		image => $args{file},
		original_name => $args{name},
		mimetype => $args{type}
		#link_url => $args{url}
	};
	if (defined $args{movie_id} ) {
		$params->{movie_id} = $args{movie_id};
	}
	elsif( defined $args{movie_version_id} && !$args{event_id} ) {
		my $mid = $self->get_movie_id_for_movie_version($args{movie_version_id});
		return undef unless (defined $mid);
		$params->{movie_id} = $mid;
	}
	# either movie_version_id or event_id is set in Program controller, the other is undef
	elsif( defined $args{event_id} && !$args{movie_version_id} && !$args{movie_id} ) {
		$params->{event_id} = $args{event_id};
	}

	try {
		my $image_model = $self->dbi->model('movie_image');
		$image_model->insert($params);
		$last_id = $self->dbi->select('last_insert_id()')->value;

		if ( $args{url} =~ /.*\/$/ ) {
			$args{url} .= $last_id;
		}
		else {
			$args{url} .= '/' . $last_id;
		}
		$image_model->update({link_url => $args{url}}, where => {id => $last_id});
	}
	catch {
		warn "caught error: $@";
	}
	return $last_id;
}


sub update_image {
	my $self = shift;
	my (%args) = @_;
	return -1 unless (defined $args{movie_id});
	# empty url removes this flag from all images of this movie (=delete)
	my $set_param = {};
	if ($args{artwork}) {
		$set_param->{is_artwork} = 0;
	}
	if ($args{featured}) {
		$set_param->{is_featured} = 0;
	}

	# reset this params first
	my $image_model = $self->dbi->model('movie_image');
	$image_model->update( $set_param, where => {movie_id => $args{movie_id}} );

	# now set new ones
	foreach (keys %{$set_param}) {
		$set_param->{$_} = 1;
	}
	# first check if this url exists or if given url is an absolute one while locally uploaded images
	# have relative one saved only:
	# a) http://webservice.cinetixx.de/image/blah.blub.jpg
	# b) /m-image/1234
	my $res = $image_model->select( where => {movie_id => $args{movie_id}, link_url => $args{url}} );
	if ( $res->fetch_one || !defined $args{url} ) {
		$image_model->update( $set_param, where => {movie_id => $args{movie_id}, link_url => $args{url}} );
	}
	else {
		# try version without scheme/protocol etc. - use $u->path or $u->path_query?
		my $url = Mojo::URL->new($args{url});
		$image_model->update( $set_param, where => {movie_id => $args{movie_id}, link_url => $url->path} );
	}
}

sub save_image {
	my $self = shift;
	my (%args) = @_;

	return undef unless (defined $args{url} &&
		(defined $args{movie_id} || defined $args{movie_version_id} || defined $args{event_id}));

	my $last_id;
	my $params = { link_url => $args{url} };
	if (defined $args{movie_id} ) {
		$params->{movie_id} = $args{movie_id};
	}
	elsif (defined $args{movie_version_id}) {
		my $mid = $self->get_movie_id_for_movie_version($args{movie_version_id});
		return undef unless (defined $mid);
		$params->{movie_id} = $mid;
	} elsif (defined $args{event_id}) {
		$params->{event_id} = $args{event_id};
	}
	try {
		my $image_model = $self->dbi->model('movie_image');
		$image_model->insert($params);
		$last_id = $self->dbi->select('last_insert_id()')->value;
	}
	catch {
		warn "caught error: $@";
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
			if( $args{movie_id} && !$args{event_id} ) {
				$params->{movie_id} = $args{movie_id};
			}
			elsif ( $args{movie_version_id} && !$args{event_id} ) {
				my $mid = $self->get_movie_id_for_movie_version($args{movie_version_id});
				return undef unless (defined $mid);
				$params->{movie_id} = $mid;
			}
			elsif( $args{event_id} && !($args{movie_version_id} || $args{movie_id}) ) {
				$params->{event_id} = $args{event_id};
			}
			$params->{link_url} = $args{url};
		}
		my $result = $image_model->select(
				column => $image_model->columns_image_logo,
				where => $params );
		my $row = $result->fetch_hash_one;

		if ( defined $row ) {
			# delete does not work, will be reimported next time from external server
			# check with and without table name - differs how it was called (where clause)
			if ( $row->{'movie_images.is_imported'} || $row->{'is_imported'} ) {
				# update instead (and delete blob data)
				$image_model->update(
					{is_deleted => 1, is_artwork => 0, is_featured => 0, image => undef},
					where => {id => $row->{'movie_images.id'}} );
			}
			else {
				$image_model->delete( where => $params );
			}

			# if no logo anymore, set first as logo
			if ( $row->{'movie_images.is_artwork'} == 1 ) {
				my $result =$image_model->select(
					column => ['min(id)'],
					where => { 'movie_images.movie_id' => $row->{'movie_images.movie_id'}, is_deleted => 0 } );
				my $row2 = $result->fetch_one;
				if ( defined $row2 ) {
					$image_model->update( {is_artwork => 1}, id => $row2->[0] );
				}
			}
		}
	}
	catch {
		warn "caught error: $@";
	}
}


sub list {
	my $self = shift;
	my $start_date = shift;
	my $end_date = shift;
	my @showList;

	my $param = {};
	$param->{startDate} = $start_date if defined $start_date;
	$param->{endDate} = $end_date if defined $end_date;
	# needs fixed DBIx-Custom 0.42 for mariadb
	#	my $param = {
	#		startDate => $start_date // $self->dbi->not_exists,
	#		endDate => $end_date // $self->dbi->not_exists
	#	};

	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time >= :startDate', 'shows.start_time <= :endDate', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $show_model->list_column,
			where => $where,
			append => ' order by shows.start_time asc, auditorium.name desc' );

	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		if ( $row->{'shows.movie_id'} ) {
			my $movie = Cinema::Domain::Movies::Movie->new(
					id => $row->{'shows.movie_id'},
					title => $row->{'view_movies.movies__title'}
			);
			$movie->set_database_hash( $row );
			my $show = Cinema::Domain::Movies::Show->new(
					id => $row->{'shows.id'},
					movie_id => $row->{'shows.movie_id'},
					start_time => $row->{'shows.start_time'},
					version => $row->{'view_movies.movie_versions__version'},
					kino => $row->{'auditorium.name'},
					movie => $movie,
					timezone => $self->timezone
			);
			push @showList, $show;
		}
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
	$where->clause( ['and', 'shows.id = :showid', 'shows.cancelled = 0'] );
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
		my ($movie, $version);
		if ( $row->{'shows.movie_id'} ) {
			$movie = Cinema::Domain::Movies::Movie->new(
					id => $row->{'shows.movie_id'},
					title => $row->{'view_movies.movies__title'}
			);
			$movie->set_database_hash( $row );
			$version = $movie->version;
		}
		else {
			# event version shall be set
			$version = $row->{'program_events.version'};
			$version = "" unless defined ($version);
		}
		$show = Cinema::Domain::Movies::Show->new(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'shows.event_id'},
				start_time => $row->{'shows.start_time'},
				bookable => $row->{'shows.bookable'},
				version => $version,
				kino => $row->{'auditorium.name'},
				movie => $movie,
				timezone => $self->timezone
		);
	}
	return $show;
}


sub item_movie {
	my $self = shift;
	my $mid = shift;
	return undef unless (defined $mid);

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $movie_model->select(
			where => {'movie_versions__id' => $mid },
			reuse => $self->queries );

	my $movie;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		$movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'movie_versions__id'},
				title => $row->{'movies__title'},
		);
		$movie->set_database_hash( $row );
	}

	$self->_load_images_for_movie( $movie ) if ( defined $movie );
	return $movie;
}

sub item_image {
	my $self = shift;
	my $iid = shift;
	return undef unless (defined $iid);

	my $image_model = $self->dbi->model('movie_image');
	my $result = $image_model->select(
			column => $image_model->columns_image_binary,
			where => { $image_model->primary_key => $iid},
			reuse => $self->queries );

	my %image;
	my $row;
	if ( $row = $result->fetch_hash_one ) {
		if ( defined $row->{'movie_images.image'} ) {
			$image{'data'} = $row->{'movie_images.image'};
			$image{'mime'} = $row->{'movie_images.mimetype'};
			return \%image;
		}
	}
	return undef;
}


sub shows_for_movie {
	my $self = shift;
	my %args = @_;
	my $mid = $args{'movie_id'} || die 'movie_id parameter missing';
	my $versions = $args{'all_versions'} || 0;
	my $seconds_in_past = $args{'seconds_in_past'} || 0;  # value in seconds

	my $where = $self->dbi->where();
	my $param = {
		movieId => $mid,
		secPast => $seconds_in_past
    };
	$where->param( $param );

	# easier select, only movies for this language version
	if ( ! $versions ) {
		$where->clause( ['and', 'shows.cancelled = 0', 'shows.start_time > DATE_SUB(current_timestamp, interval :secPast second)',
				'shows.movie_id = :movieId'] );
	}
	else  {
		# bit mor complex - need all movie_version ids from the corresponding base movie for
		# all language, not only the one given as parameter
		$where->clause( ['and', 'shows.cancelled = 0', 'shows.start_time > DATE_SUB(current_timestamp, interval :secPast second)',
				'movie_versions.movie_id  in (select m.id from movies m inner join movie_versions mv2
					on m.id=mv2.movie_id where mv2.id = :movieId)', ] );
	}
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $show_model->ticket_column,
			where => $where,
			append => ' order by shows.start_time asc, shows.auditorium_id asc' );

	# get result as an hash
	my @show_list;
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $show = Cinema::Domain::Movies::Show->new(
			id => $row->{'shows.id'},
			movie_id => $row->{'shows.movie_id'},
			event_id => $row->{'shows.event_id'},
			start_time => $row->{'shows.start_time'},
			version => $row->{'movie_versions.version'},
			bookable => $row->{'shows.bookable'},
			external_id => $row->{'shows.external_id'},
			timezone => $self->timezone
		);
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
	$where->clause( ['and', 'shows.event_id = :eventid', 'shows.cancelled = 0'] );
	$where->param( $param );

	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $show_model->detail_column,
			where => $where );

	# get result as a hash
	my $show;
	my $row;
	while ( $row = $result->fetch_hash ) {
		# should not be true as it is "shows for event" but test nonetheless
		my $version;
		my $movie;
		if ( $row->{'shows.movie_id'} ) {
			$movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'shows.movie_id'},
				title => $row->{'view_movies.movies__title'}
			);
			$movie->set_database_hash( $row );
			$version = $movie->version;
		}
		else {
			# this should happen...
			$version = $row->{'program_events.version'};
			$version = "" unless (defined $version);
		}
		$show = Cinema::Domain::Movies::Show->new(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'shows.event_id'},
				start_time => $row->{'shows.start_time'},
				bookable => $row->{'shows.bookable'},
				version => $version,
				kino => $row->{'auditorium.name'},
				external_id => $row->{'shows.external_id'},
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
	my $max_count = shift;
	return undef unless (defined $eid);

	my $movie_model = $self->dbi->model('view_movies');
	my $result = $self->dbi->select(
			column => $movie_model->columns_movie_list,
			table => 'movies_for_event',
			join => 'join view_movies on view_movies.movie_versions__id=movies_for_event.movie_id',
			where => {'movies_for_event.event_id' => $eid } );

	my @movie_list;
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'view_movies.movie_versions__id'},
				title => $row->{'view_movies.movies__title'}
		);
		$movie->set_database_hash( $row );

		$self->_load_images_for_movie( $movie ) if ( defined $movie );
		push @movie_list, $movie;

		last if (defined $max_count && $max_count == scalar(@movie_list));
	}

	return @movie_list;
}


sub shows_featured {
	my $self = shift;
	my $max = shift;
	$max = 6 unless defined $max;
	my $cancelled = shift // 0;

	my $needed = $max;
	my %shows;
	my $row;

	# step 1: get all with flag "featured"
	my $where = $self->dbi->where();
	$where->clause( ['and', 'shows.start_time > current_timestamp', 'shows.cancelled <= :cancelled',
		'view_movies.movie_versions__is_featured > 0'] );
	$where->param({ cancelled => $cancelled });
	my $show_model = $self->dbi->model('show');
	my $result = $show_model->select(
			column => $show_model->column_featured_page,
			where => $where,
			append => 'GROUP BY view_movies.movie_versions__id' );
	while ( $row = $result->fetch_hash ) {
		my $movie = new Cinema::Domain::Movies::Movie(
				id => $row->{'view_movies.movie_versions__id'},
				title => $row->{'view_movies.movies__title'} );
		$movie->set_database_hash($row);
		$self->_load_images_for_movie($movie);
		my $show = new Cinema::Domain::Movies::Show(
				id => $row->{'shows.id'},
				movie_id => $row->{'shows.movie_id'},
				event_id => $row->{'shows.event_id'},
				external_id => $row->{'shows.external_id'},
				start_time => $row->{'shows.start_time'},
				version => $movie->version,
				movie => $movie,
				timezone => $self->timezone );

		$shows{$show->movie_id} = $show;
		$needed--;
		last if ($needed == 0);
	}

	# step 2: get random movie if to short
	# fetch shows here to have link to movie or event as needed
	RND_FETCH: {
		if ( $needed > 0 ) {

			my $sql_min_max = 'SELECT MIN(s.id), MAX(s.id), COUNT(DISTINCT(s.movie_id)) FROM `shows` s WHERE s.start_time>current_timestamp';
			my $sql_select = 'SELECT id, movie_id FROM `shows` WHERE id >= :RND AND start_time>current_timestamp AND movie_id>0 AND cancelled = 0 ORDER BY id ASC';

			$result = $self->dbi->execute($sql_min_max);
			my $min_max = $result->fetch_one;

			# be shure to exit (e.g. no more than 3 movies avail...)
			while ( defined $min_max->[0] && $needed > 0 ) {

				if ( $min_max->[2] < $needed + 4 ) {

					# do not try to find different, just use all avail up-to needed
					$result = $self->dbi->execute( $sql_select, {RND => 0, reuse => $self->queries} );

					while ( $row = $result->fetch ) {
						if ( ! defined $shows{$row->[1]} ) {
							my $show = $self->item_show( $row->[0] );
							# ignore movies with featured=-1 - these are hidden ones
							if ( $show->movie->is_featured >= 0) {
								$self->_load_images_for_movie($show->movie);
								$shows{$show->movie_id} = $show;
								$needed--;
								last RND_FETCH if ($needed == 0);
							}
						}
					}
					# nothing more to fetch - leave outer while!
					last RND_FETCH;
				}
				else {
					my $random = (rand() * ($min_max->[1] - $min_max->[0])) + $min_max->[0];
					$result = $self->dbi->execute( $sql_select, {RND => $random, reuse => $self->queries, append => 'LIMIT 1' } );

					if ( $row = $result->fetch_one ) {
						# ok - get data, check movie_id, not id as many shows may have same movie!
						if ( ! defined $shows{$row->[1]} ) {
							my $show = $self->item_show( $row->[0] );
							if ( $show->movie->is_featured >= 0 ) {
								$self->_load_images_for_movie($show->movie);
								$shows{$show->movie_id} = $show;
								$needed--;
							}
						}
					}
				}
			}
		}
	}
	return values %shows;
}


sub set_movie_field {
	my $self = shift;
	my (%args) = @_;
	return -1 unless (defined $args{movie_id});
	my $set_param = {};
	if ( exists $args{featured} ) {
		if ( $args{featured} ) {
			$set_param->{is_featured} = 1;
		}
		else {
			$set_param->{is_featured} = 0
		}
	}

	my $movie_model = $self->dbi->model('movie_versions');
	# attention  this is the real movie version id
	$movie_model->update( $set_param, where => {id => $args{movie_id}} );
}



sub get_versions_for_movie {
	my $self = shift;
	my $mid = shift;
	my $args = shift;

	# TODO - stimmt nicht mehr nach db umbau
	my $sql;
	my @versions;
	if ( $args->{'distinct'} ) {
		$sql = 'SELECT distinct(mv.version) FROM movie_versions mv JOIN shows s ON mv.id=s.movie_id '
			.' WHERE s.movie_id= :MOVIE and s.start_time>current_timestamp';
	}
	else {
		$sql = 'SELECT mv.version, s.start_time FROM movie_versions mv JOIN shows s ON mv.id=s.movie_id '
			.' WHERE s.movie_id= :MOVIE and s.start_time>current_timestamp';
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

__PACKAGE__->meta->make_immutable;
no Moose;
1;

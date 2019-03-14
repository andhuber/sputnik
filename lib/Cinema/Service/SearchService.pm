package Cinema::Service::SearchService;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;

use Cinema::Domain::Movies::Show;
use Cinema::Service::ProgramEventService;

extends 'Cinema::Service::BaseMovieService';

has eventService => (
		is => 'ro',
		isa => 'Item',
		lazy => 1,
		default => sub {
			my $self = shift;
			Cinema::Service::ProgramEventService->new( dbi => $self->dbi )
		}
	);


sub list_movies {
	my $self = shift;
	my $keyword = shift;
	my $search_string = '%'  . $keyword . '%';
	my @movieList;
	
	# movies
	my $where = $self->dbi->where(
		clause => ['and', 'shows.start_time > current_timestamp',
			['or', ':movies__title{like}', ':movies__director{like}', ':movies__cast{like}', 
	    	':movies__original_title{like}', ':movie_versions__title{like}']],
    	param => {movies__title => $search_string, movies__director => $search_string, movies__cast => $search_string,
	    	movies__original_title => $search_string, movie_versions__title => $search_string
	    }
	);
	
	my $movie_model = $self->dbi->model('view_movies');
	
	my $result = $movie_model->select( 
			column => $movie_model->columns_distinct_movie_list,
			where => $where,
			append => 'group by view_movies.movie_versions__id'
	);
			
	my $row;
	while ($row = $result->fetch_hash) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'view_movies.movie_versions__id'},
				title => $row->{'view_movies.movie_versions__title'}
		);
		$movie->set_database_hash( $row );
		$self->_load_images_for_movie($movie);
		push @movieList, $movie;
	}
	
	# movie_previews
	$where = $self->dbi->where(
		clause => ['and', ':title{like}', 'published = 1'],
		param => {title => $search_string}
		);
	$result = $self->dbi->select( 
			table => 'movie_previews',
			where => $where
			);
	while ($row = $result->fetch_hash) {
		my $movie = Cinema::Domain::Movies::Movie->new(
				id => $row->{'id'},
				title => $row->{'title'},
				desc_version => $row->{'description'},
				image_url => [ $row->{'image_url'} ],
				country => $row->{'date_from'},
				version => $row->{'lang'},
				is_linkable => 0
		);
		if (!$row->{'image_url'}) {
			$movie->image_url(['/image/' . $row->{'image_id'}]);
		}
		push @movieList, $movie;
	}
	# events
	$where = $self->dbi->where(
		clause => ['and', 'end_time > current_timestamp', ['or', ':title{like}', ':description{like}']],
		param => {title => $search_string, description => $search_string}
		);
	$result = $self->dbi->select( 
			table => 'program_events',
			where => $where
			);
	while ($row = $result->fetch_hash) {
		my $event = Cinema::Domain::Movies::Event->new(
				id => $row->{'id'},
				title => $row->{'title'},
				desc_version => $row->{'description'}
		);
		if (!$row->{'image_url'}) {
			$self->eventService->_get_images_for_event( $event );
		}
		push @movieList, $event;
	}
	# movies for event
	my $model = $self->dbi->model('events');
	$where = $self->dbi->where(
		clause => ['or', 'view_movies.movies__title like :title', 
						'view_movies.movies__original_title like :title', 
						'view_movies.movie_versions__title like :title',
						'view_movies.movies__director like :director', 
						'view_movies.movies__cast like :cast'],
		param => {'title' => $search_string, 
			'director' => $search_string,
			'cast' => $search_string}
		);
	$result = $model->select( 
			column => $model->columns_event_list,
			where => $where,
			append => 'group by program_events.id'
			);
	while ($row = $result->fetch_hash) {
		my $event = Cinema::Domain::Movies::Event->new(
				id => $row->{'program_events.id'},
				title => $row->{'program_events.title'},
				desc_version => $row->{'program_events.description'}
		);
		if (!$row->{'image_url'}) {
			$self->eventService->_get_images_for_event( $event );
		}
		push @movieList, $event;
	}
	
	@movieList = $self->sort_movies($keyword, \@movieList);
	
	return \@movieList;
}

sub sort_movies {
	my $self = shift;
	my $keyword = shift;
	my $movies = shift;
	
	# 'rate' movies and put in hash
	my %movies_hash;
	my $counter = 0;
	foreach (@$movies) {
		# 1. whole keyword in title
		if ($_->{'title'} =~ /\b($keyword)\b/i) {
			$movies_hash{'A' . $counter} = $_;
		}
		# 2. whole keyword in director
		elsif ($_->{'director'} =~ /\b($keyword)\b/i) {
			$movies_hash{'B' . $counter} = $_;
		}
		# 3. title contains keyword
		elsif ($_->{'title'} =~ /$keyword/i) {
			$movies_hash{'C' . $counter} = $_;
		}
		# 4. director contains keyword
		elsif ($_->{'director'} =~ /$keyword/i) {
			$movies_hash{'D' . $counter} = $_;
		}
		# 5. cast contains keyword - column is not part of movie object so it cannot be checked
		else {
			$movies_hash{'E' . $counter} = $_;
		}
		$counter++;
	}
	
	# sort movies alphabetically
	my @keys = sort keys %movies_hash;
	
	# write back to array
	my @sorted_movies = ();
	foreach (@keys) {
		push @sorted_movies, $movies_hash{$_};
	}
	
	return @sorted_movies;
}

__PACKAGE__->meta->make_immutable;
no Moose;
1;
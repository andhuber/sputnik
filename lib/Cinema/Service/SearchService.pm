package Cinema::Service::SearchService;

use Moose; #does use strict; use warnings; for you
use namespace::autoclean;

use Cinema::Domain::Movies::Show;

extends 'Cinema::Service::BaseMovieService';

sub list_movies {
	my $self = shift;
	my $search_string = shift;
	$search_string = '%'  . $search_string . '%';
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
		my $movie = new Cinema::Domain::Movies::Movie(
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
		my $movie = new Cinema::Domain::Movies::Movie(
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
	
	return \@movieList;
}

__PACKAGE__->meta->make_immutable;
no Moose;
1;
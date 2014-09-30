package Cinema::Site::Program;
use Mojo::Base 'Mojolicious::Controller';
use DateTime;
use Cinema::Service::ProgramService;
use utf8;
use Image::Info qw(image_type);

has programService => sub {
	new Cinema::Service::ProgramService( dbi => shift->app->dbi );
};


sub viewCurrentWeek {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_current_week();
	$self->app->log->debug(
		'show program from ' . $date_now . ' to ' . $date_end );
	my @showlist = $self->programService->list( $date_now, $date_end );
	my @reslist = $self->_reformat_week_list(@showlist);
	
	# Render template "program/viewCurrentWeek.html.ep" with message
	# program/viewCurrentWeek.rss.ep
	# using program/viewCurrentWeek.json.ep does not work - encoding to utf-8 gets
	# screwed up - must use render(json=>..)
	if ( $self->stash->{'format'} eq 'json' ) {
		$self->render( json => {title => "program of week - sputnik",
  								list => \@reslist} );
	}
	else {
		$self->stash( list => \@reslist );
		$self->stash( current_date => $date_now );
		$self->render()
  	}
}

sub showMovies {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_current_week();
	$self->app->log->debug(
		'show movies from ' . $date_now );

	my @movieList =
	  $self->programService->listMovies( $date_now );

	$self->stash( movies => \@movieList );
	$self->render();
}


sub program_of_week_long {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_current_week();
	$self->app->log->debug(
		'show long movie list from ' . $date_now . ' to ' . $date_end );

	my @movieList =
	  $self->programService->list_movies_long( $date_now, $date_end );

	# create list manually - otherwise default TO_JSON on show is called
	my $json_data = {start_date => $date_now, end_date => $date_end,
		movies => []};
	foreach my $show (@movieList) {
		push $json_data->{'movies'}, $show->TO_JSON_LONG;
	}
	$self->render(json => $json_data ); 
}


sub edit_movie {
	my $self = shift;
	my $id   = $self->param('id');

	my @res   = $self->programService->getMovieDetails($id);
	my $movie = $res[0];

	$self->render( json => $movie );
}

sub save_movie {
	my $self = shift;
	my $id   = $self->param('id');

	my $jsondata = $self->req->json;
	$self->programService->updateMovieDetails( $id, $jsondata );
	$self->render( json => 'ok' );
}

sub save_image {
	my $self = shift;
	my $id = $self->param('id');
	
	my $jsondata = $self->req->json;
	$self->programService->saveImage($id, $jsondata->{'url'});
	$self->render(json => 'ok');
}

sub upload_image {
	my $self = shift;
	my $id = $self->param('id');
	
	my $upload = $self->req->upload('files');
	my $file = $upload->{'asset'}->{'content'};
	my $name = $upload->{'filename'};
	
	my $base = $self->req->url->to_abs->base;
	
	my $tmpPath = $self->app->home->rel_dir('files/upload/' . $name);
	$upload->move_to($tmpPath);
	
	# convert type to format image/jpeg, image/gif, image/png
	my $type = lc image_type($tmpPath)->{file_type};
	if(($type eq 'jpeg') or ($type eq 'jpg') or ($type eq 'jpe')) {
		$type = 'image/jpeg';
	} elsif($type eq 'png') {
		$type = 'image/png';
	} elsif($type eq 'gif') {
		$type = 'image/gif';
	} else {
		# TODO: get the *** out here and render error code
		$self->render(text => 'unsupported image type', status => 406);
		return;
	}
	system "rm -rf $tmpPath";
	
	$self->programService->saveImageAsBLOB($id, $file, $name, $type, $base . '/m-image');
	$self->render(json => 'ok');
}

sub view_show {
	my $self = shift;
	my $sid  = $self->param('id');

	$self->app->log->debug( 'show details for show ' . $sid );
	my $show = $self->programService->get_show($sid);
	$self->stash( show => $show );
	$self->render();
}

sub view_movie {
	my $self = shift;
	my $mid  = $self->param('id');

	$self->app->log->debug( 'show details for movie ' . $mid );
	my $movie = $self->programService->item_movie($mid);
	$self->stash( movie => $movie );
	$self->render();
}

sub get_image {
	my $self = shift;
	my $mid  = $self->param('id');
	my $image = $self->programService->item_image($mid);
	$self->render(text => "item not found", status => 404) unless defined ($image);
	
	$self->res->headers->content_type( $image->{'mime'} );
	$self->render( data => $image->{'data'} );
}


sub preview_week {
	my $self = shift;

	my $date_now = DateTime->today();
	my $date_end = DateTime->today();
	$date_end->add( days => 12 );

	$self->app->log->debug(
		'preview program from ' . $date_now . ' to ' . $date_end );
	my @showlist = $self->programService->list( $date_now, $date_end );
	my @reslist = $self->_reformat_week_list(@showlist);
	
	$self->stash( list => \@reslist );
	$self->render()
}

sub preview_details {
	my $self = shift;

	my $date_now = DateTime->today();
	my $date_end = DateTime->today();
	$date_end->add( days => 12 );

	$self->app->log->debug(
		'preview movie details from ' . $date_now . ' to ' . $date_end );
	my @showList = $self->programService->list_movies_long( $date_now, $date_end );

	# need to remove duplicates, only movies are of interest
	my %movieList;
	for my $show (@showList) {
		$movieList{$show->movie_id} = $show->movie;
	}
	my @movieList = (values %movieList);
	
	$self->stash( list => \@movieList );
	$self->render();
}


sub _get_dates_of_current_week {
	# program from now to next thursday -> use friday because end is exclusive
	my $desired_day   = 5;
	my $date_now      = DateTime->today();
	my $date_thursday = DateTime->today();
	if ( $date_thursday->day_of_week < $desired_day ) {
		# show next week too if max 2 days left
		my $numDays = 5 - $date_thursday->day_of_week;
		$numDays += 7 if ( $numDays <= 2 );
		$date_thursday->add( days => ($numDays) );
	}
	else {
		$date_thursday->add(
			days => ( 7 - ( $date_thursday->day_of_week % 5 ) ) );
	}
	return ($date_now, $date_thursday)
}

sub _reformat_week_list {
	my $self = shift;
	my @showlist = @_;
	
	# reformat list to: 
	# {day:'friday',movies:[m1, m2,...], day:'saturday', movies:[...]}
	my @reslist;
	my $cur_day = '';
	my $a_day   = {};
	for my $show (@showlist) {
		if ( !defined $a_day->{'day'} ) {
			$a_day->{'day'} = $show->datetime->day_name . " " . $show->get_day;
			$a_day->{'movies'} = [];
			$cur_day = $show->datetime->day_name;
		}
		else {
			my $movie_day = $show->datetime->day_name;
			if ( $cur_day ne $movie_day ) {

				# start a new day, save the last to our result set
				push @reslist, $a_day;
				$a_day = {};
				$a_day->{'day'} =
				  $show->datetime->day_name . " " . $show->get_day;
				$a_day->{'movies'} = [];
				$cur_day = $show->datetime->day_name;
			}
		}
		push $a_day->{'movies'}, $show;
	}

	# and push last one
	push @reslist, $a_day;
	return @reslist;	
}


1;

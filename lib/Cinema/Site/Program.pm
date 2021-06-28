package Cinema::Site::Program;
use Mojo::Base 'Mojolicious::Controller';
use DateTime;
use Cinema::Domain::Movies::MoviePreview;
use Cinema::Service::ProgramService;
use Cinema::Service::ProgramEventService;
use Cinema::Service::MoviePreviewService;
use Cinema::Utils::FormatHelper qw(reformat_week_list get_image_type create_url);
use Validator::Custom;
use utf8;
use Image::Info qw(image_type);
use Imager;


has programService => sub {
	my $self = shift;
	Cinema::Service::ProgramService->new( dbi => $self->app->dbi );
};

has previewService => sub {
	Cinema::Service::MoviePreviewService->new( dbi => shift->app->dbi );
};

has eventService => sub {
	my $self = shift;
	Cinema::Service::ProgramEventService->new( dbi => $self->app->dbi );
};


# this method lists all shows of the current week with their time, name and some
# other meta-infos either as json or as html listing. Every Time a movie is shown
# has its own entry.
# There are no images or description texts of these movies.
sub view_current_week {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_remaining_week();
	$self->app->log->debug(
		'show program from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');
	my @showlist = $self->programService->list_shows_medium( $date_now, $date_end );
	my @reslist = reformat_week_list(@showlist);

	# Render template "program/view_current_week.html.ep" with message
	# program/view_current_week.rss.ep
	# using program/view_current_week.json.ep does not work - encoding to utf-8 gets
	# screwed up - must use render(json=>..)
	if ( $self->stash->{'format'} && $self->stash->{'format'} eq 'json' ) {
		$self->render( json => {title => "program of week - sputnik",
  								list => \@reslist} );
	}
	else {
		$self->stash( list => \@reslist );
		$self->stash( current_date => $date_now );
		$self->render()
  	}
}


# This methods lists all movies coming in the next days with some short meta informations
# and an image as well as a teaser to the description text. There is one entry per movie
# - it does not matter if the movie is shown one or multiple times.
sub view_current_movies {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_remaining_week();

	if ( $self->stash('movies') eq 'all' ) {
		$date_end = undef;
		$self->app->log->debug( 'show program from ' . $date_now . ' (all)' ) if $self->app->log->is_level('debug');
	}
	else {
		$self->app->log->debug( 'show program from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');
	}
	my @movielist = $self->programService->list_distinct_movies_long( $date_now, $date_end );

	# fetch events too if needed
	if ( $self->stash('show_events') eq 'true' ) {
		$self->app->log->debug( 'add events to show program list too' ) if $self->app->log->is_level('debug');
		my @eventlist = $self->eventService->list_public( $date_now, $date_end );
		if ( @eventlist > 0 ) {
			# only add and sort if some events are found...
			push(@eventlist, @movielist);
			@movielist = sort { $a->get_title cmp $b->get_title } @eventlist;
		}
	}

	# remove hidden ones
	my @keep = ();
	while (@movielist) {
	    my $element = shift @movielist;
	    push @keep, $element unless ( $element->is_featured < 0 );
	}

	# Render template "program/view_current_movies.html.ep" with message
	# program/view_currentmovies.rss.ep
	$self->stash( list => \@keep );
	$self->render()
}

sub view_filtered_movies {
	my $self = shift;
	my $date = $self->param('date');

	my $start_date = DateTime->from_epoch( epoch => $date / 1000 );
	$start_date->set_time_zone( 'Europe/Berlin' );

	$start_date->set( hour   => 0,
      				  minute => 0,
      				  second => 0 );
    my $end_date = $start_date->clone->set( hour   => 23,
      										minute => 59,
      										second => 59 );

	my @movielist = $self->programService->list_filtered_movies_long( $start_date, $end_date );

	$self->render(json => { ids => \@movielist } );
}

sub tickets {
	my $self = shift;
	my $show_id = $self->param('showid');
	my $shop_url = $self->app->config->{'tickets'}->{'shopUrl'};

	if ( defined $show_id ) {
		$self->app->log->info( 'query ticket sale for id ' . $show_id );
		$shop_url = create_url($shop_url, {showId => $show_id});
	}
	else {
		$self->app->log->info( 'query ticket sale, all events shown' );
		my $pos = CORE::rindex( $shop_url, '&' );
		if ( $pos > 0 ) {
			$shop_url = substr($shop_url, 0, $pos);
		}
		else {
			$shop_url = create_url($shop_url, {showId => 0});
		}
	}
	$self->stash( shopUrl => $shop_url );
	$self->render();
}


sub list_movies {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_remaining_week();
	$self->app->log->debug('show movies from ' . $date_now ) if $self->app->log->is_level('debug');

	my @movies = $self->programService->list_movies( $date_now );
	my @event_movies = $self->programService->list_movies_for_all_events( $date_now );

	$self->stash( uploadUrl => $self->url_for('/members/program/images') );
	$self->stash( movies => \@movies );
	$self->stash( event_movies => \@event_movies );
	$self->render();
}


sub program_of_week_long {
	my $self = shift;

	my ($date_now, $date_end) = $self->_get_dates_of_remaining_week();
	$self->app->log->debug(
		'show long movie list from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');

	my @movieList =
	  $self->programService->list_movies_long( $date_now, $date_end );

	# create list manually - otherwise default TO_JSON on show is called
	my $json_data = {start_date => $date_now, end_date => $date_end,
		movies => []};
	foreach my $show (@movieList) {
		push @{$json_data->{'movies'}}, $show->TO_JSON_LONG;
	}
	$self->render(json => $json_data );
}

sub program_of_week_short {
	my $self = shift;
	my $days = $self->param('days');
	# days can be undef - ok for method call
	my ($date_now, $date_end) = $self->_get_dates_of_remaining_week($days);
	$self->app->log->debug(
		'show short movie list from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');

	my @movieList = $self->programService->list_movies_short(
			$date_now->truncate( to => 'day' ),
			$date_end->truncate( to => 'day' ) );
	my @reslist = reformat_week_list(@movieList);

	$self->render(json => {title => "program of week - sputnik", list => \@reslist} );
}


# page with all movies coming soon in the cinema
# this page just shows an image with title and some short infos about
# the movie
sub view_coming_soon {
	my $self = shift;
	my @list = $self->previewService->list_published;
	for my $p (@list) {
		$self->_add_preview_image_urls($p);
	}
	$self->stash( list => \@list );
	$self->render();
}


# page to list all coming movies for editing
sub list_movie_comingsoon {
	my $self = shift;
	my @list = $self->previewService->list;
	for my $p (@list) {
		$self->_add_preview_image_urls($p);
	}
	$self->stash( uploadUrl => $self->url_for('/members/cms/images') );
	$self->stash( list => \@list );
	$self->render();
}


sub get_movie_comingsoon {
	my $self = shift;
	my $id = $self->param('id');
	return $self->render(json => {text=>'param missing'}, status => 400) unless defined $id;

	my $preview = $self->previewService->get($id);
	if (defined $preview) {
		$self->_add_preview_image_urls($preview);
		$self->render(json => $preview);
	}
	else {
		$self->render(json => {text=>'not found'}, status => 404);
	}
}

sub edit_movie_comingsoon {
	my $self = shift;
	my $id   = $self->param('id');
	return $self->render(json => {text=>'param missing'}, status => 400) unless defined $id;

	my $count = -1;
	my $data = $self->req->json;
	if ( defined $data ) {
		my ($vresult, $newData) = $self->_validate_coming_soon_data($data);
		if ( $vresult->is_ok ) {

			$newData->id($id);
			my $oldData = $self->previewService->get($id);
			# save current published flag (not send from client)
			$newData->published( $oldData->published() );
			# check if image url is really modified
			if ( $oldData->image_id > 0 ) {
				$self->_add_preview_image_urls($oldData);
				if ( $oldData->image_url eq $newData ) {
					$newData->image_id( $oldData->image_id );
					$newData->image_url('');
				}
			}

			$count = $self->previewService->edit($newData);
			$self->render( json => {text=>'ok'} );
		}
		else {
			$self->app->log->debug( 'edit movie preview request validation failed for '.
					join(':', keys(%{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
			$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
		}
	}
	else {
		$self->render(json => {text=>'param missing'}, status => 400);
	}
}

sub create_movie_comingsoon {
	my $self = shift;
	my $data = $self->req->json;
	my ($vresult, $newData) = $self->_validate_coming_soon_data($data);

	if ( $vresult->is_ok ) {
		my $id = $self->previewService->insert($newData);
		if ( $id > 0 ) {
			my $url = $self->url_for('/members/program/coming-soon/' . $id);
			$self->render( json => {text=>'success', id => $id,
				url => $url } );
		}
		else {
			$self->render( json => {text=>'error saving new data'}, status => 500 );
		}
	}
	else {
		$self->app->log->debug( 'create movie preview request validation failed for '.
				join(':', keys(%{$vresult->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vresult->messages_to_hash}, status => 400 );
	}
}

sub delete_movie_comingsoon {
	my $self = shift;
	my $id   = $self->param('id');
	return $self->render(json => {text=>'param missing'}, status => 400) unless defined $id;

	$self->app->log->info("delete comming-soon entry with id " . $id . " by " . $self->current_user->login );
	my $count = $self->previewService->delete($id);
	$self->render( json => {text=>'ok'} )
}


sub order_movie_comingsoon {
	my $self = shift;
	my $jsondata = $self->req->json;
	return $self->render(json => {text=>'data missing'}, status => 400) unless defined $jsondata;

	$self->app->log->info("reorder comming-soon entry with to " . $jsondata );
	if ( $self->previewService->reorder(@{$jsondata}) ) {
		$self->render(json => {text=>'ok'});
	}
	else {
		$self->render(json => {text=>'error saving data'}, status => 500)
	}
}


sub publish_movie_comingsoon {
	my $self = shift;
	my $id = $self->param('id');
	my $doPublish = 0;
    if ( defined $self->param('publish') ) {
    	$doPublish = 1 if ( lc($self->param('publish')) == 1 );
    }
    else {
		my $jsondata = $self->req->json;
		$doPublish = $jsondata-> {'publish'};
    }

	if($doPublish == 1) {
  		$self->app->log->info("publishing entry with id " . $id);
  		$self->previewService->publish($id);
	} else {
		$self->app->log->info("unpublishing entry with id " . $id);
		$self->previewService->unpublish($id);
	}

	$self->render(json => {text=>'ok'});
}

sub movie_set_featured {
	my $self = shift;
	my $id = $self->param('id');
	my $doFeature = 0;
    if ( defined $self->param('featured') ) {
    	$doFeature = 1 if ( lc($self->param('featured')) == 1 );
    }
    else {
		my $jsondata = $self->req->json;
		$doFeature = $jsondata-> {'featured'};
    }

	$self->app->log->info("setting movie as featured=$doFeature with id " . $id);
	$self->programService->set_movie_field(movie_id => $id, featured => $doFeature);
	$self->render(json => {text=>'ok'});
}

sub edit_movie {
	my $self = shift;
	my $id = $self->param('id');

	my $movie = $self->programService->get_movie_details($id);
	$self->render( json => $movie->TO_JSON_LONG );
}

sub get_movie_images {
	my $self = shift;
	my $id = $self->param('id');

	my $movie = $self->programService->get_movie_images($id);
	$self->render( json => $movie );
}

sub save_movie {
	my $self = shift;
	my $id   = $self->param('id');
	my $jsondata = $self->req->json;

	# todo data validieren

	$self->programService->updateMovieDetails( $id, $jsondata );
	$self->render( json => {text=>'ok'} );
}

# saves external image with provided URL
sub save_image {
	my $self = shift;
	my $mid = $self->param('mid');
	my $eid = $self->param('eid');
	my $jsondata = $self->req->json;

	return $self->render( json => {message => 'missing params'}, status => 400 )
		unless (( defined $mid || defined $eid ) && defined $jsondata->{'url'});

	# todo data validieren
	# ...
	if( defined $mid && !$eid ) {
		$self->programService->save_image( movie_version_id => $mid, url => $jsondata->{'url'} );
	} elsif( defined $eid && !$mid ) {
		$self->programService->save_image( event_id => $eid, url => $jsondata->{'url'} );
	}
	$self->render(json => {text=>'ok'});
}

sub delete_image {
	my $self = shift;
	my $movie_id = $self->param('mid');
	my $event_id = $self->param('eid');
	my $image_id = $self->param('iid');
	my $jsondata = {};
	if ( defined $image_id ) {
		$jsondata = { id => $image_id };
	}
	else {
		$jsondata = $self->req->json;
	}

	return $self->render( json => {message => 'missing params'}, status => 400 )
		unless (defined $movie_id || defined $event_id);

	if( defined $movie_id && !$event_id ) {
		$self->programService->delete_image( movie_version_id => $movie_id, %{$jsondata} );
	} elsif( defined $event_id && !$movie_id ) {
		$self->programService->delete_image( event_id => $event_id, %{$jsondata} );
	}

	$self->render(json => {text=>'ok'});
}

# uploads image from local machine
sub upload_image {
	my $self = shift;
	my $mid = $self->param('mid');
	my $eid = $self->param('eid');

	my $upload = $self->req->upload('files');
	my $name = $upload->{'filename'};
	my $size = $upload->size;

	# small images are served in-memory as content
	# large ones are saved to disc
	my $type;
	my $file = $upload->{'asset'}->{'content'};
	if ( ! defined $file ) {
		$upload->{'asset'}->{'cleanup'} = 1;
		my $file_disc = $upload->{'asset'}->{'path'};
		$self->render( json => {text=>"upload error"}, status => 500) unless ( defined $file_disc );

		# now read into our $file var
		open IMAGE, "<", $file_disc;
		binmode IMAGE;
		my $size_read = 0;
		my ($buf, $data, $n);
		while (($n = read IMAGE, $data, 512) != 0) {
			$file .= $data;
			$size_read += $n;
		}
		close IMAGE;
		$self->app->log->info( "image upload read bytes: $size_read, uploaded size: $size");

		$type = get_image_type($file_disc);
	}
	else {
		# image in-memory, need file to get type
		my $tmpPath = $self->app->home->rel_file('files/upload/' . $name);
		$upload->move_to($tmpPath);
		$type = get_image_type($tmpPath);
		system "rm -rf $tmpPath";
	}

	if ( ! defined $type ) {
		$self->render(json => {text=>'unsupported image type'}, status => 406);
		return;
	}

	# prevent problems with reverse proxies - do not use absolute urls
	# only save relative images as they are delivered from the same server as the html...
	# the jquery file upload plugin is fine with this
	my %params = (
		file => $file,
		name => $name,
		type => $type,
		url => $self->url_for('/m-image')->to_string
	);
	my $image_id = undef;
	my $delete_url = '';
	if ( defined $mid && !$eid ) {
		$params{movie_version_id} = $mid;
		$delete_url = $self->url_for('/members/movies/'. $mid .'/images/' . $image_id);
	}
	elsif ( defined $eid && !$mid ) {
		$params{event_id} = $eid;
		$delete_url = $self->url_for('/members/events/'. $eid .'/images/' . $image_id)
	}
	$image_id = $self->programService->save_image_as_blob(%params);


	if ( defined $image_id ) {
		# return complex json for file_upload widget
		$self->render(json => {'files' => [
			{ "url" => $self->url_for('/m-image/' . $image_id),
			  "thumbnailUrl" => $self->url_for('/m-thumb/' . $image_id),
			  "name" => $name,
			  "type" => $type,
			  "size" => $size,
			  "deleteUrl" => $delete_url,
			  "deleteType" => "DELETE" }
			]});
	}
	else {
		$self->render(json => {text=>'error'}, status => 400);
	}
}

sub view_show {
	my $self = shift;
	my $sid  = $self->param('id');

	$self->app->log->debug( 'show details for show ' . $sid ) if $self->app->log->is_level('debug');
	my $show = $self->programService->get_show($sid);
	return $self->render( template => 'error404', status => 404) unless defined ($show);
	$self->stash( show => $show );
	$self->render();
}

sub view_movie {
	my $self = shift;
	my $mid  = $self->param('id');

	$self->app->log->debug( 'show details for movie ' . $mid ) if $self->app->log->is_level('debug');
	my $movie = $self->programService->item_movie($mid);
	return $self->render( template => 'error404', status => 404) unless defined ($movie);
	$self->stash( movie => $movie );

	my $show_tickets = $self->app->config->{'program'}->{'tickets_in_movie_detail'};
	my $all_tickets = $self->app->config->{'program'}->{'tickets_all_language'};
    my $seconds_in_past = $self->app->config->{'program'}->{'tickets_visible_after_start'};
	if ( $show_tickets == 1 ) {
		my @shows = $self->programService->shows_for_movie(movie_id => $mid, all_versions => $all_tickets,
            seconds_in_past => => $seconds_in_past );
		$self->stash( shows => \@shows );
		$self->stash( shopUrl => $self->app->config->{'tickets'}->{'shopUrl'} );
	}
	$self->render();
}

sub get_image {
	my $self = shift;
	my $mid  = $self->param('id');
	my $image = $self->programService->item_image($mid);
	return $self->render(text => "item not found", status => 404) unless defined ($image);

	my $max_age = $self->app->config->{'program'}->{'image_cache_max_age'};
	$self->res->headers->cache_control('max-age=' . $max_age);
	$self->res->headers->content_type( $image->{'mime'} );
	$self->render( data => $image->{'data'} );
}

sub get_image_thumb {
	my $self = shift;
	my $mid  = $self->param('id');
	my $image = $self->programService->item_image($mid);
	return $self->render(text => "item not found", status => 404) unless defined ($image);

	# Imager needs type without "image/" part...
	my $type = $image->{'mime'};
	$type =~ s/.+\/(.+)/$1/;
	my $thumb = Imager->new(data => $image->{'data'}, type => $type );
	my $height = $thumb->getheight;
	my $width = $thumb->getwidth;
	my $img_altered = 0;
	my $orient = 'P'; #default
    if ($height < $width){
        $orient = 'L';
    }
	# resize to max 200x200
	if ( $orient eq 'P' && $height > 200 ) {
		$thumb = $thumb->scale( ypixels=>200 );
		$img_altered = 1;
	}
	elsif ( $orient eq 'L' && $width > 200 ) {
		$thumb = $thumb->scale( xpixels=>200 );
		$img_altered = 1;
	}
	# write back into image hash
	if ( $img_altered ) {
		$thumb->write( data => \$image->{'data'}, type => $type );
	}

	# send to browser
	my $max_age = $self->app->config->{'program'}->{'image_cache_max_age'};
	$self->res->headers->cache_control('max-age=' . $max_age);
	$self->res->headers->content_type( $image->{'mime'} );
	$self->render( data => $image->{'data'} );
}


sub preview_week_movies {
	my $self = shift;

	my $date_now = DateTime->today();
	my $date_end = DateTime->today();
	my $preview_days = $self->app->config->{'program'}->{'edit_preview_days'};
	$date_end->add( days => $preview_days );

	$self->app->log->debug(
		'preview program from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');
	my @showlist = $self->programService->list_distinct_movies_long( $date_now, $date_end );

	$self->stash( list => \@showlist );
	$self->render()
}

sub preview_week_shows {
	my $self = shift;

	my $date_now = DateTime->today();
	my $date_end = DateTime->today();
	my $preview_days = $self->app->config->{'program'}->{'edit_preview_days'};
	$date_end->add( days => $preview_days );

	$self->app->log->debug(
		'preview program from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');
	my @showlist = $self->programService->list( $date_now, $date_end );
	my @reslist = reformat_week_list(@showlist);

	$self->stash( list => \@reslist );
	$self->render()
}

sub preview_details {
	my $self = shift;

	my $date_now = DateTime->today();
	my $date_end = DateTime->today();
	my $preview_days = $self->app->config->{'program'}->{'edit_preview_days'};
	$date_end->add( days => $preview_days );

	$self->app->log->debug(
		'preview movie details from ' . $date_now . ' to ' . $date_end ) if $self->app->log->is_level('debug');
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

sub _get_dates_of_remaining_week {
	my $self = shift;
	my $numDays = shift;
	my $date_now = DateTime->today();
	my $date_end = DateTime->today();

	if ( defined $numDays ) {
		$date_end->add( days => $numDays );
	}
	elsif ( $self->app->config->{'program'}->{'use_fixed_week_day'} ) {
		# program from now to next thursday -> use friday because end is exclusive
		my $desired_day = $self->app->config->{'program'}->{'fix_week_day_number'} + 1;

		if ( $date_end->day_of_week < $desired_day ) {
			# show next week too if max 2 days left
			$numDays = 5 - $date_end->day_of_week;
			$numDays += 7 if ( $numDays <= 2 );
			$date_end->add( days => ($numDays) );
		}
		else {
			$date_end->add(
				days => ( 7 - ( $date_end->day_of_week % 5 ) ) );
		}
	}
	else {
		# use rolling week - everytime next 7 days
		$date_end->add( days => 14 );
	}

	return ($date_now, $date_end->truncate( to => 'day'))
}


sub _add_preview_image_urls {
	my $self    = shift;
	my $preview = shift;

	if ( $preview->image_id > 0 ) {
		$preview->image_url(  $self->url_for('/image/' . $preview->image_id)->to_string );
		$preview->image_thumb( $self->url_for('/thumb/' . $preview->image_id)->to_string );
	}
}


sub _validate_coming_soon_data {
	my $self = shift;
	my $data = shift;
	# validate input - return error for display
	my $vc = Validator::Custom->new;
	my $rules = $vc->create_rule;
	$rules->require('title')->check(
		'trim_uni_collapse',
		['not_blank' => 'Titel ist leer'],
	    [{length => [1, 150]} => 'Titel ist zu lang (<150 Zeichen)']
	);
	$rules->optional('date')->check(
		'trim_uni_collapse',
		[{length => [0, 50]} => 'Datumsangabe ist zu lang (<50 Zeichen)']
		);
	$rules->optional('lang')->check(
		'trim_uni_collapse',
		[{length => [0, 20]} => 'Sprache ist zu lang (<20 Zeichen)']
		);
	$rules->optional('description')->check(
		'trim_uni_collapse',
		[{length => [0, 1000]} => 'Beschreibung ist zu lang (<1000 Zeichen)']
		);
	$rules->optional('image_id')->check('int')->default(0);
	$rules->optional('image_url')->check(
		'trim_uni_collapse',
	    [{length => [0, 250]} => 'Bild-URL ist zu lang (<250 Zeichen)']
	);
	$rules->optional('link_url')->check(
		'trim_uni_collapse',
	    [{length => [0, 250]} => 'Link-URL ist zu lang (<250 Zeichen)']
	);
	my $res = $vc->validate($data, $rules);
	if ( $res->is_ok) {
		return ( $res, new Cinema::Domain::Movies::MoviePreview($res->data));
	}
	else {
		return $res;
	}
}


1;


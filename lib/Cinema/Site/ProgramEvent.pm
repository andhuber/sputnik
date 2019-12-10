package Cinema::Site::ProgramEvent;

use Mojo::Base 'Mojolicious::Controller';
use namespace::autoclean;
use utf8;
use Validator::Custom;

use Cinema::Site::Pages;
use Cinema::Domain::Movies::Event;
use Cinema::Domain::Movies::MoviePreview;
use Cinema::Service::ProgramService;
use Cinema::Service::ProgramEventService;


has eventService => sub {
	new Cinema::Service::ProgramEventService( dbi => shift->app->dbi );
};

has programService => sub {
	new Cinema::Service::ProgramService( dbi => shift->app->dbi );
};


# this method just redirects to the cms page 'events', nothing
# used from database
sub view_static_events {
	my $self = shift;
	# redirect to static events page instead...
	# overwrite controller and action for template selection and set url parameter
	$self->req->params->append( url => 'events' );
	$self->stash( controller => 'pages', action=> 'show' );
	return $self->Cinema::Site::Pages::show;
}

# this method lists all events beginning with today where start is in the
# future or end is not set
# if list is empty the static events page from cms is used instead
sub view_coming_events {
	my $self = shift;

	my $date_now = DateTime->today(); #->add( days => -3 );
	$self->app->log->debug('show events from ' . $date_now ) if $self->app->log->is_level('debug');
	my @eventlist = $self->eventService->list_public( $date_now );

	if ( scalar(@eventlist) == 0 ) {
		$self->view_static_events;
	}

	# using program/view_current_week.json.ep does not work - encoding to utf-8 gets
	# screwed up - must use render(json=>..)
	if ( $self->stash->{'format'} && $self->stash->{'format'} eq 'json' ) {
		$self->render( json => {title => "coming events - sputnik cinema",
  								list => \@eventlist} );
	}
	else {
		$self->stash( list => \@eventlist );
		$self->stash( current_date => $date_now );
		$self->render()
  	}
}

sub view_event {
	my $self = shift;
	my $id = $self->param('id');
	$self->app->log->debug( 'event details for event ' . $id ) if $self->app->log->is_level('debug');

	my $event = $self->eventService->get($id);
	return $self->render( template => 'error404', status => 404 ) unless ( defined $event );

	my @shows = $self->programService->shows_for_event($id);
	my @movies = $self->programService->movies_for_event($id);

	$event->add_images_from_movies(@movies);

	$self->stash( event => $event );
	$self->stash( shows => \@shows );
	$self->stash( movies => \@movies );
	$self->stash( shopUrl => $self->app->config->{'tickets'}->{'shopUrl'} );
	$self->render();
}


sub view_featured {
	my $self = shift;
	my $count = $self->app->config->{'program'}->{'max_featured_movies'} // 6;
	$self->app->log->debug( 'show featured shows: ' . $count ) if $self->app->log->is_level('debug');

	my @show_list = $self->programService->shows_featured($count, 0);
	my @reslist;

	for my $show (@show_list) {
		my $page;
		if ($show->event_id) {
			my $event = $self->eventService->get($show->event_id);
			$page = new Cinema::Domain::Movies::MoviePreview(title => $event->title);
			$page->link_url( $self->url_for('/program/event/'.$show->event_id)->to_string );
		}
		else {
			$page = new Cinema::Domain::Movies::MoviePreview(title => $show->movie->get_title);
			$page->link_url( $self->url_for('/program/movie/'.$show->movie_id)->to_string );
		}
		my @versions = $self->programService->get_versions_for_movie($show->movie_id, {distinct => 1});
		$page->lang( $self->_get_version_string(@versions) );   # todo - D/E etc in Wort uebersetzen
		# manually choosen movies may have featured image, new randomly choosen not...
		if ( $show->movie->image_featured_url ) {
			$page->image_url( $show->movie->image_featured_url);
		}
		else {
			$page->image_url( pop @{$show->movie->image_url});
		}
		push @reslist, $page;
	}
	$self->stash( list => \@reslist );
	$self->render();
}


sub list_events {
	my $self = shift;
	my @list = $self->eventService->list;
	$self->stash( uploadUrl => $self->url_for('/members/cms/images') );
	$self->stash( events => \@list );
	$self->render();
}


sub get_event {
	my $self = shift;
	my $id = $self->param('id');
	$self->app->log->debug( 'get event details for event ' . $id ) if $self->app->log->is_level('debug');

	my $event = $self->eventService->get($id);
	return $self->render( template => 'error404', status => 404 ) unless ( defined $event );

	my @movies = $self->programService->movies_for_event($id);
	$event->add_images_from_movies(@movies);

	my $json = $event->TO_JSON;
	$json->{movie_data} = [];

	foreach (@movies) {
		push @{$json->{movie_data}}, $_->TO_JSON_SHORTLIST;
	}
	$self->render( json => $json );
}


sub save_event {
	my $self = shift;
	my $id = $self->param('id');
	my $data = $self->req->json;
	return $self->render(json => {error => 'missing parameter'}, status => 400 ) unless (defined $id && defined $data);

	my ($vres, $new_data) = $self->_validate_event($data);
	if ( $vres->is_ok ) {
		# fix name of one column
		my $minutes = delete $new_data->{duration};
		$new_data->{duration_minutes} = $minutes if (defined $minutes);

		my $count = $self->eventService->update($id, $new_data);
		if ( $count ) {
			$self->render( json => {text=>'ok'} );
		}
		else {
			$self->render(json => {error => 'error saving'}, status => 500 )
		}
	}
	else {
		$self->app->log->debug( 'edit movie preview request validation failed for '.
				join(':', keys(%{$vres->messages_to_hash})) ) if $self->app->log->is_level('debug');
		$self->render( json => { messages => $vres->messages_to_hash}, status => 400 );
	}
}


sub publish_event {
	my $self = shift;
	my $eid = $self->param('id');
	my $publish = $self->param('publish');
	return $self->render(json => {error => 'missing parameter'}, status => 400 ) unless (defined $eid && defined $publish);

	my $ret = $self->eventService->modify( $eid, { publish => $publish } );
	if ( $ret ) {
		$self->render(json => "ok");
	}
	else {
		$self->render(json => {error => 'error saving'}, status => 500 );
	}
}

sub get_event_images {
	my $self = shift;
	my $id = $self->param('id');

	my $event = $self->eventService->get_event_images($id);
	$self->render( json => $event );
}

sub _get_version_string {
	my $self = shift;
	my $ret = '';
	foreach my $lang (sort @_) {
		if ( 'D' eq $lang ) {
			$ret .= ' und Deutsch';
		}
		elsif ( 'E' eq $lang ) {
			$ret .= ' und Englisch';
		}
		else {
			$ret .= ' und ' . $lang;
		}
	}
	# remove ' und '
	$ret = substr($ret, 5) if ( length($ret) > 5);
	return $ret;
}

sub _validate_event {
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
	$rules->optional('duration')->check(
		'trim_uni_collapse',
		[{uint => [0, 500]} => 'Zeitraum ist keine Zahl (<500)']
		);
	$rules->optional('description')->check(
		'trim_uni_collapse',
		[{length => [0, 1000]} => 'Beschreibung ist zu lang (<1000 Zeichen)']
		);
	my $res = $vc->validate($data, $rules);
	if ( $res->is_ok) {
		return ( $res, $res->data);
	}
	else {
		return $res;
	}
}


1;

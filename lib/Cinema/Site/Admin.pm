package Cinema::Site::Admin;
use Mojo::Base 'Mojolicious::Controller';
use DateTime;
use DateTime::Format::DateParse;
use File::Basename 'dirname';
use HTTP::Headers;
use HTTP::Message;
use Cinema::Service::ProgramService;
use Cinema::Utils::FormatHelper qw(reformat_week_list html_to_pdf);
use Mojo::Upload;
use File::Copy;

has programService => sub {
	my $self = shift;
	new Cinema::Service::ProgramService( dbi => $self->app->dbi );
};

has timezone => sub {
	DateTime::TimeZone->new( name => 'Europe/Berlin' );
};


sub updateDB {
	my $self = shift;

	# call python /tools/cinetixx/main.py here
	# read path to script from config
	my $output;
	my $interpreter = $self->app->config->{'movie_import'}->{'interpreter'};
	my $script = $self->app->config->{'movie_import'}->{'script'};
	my $config = $self->app->config->{'movie_import'}->{'config_param'};
	if ( defined $config && length($config) > 0 )  {
		$config .= " " . $self->app->config_file;
	}
	$self->app->log->info("EXEC with " . $interpreter ." " . $self->app->home . "/" . $script ." ". $config ." 10 2>&1");
	open(EXEC, '-|',
		$interpreter ." " . $self->app->home . "/" . $script ." ". $config ." 10 2>&1")
	  or $output = "can't execute script: $!";

	while ( my $line = <EXEC> ) {
		$output .= $line;
	}
	close(EXEC);
	$self->render( json => $output );
}

sub imageupload {
	my $self = shift;
	$self->stash( uploadUrl => $self->url_for('/members/cms/images') );
	$self->render( template => 'admin/upload' );
}

sub flyerupload {
	my $self = shift;
	$self->stash( uploadUrl => $self->url_for('/members/cms/flyer') );
	$self->render( template => 'admin/flyerupload' );
}

sub save_flyer {
	my $self = shift;
	my $upload = $self->req->upload('file');
	my $size = $upload->size;

	# file too big
	if ($size > $self->app->config->{'flyer'}->{'max_filesize'}) {
		$self->render( json => 'Datei zu groß', status => 500);
	}
	# date missing
	elsif (!$self->param('date')) {
		$self->render( json => 'Datum fehlt', status => 400);
	} else {
		my $date = DateTime->from_epoch( epoch => $self->param('date') / 1000 );
		my $override = $self->param('override') ? 1 : 0;
		my $dir = $self->app->config->{'flyer'}->{'upload_path'};
		# create directory on disc
		my $abs_dir = $self->app->home->rel_file($dir);
		if (! -e $abs_dir) {
			mkdir $abs_dir;
		}
		# create name
		$date->set_time_zone( 'Europe/Berlin' );
		my $formatted_date = $date->strftime("%Y-%m-%d");

		my $file = $self->app->home->rel_file($dir . $formatted_date . ".pdf");

		# check if file with same name exists
		if (! -e $file || $override) {
			$upload->move_to($file);
			$self->render( json => "ok", status => 200);
		}
		else {
			$self->render( json => "Datei existiert bereíts", status => 400);
		}
	}
}

sub filter_flyers {
	my $self = shift;
	my $filter = shift;

	my $dir = $self->app->home->rel_file($self->app->config->{'flyer'}->{'upload_path'});
	my $pub_dir = $dir;
	$pub_dir =~ s/^.*public(.*$)/$1/;
	my @flyers;

	if (-e $dir) {
		opendir (DIR, $dir) or die $!;
		while (readdir(DIR)) {
			if(/$filter/i) {
				my $flyer = $pub_dir . '/' . $_;
				push @flyers, $flyer;
			}
		}
    }
    my @sorted_flyers = sort {$b cmp $a} @flyers;
    return @sorted_flyers;
}

sub get_uploaded_flyers {
	my $self = shift;
	my $filter = '^\d+[\w\-]*\.pdf$';

	my @flyers = $self->filter_flyers($filter);
    $self->render( json => \@flyers, status => 200);
}

sub flyers_all_in_one {
	my $self = shift;
	my $year = $self->req->param('year');
	# create temporary directory to store combined flyer
	my $tmp_dir = $self->app->home->rel_file("/files/public/tmp/");
	if (! -e $tmp_dir) {
			mkdir $tmp_dir;
	}
	# get all flyers from given year
	my $filter = "^$year";
	my @all_flyers = $self->filter_flyers($filter);

	# only combine pdfs if any exist
	if(scalar @all_flyers > 0) {
		# add absolute path to all flyers
		foreach(@all_flyers) {
			$_ = $self->app->home->rel_file("/files/public/") . $_;
		}

		# create destination for combined flyer
		my $filename = "programmflyer_" . $year . "_" . localtime(time) . ".pdf";
		my $dest_flyer = $tmp_dir . "/" . $filename;
		push @all_flyers, $dest_flyer;

		# call pdfunite
	    system("/usr/bin/pdfunite", @all_flyers) == 0
	        or die "system /usr/bin/pdfunite @all_flyers failed: $?";

		# set response headers to prompt download
		$self->res->headers->content_type('application/pdf');
		$self->res->headers->content_disposition("attachment; filename='" . $filename . "'");

		# provide public path
		my $pub_dest_flyer = $dest_flyer;
		$pub_dest_flyer =~ s/^.*public(.*$)/$1/;
		$self->reply->static($pub_dest_flyer);
	} else {
		$self->stash( error_msg => "Für dieses Jahr gibt es keine Flyer." );
		$self->stash( uploadUrl => $self->url_for('/members/cms/flyer') );
		$self->render( template => 'admin/flyerupload' );
	}
}

sub im_export {
	my $self = shift;
	$self->render( template => 'admin/im-export' );
}

sub export_program_pdf {
	my $self = shift;

	my @dates = _get_cinema_week_from_next_thursday();
	my $start = $dates[0];
	my $end = $dates[1];

	# get show list
	my @showList = $self->programService->list($start, $end);
	my @reslist = reformat_week_list(@showList);

	# movies
	my @showListLong = $self->programService->list_movies_long($start, $end);
	my %movieList;
	for my $show (@showListLong) {
		$movieList{$show->movie_id} = $show->movie;
	}
	my @movieList = (values %movieList);
	my @sortedList = sort {$a->{title} cmp $b->{title}} @movieList;

	$self->stash( list => \@reslist, movies => \@sortedList,
			fromDate => $start->dmy(), untilDate => $end->dmy() );
	my $html = $self->render_to_string('program/preview_week_pdf');

	return $self->render(template => 'error404', status => 404)
		unless defined ($html);

	# convert to PDF
	my $data = html_to_pdf($html->to_string);

	# set headers
	$self->res->headers->content_type( 'application/pdf' );
	my $file = 'program' . $start->dmy() . '.pdf';
	$self->res->headers->content_disposition("attachment; filename=$file");
	$self->res->headers->cache_control('max-age=1, no-cache');

	# render PDF data
	$self->render( data => $data );
}

sub export_program_flyer {
	my $self = shift;

	## first - create date list
	my @dates = _get_cinema_week_from_next_thursday();
	my $start = $dates[0];
	my $end = $dates[1];
	# create list of start-dates for drop-down
	my @startDates = (
			$start->clone(),
			$start->clone()->add(days => -7),
			$start->clone()->add(days => -14)
	);

	# check if param given for other start date than next week
	my $sdt = $self->param('start');
	if ($sdt) {
		$start = DateTime::Format::DateParse->parse_datetime($sdt, $self->timezone->name());
		$end = $start->clone()->add(days => 7)->add( seconds => -1 );
	}

	## second - get current show list
	my @showList = $self->programService->list_shows_medium($start, $end);
	my @reslist = reformat_week_list(@showList);

	## third - extract all movies from list - get base version for single movie list
	# createnew "movie" object as it must contain all aired versions as string for concatenation
	# "real" movie object not useful there...
	my %movieList;
	for my $show (@showList) {
		#  TODO special handling for events needed
		if ($show->movie) {
			my $m = $movieList{$show->movie->base_movie_id};
			if ($m) {
				# add version to existing movie
				$m->{version}->{$show->movie->version} = 1;
			}
			else {
				# create new object
				$m->{get_title} = $show->get_title_without_version($show->movie->version);
				$m->{version}->{$show->movie->version} = 1;
				$m->{year} = $show->movie->year;
				$m->{country} = $show->movie->country;
				$m->{director} = $show->movie->director;
				$movieList{$show->movie->base_movie_id} = $m;
			}
		}
	}
	my @movieList = (values %movieList);
	my @sortedList = sort {$a->{get_title} cmp $b->{get_title}} @movieList;

	## fourth - get list of new movies not running the week before
	my @showOldList = $self->programService->list_shows_medium($start->clone()->add(days => -7), $start);
	my %movieNewList = %movieList;
	for my $show (@showOldList) {
		#  TODO special handling for events needed
		if ($show->movie) {
			delete( $movieNewList{$show->movie->base_movie_id} );
		}
	}
	my @sortedNewList = sort {$a->{get_title} cmp $b->{get_title}} (values %movieNewList);

	## last - prepare rendering
	$self->stash( list => \@reslist );
	$self->stash( movies => \@sortedList );
	$self->stash( newMovies => \@sortedNewList );
	$self->stash( startDateList => \@startDates );
	$self->stash( startDateSelected => $start );
	$self->stash( fromDate => $start->dmy('.'), untilDate => $end->dmy('.') );

	# render data
	$self->render( template => 'program/export_flyer' );
}

sub _dates_of_current_week {
	my $self = shift;
	my $date_end = DateTime->today();

	# figure out next thursday: 1 - Monday, 4 - Thursday
	my $thursday = 4;
	while($date_end->day_of_week() != $thursday) {
		$date_end->add( days => 1 );
	}
	# set end date to value of start date and substract 7 days from there
	my $date_start = $date_end->clone();
	$date_start->add( days => -7 );

	return ($date_start, $date_end)
}

# workaround for wednesdays where cinetixx does not reveal any future program items
sub _get_cinema_week_from_next_thursday {
	my $self = shift;
	my $date_start = DateTime->today();

	# figure out next thursday: 1 - Monday, 4 - Thursday
	my $thursday = 4;
	my $current_day = $date_start->day_of_week();
	if ( $current_day < $thursday) {
		$date_start->add( days => ($thursday - $current_day) );
	}
	elsif ( $current_day > $thursday ) {
		$date_start->add( days => (7 - $current_day + $thursday ) );
	}
	# set end date to value of start date and add 7 days from there minus 1 sec
	# (this is next wednesday 23:59:59)
	my $date_end = $date_start->clone();
	$date_end->add( days => 7 )->add( seconds => -1 );

	return ($date_start, $date_end)
}

# user login formular
sub login {
	my $self = shift;
	my $name = $self->param('name');
	my $pass = $self->param('pass');
	my $from = $self->param('from');
	$from = $self->url_for('/') unless defined $from;

	# Render template "homepage/login.html.ep" with message
	# send login flash (later)
	unless ( defined $name ) {
		$self->stash( from_url => $from );
		$self->render();
		return;
	}
	$self->app->log->info("login called with $name / ****");

	# now try to auth...
	my $auth_ok = $self->authenticate( $name, $pass );

	unless ($auth_ok) {
		$self->app->log->warn("login auth user $name failed");
		# send popup to notify user and return to login form
		$self->notify( warn => 'Password or User does not match' );
		$self->stash( from_url => $from );
		$self->render();
		return;
	}

	# user stored in session and send back to "from" if set
	$self->app->log->info("login auth user $name success");
	$self->notify(success => 'Welcome ' . $self->current_user->fullname . '!');
	$self->app->log->info("login auth ok - shall redirect? $from");
	$from = '/' unless defined $from;
	$self->stash( fromUrl => $from );
	$self->render( template => 'redirect' );
}

sub logout {
	my $self = shift;
	$self->session( expires => 1 );
	$self->notify( success => 'Goodbye' );
	$self->redirect_to('/');
}

# get url for current pages (start/impressum) and an array with all available (published)
# pages from cms to let the user select the new start/impressum page
sub list_default_pages {
	my $self = shift;
	my @list = $self->app->pagesService->sortedList($self->app->pagesService->menu_all);
	$self->app->log->info("admin/default_page called, rendering pages list");

	my @filteredList;
	for my $page (@list) {
		if ( $page->{'published'} ) {
			push @filteredList, $page;
		}
	}
	$self->stash( pages => \@filteredList );
	$self->stash( current_start => $self->app->config->{'cms'}->{'page_start'} );
	$self->stash( current_impressum => $self->app->config->{'cms'}->{'page_impressum'} );
	$self->render( template => 'admin/default_pages' );
}


sub edit_default_page {
	my $self = shift;
	my $jsondata = $self->req->json;

	return $self->render(text => "param missing", status => 400)
			unless (defined $jsondata);

	# only accept some sources:
	my $changed = 0;
	if ( defined $jsondata->{'page_start'} ) {
		$jsondata->{'page_start'} =~ s/^\s+|\s+$//g;
		if ( $jsondata->{'page_start'} =~ /^\/[a-zA-Z\-_0-9\/]*$/ ) {
			if ( $jsondata->{'page_start'} ne $self->app->config->{'cms'}->{'page_start'} ) {
				$self->app->log->debug("set new start page to: " . $jsondata->{'page_start'}) if $self->app->log->is_level('debug');
				$self->app->config->{'cms'}->{'page_start'} = $jsondata->{'page_start'};
				$changed = 1;
			}
		}
		else {
			return $self->render( status => 400, text => 'illegal url for start page' );
		}
	}
	if ( defined $jsondata->{'page_impressum'} ) {
		$jsondata->{'page_impressum'} =~ s/^\s+|\s+$//g;
		if ( $jsondata->{'page_impressum'} =~ /^\/[a-zA-Z\-_0-9\/]*$/ ) {
			if ( $jsondata->{'page_impressum'} ne $self->app->config->{'cms'}->{'page_impressum'} ) {
				$self->app->log->debug("set new impressum page to: " . $jsondata->{'page_impressum'}) if $self->app->log->is_level('debug');
				$self->app->config->{'cms'}->{'page_impressum'} = $jsondata->{'page_impressum'};
				$changed = 1;
			}
		}
		else {
			return $self->render( status => 400, json => 'illegal url for impressum page' );
		}
	}

	return $self->render(json => 'ok') unless ($changed);

	$self->app->memorize->expire('nav_menu_main');
	$self->app->memorize->expire('nav_footer');
	$self->app->log->info('save new config file - cms params: ' . $self->app->config->{'cms'});

	if( Cinema::Utils::ConfigHelper::write_config_file($self->app) ) {
		$self->render( json => 'ok');
	}
	else {
		$self->render( json => 'save failed', status => 500);
	}
}

1;

#

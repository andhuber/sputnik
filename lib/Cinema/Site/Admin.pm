package Cinema::Site::Admin;
use Mojo::Base 'Mojolicious::Controller';
use DateTime;
use PDF::FromHTML;
#use PDF::WebKit;
use File::Basename 'dirname';
use HTTP::Headers;
use HTTP::Message;
use Cinema::Service::ProgramService;
use Cinema::Service::FormatHelper qw(reformat_week_list);

has programService => sub {
	my $self = shift;
	new Cinema::Service::ProgramService( dbi => $self->app->dbi );
};

sub updateDB {
	my $self = shift;

	# call python /tools/cinetixx/main.py here
	# read path to script from config
	my $output;
	my $interpreter = $self->app->config->{'movie-import'}->{'interpreter'};
	my $script = $self->app->config->{'movie-import'}->{'script'};
	my $config = $self->app->config->{'movie-import'}->{'config-param'};
	if ( defined $config && length($config) > 0 )  {
		$config .= " " . $self->app->config_file;
	}
	open(EXEC, '-|', 
		$interpreter ." " . $self->app->home . "/" . $script ." ". $config ." 10")
	  or $output = "can't execute script: $!";

	while ( my $line = <EXEC> ) {
		$output .= $line;
	}
	$self->render( json => $output );
}

sub imageupload {
	my $self = shift;
	$self->render( template => 'admin/upload' );
}

sub downloadProgram {
	my $self = shift;
	
	my @dates = _fake_dates_of_current_week();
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
	$self->render(text => "item not found", status => 404) unless defined ($html);
	
	# convert to PDF
	my $data = $self->htmlToPDF($html);
	
	# set headers
	$self->res->headers->content_type( 'application/pdf' );
	my $file = 'program' . $start->dmy() . '.pdf';
	$self->res->headers->content_disposition("attachment; filename=$file");
	$self->res->headers->cache_control('max-age=1, no-cache');
	
	# render PDF data
	$self->render( data => $data );
}

sub _dates_of_current_week {
	my $self = shift;
	my $date_start = DateTime->today();
	
	# figure out next thursday: 1 - Monday, 4 - Thursday
	my $thursday = 4;
	while($date_start->day_of_week() != $thursday) {
		$date_start->add( days => 1 );
	}
	# set end date to value of start date and add 7 days from there
	my $date_end = $date_start->clone();
	$date_end->add( days => 7 );
	
	return ($date_start, $date_end)
}

# workaround for wednesdays where cinetixx does not reveal any future program items
sub _fake_dates_of_current_week {
	my $self = shift;
	my $date_start = DateTime->today();
	
	# figure out next thursday: 1 - Monday, 4 - Thursday
	my $thursday = 4;
	while($date_start->day_of_week() != $thursday) {
		$date_start->add( days => 1 );
	}
	# set end date to value of start date and add 7 days from there
	my $date_end = $date_start->clone();
	$date_end->add( days => -7 );
	
	return ($date_end, $date_start)
}

sub htmlToPDF {
	my $self = shift;
	# html string
	my $input = shift;
	return $self->_pdf_fromhtml_module($input->to_string);
	#return $self->_pdf_webkit_module($input->to_string);
}

# user login formular
sub login {
	my $self = shift;
	my $name = $self->param('name');
	my $pass = $self->param('pass');
	my $from = $self->param('from');
	$from = url_for('/') unless defined $from;

	# Render template "homepage/login.html.ep" with message
	# send login flash (later)
	unless ( defined $name ) {
		$self->stash( from_url => $from );
		$self->render();
		return;
	}
	$self->app->log->info("login called with $name / $pass");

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

	# user i stored in session and send back to "from" if set
	$self->app->log->info("login auth user $name success");
	$self->notify(success => 'Welcome ' . $self->current_user->fullname . '!');
	$self->app->log->info("login auth ok - shall redirect? $from");
	$from = '/' unless defined $from;
	$self->redirect_to($from);
}

sub logout {
	my $self = shift;
	$self->session( expires => 1 );
	$self->notify( success => 'Goodbye' );
	$self->redirect_to('/');
}


sub _pdf_fromhtml_module {
	my $self = shift;
	my $input = shift;
	my $pdf = PDF::FromHTML->new( encoding => 'utf-8' );
	
	# load from a scalar reference:
	$pdf->load_file(\$input);
	# Perform the actual conversion:
	$pdf->convert(
		FontUnicode => 'Arial',
	    Font        => 'Arial',
	    PageSize    => 'A4',
	    LineHeight  => 11,
	    Landscape   => 0,
	);
	 
	# write to a scalar reference:
	my $output;
	return $pdf->write_file(\$output);
}

sub _pdf_webkit_module {
	my $self = shift;
	my $input = shift;
	my $pdf = PDF::WebKit->new( \$input,
			page_size => 'A4', 
			orientation => 'Portrait',
			encoding => 'utf-8' );
	my $output = $pdf->to_pdf;
	return $output;
}


1;

#

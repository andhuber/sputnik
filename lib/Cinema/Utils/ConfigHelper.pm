package Cinema::Utils::ConfigHelper;

use strict;
use warnings;
use File::Copy;
use JSON;
use Mojo::Util qw(decode encode);

# get anonymous hasref with default configuration if nothing other can be found
sub get_default_config() {
	return {
		db => {
			driver		=> 'dbi:mysql',
			host		=> 'localhost',
			database	=> 'sputnik',
			username	=> undef,
			password	=> undef,
			options		=> { mysql_enable_utf8 => 1 },
		},
		secrets			=> [],
		upload_path		=> 'files/upload/',
		extra_static_paths	=> ['static'],
		thumbs => { 
			image_max_width => 200, 
			image_max_heigth => 200 
		},
		program => { 
			use_fixed_week_day => 1, 
			fix_week_day_number => 4,
			nav_program_days => 4, 
			edit_preview_days => 12,
			image_cache_max_age => 86400,
			tickets_in_movie_detail => 1 
		},
		news => { max_published => 10 },
		cms => { 
			image_cache_max_age => 86400, 
			page_start => '/', 
			page_impressum => '/contact'
		},
		tickets => { shopUrl => 'https://www.kinoheld.de/Kino-Berlin/Sputnik Kino/?mode=widget&target=self&rb=1&showId={showId}' }
	}
}


sub write_config_file {
	my $app = shift;
	
	my $cfg_file = $app->config_file.'.tmp$';
	my $json_str = JSON->new->utf8(1)->pretty(1)->encode($app->config);
	open my $fh, ">", $cfg_file;
	print $fh $json_str;
	close $fh;

	move($cfg_file, $app->config_file) or return 0;
	signal_reload_to_parent($app);
	return 1;
}


sub signal_reload_to_parent {
	my $app = shift;
	my $ppid = getppid();
	# check if where are on hypnotoad or morbo
	# in-app reload via signals only supported on hypnotoad
	# $ENV{HYPNOTOAD_PID} was initial ppid - can be changed through reloads
	if ( $ENV{HYPNOTOAD_EXE} ) {
		$app->log->info( "Starting hot deployment for Hypnotoad server $ppid" );
		kill 'USR2', $ppid;
	}
}


1;
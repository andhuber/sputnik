package Cinema::Utils::ConfigHelper;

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
		thumbs => { image_max_width => 200, image_max_heigth => 200 },
		program => { use_fixed_week_day => 1, fix_week_day_number => 4, 
			edit_preview_days => 12 },
		news => { max_published => 10 }
	}
}


sub read_config_file {
	
}

sub write_config_file {
	
}


1;
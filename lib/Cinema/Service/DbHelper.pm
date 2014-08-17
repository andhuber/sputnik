package Cinema::Service::DbHelper;

use DBIx::Custom;

sub get_db_handle() {
	my $self = shift;
	my $config = shift;
	$config = get_default_config() unless $config;
	my $dbi = shift;
	
	unless ( defined $dbi ) {
		$dbi = DBIx::Custom->connect(
			dsn => $config->{'db_dsn'},
			user => $config->{'db_user'},
			password => $config->{'db_password'},
			option => {mysql_enable_utf8 => 1} );
		my $dbiopt = $dbi->default_option;
		$dbiopt->{'PrintError'} = 1;
		$dbiopt->{'RaiseError'} = 0;
		
		$dbi->dbi_option( $dbiopt );
		$dbi->include_model('DbModel');
		#dbi->include_model('Cinema::DbModel');
	}
	return $dbi;
}

sub get_default_config {
	my $cfg = {db_dsn => "dbi:mysql:dbname=sputnik",
			db_user => 'sputnik',
			db_password => 'GGhhJJkk',
	};
	return $cfg;
}

1;
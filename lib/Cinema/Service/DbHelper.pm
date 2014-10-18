package Cinema::Service::DbHelper;

use DBIx::Custom;

sub get_db_handle {
	my $config = shift;
	my $dbi = shift;
	
	unless ( defined $dbi ) {
		$dbi = DBIx::Custom->connect(
			dsn => $config->{'db_dsn'},
			user => $config->{'db_user'},
			password => $config->{'db_password'},
			option => $config->{'db_options'},
			connector => 1 );
		my $dbiopt = $dbi->default_option;
		$dbiopt->{'PrintError'} = 1;
		$dbiopt->{'RaiseError'} = 0;
		
		# TODO change to 'fixup' as default, only inserts with 'ping'
		$dbi->connector->mode('ping');	# possible: fixup (fastest), ping (safe+slower)
		$dbi->dbi_option( $dbiopt );
		$dbi->include_model('DbModel');
		#dbi->include_model('Cinema::DbModel');
	}
	return $dbi;
}

1;
package Cinema::Utils::DbHelper;

use strict;
use warnings;
use DBIx::Custom;

our @EXPORT_OK = ( "get_db_handle" );

sub get_db_handle {
	my $config = shift;
	my $dbi = shift;
	
	unless ( defined $dbi ) {
		my $dsn = $config->{'db'}->{'driver'} 
			.':database='. $config->{'db'}->{'database'}
			.';host='. $config->{'db'}->{'host'};
		$dbi = DBIx::Custom->connect(
			dsn => $dsn,
			user => $config->{'db'}->{'user'},
			password => $config->{'db'}->{'password'},
			option => $config->{'db'}->{'options'},
			connector => 1 );
		my $dbiopt = $dbi->default_option;
		$dbiopt->{'PrintError'} = 1;
		$dbiopt->{'RaiseError'} = 0;
		
		# TODO change to 'fixup' as default, only inserts with 'ping'
		$dbi->connector->mode('ping');	# possible: fixup (fastest), ping (safe+slower)
		$dbi->default_option( $dbiopt );
		$dbi->include_model('DbModel');
		#dbi->include_model('Cinema::DbModel');
	}
	return $dbi;
}


1;
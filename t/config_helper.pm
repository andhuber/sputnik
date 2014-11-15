package config_helper;

use JSON qw( from_json ); 
use File::Basename qw( dirname );
use Cinema::Utils::DbHelper;

sub get_config() {
	my $json_cfg; 
	my $json_file = dirname(__FILE__).'/../lib/Cinema/config.json';
	open(my $fh, '<:encoding(UTF-8)', $json_file) or die "Could not open file '$json_file' $!";
	while (<$fh>) { $json_cfg .= $_; }
	close $fh;

	return from_json( $json_cfg );
} 

sub get_dbi {
	my $config = shift;
	return Cinema::Utils::DbHelper::get_db_handle( $config );
}

sub get_dbi_and_config() {
	my $config = get_config();
	return get_dbi( $config );
}

1;
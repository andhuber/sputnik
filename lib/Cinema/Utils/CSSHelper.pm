package Cinema::Utils::CSSHelper;

use strict;
use parent ("Exporter");

our @EXPORT_OK = ('css_class_for_movie_version', 'has_non_german_version');

sub css_class_for_movie_version {
	my $version_string = shift;
	if ( $version_string =~ /omu/i ) {
		return 'language-omu';
	}
	elsif ( $version_string =~ /englut/i ) {
		return 'language-omeu';
	}
	elsif ( $version_string =~ /omeu/i ) {
		return 'language-omeu';
	}
	elsif ( $version_string =~ /ov/i ) {
		return 'language-ov';
	}
	return '';
}

sub has_non_german_version {
	foreach(@_) {
		if ( $_->version =~ /^o/i ) {
			return 1;
		}
	}
	return 0;
}


return 1;
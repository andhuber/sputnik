#!/usr/bin/perl

use CGI;
use CGI::Carp qw(fatalsToBrowser);

my $cgi = new CGI;
print $cgi->header('text/plain'). $cgi->start_html();
get_extutils_installed();
get_find_modules();
print $cgi->end_html();

sub get_extutils_installed {
	use ExtUtils::Installed;
	my $Inst = ExtUtils::Installed->new();
	my @Modules = $Inst->modules();
	print $cgi->h2("Current List of Installed PERL Modules:\n");
	foreach my $mod(@Modules){
		print $cgi->p("$mod\n");
	}
}


sub get_find_modules {
	print $cgi->h2("\nInstalled PERL Modules with 'find':\n");
	system('find -L `perl -e \'{print join $/, grep {/[^.]/} @INC}\'` -name *pm 2>/dev/null');
}
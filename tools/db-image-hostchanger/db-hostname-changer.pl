#!/usr/bin/perl
use strict;
use warnings FATAL => 'all';
use v5.10; # for say() function
binmode STDOUT, ":utf8";
use utf8;

use File::Spec::Functions qw(rel2abs);
use File::Basename;
use DBI;
use DBD::mysql;
use JSON;

my $configFile = '../../lib/Cinema/config.json';
my $oldHost = 'sputnik.trilobyte-se.de';
my $newHost = 'www.sputnik-kino.com';

chdir dirname(rel2abs($0));

# read website config file for db connection parameter
my $json;
{
    local $/; #Enable 'slurp' mode
    open my $fh, "<", $configFile or die "Could not open config file: $configFile";
    $json = <$fh>;
    close $fh;
}
my $cfg = decode_json($json);

# connect to db and prepare our statments
my $dbh = DBI->connect($cfg->{db}->{driver}.':database='.$cfg->{db}->{database}.';host='.$cfg->{db}->{host},
    $cfg->{db}->{user}, $cfg->{db}->{password}) or die "Could not connect to database: $DBI::errstr";
$dbh->{PrintError} = 0;    # attributes
$dbh->{RaiseError} = 1;
$dbh->{AutoCommit} = 0;

my $sth = $dbh->prepare("SELECT id, body, body_markdown FROM pages WHERE body like ? OR body_markdown like ?");
my $sth2 = $dbh->prepare("UPDATE pages SET body=?, body_markdown=? WHERE id=?");

# now execute select and update all pages found with the 'newHost' hostname in one transaction
$sth->execute("%$oldHost%", "%$oldHost%") or die "Could not select from database: $sth->errstr";
my @row;
while ( @row = $sth->fetchrow_array() )  {
    # replace host name
    my $body = $row[1];
    my $body_md = $row[2];
    $body =~ s/$oldHost/$newHost/gi;
    $body_md =~ s/$oldHost/$newHost/gi;

    $sth2->execute($body, $body_md, $row[0]) or say "update of id $row[0] failed with $sth2->errstr";
}

# commit transaction with all updates or rollback if an error occured
$dbh->rollback () if $@;   # rollback if transaction failed
$dbh->{AutoCommit} = 1;    # restore auto-commit mode - implicit commit for open trx

$dbh->disconnect();
#say "All cms opages converted!";

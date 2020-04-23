use strict;
use warnings;

use 5.18.0;
use Module::Build;

my $builder = Module::Build->new(
  module_name => 'Cinema::Site',
  dist_author => 'Stefan Seide',
  license => 'perl',
  dist_abstract => 'website for cinemas',

  requires => {
    'perl' => '5.18.0',
    'Moose' => 0,
    'TryCatch' => 0,
    'Mojolicious' => '>= 7.70',
    'Mojolicious::Plugin::Memorize' => 0,
    'Mojolicious::Plugin::Notifications' => '1.0',
    'Mojolicious::Plugin::Authentication' => '1.32',
    'Mojolicious::Plugin::Mail' => '1.3',
    # not working with current mojolicious
    #'Mojolicious::Plugin::SizeLimit' => 0,
    'Validator::Custom' => '1.0201',
    'DBD::mysql' => 0,
    'DBI' => 0,
    'DBIx::Connector' => '0.56',
    'DBIx::Custom' => '0.41',
    'EV' => '>= 4.0',
    'IO::Socket::IP' => 0,
    'IO::Socket::Socks' => 0,
    # optional for ssl support
    #'IO::Socket::SSL' => 0,
    'Crypt::Eksblowfish::Bcrypt' => 0,
    'Term::Prompt' => 0,
    'File::ShareDir' => 0,
    'File::Copy::Recursive' => 0,
    'File::Next' => 0,
    'List::Util' => 0,
    'String::Util' => '1.23',
    'DateTime::Format::DateParse' => '0.05',
    'DateTime::TimeZone' => 0,
    'DateTime::TimeZone::SystemV' => 0,
    'DateTime::TimeZone::Tzfile' => 0,
    'HTML::Escape' => 0,
    'HTML::Restrict' => '2.2.2',
    'HTML::Strip' => '2.10',
    'HTML::Tidy' => 0,
    'Email::Valid' => '0.190',
    'Authen::SASL' => '2.15',
    'MIME::Base64' => 0,
    'Net::DNS' => 0,
    # add non-blocking dns
    'Net::DNS::Native' => '>= 0.15',
    'Image::Info' => '1.36',
    'Imager' => 0,
    'JSON' => 0,
    'PDF::FromHTML' => 0,
    #'PDF::WebKit' => 0,
    'UUID::Tiny' => '1.04',
    'XML::Parser' => 0
  },
  configure_requires => {
    'Module::Build' => 0.38,
  },
  build_requires => {
  	# perl side of intellij debugger of perl (camelcade) plugin
  	# useless with eclipse epic or other tools
  	'Devel::Camelcadedb' => '1.6.1.2'
  },

  share_dir => 'files',

  meta_merge => {
    resources  => {
      repository => "https://git.trilobyte-se.de/git/kino/sputnik-website.git",
      bugtracker => "https://redmine.trilobyte-se.de/projects/sputnik-website/issues",
    },
    no_index => {
      file      => [ 'README.pod', 'README' ],
    },
  }
);

$builder->create_build_script;


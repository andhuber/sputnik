use strict;
use warnings;

use 5.10.1;
use Module::Build;

my $builder = Module::Build->new(
  module_name => 'Cinema::Site',
  dist_author => 'Stefan Seide',
  license => 'perl',
  dist_abstract => 'website for cinemas',
  
  requires => {
    'perl' => '5.10.1',
    'Moose' => 0,
    'TryCatch' => 0,
    'Mojolicious' => '5.14',  # secrets min version 
    'Mojolicious::Plugin::Memorize' => 0,
    'Mojolicious::Plugin::Notifications::Humane' => '0.07',
    'Mojolicious::Plugin::Authentication' => '1.26',
    'DBI' => 0,
    'DBD::mysql' => 0,
    'EV' => 0,
    'IO::Socket::IP' => 0,
    'IO::Socket::Socks' => 0,
    # optional for ssl support
    #'IO::Socket::SSL' => 0,
    'DBIx::Connector' => 0,
    'DBIx::Custom' => 0,
    'Crypt::Eksblowfish::Bcrypt' => 0,
    'Term::Prompt' => 0,
    'File::ShareDir' => 0,
    'File::Copy::Recursive' => 0,
    'File::Next' => 0,
    'List::Util' => 0,
    'String::Util' => 0, 
    'DateTime::Format::DateParse' => 0,
    'HTML::Restrict' => 0,
    'Image::Info' => 0,
    'Imager' => 0,
    'JSON' => 0,
    'PDF::FromHTML' => 0,
    #'PDF::WebKit' => 0
  },
  configure_requires => {
    'Module::Build' => 0.38,
  },

  share_dir => 'lib/Cinema/Site/files',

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


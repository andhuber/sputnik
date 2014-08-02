package Cinema::Service::UserService;

use TryCatch;
use Moose; #does use strict; use warnings; for you
use DBIx::Custom;
use DbModel::news;
use Cinema::Domain::User;
use namespace::autoclean; 

has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() }, );

sub __get_db_handle() {
	my $self = shift;
	if ( ! defined $self->dbi ) {
		$self->dbi( DBIx::Custom->connect(
			dsn => "dbi:mysql:dbname=sputnik",
			user => 'sputnik',
			password => 'GGhhJJkk',
			option => {mysql_enable_utf8 => 1} ));
		my $dbiopt = $self->dbi->default_option;
		$dbiopt->{'PrintError'} = 1;
		$dbiopt->{'RaiseError'} = 0;
		
		$self->dbi->dbi_option( $dbiopt );
		$self->dbi->include_model('DbModel');
		#$self->dbi->include_model('Cinema::DbModel');
	}
	return $self->dbi;
}


sub list {
	my $self = shift;
	my $result = $self->dbi->model('users')->select();
	my @userList;
	
	# get result as an hash and store into user object
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $user = Cinema::Domain::User->new($row);
		push @userList, $user;
	}
	return @userList;
} 

# get user either by user_id or by login name
# call method with get(user_id => 5) or get(login => 'blah')
sub get {
	my $self = shift;
	my %args = @_;
	return undef unless %args;

	my $result;	
	if ( defined $args{'login'} ) {
		$result = $self->dbi->model('users')->select( 
				where => { login => $args{'login'} } );
	}
	elsif ( defined $args{'user_id'} ) {
		$result = $self->dbi->model('users')->select( 
				where => { user_id => $args{'user_id'} } );
	}
	else {
		return undef;
	}
	
	my $row;
	if ( $row = $result->fetch_hash ) {
		# short version - 'cause class attributes are same as table columns
		my $user = Cinema::Domain::User->new($row);
		
		# long version if renaming needed
#		my $user = Cinema::Domain::User->new(
#			user_id => $row->{'user_id'},
#			login => $row->{'login'},
#			fullname => $row->{'fullname'},
#			password => $row->{'password'},
#			is_author => $row->{'is_author'},
#			is_admin => $row->{'is_admin'}
#		);
		
		return $user;
	}
	return undef;
} 


sub auth_login {
	my $self = shift;
	my $login = shift;
	my $pw = shift;
	
	my $result = $self->dbi->model('users')->select( 
			where => { login => $login } );
	
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $user = Cinema::Domain::User->new( $row );
		return $user if ( $user->compare_password($pw) );
	}
	return undef;
} 

sub count {
	my $self = shift;
	my $result = $self->dbi->model('users')->count();
	return $result;
} 

sub create {
	my $self = shift;
	my $user = shift;
	my $last_id = 0;

	try {
		my $result = $self->dbi->model('users')->insert(
			{ 	login => $user->login,
				password => $user->password,
				fullname => $user->fullname,
				is_author => $user->is_author,
				is_admin => $user->is_admin,
				
			}
		);
		# get generated user id and return + save into user object
		$last_id = $self->dbi->select('last_insert_id()')->value;
		$user->user_id($last_id);
	} 
	catch ($err) {
		# error in $_
		warn "caught error: $err";
	}
	return $last_id;
} 

sub delete {
	my $self = shift;
	my $user_id = shift;
	return 0 unless defined $user_id;
	
	my $count = $self->count();
	return 0 if ( $count <= 1 );
	
	my $result = $self->dbi->model('users')->delete( id => $user_id );
	return 1;
} 

sub change_password {
	my $self = shift;
	my $user = shift;

	my $result = $self->dbi->model('users')->update(
			{ password => $user->password },
			where => { user_id => $user->user_id } 
	);
	return 1;	
} 


$ENV{DBIX_CUSTOM_DEBUG} = 1;

__PACKAGE__->meta->make_immutable;
no Moose;
1;
package Cinema::Service::UserService;
#use Cinema::DbModel::news;
use DbModel::news;
use DBIx::Custom;
use Cinema::Domain::User;

sub __get_db_handle() {
	my $dbi = DBIx::Custom->connect(
			dsn => "dbi:mysql:dbname=sputnik",
			user => 'sputnik',
			password => 'GGhhJJkk',
			option => {mysql_enable_utf8 => 1} );
	return $dbi;
}


sub list {
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->select();
	my @userList;
	
	# get result as an hash and store into user object
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $user = Cinema::Domain::User->new(
			user_id => $row->{'id'},
			login => $row->{'id'},
			fullname => $row->{'fullname'},
			password => $row->{'password'},
			is_author => $row->{'is_author'},
			is_admin => $row->{'is_admin'}
		);
		push @userList, $user;
	}
	return @userList;
} 

# get user either by user_id or by login name
# call method with get(user_id => 5) or get(login => 'blah')
sub get {
	my $self = shift;
	return undef unless ((scalar @_) == 2);

	my $result;	
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');

	if ( $_[0] eq 'login' ) {
		$result = $dbi->model('users')->select( 
				where => { login => $_[2] } );
	}
	else {
		$result = $dbi->model('users')->select( 
				where => { user_id => $_[2] } );
	}
	
	my $row;
	if ( $row = $result->fetch_hash ) {
		my $user = Cinema::Domain::User->new(
			user_id => $row->{'id'},
			login => $row->{'id'},
			fullname => $row->{'fullname'},
			password => $row->{'password'},
			is_author => $row->{'is_author'},
			is_admin => $row->{'is_admin'}
		);
		
		return $user;
	}
	return undef;
} 


sub auth_login {
	my $self = shift;
	my $login = shift;
	my $pw = shift;
	my $dbi = __get_db_handle();
	
	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->select( 
			where => { login => $login } );
	
	my $row;
	while ( $row = $result->fetch_hash ) {
		my $user = Cinema::Domain::User->new(
			user_id => $row->{'id'},
			login => $row->{'id'},
			fullname => $row->{'fullname'},
			password => $row->{'password'},
			is_author => $row->{'is_author'},
			is_admin => $row->{'is_admin'}
		);
		
		return $user if ( $user->compare_passwords($pw) );
	}
	return undef;
} 

sub count {
	my $dbi = __get_db_handle();
	#$dbi->include_model('Cinema::DbModel');
	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->count();
	
	my $row;
	if ( $row = $result->fetch ) {
		return $row->[0];
	}
	return 0;
} 

sub create {
	my $self = shift;
	my $user = shift;
	my $dbi = __get_db_handle();

	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->insert(
		{ user_id => $user->user_id,
			login => $user->login,
			password => $user->password,
			
		}
	);
	my @userList;
	
	# get result as an hash
	my $row;
	while ( $row = $result->fetch_hash ) {
		#print "ID $row->{'id'}: $row->{'title'} / $row->{'author'}\n";
		#print "  Time: $row->{'created_time'} / $row->{'modified_time'}\n";
		#print "  $row->{'body'}\n\n";
		push @userList, $row;
	}
	return @userList;
} 

sub delete {
	my $self = shift;
	my $user_id = shift;
	return unless defined $user_id;
	
	my $count = count();
	return 0 if ( $count <= 1 );
	
	my $dbi = __get_db_handle();
	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->delete( id => $user_id );
	return 1;
} 

sub change_password {
	my $self = shift;
	my $user = shift;
	my $dbi = __get_db_handle();

	$dbi->include_model('DbModel');
	$result = $dbi->model('users')->update(
			{ password => $user->passsword },
			where => { user_id => $user->user_id } 
	);
	return 1;	
} 


$ENV{DBIX_CUSTOM_DEBUG} = 1;
1;
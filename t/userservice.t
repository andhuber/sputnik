use Test::More tests => 21;
use config_helper;
;

use_ok( 'Cinema::Domain::User' );
use_ok( 'Cinema::Service::UserService' );

my $dbi = config_helper::get_dbi_and_config();
my $srv = new Cinema::Service::UserService(dbi => $dbi);
ok( $srv, "new service object created" );
ok( $srv->dbi, "service has dbi handle");

# insert a admin user
my $user = new Cinema::Domain::User(login=>'testadmin', fullname=>'Test Admin', is_author=>1, is_admin=>1);
$user->set_new_password('blah');
my $resUser = $srv->create($user);
isnt( $resUser, 0, 'new admin user created');
is( $resUser, $user->user_id, '$user->user_id is set and equal return value');


# insert this user again -> Exception on mysql, return 0
my $resUser2 = $srv->create($user);
is( $resUser2, 0, 'create user failed ok - duplicate entry');


# insert a normal user
my $user2 = new Cinema::Domain::User(login=>'testuser', fullname=>'Test User');
$user2->set_new_password('blub');
my $resUser3 = $srv->create($user2);
isnt( $resUser3, 0, 'new normal user created');
is( $resUser3, $user2->user_id, '$user->user_id is set and equal return value');


# check user count - created 2 (+already existing ones)
my $count = $srv->count();
ok( $count >= 2, "check user count");


# delete a normal user
my $resDelete = $srv->delete($resUser3);
ok( $resDelete, "user $resUser3 deleted");


# get user by login
$getUser = $srv->get(login=>'testadmin');
isnt( $getUser, undef, 'get user by login' );
# cannot get attribute on undef - exeption with exit, therefor unless clause (error counted above)
is( $getUser->login, 'testadmin', 'correct user found for login' ) unless $getUser;

# get user by user_id
$getUser2 = $srv->get(user_id=> $getUser->user_id);
isnt( $getUser2, undef, 'get user by user_id' );
is( $getUser->user_id, $getUser2->user_id, 'correct user found for id' ) unless $getUser && $getUser2;


# authenticate user
my $auth_ok = $srv->auth_login('testadmin', 'blah');
ok( $auth_ok, 'password check when pass ok');

$auth_ok = $srv->auth_login('testadmin', 'dsgff');
ok( ! $auth_ok, 'password check when pass false');

$auth_ok = $srv->auth_login('testadmin');
ok( ! $auth_ok, 'password check when pass undef');

# change password:
$user2 = $srv->get(login=>'testadmin');
$user2->set_new_password('blubber');
my $change_ok = $srv->change_password($user2);
ok( $change_ok, 'password changed');
# ... now get user again and ceck pw
my $user3 = $srv->get(login=>'testadmin');
ok( $user3, 'get user after password change ok');
is( $user2->password, $user3->password, 'new password really set in database' );


# list all user
my @result = $srv->list();
isnt( @result, undef, 'user list defined' );
ok( (scalar @result) > 0, 'user list not empty' );


done_testing();

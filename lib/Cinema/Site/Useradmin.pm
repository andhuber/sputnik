package Cinema::Site::Useradmin;
use Mojo::Base 'Mojolicious::Controller';
use Cinema::Service::UserService;
use String::Util qw(trim);


sub list_user {
	my $self = shift;
	$self->abort(401) unless $self->current_user->is_admin();
  
	my @user_list = $self->app->userService->list();
	$self->stash(list => \@user_list);
	$self->app->log->info("edit called, rendering user list for admin");
	$self->render();
}

sub get_user {
	my $self = shift;
    $self->abort(401) unless $self->current_user->is_admin();
	my $user = undef;
	my $id = $self->param('id');
    if ( defined $id ) {
		$user = $self->app->userService->get(user_id => $id);
    }
	return $self->render(json => {text=>'not found'}, status => 404) unless defined ($user);

	$self->app->log->info("editUser called, rendering user with id " . $id);
	$self->render(json => $user );
}

sub create_user {
	my $self = shift;
    $self->abort(401) unless $self->current_user->is_admin();
	my $jsondata = $self->req->json;

	if ( ! defined $jsondata->{'login'} ) {
		return $self->render(json => "required login missing", status => 400);
	}
	
	$self->app->log->info("createUser called, new user with login " . $jsondata->{'login'});
	# check if this login already exists
	my $checkUser = $self->app->userService->get(login => $jsondata->{'login'});
	if ( defined $checkUser ) {
		return $self->render(json => "duplicate entry, login already exists", status => 409);
	}
	
	# this constructor does not encrypt the new password set from client
	# do it manually 
	my $user = new Cinema::Domain::User($jsondata);
	$user->set_new_password($user->password);
	my $ret = $self->app->userService->create($user);	
	
	if(defined $user && $ret != -1) {
		$self->app->log->info("createUser success: " . $user->user_id . "/" . $user->login);
		$self->render(json => $user );
	} else {
		$self->render(text => "duplicate key entry", status => 409);
	}
}


sub edit_user {
	my $self = shift;
    $self->abort(401) unless $self->current_user->is_admin();
    
	my $id = $self->param('id');
	return $self->render(json => "item not found", status => 404) unless defined ($id);

	my $jsondata = $self->req->json;
	# do not allow current_user to remove its admin flag
	if ( $self->current_user->user_id == $id ) {
		$jsondata->{'is_admin'} = 1;
	}
		
	$self->app->log->info("editUser called, editing user with id " . $id);
	my $dbUser = $self->app->userService->get(user_id => $id);
	return $self->render(json => "item not found", status => 404) unless defined ($dbUser);

	if ( defined $jsondata->{'login'} && $dbUser->login ne $jsondata->{'login'} ) {
		# check if this login already exists
		my $checkUser = $self->app->userService->get(login => $jsondata->{'login'});
		if ( defined $checkUser ) {
			return $self->render(json => "item not found", status => 404) unless defined ($dbUser);
		}
	}
	if ( defined $jsondata->{'fullname'} ) {
		$dbUser->fullname( $jsondata->{'fullname'} );
	}
	if ( defined $jsondata->{'is_admin'} ) {
		$dbUser->is_admin( $jsondata->{'is_admin'} );
	}
	if ( defined $jsondata->{'is_author'} ) {
		$dbUser->is_author( $jsondata->{'is_author'} );
	}
	
	my $ret = $self->app->userService->edit($dbUser);
	
	if ( $ret ) {
		# on succes return new/updated user object for gui updates
		$self->render(json => $dbUser);		
	}
	else {
		$self->render(json => 'error', status=> 500);
	}
	
}


sub edit_password {
	my $self = shift;
    $self->abort(401) unless $self->current_user->is_admin();
    
    my $user = undef;
	my $id = $self->param('id');
	if ( defined $id ) {
		$user = $self->app->userService->get(user_id => $id);
	}
	return $self->render(json => "item not found", status => 404) unless defined ($user);

	my $pw = trim($self->param('password'));
	$pw = undef if ( !defined $pw || length($pw) == 0 );
	return $self->render(json => "password missing or empty", status => 422) unless defined ($pw);
	
	$user->set_new_password( $pw );
	my $ret = $self->app->userService->change_password( $user );
	
	if ( $ret ) {
		return $self->render(json => 'password changed');
	}
	else {
		return $self->render(json => 'password change failed', status => 500);
	}
}


sub delete_user {
	my $self = shift;
    $self->abort(401) unless $self->current_user->is_admin();

	my $id = $self->param('id');
	return $self->render(json => "item not found", status => 404) unless defined ($id);
	return $self->render(json => "cannot delete yourself", status => 400) unless ($id != $self->current_user->user_id);
	
	my $ret = $self->app->userService->delete($id);
	if ( $ret ) {
		$self->render(json => 'ok', status=> 200);
	}
	else {
		$self->render(json => 'error', status=> 500);
	}
}


1;
#
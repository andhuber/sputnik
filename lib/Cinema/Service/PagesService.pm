package Cinema::Service::PagesService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you
use DBIx::Custom;

use Cinema::Service::DbHelper;
use Cinema::Domain::NewsEntry;
use namespace::autoclean; 
use DateTime;
use TryCatch;

has dbi => ( is => 'rw', isa => 'Item', required => 0, 
				default => sub { shift->__get_db_handle() }, );

sub __get_db_handle() {
	my $self = shift;
	if ( ! defined $self->dbi ) {
		$self->dbi( Cinema::Service::DbHelper::get_db_handle() );
	}
	return $self->dbi;
}

# do not touch - needed in pages#show / Site.pm for routing
sub getByUrl {
	my $self = shift;
	my $url = shift;
	my $where = $self->dbi->where;
	$where->clause("url='/" . $url ."'");
	
	my $result = $self->dbi->model('pages')->select(where => $where);
	my $row = $result->fetch_hash_one;

	return $row;
}

sub getById {
	my $self = shift;
	my $id = shift;
	my $result = $self->dbi->model('pages')->select(where => {id => $id} );
	return $result->fetch_hash_one;
}

sub findIdByOrder {
	my $self = shift;
	my $order = shift;
	my $result = $self->dbi->model('displayorder')->select(where => {displayorder => $order});
	return $result->fetch_hash_one->{"page_id"};
}

sub findOrderById {
	my $self = shift;
	my $id = shift;
	my $result = $self->dbi->model('displayorder')->select(where => {page_id => $id});
	return $result->fetch_hash_one->{"displayorder"};
}

sub sortedList {
	my $self = shift;
	my $maxCount = ~0;
	if ( (scalar @_) == 2 ) {
		$maxCount = $_[1] + 1;
	}
	my $result = $self->dbi->model('displayorder')->select(append => ' order by displayorder asc' );
	
	my @pagesList;
	
	# get result as a hash
	my $row;
	while ( (--$maxCount > 0) && ($row = $result->fetch_hash) ) {
		
		push @pagesList, $row;
	}
	return @pagesList;
}

sub updateOrder {
	my $self = shift;
	my $id = shift;
	my $order = shift;
	$self->dbi->update({displayorder => $order},
	    table => 'displayorder',
	    where => {page_id => $id}
	);
}

sub insert {
	my $self = shift;
	my $page = shift;
	my $title = $page->{"title"};
	my $url = $page->{"url"};
	my $body = $page->{"body"};
	my $body_markdown = $page->{"body_markdown"};
	my $last_id = 0;

	try {
		$self->dbi->insert({title => $title, url => $url, body => $body, body_markdown => $body_markdown},
		    table => 'pages');
		$last_id = $self->dbi->select('last_insert_id()')->value;
	}
	catch ($err) {
		# return error 409 on duplicate key entry
		my $msg = $err->{'message'};
		if (index($msg, 'Duplicate entry') != -1) {
			return -1;
		}
		warn "caught error: $err";
	}
	  
	# insert entry in displayorder table, default: at end of list   
	$self->assignOrder($last_id);
	
	return $last_id; 
}

sub assignOrder {
	my $self = shift;
	my $id = shift;
	my $entries = scalar $self->sortedList();
	
	$self->dbi->insert({displayorder => ++$entries, page_id => $id},
	    table => 'displayorder');
}

sub update {
	my $self = shift;
	my $id = shift;
	my $page = shift;
	my $title = $page->{"title"};
	my $url = $page->{"url"};
	my $body = $page->{"body"};
	my $body_markdown = $page->{"body_markdown"};
	
	$self->dbi->update({title => $title, url => $url, body => $body, body_markdown => $body_markdown},
	    table => 'pages',
	    where => {id => $id},
	);
}

sub delete_item {
	my $self = shift;
	my $id = shift;
	
	# update order before deleting a page
	my $order = $self->findOrderById($id);
	$self->updateOrderForAllItems($order);
	
	# delete page
	$self->dbi->delete(
    	table => 'pages',
    	where => {id => $id},
  );
}

sub publish {
	my $self = shift;
	my $id = shift;
	$self->dbi->update({published => 1},
	    table => 'pages',
	    where => {id => $id},
	);
}

sub unpublish {
	my $self = shift;
	my $id = shift;
	$self->dbi->update({published => 0},
	    table => 'pages',
	    where => {id => $id},
	);
}

sub updateOrderForAllItems {
	my $self = shift;
	my $order = shift;
	
	my $entries = scalar $self->sortedList();
	# move each item one up, starting with one below to-be-deleted item, ending with last item
	for(my $i = $order + 1; $i <= $entries; $i++) {
		my $loopId = $self->findIdByOrder($i);
		my $newOrder = $i;
		$newOrder--;
		$self->updateOrder($loopId, $newOrder);
	}
}

sub moveDown {
	my $self = shift;
	my $id = shift;
	
	# find out current position
	my $order = $self->findOrderById($id);
	
	my $entries = scalar $self->sortedList();
	my $newOrder = $order;
	
	# if item is not on last position
	if($order != $entries) {
		$newOrder++;
		
		# find item on position to be occupied
		my $otherId = $self->findIdByOrder($newOrder);
		
		# move item one down
		$self->updateOrder($id, $newOrder);
		
		# move other item one up
		$self->updateOrder($otherId, $order);
	} 
	else {
		# whatever needs doing here. error alert? aber so doof sind unsere user doch nicht :-)
	}
}
	
sub moveUp {
	my $self = shift;
	my $id = shift;
	
	# find out current position
	my $order = $self->findOrderById($id);
	my $newOrder = $order;
	
	# if item is not on first position
	if($order != 1) {
		$newOrder--;
		
		# find item on position to be occupied
		my $otherId = $self->findIdByOrder($newOrder);
		
		# move item one down
		$self->updateOrder($id, $newOrder);
		
		# move other item one up
		$self->updateOrder($otherId, $order);
	} 
	else {
		# whatever needs doing here. error alert? aber so doof sind unsere user doch nicht :-)
	}
}
	
# for possible drag & drop implementation, tested and works
sub moveToPos {
	my $self = shift;
	my $id = shift;
	my $pos = shift;
	my $order = $self->findOrderById($id);
	
	# case item goes up
	if($order > $pos) {
		# move each item one DOWN, starting with current position -1, ending with desired position
		for(my $i = $order - 1; $i >= $pos; $i--) {
			my $loopId = $self->findIdByOrder($i);
			my $newOrder = $i;
			$newOrder++;
			$self->updateOrder($loopId, $newOrder);
		}
	}
	# case item goes down
	elsif($order < $pos) {
		# move each item one UP, starting with desired position, ending with current position + 1
		for(my $i = $pos; $i > $order; $i--) {
			my $loopId = $self->findIdByOrder($i);
			my $newOrder = $i;
			$newOrder--;
			$self->updateOrder($loopId, $newOrder);
		}
	}
	# item goes to given position
	$self->updateOrder($id, $pos);
}


__PACKAGE__->meta->make_immutable;
no Moose;

1;
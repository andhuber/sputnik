package Cinema::Service::PagesService;

use DBIx::Custom;
use Moose; #does use strict; use warnings; for you

use namespace::autoclean; 
use DateTime;
use TryCatch;


has dbi => ( is => 'rw', isa => 'Item', required => 1 );

# constant to request the main menu for order/sorted list, default if nothing set 
has menu_main => ( is => 'ro', isa => 'Int', default => 1 );

# constant to request the footer menu for order/sorted list
has menu_footer => ( is => 'ro', isa => 'Int', default => 2 );

# constant to request all pages for order/sorted list
has menu_all => ( is => 'ro', isa => 'Int', default => 0 );


# do not touch - needed in pages#show / Site.pm for routing
# this method only returns published pages
sub getByUrl {
	my $self = shift;
	my $url = shift;
	$url = '/'.$url unless (index($url, '/') == 0);
	my $result = $self->dbi->model('pages')->select(where => { url => $url, published => 1});
	my $row = $result->fetch_hash_one;
	return $row;
}

sub getById {
	my $self = shift;
	my $id = shift;
	my $table = $self->dbi->model('pages');
	my $result = $table->select(where => {$table->primary_key => $id} );
	return $result->fetch_hash_one;
}

# find the id of an page within the menu of the given type for an given position
# param 1: class
# param 2: page id
# param 3: type of menu (menu_main, menu_footer)
sub findIdByOrder {
	my $self = shift;
	my $order = shift;
	my $menu_type = shift;
	
	my $where = $self->dbi->where;
	if ( $menu_type eq $self->menu_footer ) {
		$where->clause( 'order_footer = :order' );
	}
	else {
		$where->clause( 'order_main = :order' );
	}
	$where->params( {order => $order} );

	my $result = $self->dbi->model('displayorder')->select(where => $where);
	return $result->fetch_hash_one->{"page_id"};
}

# find the position of an page id within the menu of the given type
# param 1: class
# param 2: page id
# param 3: type of menu (menu_main, menu_footer)
sub findOrderById {
	my $self = shift;
	my $id = shift;
	my $menu_type = shift;

	my $result = $self->dbi->model('displayorder')->select(where => {page_id => $id});

	if ( $menu_type eq $self->menu_footer ) {
		return $result->fetch_hash_one->{"order_footer"};
	}
	else {
		return $result->fetch_hash_one->{'order_main'};
	}
}


sub main_menu() {
	my $self = shift;
	my @pages = $self->sortedList( $self->menu_main );
	my @list;
	
	for my $page (@pages) {
		if ($page->{'published'}) {
			if ($page->{'editable'}) {
				$page->{'url'} = '/show' . $page->{'url'};
			}
			push @list, $page;
		}
	}
	return @list;
	
}

# get the sorted list of all pages for an given menu
# param 1: class
# param 2: type of menu (menu_main, menu_footer)
# param 3: (optional) max number of entries in result list
sub sortedList {
	my $self = shift;
	my $menu_type = shift;
	my $maxCount = ~0;
	if ( (scalar @_) == 3 ) {
		$maxCount = $_[2] + 1;
	}

	my $table = $self->dbi->model('displayorder');
	my $append;
	my $where = $self->dbi->where;
	my $join = $table->join;
	if ( $menu_type eq $self->menu_all ) {
		$append = ' order by order_main asc';
		$join = $table->all_join
	}
	elsif ( $menu_type eq $self->menu_footer ) {
		$append = ' order by order_footer asc';
		$where->clause( 'order_footer > 0' );
	}
	else {
		$append = ' order by order_main asc';
		$where->clause( 'order_main > 0' );
	}
	my $result = $table->select( join => $join, append => $append, where => $where );
	
	
	# get result as a hash
	my @pagesList;
	my $row;
	while ( (--$maxCount > 0) && ($row = $result->fetch_hash) ) {
		
		push @pagesList, $row;
	}
	return @pagesList;
}

sub updateOrder {
	my $self = shift;
	my $id = shift;
	my $menu_type = shift;
	my $order = shift;
	
	my $upd_columns;
	if ( $menu_type eq $self->menu_footer ) {
		$upd_columns = {order_footer => $order}
	}
	else {
		$upd_columns = {order_main => $order}
	}
	
	$self->dbi->update( $upd_columns,
	    table => 'displayorder',
	    where => {page_id => $id}
	);
}

sub insert {
	my $self = shift;
	my $page = shift;
#	my $title = $page->{"title"};
#	my $url = $page->{"url"};
#	my $body = $page->{"body"};
#	my $body_markdown = $page->{"body_markdown"};
#	my $menu_main = $page->{'menu_main'};
	
	my $last_id = 0;

	try {
		$self->dbi->model('pages')->insert(
			{ title => $page->{"title"}, url => $page->{"url"}, body => $page->{"body"},
			  body_markdown => $page->{"body_markdown"} }
		);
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
	if ( defined $page->{'menu_main'} && $page->{'menu_main'} > 0 ) {
		$self->assignOrder($last_id, $self->menu_main);
	} 
	if ( defined $page->{'menu_footer'} && $page->{'menu_footer'} > 0 ) {
		$self->assignOrder($last_id, $self->menu_footer);
	} 
	
	return $last_id; 
}

sub assignOrder {
	my $self = shift;
	my $id = shift;
	my $menu_type = shift;
	my $entries = scalar $self->sortedList( $menu_type );

	my $table = $self->dbi->model('displayorder');
	my $result = $table->select(where => {page_id => $id});
	my $row = $result->fetch_hash_one;
	
	if ( defined $row ) {
		if ( $menu_type eq $self->menu_footer ) {
			$table->update({order_footer => ++$entries}, where => {page_id => $id});
		}
		else {
			$table->update({order_main => ++$entries}, where => {page_id => $id});
		}
	}
	else {
		if ( $menu_type eq $self->menu_footer ) {
			$table->insert({order_footer => ++$entries, page_id => $id});
		}
		else {
			$table->insert({order_main => ++$entries, page_id => $id});
		}
	}
}

sub update {
	my $self = shift;
	my $id = shift;
	my $page = shift;
	my $title = $page->{"title"};
	my $url = $page->{"url"};
	my $body = $page->{"body"};
	my $body_markdown = $page->{"body_markdown"};
	
	try {
		my $table = $self->dbi->model('pages');
		my $count = $table->update(
			{title => $title, url => $url, body => $body, body_markdown => $body_markdown},
	    	where => {$table->primary_key => $id},
			);
		return $count;
	}
	catch ($err){
		# return error 409 on duplicate key entry
		my $msg = $err->{'message'};
		if (index($msg, 'Duplicate entry') != -1) {
			return -1;
		}
		warn "caught error: $err";
	}
}

sub delete_item {
	my $self = shift;
	my $id = shift;
	
	# update order before deleting a page
	$self->delete_item_from_menu_order($id);
	
	# delete page
	my $table = $self->dbi->model('pages');
	$table->delete( where => {$table->primary_key => $id} );
}

sub publish {
	my $self = shift;
	my $id = shift;
	my $table = $self->dbi->model('pages');
	$table->update( {published => 1}, where => {$table->primary_key => $id} );
}

sub unpublish {
	my $self = shift;
	my $id = shift;
	my $table = $self->dbi->model('pages');
	$table->update( {published => 0}, where => {$table->primary_key => $id} );
}

sub delete_item_from_menu_order {
	my $self = shift;
	my $page_id = shift;

	my $table = $self->dbi->model('displayorder');
	$table->delete(where => {page_id => $page_id});
	$self->dbi->execute('call reorder_all_pages');
}

sub moveDown {
	my $self = shift;
	my $id = shift;
	my $menu_type = shift;
	
	# find out current position
	my $order = $self->findOrderById($id, $menu_type);
	
	my $entries = scalar $self->sortedList($menu_type);
	my $newOrder = $order;
	
	# if item is not on last position
	if($order != $entries) {
		$newOrder++;
		
		# find item on position to be occupied
		my $otherId = $self->findIdByOrder($newOrder, $menu_type);
		
		# move item one down
		$self->updateOrder($id, $menu_type, $newOrder);
		
		# move other item one up
		$self->updateOrder($otherId, $menu_type, $order);
	}
}
	
sub moveUp {
	my $self = shift;
	my $id = shift;
	my $menu_type = shift;
	
	# find out current position
	my $order = $self->findOrderById($id, $menu_type);
	my $newOrder = $order;
	
	# if item is not on first position
	if($order != 1) {
		$newOrder--;
		
		# find item on position to be occupied
		my $otherId = $self->findIdByOrder($newOrder, $menu_type);
		
		# move item one down
		$self->updateOrder($id, $menu_type, $newOrder);
		
		# move other item one up
		$self->updateOrder($otherId, $menu_type, $order);
	} 
}
	
# for possible drag & drop implementation, tested and works
sub moveToPos {
	my $self = shift;
	my $id = shift;
	my $menu_type;
	my $pos = shift;
	my $order = $self->findOrderById($id, $menu_type);
	
	# case item goes up
	if($order > $pos) {
		# move each item one DOWN, starting with current position -1, ending with desired position
		for(my $i = $order - 1; $i >= $pos; $i--) {
			my $loopId = $self->findIdByOrder($i, $menu_type);
			my $newOrder = $i;
			$newOrder++;
			$self->updateOrder($loopId, $menu_type, $newOrder);
		}
	}
	# case item goes down
	elsif($order < $pos) {
		# move each item one UP, starting with desired position, ending with current position + 1
		for(my $i = $pos; $i > $order; $i--) {
			my $loopId = $self->findIdByOrder($i, $menu_type);
			my $newOrder = $i;
			$newOrder--;
			$self->updateOrder($loopId, $menu_type, $newOrder);
		}
	}
	# item goes to given position
	$self->updateOrder($id, $menu_type, $pos);
}

# completly overwrite the entire menu order of the footer menu withe give page_id array
sub set_menu_footer {
	my $self = shift;
	my @new_list = @_;
	
	$self->dbi->update_all({order_footer => 0}, table => 'displayorder');
	
	my $table = $self->dbi->model('displayorder');
	my $count;
	my $i = 0;
	while ( $i < @new_list ) {
		$count = $table->update( {order_footer => $i+1}, where => {page_id => $new_list[$i]} );
			
		if ($count == 0) {
			$count = $table->insert( {order_footer => $i+1, page_id => $new_list[$i]} );
		}
		$i = $i + 1;
	}
	return $count;
}


__PACKAGE__->meta->make_immutable;
no Moose;

1;

=encoding utf8

=head1 NAME

PagesService - Data service to store / retrieve the diffrent CMS pages

=head1 SYNOPSIS

package MyApp;
use Cinema::Service::PagesService;
# Create - needs database object (DBIx::Custom)
my $pages = 
# Read
my $page1 = $pages->getByUrl('/start');
my $page2 = $pages->findOrderById(10);
# Update
$pages->update();
# Delete
$pages->delete_item(10);

=head1 DESCRIPTION

This service class stores the pages from the CMS and gives some methods
to modify or delete them. Pages contains the Name, URL to display at, 
texts in either Markdown or HTML syntax. Associated with the page informations
are their position within the menu structure in the site for ordering.

The page service is a Moose class.

=head1 ATTRIBUTES

=cut
package Cinema::Site::Homepage;
use Mojo::Base 'Mojolicious::Controller';

# This action will render the main index page
sub index {
	my $self = shift;
	my $page = $self->app->config->{'cms'}->{'page_start'};
	
	if ( defined $page ) {
		my $haspage = $self->app->pagesService->getByUrl($page);
		if ( defined $haspage ) {
			if ( $haspage->{'editable'} ) {
				$page = '/show'.$page;
			}
			return $self->redirect_to($page);
		}
	}
	
	# Fallback - Render template "homepage/index.html.ep" with message
	$self->stash( msg => '<h2>Willkommen im Sputnik!</h2><p>Zur ersten Konfiguration bitte als <a href="/members">Admin einloggen</a> und die Seiten konfigurieren' );
	return $self->render();
}


# This action will render the impressum page
sub impressum {
	my $self = shift;
	my $page = $self->app->config->{'cms'}->{'page_impressum'};
	
	if ( defined $page ) {
		my $haspage = $self->app->pagesService->getByUrl($page);
		if ( defined $haspage ) {
			if ( $haspage->{'editable'} ) {
				$page = '/show'.$page;
			}
			return $self->redirect_to($page);
		}
	}
	
	# Fallback - Render template "homepage/impressum.html.ep"
	$self->render();
}

1;

#

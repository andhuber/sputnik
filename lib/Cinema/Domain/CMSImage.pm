package Cinema::Domain::CMSImage;

use Moose; #does use strict; use warnings; for you
use Image::Info qw(image_type);
use Imager;

has id => ( is => 'rw', isa => 'Int', required => 1 );
has mimetype => ( is => 'rw', isa => 'Str', required => 1 );
has image  => ( is => 'rw', isa => 'Item', required => 1 );

sub scale {
	my $self = shift;
	my $width = shift;
	my $height = shift;
	
	# Imager needs type without "image/" part...
	my $type = $self->mimetype;
	$type =~ s/.+\/(.+)/$1/;
	my $thumb = Imager->new(data => $self->image, type => $type );
	my $prev_height = $thumb->getheight;
	my $prev_width = $thumb->getwidth;
	my $img_altered = 0;
	my $orient = 'P'; #default
    if ($prev_height < $prev_width){
        $orient = 'L';
    }
	# resize to max 200x200
	if ( $orient eq 'P' && $prev_height > $height ) {
		$thumb = $thumb->scale( ypixels=>$height );
		$img_altered = 1;
	}
	elsif ( $orient eq 'L' && $prev_width > $width ) {
		$thumb = $thumb->scale( xpixels=>$width );
		$img_altered = 1;
	}
	# write back into image hash
	if ( $img_altered ) {
		my $new_data;
		$thumb->write( data => \$new_data, type => $type );
		$self->image($new_data)
	}
}


no Moose;
__PACKAGE__->meta->make_immutable;
1;
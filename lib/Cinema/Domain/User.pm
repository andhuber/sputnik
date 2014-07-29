package Cinema::Domain::User;

use Moose; #does use strict; use warnings; for you
use Crypt::Eksblowfish::Bcrypt qw(bcrypt en_base64);

has user_id => ( is => 'ro', isa => 'Int', required => 1 );
has login => ( is => 'rw', isa => 'Str', required => 1 );
has fullname  => ( is => 'rw', isa => 'Str' );
has password => ( is => 'rw', isa => 'Str' );
has is_author => ( is => 'rw', isa => 'Bool', default => 0 );
has is_admin => ( is => 'rw', isa => 'Bool', default => 0 );


sub set_new_password {
    my $self = shift;
    my $pw = shift;
    $pw = $self->_crypt_password( $pw );
    $self->set_password($pw);
}

sub compare_password {
    my $self = shift;
    my $pw = shift;
    $pw = $self->_crypt_password( $pw );
    if ( $pw eq $self->password ) {
    	return 1;
    }
    return 0;
}


sub _crypt_password() {
	my $self = shift;
	my $passwd = shift;
	#my $cost = sprintf('%02d', $config->{cost} || 6);
	my $cost = 6;
   	my $settings = join( '$', '$2a', $cost, $self->_salt() );
   	return bcrypt( $passwd, $settings )
}


sub _salt {
    my $num = 999999;
    my $cr = crypt( rand($num), rand($num) ) . crypt( rand($num), rand($num) );
    en_base64(substr( $cr, 4, 16 ));
}

no Moose;
__PACKAGE__->meta->make_immutable;
1;
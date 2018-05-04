package Cinema::Utils::Validators;

use Validator::Custom;
use Email::Valid;
use UUID::Tiny ':std';

# this validators are taken from the Constrain:Custom wiki at
# https://github.com/yuki-kimoto/Validator-Custom/wiki/

# validate if string is an email address (RFC822 compliant)
sub valid_email {
	require Email::Valid;
	return 0 unless $_[0];
	return Email::Valid->address(-address => $_[0]) ? 1 : 0;
}

# validate if email is RFC822 compliant and an MX record exists in DNS
sub valid_email_mx {
	require Email::Valid;
	return 0 unless $_[0];
	return Email::Valid->address(-address => $_[0], -mxcheck => 1) ? 1 : 0;
}

sub valid_uuid {
	# syntax for new check function
    #my ($vc, $value, $arg) = @_;
    #return is_uuid_string($value);

	# old constraint
	return is_uuid_string($_[0]);
};

sub get_validator {
	my $vc = Validator::Custom->new;
	$vc->register_constraint( email => \&Cinema::Utils::Validators::valid_email );
	$vc->register_constraint( email_mx => \&Cinema::Utils::Validators::valid_email_mx );
	$vc->register_constraint( uuid => \&Cinema::Utils::Validators::valid_uuid);

	return $vc;
}

1;

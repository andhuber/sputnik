use Test::More tests => 1;
use PDF::FromHTML;
use File::Basename 'dirname';
use HTTP::Headers;
use HTTP::Message;

my $pdf = PDF::FromHTML->new( encoding => 'utf-8' );
 
# Loading from a file:
my $file = dirname(__FILE__).'/../lib/Cinema/Site/files/upload/index.html';
$pdf->load_file($file);
 
# Or from a scalar reference:
# $pdf->load_file(\$input);
 
# Perform the actual conversion:
$pdf->convert(
    # With PDF::API2, font names such as 'traditional' also works
    Font        => 'Arial',
    LineHeight  => 10,
    Landscape   => 1,
);
 
# Write to a file:
$pdf->write_file($file.'.pdf');
 
# Or to a scalar reference:
my $output;
$pdf->write_file(\$output);

done_testing();
package DbModel;
#package Cinema::DbModel;

use strict;
use warnings;
use DBIx::Custom::Model -base;


# due to bug in current DBIx:Custom 0.30 it is not possible
# to define an db model in the Cinema subdirectory
# -> model must be defined top level

1;
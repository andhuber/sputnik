#!/bin/bash
# start production server with reverse proxy support
# reloads changes if started again with same app
#
# use same port as production server for easy switching as needed
# config is done through "hypnotoad" section in config file
#set -x

DIR=$(dirname $0)
cd $DIR

SLURM=$DIR/perl5/bin/hypnotoad
P5_DIR=$DIR/perl5/lib/perl5
NATIVE_DIR=$(find $P5_DIR -name "*linux-gnu*")
ENV_DIR=$(which envdir)

if [ "$1" = "stop" ]; then
	echo "stop called"
	PARAMS=--stop
fi

# check if optional "environment" directory exists and apply all files found in there
# as environment variables for the server process
if [ -d "environment" -a "$ENV_DIR" != "" ]; then
    SLURM="envdir environment $SLURM"
fi

PERL5LIB=$P5_DIR:$NATIVE_DIR:$PERL5LIB $SLURM script/cinema_site $PARAMS


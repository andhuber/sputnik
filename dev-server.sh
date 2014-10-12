#!/bin/bash
# start dev server with auto reload of changed resources

DIR=$(dirname $0)
cd $DIR

MORBO=$DIR/perl5/bin/morbo
P5_DIR=$DIR/perl5/lib/perl5
NATIVE_DIR=$(find $P5_DIR -name "*linux-gnu*")

PERL5LIB=$P5_DIR:$NATIVE_DIR:$PERL5LIB $MORBO script/cinema_site


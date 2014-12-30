#!/bin/bash

cd $(dirname $0)/..

DEST=lib/Cinema/Site/files/public/f5/css/foundation.css

perl -p -i -e 's/font-family: "Helvetica Neue", Helvetica, Roboto, Arial, sans-serif;/font-family: "Roboto Condensed","Helvetica Neue",Helvetica,sans-serif;/g' $DEST

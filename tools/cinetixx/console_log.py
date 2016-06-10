#!/usr/bin/python
# -*- coding: utf-8 -*-

from __future__ import print_function
import sys

def eprint(*args, **kwargs):
    args = list(args)
    args[0] = "ERROR: " + args[0]
    print(*args, file=sys.stderr, **kwargs)
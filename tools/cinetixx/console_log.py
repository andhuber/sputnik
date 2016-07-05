#!/usr/bin/python
# -*- coding: utf-8 -*-

from __future__ import print_function
import sys


def eprint(*args, **kwargs):
    args = list(args)
    args[0] = "ERROR: " + args[0]
    print(*args, file=sys.stderr, **kwargs)


# method for debug/console output from http://code.activestate.com/recipes/466341-guaranteed-conversion-to-unicode-or-byte-string/
def safe_str(obj):
    """ return the byte string representation of obj """
    try:
        return str(obj)
    except UnicodeEncodeError:
        # obj is unicode
        return unicode(obj).encode('unicode_escape')

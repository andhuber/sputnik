#!/usr/bin/python
# -*- coding: utf-8 -*-

from __future__ import print_function
import sys

# this one gets overwritten inside eprint function to signal
# program had error and set exitcode accordingly (used for cron)
exit_error_code = 0


def eprint(*args, **kwargs):
    args = list(args)
    args[0] = "ERROR: " + args[0]
    print(*args, file=sys.stderr, flush=True, **kwargs)
    global exit_error_code
    exit_error_code = 1


# method for debug/console output from http://code.activestate.com/recipes/466341-guaranteed-conversion-to-unicode-or-byte-string/
def safe_str(obj):
    """ return the byte string representation of obj """
    try:
        return str(obj)
    except UnicodeEncodeError:
        # obj is unicode
        return obj.encode('unicode_escape')

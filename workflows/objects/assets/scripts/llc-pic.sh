#!/bin/sh
# The native runtime uses address tables. Keep them relocatable in Linux PIEs.
exec /usr/bin/llc-18 "$@" -relocation-model=pic

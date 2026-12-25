#!/bin/bash
# v.sh OUT step... ; steps: c:X,Y click  t:TEXT type  k:KEY  s:SECONDS  p:NAME shot
cd /src/test; out=$1; shift; l=()
for a in "$@"; do v=${a#*:}; case $a in c:*) python3 vm.py click i ${v/,/ };; t:*) python3 vm.py type i "$v";; k:*) python3 vm.py key i $v;; s:*) sleep $v;; p:*) python3 vm.py shot i /tmp/$v.png; l+=(/tmp/$v.png);; esac; sleep .4; done
montage "${l[@]}" -tile 2x -geometry 900x+4+4 shots/$out.png

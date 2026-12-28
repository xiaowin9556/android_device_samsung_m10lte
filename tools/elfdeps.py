#!/usr/bin/env python3
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
"""elfdeps.py LIB -d DIR [-d DIR...]: resolve the undefined dynamic symbols of
32-bit LIB through its own DT_NEEDED closure and report unresolved ones/missing libs."""
import argparse, os, re, subprocess, sys
from functools import lru_cache
def run(*a): return subprocess.run(a,capture_output=True,text=True,errors='replace').stdout
@lru_cache(None)
def info(p):
    need=re.findall(r'NEEDED.*\[(.*)\]',run('readelf','-dW',p)); und,dfn=set(),set()
    for l in run('readelf','--dyn-syms','-W',p).replace('<OS specific>: 10','IFUNC').splitlines():
        f=l.split()
        if len(f)<8 or not f[0].endswith(':') or f[7]=='': continue
        n=f[7].split('@')[0]
        if f[6]=='UND':
            if f[4]!='WEAK': und.add(n)
        elif f[4] in('GLOBAL','WEAK'): dfn.add(n)
    return need,und,dfn
ap=argparse.ArgumentParser(); ap.add_argument('libs',nargs='+'); ap.add_argument('-d',action='append',default=[]); ap.add_argument('-q',action='store_true')
a=ap.parse_args()
def find(n):
    for d in a.d:
        p=os.path.join(d,n)
        if os.path.isfile(p): return p
bad=0
for lib in a.libs:
    if not os.path.isfile(lib): print('FAIL',lib,': file not found'); bad+=1; continue
    need,und,_=info(lib); seen,todo,miss={},list(need),[]
    while todo:
        n=todo.pop(0)
        if n in seen: continue
        p=seen[n]=find(n)
        if p: todo+=info(p)[0]
        else: miss.append(n)
    have=set().union(*[info(p)[2] for p in seen.values() if p]) if seen else set()
    un=sorted(und-have-info(lib)[2]); bad+=bool(un or miss)
    print(f"{'FAIL' if un or miss else 'PASS'} {os.path.basename(lib)}: {len(und)} imports, missing libs {miss}, unresolved {len(un)}")
    if not a.q:
        for u in un: print('    ',u)
sys.exit(bool(bad))

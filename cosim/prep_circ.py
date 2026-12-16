#!/usr/bin/env python3
"""Make a simulation copy of Datapath.circ for the Logisim co-simulation.

  * the main clock (the one wired to the "Clock" tunnels) gets 1/1 tick durations
  * the other Clock components in Main (used as manual "clear" buttons) become constant 0
  * the Instructions Cache ROM is filled with the given program

usage: prep_circ.py <in.circ> <program.dat> <out.circ>
"""
import sys
import xml.etree.ElementTree as ET

src, prog, dst = sys.argv[1:4]
tree = ET.parse(src)
root = tree.getroot()

def circuit(name):
    return next(c for c in root.findall('circuit') if c.get('name') == name)

def attr(comp, name):
    a = next((a for a in comp.findall('a') if a.get('name') == name), None)
    if a is None:
        a = ET.SubElement(comp, 'a', name=name)
    return a

def loc(s):
    x, y = s.strip('()').split(',')
    return int(x), int(y)

# ---- find which Main clock drives the "Clock" tunnels (union-find over wire end points)
main = circuit('Main')
parent = {}
def find(p):
    parent.setdefault(p, p)
    while parent[p] != p:
        parent[p] = parent[parent[p]]
        p = parent[p]
    return p
for w in main.findall('wire'):
    parent[find(loc(w.get('from')))] = find(loc(w.get('to')))
clock_nets = {find(loc(c.get('loc'))) for c in main.findall('comp')
              if c.get('name') == 'Tunnel' and attr(c, 'label').get('val') == 'Clock'}

n_main = 0
for c in main.findall('comp'):
    if c.get('name') != 'Clock':
        continue
    if find(loc(c.get('loc'))) in clock_nets:
        attr(c, 'highDuration').set('val', '1')
        attr(c, 'lowDuration').set('val', '1')
        n_main += 1
    else:
        facing = next((a.get('val') for a in c.findall('a') if a.get('name') == 'facing'), None)
        for a in list(c):
            c.remove(a)
        c.set('lib', '0')
        c.set('name', 'Constant')
        if facing:
            ET.SubElement(c, 'a', name='facing', val=facing)
        ET.SubElement(c, 'a', name='value', val='0x0')
if n_main != 1:
    sys.exit('expected exactly one main clock, found %d' % n_main)

# ---- program -> Instructions Cache ROM
words = [w for w in open(prog).read().split() if w]
rom = next(c for c in circuit('Instructions Cache').findall('comp') if c.get('name') == 'ROM')
lines = [' '.join(words[i:i + 8]) for i in range(0, len(words), 8)]
attr(rom, 'contents').text = 'addr/data: 16 32\n' + '\n'.join(lines) + '\n'

tree.write(dst, encoding='UTF-8', xml_declaration=True)

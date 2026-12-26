"""Reimport both GLBs in a clean Blender session."""
import bpy
from pathlib import Path
from mathutils import Vector

def load(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30
    bpy.ops.import_scene.gltf(filepath=str(Path(__file__).with_name(name+'.glb')))
    return bpy.context.scene

scene = load('Skyline')
last = None
for i in range(-3,148):
    deck = scene.objects['Deck_%03d'%i]
    # Sloped decks may have lower top vertices than the high underside.
    corners = {}
    for v in deck.data.vertices:
        p = deck.matrix_world @ v.co
        key = (round(p.y,3),round(p.x,3))
        corners[key] = max(corners.get(key,-100),p.z)
    assert len(corners)==4
    a,b,c,d = [Vector((x,y,corners[y,x])) for y,x in sorted(corners)]
    assert b.x-a.x>=3.09 and abs(c.z-a.z)<.8
    if last:
        assert all((u-v).length<.001 for u,v in zip(last,(a,b)))
    last = c,d
assert abs(c.z-60)<.001
scene = load('Tandem')
def pose(f):
    scene.frame_set(f)
    return {o.name:o.matrix_world.copy() for o in scene.objects if o.type=='MESH'}
start = pose(1)
mid = pose(9)
end = pose(31)
def diff(a,b):
    return max(abs(x-y) for u,v in zip(a,b) for x,y in zip(u,v))
assert all(diff(start[n],end[n])<.001 for n in start)
for prefix,count in [('Shoe',4),('Thigh',4),('Shin',4),('Torus',2)]:
    assert sum(n.startswith(prefix) and diff(start[n],mid[n])>.01 for n in start)==count
print('PASS: 151 connected decks, 60 m climb, two moving wheels, four pedalling legs, closed loop')

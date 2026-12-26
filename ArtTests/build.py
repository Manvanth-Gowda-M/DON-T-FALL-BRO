"""Run with blender -b --factory-startup -P ArtTests/build.py"""
import bpy
from math import sin, cos, pi, sqrt, tau
from mathutils import Vector
from pathlib import Path

out = Path(__file__).resolve().parent
scene = bpy.context.scene
bpy.context.preferences.filepaths.save_version = 0
scene.render.fps = 30
scene.frame_start, scene.frame_end = 1, 31
palette = {}
navy, coral, gold, ice, mint, violet = '152344','FF503A','FFBB18','F4FAFF','12D6BC','784CEC'


def reset():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)


def mesh(name, points, faces, color):
    data = bpy.data.meshes.new(name)
    data.from_pydata(points, [], faces)
    if color not in palette:
        mat = bpy.data.materials.new(color)
        mat.diffuse_color = [pow(int(color[i:i+2],16)/255,2.2) for i in (0,2,4)] + [1]
        palette[color] = mat
    data.materials.append(palette[color])
    obj = bpy.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    return obj


def slab(name, corners, depth, color):
    verts = corners + [(x,y,z-depth) for x,y,z in corners]
    sides = [(i,i+4,(i+1)%4+4,(i+1)%4) for i in range(4)]
    return mesh(name, verts, [(0,1,2,3),(7,6,5,4)] + sides, color)


def box(name, center, size, color):
    x,y,z = center
    a,b,c = (s/2 for s in size)
    return slab(name, [(x+a*i,y+b*j,z+c) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],2*c,color)


def rod(name, a, b, radius, color, obj=None):
    delta = Vector(b)-Vector(a)
    if obj is None:
        ring = [(radius*cos(i*tau/10),radius*sin(i*tau/10),z) for z in (0,1) for i in range(10)]
        sides = [(i,(i+1)%10,10+(i+1)%10,10+i) for i in range(10)]
        obj = mesh(name,ring,[tuple(reversed(range(10))),tuple(range(10,20))]+sides,color)
    obj.location = a
    obj.scale.z = delta.length
    obj.rotation_mode = 'QUATERNION'
    obj.rotation_quaternion = Vector((0,0,1)).rotation_difference(delta)
    return obj


def save(name):
    scene.frame_set(1)
    assert all(not o.data.validate() for o in scene.objects)
    print(name, len(scene.objects), 'objects', sum(len(p.vertices)-2 for o in scene.objects for p in o.data.polygons),'triangles')
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_animation_mode='SCENE',export_anim_scene_split_object=False,export_force_sampling=True)


reset()
# Cross sections at 4 m intervals. Adjacent decks use identical end vertices.
def section(i):
    if i <= 0 or i >= 144:
        return 0,i*4,60 if i>=144 else 0,6
    zone = min(i//48,2)
    t = i%48
    u = max(0,min(1,(t-4)/40))
    x = (10+zone*3)*sin(tau*u)*sin(pi*u)**2
    z = zone*20 + 10*(1-cos(pi*u))
    w = 6 if t<=4 or t>=44 else (4.8,3.4,2.5)[zone]
    if 20<=t<=28:
        w = (3,2,1.55)[zone]
    return x,i*4,z,w


def edge(i,side,inset=0,h=0):
    x,y,z,w = section(i)
    return x+side*(w-inset),y,z+h


for i in range(-3,148):
    zone = min(2,max(0,i//48))
    accent = [mint,gold,violet][zone]
    surface = ['397D91','44516B','514591'][zone]
    slab('Deck_%03d'%i,[edge(i,-1),edge(i,1),edge(i+1,1),edge(i+1,-1)],.55,surface)
    x,y,z,w = section(i)
    for s in (-1,1):
        line = [edge(i,s,0,.025),edge(i,s,.24,.025),edge(i+1,s,.24,.025),edge(i+1,s,0,.025)]
        slab('Stripe',line if s<0 else line[::-1],.025,accent if i%2 else ice)
        if i%4==0:
            box('Beacon',(x+s*(w+.2),y,z+.4),(.35,.35,1.9),accent)
        if i%6==0:
            bx = x+s*(18+(i*7)%13)
            top = z-6+(i*17+s)%18
            box('Tower',(bx,y,top-55),(12,16,110),navy)
            for j in range(5):
                box('Neon',(bx-s*6.05,y,top-2-j*3),(.12,13,.55),accent)
            if zone==1 and i%12==0:
                box('Crane',(bx,y,z+6),(1,1,30),gold)
                box('Jib',(bx-s*6,y,z+21),(24,1,1),gold)
            if zone==2:
                box('Cloud',(bx,y,top),(17,9,3),ice)
    if i%48==0:
        for s in (-1,1):
            box('Gate',(s*5.6,y,z+3),(.6,.6,6),accent)
        for j in range(12):
            box('Banner',(j-5.5,y,z+6),(1,.7,1),ice if j%2 else navy)
    if i in (12,36,58,84,108,132):
        # Giant rubber ducks mark the outside of the racing line.
        d = 1 if i%48<24 else -1
        a = x+d*(w+3)
        box('Duck',(a,y,z+1),(5,4,3),gold)
        box('Head',(a,y-1,z+3),(3,3,3),gold)
        box('Bill',(a,y-3,z+2.6),(2.6,1,.6),coral)
        for s in (-1,1):
            box('Eye',(a+s*.8,y-2.55,z+3.6),(.35,.2,.55),navy)
save('Skyline')

reset()
wheels = []
for y in (-1.05,1.05):
    # Tire and spokes rotate together around the local X axle.
    bpy.ops.mesh.primitive_torus_add(major_radius=.34,minor_radius=.04,major_segments=32,minor_segments=8)
    wheel = bpy.context.object
    wheel.data.materials.append(palette[navy])
    wheel.rotation_euler.y = pi/2
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=False)
    wheel.location = (0,y,.38)
    wheels.append(wheel)
    for i in range(12):
        spoke = rod('Spoke',(0,0,0),(0,.33*cos(i*pi/6),.33*sin(i*pi/6)),.009,gold if i==0 else ice)
        spoke.parent = wheel
    rod('Fork',(0,y,.38),(0,y*.68,.94),.045,coral)
for z in (.38,.9):
    rod('Frame',(0,-1.05 if z<.5 else -.72,z),(0,1.05 if z<.5 else .72,z),.043,coral)

for y,color in [(-.57,mint),(.36,violet)]:
    rod('Seat tube',(0,y,.38),(0,y,.98),.04,coral)
    rod('Diagonal',(0,y,.38),(0,y+.4,.9),.04,gold)
    box('Saddle',(0,y,.97),(.25,.3,.075),navy)
    rod('Stem',(0,y+.36,.9),(0,y+.48,1.29),.03,navy)
    rod('Bars',(-.31,y+.48,1.29),(.31,y+.48,1.29),.03,navy)
    rod('Jersey',(0,y,1.08),(0,y+.14,1.48),.185,color)
    box('Helmet',(0,y+.19,1.75),(.4,.43,.38),gold)
    box('Visor',(0,y+.38,1.74),(.41,.11,.15),navy)
    rod("Axle",(-.17,y,.43),(.17,y,.43),.033,navy)
    for side in (-1,1):
        x = side*.17
        rod('Sleeve',(x,y+.14,1.48),(side*.28,y+.29,1.26),.07,color)
        rod('Glove',(side*.28,y+.29,1.26),(side*.27,y+.48,1.29),.058,navy)
        parts = [None]*4
        hip = Vector((x,y,1.08))
        for f in range(31):
            angle = tau*f/30
            foot = Vector((x,y+side*.16*sin(angle),.43+side*.16*cos(angle)))
            v = foot-hip
            knee = hip+v/2+Vector((0,-v.z,v.y)).normalized()*sqrt(.43**2-v.length_squared/4)
            for k,(label,a,b,r,c) in enumerate([
                ('Thigh',hip,knee,.085,navy),('Shin',knee,foot,.065,color),
                ('Crank',(x,y,.43),foot,.025,gold),
                ('Shoe',foot-Vector((0,.07,0)),foot+Vector((0,.16,0)),.055,ice)]):
                obj = parts[k] = rod(label,a,b,r,c,parts[k])
                for prop in ['location','rotation_quaternion','scale']:
                    obj.keyframe_insert(data_path=prop,frame=f+1)
for wheel in wheels:
    for f in range(31):
        wheel.rotation_euler.x = -2*tau*f/30
        wheel.keyframe_insert(data_path='rotation_euler',frame=f+1)
save('Tandem')

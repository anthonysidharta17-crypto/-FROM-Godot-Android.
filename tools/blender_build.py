import bpy,json,math,hashlib
from pathlib import Path
root=Path.cwd()
out=root/'blender_output'
out.mkdir(exist_ok=True)
def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def material(name,c,rough=.65):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=(*c,1)
    p.inputs['Roughness'].default_value=rough
    return m
def shape(name,loc,size,mat,sphere=False):
    if sphere:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=16,location=loc)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    o=bpy.context.object
    o.name=name
    o.scale=tuple(v/2 for v in size) if sphere else size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat)
    if sphere:
        for p in o.data.polygons:p.use_smooth=True
    return o
def save(p,category):
    folder=out/category
    folder.mkdir(exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/(p.stem+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(folder/(p.stem+'.glb')),export_format='GLB')
for p in sorted((root/'world/buildings').glob('*.json')):
    clear()
    d=json.loads(p.read_text())
    wood=material('Weathered wood',(.32,.22,.13))
    roof=material('Roof',(.12,.13,.14))
    shape('Floor',(0,0,.1),(8,10,.2),wood)
    for x in (-4,4):shape('Side wall',(x,0,1.5),(.18,10,3),wood)
    shape('Rear wall',(0,5,1.5),(8,.18,3),wood)
    for x in (-2.5,2.5):shape('Front wall',(x,-5,1.5),(3,.18,3),wood)
    shape('Roof',(0,0,3.15),(8.5,10.5,.25),roof)
    save(p,'buildings')
for category in ('protagonists','npcs','monsters'):
    for p in sorted((root/'characters'/category).glob('*.json')):
        clear()
        d=json.loads(p.read_text())
        a=d.get('appearance',{})
        h=float(a.get('height_cm',175))/175
        seed=int(hashlib.sha256(p.stem.encode()).hexdigest()[:8],16)
        skin=material('Skin',(.46,.27,.17))
        cloth=material('Clothing',(.12+(seed%7)*.04,.17,.21))
        hair=material('Hair',(.045,.028,.017))
        white=material('Eye white',(.8,.8,.75),.25)
        iris=material('Iris',(.07,.045,.025),.25)
        def s(n,l,z,m):return shape(n,tuple(v*h for v in l),tuple(v*h for v in z),m,True)
        s('Head',(0,0,1.59),(.19,.21,.25),skin)
        s('Hair cap',(0,.025,1.67),(.20,.21,.13),hair)
        s('Neck',(0,0,1.43),(.09,.09,.15),skin)
        s('Torso',(0,0,1.17),(.39,.23,.48),cloth)
        s('Pelvis',(0,0,.88),(.32,.22,.24),cloth)
        for sign in (-1,1):
            x=sign*.045
            s('Eye',(x,-.095,1.61),(.036,.023,.025),white)
            s('Iris',(x,-.107,1.61),(.015,.006,.015),iris)
            s('Upper arm',(sign*.24,0,1.22),(.12,.13,.30),cloth)
            s('Forearm',(sign*.25,0,.98),(.09,.10,.25),skin)
            s('Palm',(sign*.25,0,.82),(.075,.045,.10),skin)
            for i in range(4):
                s('Finger',(sign*.25+(i-1.5)*.017,0,.75),(.015,.018,.07),skin)
            s('Thumb',(sign*.20,-.015,.81),(.025,.025,.06),skin)
            s('Thigh',(sign*.10,0,.66),(.15,.16,.39),cloth)
            s('Shin',(sign*.10,0,.30),(.12,.13,.37),cloth)
            s('Shoe',(sign*.10,-.05,.075),(.13,.24,.13),hair)
        s('Nose',(0,-.112,1.57),(.045,.055,.065),skin)
        save(p,category)
assert list(out.rglob('*.glb'))

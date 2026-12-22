import bpy, json, math
from pathlib import Path
root=Path.cwd()
out=root/'blender_output'
out.mkdir(exist_ok=True)
def box(name,loc,size,color):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    o=bpy.context.object
    o.name=name
    o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*color,1)
    o.data.materials.append(m)
    b=o.modifiers.new('Rounded edges','BEVEL')
    b.width=.015
    b.segments=3
    o.modifiers.new('Normals','WEIGHTED_NORMAL')
    return o
for p in sorted((root/'world/buildings').glob('*.json')):
    d=json.loads(p.read_text())
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    # Initial architectural sample; not final interiors.
    w,l=8,10
    box('Floor',(0,0,.1),(w,l,.2),(.25,.18,.12))
    for x in (-w/2,w/2):
        box('Side wall',(x,0,1.5),(.18,l,3),(.45,.38,.28))
    box('Rear wall',(0,l/2,1.5),(w,.18,3),(.45,.38,.28))
    for x in (-2.5,2.5):
        box('Front wall',(x,-l/2,1.5),(3,.18,3),(.45,.38,.28))
    box('Roof',(0,0,3.15),(w+.5,l+.5,.25),(.18,.19,.2))
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(p.stem+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(out/(p.stem+'.glb')),export_format='GLB')
assert list(out.glob('*.glb'))

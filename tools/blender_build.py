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
    w,l=map(float,d.get('footprint_m',[8,10]))
    h=float(d.get('ceiling_height_m',2.7))
    t=float(d.get('wall_thickness_m',.2))
    door=d.get('openings',{}).get('front_door',{})
    dw=float(door.get('width_m',.9))
    dh=min(h,float(door.get('height_m',2.1)))
    floors=int(d.get('floors',1))
    for level in range(floors):
        z=level*h
        shape('Floor',(0,0,z+.1),(w,l,.2),wood)
        for x in (-w/2,w/2):shape('Side wall',(x,0,z+h/2),(t,l,h),wood)
        shape('Rear wall',(0,l/2,z+h/2),(w,t,h),wood)
        for x in (-(w+dw)/4,(w+dw)/4):
            shape('Front wall',(x,-l/2,z+h/2),((w-dw)/2,t,h),wood)
        if h>dh:shape('Door lintel',(0,-l/2,z+(h+dh)/2),(dw,t,h-dh),wood)
    roof_data=d.get('exterior',{}).get('roof',{})
    pitch=math.radians(float(roof_data.get('pitch_deg',30)))
    over=float(roof_data.get('overhang_m',.35))
    half=w/2+over
    for sign in (-1,1):
        panel=shape('Roof slope',(sign*half/2,0,h*floors+half*math.tan(pitch)/2),(half/math.cos(pitch),l+2*over,.18),roof)
        panel.rotation_euler.y=sign*pitch
    # Exterior trim is actual exported mesh geometry, not shader-only detail.
    trim=material('Aged painted trim',(.21,.19,.16),.82)
    for level in range(floors):
        z=level*h
        for x in (-dw/2-.045,dw/2+.045):
            if level==0:
                shape('Door jamb',(x,-l/2-t/2-.025,z+dh/2),(.09,.08,dh),trim)
        if level==0:
            shape('Door header trim',(0,-l/2-t/2-.025,z+dh+.045),(dw+.18,.08,.09),trim)
        for x in (-w/2,w/2):
            for y in (-l/2,l/2):
                shape('Corner weatherboard',(x,y,z+h/2),(.12,.12,h),trim)
        for x in (-w/2-t/2-.025,w/2+t/2+.025):
            shape('Side baseboard',(x,0,z+.18),(.06,l,.16),trim)
        shape('Rear baseboard',(0,l/2+t/2+.025,z+.18),(w,.06,.16),trim)
    # Individual exterior boards and roof courses; bounded mesh budget.
    palette=[material('Timber tone %02d'%i,(.25+i*.019,.17+i*.013,.10+i*.009),.85) for i in range(7)]
    tiles=[material('Shingle tone %02d'%i,(.095+i*.013,.09+i*.012,.08+i*.011),.9) for i in range(5)]
    def board(n,loc,size,i):
        return shape(n,loc,size,palette[i%len(palette)])
    for level in range(floors):
        z=level*h
        rows=math.ceil(h/.22)
        for j in range(rows):
            bh=min(.22,h-j*.22)
            zz=z+j*.22+bh/2
            for sign in (-1,1):
                board('Side clapboard',(sign*(w/2+t/2+.022),0,zz),(.045,l,bh-.008),j+level+sign)
            board('Rear clapboard',(0,l/2+t/2+.022,zz),(w,.045,bh-.008),j+2)
            if j*.22>=dh:
                board('Front clapboard',(0,-l/2-t/2-.022,zz),(w,.045,bh-.008),j+4)
            else:
                for sign in (-1,1):
                    board('Front clapboard',(sign*(w+dw)/4,-l/2-t/2-.022,zz),((w-dw)/2,.045,bh-.008),j+sign)
        for j in range(min(40,math.ceil(w/.24))):
            bw=w/min(40,math.ceil(w/.24))
            board('Interior floor plank',(-w/2+(j+.5)*bw,0,z+.215),(bw-.006,l,.03),j)
    for sign in (-1,1):
        courses=10
        columns=12
        for j in range(courses):
            a=(j+.5)*half/courses
            for k in range(columns):
                length=(l+2*over)/columns
                y=-l/2-over+(k+.5)*length
                sh=shape('Individual roof shingle',(sign*a,y,h*floors+(half-a)*math.tan(pitch)+.12),(half/courses/math.cos(pitch)+.025,length-.012,.045),tiles[(j*7+k*3+int(sign))%5])
                sh.rotation_euler.y=sign*pitch
    for sign in (-1,1):
        x=sign*(w/2+.12)
        for y in (-l/2,l/2):
            shape('Exposed eave support',(x,y,h*floors-.12),(.18,.18,.42),trim)
    # Join static decorative meshes by material to reduce draw calls.
    groups={}
    for obj in list(bpy.context.scene.objects):
        if obj.type=='MESH' and obj.name.startswith(('Side clapboard','Rear clapboard','Front clapboard','Interior floor plank','Individual roof shingle','Exposed eave support')):
            groups.setdefault(obj.data.materials[0].name,[]).append(obj)
    for name,objs in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for obj in objs: obj.select_set(True)
        bpy.context.view_layer.objects.active=objs[0]
        bpy.ops.object.join()
        bpy.context.object.name='Detail batch '+name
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

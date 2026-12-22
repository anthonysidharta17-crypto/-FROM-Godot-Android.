import bpy
from pathlib import Path
from mathutils import Vector
root = Path.cwd()
out = root / "visual_evidence"
out.mkdir(exist_ok=True)
for category in ("protagonists", "npcs", "monsters", "buildings"):
    for asset in sorted((root / "blender_output" / category).glob("*.glb")):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(asset))
        points = [o.matrix_world @ Vector(v) for o in bpy.context.scene.objects if o.type == "MESH" for v in o.bound_box]
        if not points:
            raise RuntimeError(f"No mesh: {asset}")
        lo = Vector(tuple(min(p[i] for p in points) for i in range(3)))
        hi = Vector(tuple(max(p[i] for p in points) for i in range(3)))
        center = (lo + hi) / 2
        size = max(hi - lo)
        scene = bpy.context.scene
        scene.render.engine = "BLENDER_WORKBENCH"
        scene.display.shading.color_type = "MATERIAL"
        scene.display.shading.light = "STUDIO"
        scene.display.shading.show_cavity = True
        scene.render.resolution_x = scene.render.resolution_y = 384
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = "PNG"
        data = bpy.data.cameras.new("Evidence")
        data.type = "ORTHO"
        cam = bpy.data.objects.new("Evidence", data)
        scene.collection.objects.link(cam)
        scene.camera = cam
        folder = out / category / asset.stem
        folder.mkdir(parents=True, exist_ok=True)
        views = [("front", (0,-1,0), center, size*1.15), ("side", (1,0,0), center, size*1.15), ("back", (0,1,0), center, size*1.15)]
        if category != "buildings":
            views.append(("face", (0,-1,0), Vector((center.x,center.y,hi.z-size*.085)), size*.25))
        else:
            views.append(("oblique", (1,-1,.65), center, size*1.6))
        for name, direction, target, scale in views:
            cam.location = target + Vector(direction).normalized()*size*3
            cam.rotation_euler = (target-cam.location).to_track_quat("-Z","Y").to_euler()
            data.ortho_scale = scale
            scene.render.filepath = str(folder / (name+".png"))
            bpy.ops.render.render(write_still=True)
            if not Path(scene.render.filepath).is_file():
                raise RuntimeError(scene.render.filepath)

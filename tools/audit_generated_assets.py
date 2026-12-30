"""Audit generated assets without Blender; run after asset generation."""
import json, struct, sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
base=Path(sys.argv[1]) if len(sys.argv)>1 else root/'blender_output'
report={'assets':[], 'errors':[], 'warnings':[]}
for catalog,category in [('world/buildings','buildings'),('characters/protagonists','protagonists'),('characters/npcs','npcs'),('characters/monsters','monsters')]:
    for source in sorted((root/catalog).glob('*.json')):
        path=base/category/(source.stem+'.glb')
        try:
            data=path.read_bytes()
            magic,version,length=struct.unpack_from('<4sII',data)
            assert magic==b'glTF' and version==2 and length==len(data), 'Invalid GLB header'
            size,kind=struct.unpack_from('<I4s',data,12)
            assert kind==b'JSON', 'Missing JSON chunk'
            doc=json.loads(data[20:20+size])
            triangles=0
            for mesh in doc.get('meshes',[]):
                for primitive in mesh['primitives']:
                    if primitive.get('mode',4)==4:
                        index=primitive.get('indices',primitive['attributes']['POSITION'])
                        triangles+=doc['accessors'][index]['count']//3
            assert triangles>0,'Empty triangle geometry'
            # A non-empty GLB is not proof of a production-ready asset.
            # Character deliverables must contain a real skinned mesh and animation.
            if category in ('protagonists','npcs','monsters'):
                skins=doc.get('skins',[])
                animations=doc.get('animations',[])
                weighted_meshes=0
                for mesh in doc.get('meshes',[]):
                    for primitive in mesh.get('primitives',[]):
                        attrs=primitive.get('attributes',{})
                        if 'JOINTS_0' in attrs and 'WEIGHTS_0' in attrs:
                            weighted_meshes+=1
                assert skins, 'Character GLB has no skin/armature'
                assert animations, 'Character GLB has no exported animation'
                assert weighted_meshes, 'Character GLB has no joint-weighted mesh'
                # Verify skin references and vertex attribute cardinality, not just names.
                node_count=len(doc.get('nodes',[]))
                for skin in skins:
                    joints=skin.get('joints',[])
                    assert len(joints)>=2, 'Character skin has fewer than two joints'
                    assert all(isinstance(j,int) and 0<=j<node_count for j in joints), 'Skin references an invalid joint node'
                for mesh in doc.get('meshes',[]):
                    for primitive in mesh.get('primitives',[]):
                        attrs=primitive.get('attributes',{})
                        if 'JOINTS_0' in attrs and 'WEIGHTS_0' in attrs:
                            position_count=doc['accessors'][attrs['POSITION']]['count']
                            joint_count=doc['accessors'][attrs['JOINTS_0']]['count']
                            weight_count=doc['accessors'][attrs['WEIGHTS_0']]['count']
                            assert position_count==joint_count==weight_count, 'Skin attributes do not match vertex count'
                animated_nodes={channel.get('target',{}).get('node') for animation in animations for channel in animation.get('channels',[])}
                assert any(j in animated_nodes for skin in skins for j in skin.get('joints',[])), 'No animation channel targets a skinned joint'
            # Buildings must expose articulated door/window nodes, not only static walls.
            if category=='buildings':
                node_names=[str(node.get('name','')).lower() for node in doc.get('nodes',[])]
                articulated=[name for name in node_names if any(token in name for token in ('door','window'))]
                assert articulated, 'Building GLB has no articulated door/window nodes'
            report['assets'].append({'id':source.stem,'category':category,'triangles':triangles,'bytes':len(data)})
            if category=='buildings' and triangles>6700:
                report['warnings'].append(f'{source.stem}: {triangles} triangles exceeds reference budget')
        except Exception as exc:
            report['errors'].append(f'{path}: {exc}')
if not report['assets']:
    report['errors'].append('No valid assets found')
output=base/'quality-report.json'
output.parent.mkdir(parents=True,exist_ok=True)
output.write_text(json.dumps(report,indent=2),encoding='utf-8')
print(f"Assets: {len(report['assets'])}; errors: {len(report['errors'])}; warnings: {len(report['warnings'])}")
sys.exit(bool(report['errors']))

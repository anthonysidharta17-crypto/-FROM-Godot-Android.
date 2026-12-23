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

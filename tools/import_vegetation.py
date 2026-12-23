"""Download selected CC0 vegetation with textures using Poly Haven API."""
import json, urllib.request
from pathlib import Path
base=Path('blender_output/vegetation')
base.mkdir(parents=True,exist_ok=True)
def get(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'UmLugarAssetImporter/1.0'}),timeout=90) as r:
        return r.read()
catalog=json.loads(get('https://api.polyhaven.com/assets?t=models'))
selected=[k for k,v in sorted(catalog.items()) if 'tree' in v.get('categories',[]) or 'trees' in v.get('categories',[])]
if not selected:
    selected=[k for k in sorted(catalog) if any(s in k for s in ('pine_tree','oak_tree','birch_tree'))]
if not selected:
    raise RuntimeError('No tree models found')
manifest=[]
for asset in selected[:3]:
    files=json.loads(get('https://api.polyhaven.com/files/'+asset))
    variant=files.get('gltf',{}).get('1k',{}).get('gltf',{})
    if not variant.get('url'):
        continue
    folder=base/asset
    folder.mkdir(exist_ok=True)
    (folder/(asset+'.gltf')).write_bytes(get(variant['url']))
    for name,info in variant.get('include',{}).items():
        target=folder/name
        if not target.resolve().is_relative_to(folder.resolve()):
            raise ValueError('Unsafe asset path')
        target.parent.mkdir(parents=True,exist_ok=True)
        target.write_bytes(get(info['url']))
    manifest.append({'asset':asset,'source':'https://polyhaven.com/a/'+asset,'license':'CC0-1.0'})
if not manifest:
    raise RuntimeError('No compatible vegetation downloaded')
(base/'sources.json').write_text(json.dumps(manifest,indent=2))

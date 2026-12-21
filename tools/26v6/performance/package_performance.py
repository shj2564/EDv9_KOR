from pathlib import Path
import sys,hashlib,shutil,json
d=Path(__file__).resolve().parent
repo=Path(r'D:\EDv9_26v6_KOR_20261213\EDv9_26v5\repo\tools')
sys.path[:0]=[str(repo/'common'),str(repo/'26v5')]
import build_26v5_raw_iso_seal as G
stage=d/'ISO_STAGE'; r=Path(sys.argv[2]) if len(sys.argv)>2 else None
def digest(path):
 h=hashlib.sha256()
 with path.open('rb') as f:
  for b in iter(lambda:f.read(4*1024*1024),b''):h.update(b)
 return h.hexdigest().upper()
if sys.argv[1]=='stage':
 assert r and r.is_dir() and not stage.exists()
 stage.mkdir()
 baseline={}
 for p in sorted(r.rglob('*')):
  if not p.is_file():continue
  rel=p.relative_to(r); q=stage/rel
  q.parent.mkdir(parents=True,exist_ok=True)
  if str(rel).lower()=='edv9_x64.exe':shutil.copyfile(d/'EDv9_x64_PERFORMANCE_UNSEALED.exe',q)
  else:
   shutil.copyfile(p,q)
   h=digest(p); assert h==digest(q),rel;baseline[str(rel)]=h
 assert len(baseline)==105 and len([p for p in stage.rglob('*') if p.is_file()])==106
 (d/'baseline_payload_sha256.json').write_text(json.dumps(baseline,indent=2),encoding='utf8')
 print('105 payload files copied and SHA256 matched',flush=True)
elif sys.argv[1]=='seal':
 G.ROOT=d;G.STAGE=stage/'EDv9_x64.exe';G.OUT=d/'EDv9_x64_PERFORMANCE_SEALED.exe'
 assert not G.OUT.exists()
 shutil.copyfile(d/'EDv9_x64_PERFORMANCE_UNSEALED.exe',G.OUT)
 manifest=json.loads((d/'integrated_static.json').read_text());(d/'edv9_guard_manifest.json').write_text(json.dumps(manifest),encoding='utf8')
 G.seal(d/'EDv9_26v6_KO_CLEAN_PERFORMANCE_QA.iso')
 assert G.verify(d/'EDv9_26v6_KO_CLEAN_PERFORMANCE_QA.iso')
else: raise ValueError('mode')

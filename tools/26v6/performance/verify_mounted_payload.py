from pathlib import Path
import hashlib,json,sys
d=Path(__file__).resolve().parent
root=Path(sys.argv[1]);expected=json.loads((d/'baseline_payload_sha256.json').read_text())
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(4*1024*1024),b''): h.update(b)
 return h.hexdigest().upper()
files={str(f.relative_to(root)):f for f in root.rglob('*') if f.is_file()}
assert len(files)==106
assert set(files)==set(expected)|{'EDv9_x64.exe'}
for rel,h in expected.items(): assert sha(files[rel])==h,rel
assert sha(files['EDv9_x64.exe'])=='66533255912489852D3107FC8E9CFF2C4BA2382A24F6896F364F7A2686B31A8E'
r={'files':106,'non_exe_matches':105,'exe_sha256':'66533255912489852D3107FC8E9CFF2C4BA2382A24F6896F364F7A2686B31A8E','status':'PASS'}
(d/'mounted_payload_verify.json').write_text(json.dumps(r,indent=2))
print(json.dumps(r),flush=True)

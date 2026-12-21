from pathlib import Path
import shutil,mmap,hashlib,json
d=Path(__file__).resolve().parent
src=d/'EDv9_26v6_KO_CLEAN_PERFORMANCE_QA.iso'; dst=d/'EDv9_PERFORMANCE_TAMPER_QA_ONLY.iso'
ini=(d/'ISO_STAGE'/'EDv9_x64.ini').read_bytes()
assert not dst.exists() and len(ini)>50
with src.open('rb') as f,mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as m:
 pos=m.find(ini); assert pos>=0 and m.find(ini,pos+1)==-1
idx=next(i for i,x in enumerate(ini) if 65<=x<=90 or 97<=x<=122); off=pos+idx
shutil.copyfile(src,dst)
with dst.open('r+b') as f:
 f.seek(off);old=f.read(1); assert old==ini[idx:idx+1]; new=bytes([old[0]^1]);f.seek(off);f.write(new)
assert dst.stat().st_size==src.stat().st_size
changed=ini[:idx]+new+ini[idx+1:]
h=lambda b:hashlib.sha256(b).hexdigest().upper()
r={'offset':off,'old_hex':old.hex(),'new_hex':new.hex(),'original_ini_sha256':h(ini),'tamper_ini_sha256':h(changed),'size':dst.stat().st_size}
(d/'tamper_info.json').write_text(json.dumps(r,indent=2),encoding='utf8')
print(json.dumps(r),flush=True)

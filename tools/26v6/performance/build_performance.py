from pathlib import Path
import sys,types,hashlib,struct,json,re
d=Path(__file__).resolve().parent
repo=d.parents[2]/'EDv9_26v5'/'repo'/'tools'
# explicit known repo path fallback for development/workingdir nesting
repo=Path(r'D:\EDv9_26v6_KOR_20261213\EDv9_26v5\repo\tools')
sys.path[:0]=[str(repo/'common'),str(repo/'26v5')]
from extract_pe_resources import parse_pe
from extract_autoit_ea06 import find_script_payload,decompress_ea06,parse_tokens
from build_26v5_clean import build_script_resource,parse_line_slices
import build_26v5_raw_iso_seal as G
sha=lambda b:hashlib.sha256(b).hexdigest().upper()
L=types.ModuleType('tokenlib')
source=(repo/'26v5'/'add_settings_persistence.py').read_text(encoding='utf-8-sig')
exec(compile(source.split('\nsrc=BASE.read_bytes()')[0],str(repo/'26v5'/'add_settings_persistence.py'),'exec'),L.__dict__)
def resources(p):
 return {tuple(v[0]):v[-1] for v in parse_pe(p)[0]}
def sc(p):
 r=resources(p); keys=[k for k in r if k[0]==10 and k[1]=='SCRIPT']; assert len(keys)==1,keys
 s=r[keys[0]]; _,b,c,z=find_script_payload(s,verbose=False); b=decompress_ea06(b) if c else b; assert len(b)==z
 n,sl=parse_line_slices(b); lines=parse_tokens(b)[1]; assert len(lines)==n
 return r,keys[0],s,[b[a:e] for a,e in sl],lines
def bounds(lines,name):
 starts=[i for i,l in enumerate(lines) if re.match(r'^FUNC '+re.escape(name)+r' \(',l,re.I)]
 assert len(starts)==1,(name,starts)
 a=starts[0]; e=next(i for i in range(a+1,len(lines)) if lines[i].upper()=='ENDFUNC')
 return a,e+1
def get(raw,lines,name):
 a,e=bounds(lines,name); return raw[a:e]
final=d/'baseline_final.exe'; base=d/'source_rc04.exe'; frag=d/'guard_fragment.exe'
assert sha(final.read_bytes())=='89154BFBCCD48DC3E84714E44EF4CA5473622C9C35C1C8641989EC9A5C6F5A77'
assert sha(base.read_bytes())=='98FB4A70FAA4B6CFAF65EBA11D2928608C1B9E43D5EEEBAE1767DE84BF72B059'
fr,fkey,fs,raw,lines=sc(final); br,bkey,bs,_,_=sc(base); gr,gkey,gs,grw,gl=sc(frag)
assert {k:v for k,v in fr.items() if k!=fkey}=={k:v for k,v in br.items() if k!=bkey}
a,e=bounds(lines,'__SONG_ISO_VERIFY')
old=raw[a:e]; oldline=old[0]
# preserve original synchronous function body byte-for-byte; only rename its declaration.
for spelling in ('__SONG_ISO_VERIFY','__SONG_ISO_Verify','__song_iso_verify'):
 needle=L.fn(spelling)
 if oldline.count(needle)==1:
  old=[oldline.replace(needle,L.fn('__SONG_ISO_VERIFYSYNC'),1)]+old[1:]; break
else: raise RuntimeError('Exact function token not found')
new=old[:]
for name in ('__SONG_ISO_PIPEBEGIN','__SONG_ISO_PIPEEND','__SONG_ISO_PIPESCAN','__SONG_ISO_VERIFY'):
 new+=get(grw,gl,name)
outrows=raw[:a]+new+raw[e:]
assert outrows[:a]==raw[:a] and outrows[a+len(new):]==raw[e:] and old[1:]==raw[a+1:e]
newcode=struct.pack('<I',len(outrows))+b''.join(outrows)
G.lib=lambda:L
out=G.append_guard_section(base.read_bytes(),build_script_resource(bs,newcode))
dest=d/'EDv9_x64_PERFORMANCE_UNSEALED.exe'; assert not dest.exists(); dest.write_bytes(out)
rr,rkey,rs,rrw,rl=sc(dest)
assert rrw==outrows
assert {k:v for k,v in rr.items() if k!=rkey}=={k:v for k,v in fr.items() if k!=fkey}
assert out.count(G.PREFIX)==1 and out.count(G.MARKER)==1
report={'status':'STATIC_INTEGRATED_UNSEALED_NOT_FOR_RELEASE','baseline_exe_sha256':sha(final.read_bytes()),'rc04_source_sha256':sha(base.read_bytes()),'new_unsealed_sha256':sha(out),'original_rows':len(raw),'new_rows':len(rrw),'replaced_guard_rows':e-a,'new_guard_rows':len(new),'all_non_script_resources_unchanged':True,'all_non_guard_tokens_identical':True,'old_sync_body_identical':True,'candidate_bytes':len(out)}
(d/'integrated_static.json').write_text(json.dumps(report,indent=2),encoding='utf8')
print(json.dumps(report,indent=2),flush=True)

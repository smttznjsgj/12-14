extends RefCounted

const BASE="user://fire"
const LEVELS={"F1":"C1.03","F2":"C2.01","F3":"C3.01","F4":"C4.02","F5":"C5.03"}

static func read_file(path):
 if not FileAccess.file_exists(path): return {}
 var f=FileAccess.open(path,FileAccess.READ)
 if not f or f.get_length()>4000000 or f.get_length()<34: return {}
 var digest=f.get_buffer(32)
 var data=f.get_buffer(f.get_length()-32)
 var ctx=HashingContext.new()
 ctx.start(HashingContext.HASH_SHA256)
 ctx.update(data)
 if ctx.finish()!=digest: return {}
 var snap=bytes_to_var(data)
 if typeof(snap)!=TYPE_DICTIONARY or snap.get("version",0) not in [1,2,3]: return {}
 if not snap.has_all(["fire","state","id","loot","health","time","layout","echo"]): return {}
 if LEVELS.get(snap.fire,"")!=snap.id or not LEVELS.has(snap.fire): return {}
 if snap.version>=2 and (not snap.has("zones") or typeof(snap.zones)!=TYPE_DICTIONARY): return {}
 var s=snap.state
 if typeof(s)!=TYPE_DICTIONARY or not s.has_all(["run","hp","heat","meat","light","heavy","eaten","steps","kills","fires","facts","picked","choices"]): return {}
 if s.hp<=0 or s.hp>100 or s.heat<=0 or s.heat>100000 or s.meat<0: return {}
 if not s.fires.has(snap.fire) or (snap.fire!="F1" and s.kills.is_empty()): return {}
 for n in s.fires.values():
  if n<0 or n>1200: return {}
 for item in snap.loot:
  if not s.kills.has(item.uid) or s.picked.has(item.uid): return {}
 for uid in snap.health:
  if s.kills.has(uid) or snap.health[uid]<=0: return {}
 return snap

static func list_saves():
 var arr=[]
 for suffix in [".sav",".prev"]:
  var s=read_file(BASE+suffix)
  if not s.is_empty(): arr.append(s)
 return arr

static func write_file(snap):
 var data=var_to_bytes(snap)
 var ctx=HashingContext.new()
 ctx.start(HashingContext.HASH_SHA256)
 ctx.update(data)
 var f=FileAccess.open(BASE+".part",FileAccess.WRITE)
 if not f: return false
 f.store_buffer(ctx.finish())
 f.store_buffer(data)
 f.close()
 if read_file(BASE+".part").is_empty(): return false
 var d=DirAccess.open("user://")
 var last=read_file(BASE+".sav")
 if not last.is_empty() and last.fire!=snap.fire and last.state.run==snap.state.run:
  if d.copy("fire.sav","fire.backup")!=OK: return false
  if d.rename("fire.backup","fire.prev")!=OK: return false
 return d.rename("fire.part","fire.sav")==OK

static func clear_current():
 var d=DirAccess.open("user://")
 for name in ["fire.sav","fire.prev"]:
  if d.file_exists(name):
   if d.rename(name,name+".old")!=OK: return false
 return true

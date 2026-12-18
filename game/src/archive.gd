extends RefCounted

const BASE="user://rooms"
const Book=preload("res://src/atlas.gd")
const LEVELS={"F1":"C1.02","F2":"C2.02","F3":"C3.02","F4":"C4.02","F5":"C5.03"}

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
 if typeof(snap)!=TYPE_DICTIONARY or snap.get("version",0)!=4: return {}
 if not snap.has_all(["fire","state","id","loot","time"]): return {}
 if typeof(snap.time)!=TYPE_STRING or typeof(snap.fire)!=TYPE_STRING or typeof(snap.id)!=TYPE_STRING: return {}
 if not LEVELS.has(snap.fire) or LEVELS[snap.fire]!=snap.id: return {}
 var s=snap.state
 if typeof(s)!=TYPE_DICTIONARY: return {}
 for key in ["kills","picked","facts","choices","gifts","fires","cleared"]:
  if typeof(s.get(key))!=TYPE_DICTIONARY: return {}
 for key in ["hp","heat","eaten","steps","light","heavy","meat"]:
  if typeof(s.get(key))!=TYPE_INT or s[key]<0: return {}
 if not s.has("run") or s.hp<=0 or s.hp>100 or s.heat<=0 or s.heat>100000: return {}
 if not s.fires.has(snap.fire) or not s.cleared.has(snap.id): return {}
 for key in s.gifts:
  if typeof(key)!=TYPE_STRING or Book.gift_name(key).is_empty(): return {}
 for n in s.fires.values():
  if typeof(n)!=TYPE_INT or n<0 or n>1200: return {}
 if typeof(snap.loot)!=TYPE_ARRAY or snap.loot.size()>1: return {}
 for item in snap.loot:
  if typeof(item)!=TYPE_DICTIONARY or typeof(item.get("p"))!=TYPE_VECTOR2 or item.get("amount")!=1: return {}
  if typeof(item.get("uid"))!=TYPE_STRING or not item.p.is_finite(): return {}
  if not s.kills.has(item.uid) or s.picked.has(item.uid): return {}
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
  if d.copy("rooms.sav","rooms.backup")!=OK: return false
  if d.rename("rooms.backup","rooms.prev")!=OK: return false
 return d.rename("rooms.part","rooms.sav")==OK

static func clear_current():
 var d=DirAccess.open("user://")
 for name in ["rooms.sav","rooms.prev"]:
  if d.file_exists(name):
   if d.rename(name,name+".old")!=OK: return false
 return true

extends "res://src/combat.gd"

const Archive=preload("res://src/archive.gd")
var saves=[]
var intro_hint=0
var flash_time=0
var idle_ticks=0
var dialogue=""
var dialogue_queue: Array[String]=[]
var reading_illustration=-1
var reading_title=""
@onready var dialogue_timer: Timer=$DialogueTimer
const ILLUSTRATIONS={"photo":0,"mirror":1,"ruin":2,"broken":0,"stay":3,"double":3}
var zone_layouts={}
const OLD_LENGTH={"C1.03":350,"C2.01":280,"C3.01":380,"C4.02":275,"C5.03":210}
const CANOPIES=[
 [],["birchland0","birchland1","birchland2","birchland3","birchland5","forest2","forest5"],
 ["birchland1","birchland3","birchland4","birchland5","forest0"],
 ["birchland0","birchland4","birchland6","birchland7","forest3","forest7"],
 ["birchland1","birchland4","birchland6","birchland7","forest0"],
 ["birchland1","birchland2","birchland5","birchland6","forest5"]
]
const ROADSIDES=[
 [],["forest8","forest9","birchland8","birchland9","forest11"],
 ["settlement9","forest9","birchland8","forest11","village4"],
 ["forest9","birchland9","birchland14","birchland15","forest10"],
 ["forest7","birchland6","birchland15","forest10","forest11"],
 ["birchland8","settlement9","village4","forest9","forest11"]
]
const FORKS=["C3.02","C3.04","C1.04","C2.03","C5.01"]
const PALETTE=[Color.WHITE,Color("f4f7ff"),Color("d5e0ed"),Color("b2b4c8"),Color("c1ccd6"),Color("ffe9d5")]

func fresh():
 if not Archive.clear_current():
  message("未能替换记录")
  return
 saves=[]
 state={"hp":100,"heat":100000,"meat":0,"eaten":0,"light":0,"heavy":0,"steps":0,"kills":{},"picked":{},"fires":{},"facts":{},"choices":{},"run":Time.get_unix_time_from_system()}
 enter("C1.01")
 cut("intro",225)

func checkpoint(fire):
 var health={}
 for e in foes: health[e.uid]=e.hp
 var snap={"version":3,"zones":zone_layouts,"state":state,"fire":fire,"id":Archive.LEVELS[fire],"layout":zone_layouts.get(Archive.LEVELS[fire],layout),"health":health,"loot":loot,"time":Time.get_datetime_string_from_system(false,true).substr(5,11),"echo":echo_x}
 if Archive.write_file(snap):
  saves=Archive.list_saves()
  message("已在篝火旁保存")
  play("chime",-7)
 else:
  reading_title="保存失败"
  reading="未能保存进度。\n请在篝火旁重试。"

func resume_snap(i):
 var valid=Archive.list_saves()
 if i>=valid.size():
  message("无法读取这份记录")
  return
 restore_snapshot(valid[i])

func restore_snapshot(snap):
 state=snap.state.duplicate(true)
 enter(snap.id,snap.layout,snap.get("zones",{}))
 loot=snap.loot.duplicate(true)
 for e in foes:
  e.hp=snap.health.get(e.uid,e.hp)
 echo_x=snap.echo
 if snap.version==1:
  # First release stores objects in local zone coordinates.
  var scale_x=(span-start_x)/(16.0*OLD_LENGTH[id])
  if echo_x>0: echo_x=start_x+echo_x*scale_x
  for item in loot:
   var x=start_x+item.p.x*scale_x
   item.p=slide(point_at(x,0),Vector2.ZERO)
 elif snap.version==2:
  # The previous world layout used the same zone order and larger spans.
  if echo_x>0: echo_x=remap_v2_x(echo_x)
  for item in loot:
   var lateral=item.p.y-lane(item.p.x)
   var new_x=remap_v2_x(item.p.x)
   item.p=slide(point_at(new_x,lateral),Vector2.ZERO)
 if echo_x>0: add_echo(echo_x,id)
 for s in spots:
  if s.k==snap.fire: p=s.p+Vector2(0,12)
 aim_camera(p-Vector2(280,200),true)
 banner_t=120
 target=focus_at()

func remap_v2_x(old_x: float)->float:
 var old_begin=0.0
 for segment in segments:
  var old_length=16.0*Book.V2_LENGTHS[segment.key]
  if old_x<=old_begin+old_length:
   var portion=clampf((old_x-old_begin)/old_length,0,1)
   return lerpf(segment.begin,segment.end,portion)
  old_begin+=old_length
 return world_end

func enter(level,locked=-1,layouts={}):
 id=level
 chapter=0 if id.begins_with("R") else int(id.substr(1,1))
 tier=severity()
 layout=tier if locked<0 else locked
 phase_seed=2.3
 start_x=0.0
 world_end=0.0
 span=0.0
 segments.clear()
 zone_layouts=layouts.duplicate(true)
 snow_tint=PALETTE[chapter]
 atmosphere=float(tier)
 arena=Vector2.ZERO
 mode="play"
 menu=""
 story=""
 reading=""
 reading_title=""
 reading_sign=false
 pending_save=""
 moving=false
 frozen_keys=true
 idle_ticks=0
 edges.clear()
 for arr in [spots,blocks,foes,loot,tracks,sparks,shadows,props]: arr.clear()
 summon={}
 boss={}
 target={}
 phase=0
 reset_action()
 immune=0
 dodge_cd=0
 snare=0
 heal_t=0
 world_tick=0
 notice_t=0
 dialogue=""
 dialogue_queue.clear()
 dialogue_timer.stop()
 reading_illustration=-1
 distance_since_step=0.0
 left_foot_next=true
 echo_x=0
 flash_time=0
 intro_hint=0
 face=Vector2.RIGHT
 aim_camera(Vector2.ZERO,true)
 fade=27
 banner_t=160 if id.ends_with(".01") else 0
 if id=="C5.B":
  p=Vector2(320,272)
  face=Vector2.UP
  spawn_boss()
  return
 if id=="R1":
  p=Vector2(236,264)
  spots=[
   {"k":"axe","p":Vector2(153,216)}, {"k":"door","p":Vector2(493,193)},
   {"k":"cold_stove","p":Vector2(206,207)}, {"k":"frost_window","p":Vector2(340,199)}
  ]
  face=Vector2.LEFT
  play("breath",-12)
  cut("wake",102)
  return
 if id=="R2":
  p=Vector2(320,318)
  face=Vector2.UP
  return
 # Only a new journey, load, or ending calls enter. Roads never call it.
 if locked>=0: zone_layouts[level]=locked
 grow_road("C1.01")
 select_zone(level)
 p=point_at(start_x,0)
 aim_camera(p-Vector2(248,202),true)
 snow_tint=PALETTE[chapter]
 atmosphere=float(tier)

func select_zone(key):
 for seg in segments:
  if seg.key!=key: continue
  id=key
  chapter=int(key.substr(1,1))
  start_x=seg.begin
  span=seg.end
  layout=zone_layouts[key]
  tier=severity()
  return

func grow_road(first):
 var key=first
 # Build the fixed run of road ahead. Conditional exits remain undecided.
 while key!="C5.B" and key!="R1" and not zone_layout_built(key):
  id=key
  chapter=int(id.substr(1,1))
  start_x=world_end
  span=start_x+Book.MAP[id][0]*16.0
  world_end=span
  layout=zone_layouts.get(id,severity())
  zone_layouts[id]=layout
  segments.append({"key":id,"begin":start_x,"end":span})
  place_zone()
  if id=="C1.05" or Book.EXTEND.has(id):
   if not state.choices.has(id): break
   key=state.choices[id]
  else:
   key=Book.after(id,1)
 if not state.kills.is_empty() and not state.facts.has("sign_echo") and first=="C2.01":
  add_echo(segments[5].begin+420,"C2.01")

func zone_layout_built(key):
 for seg in segments:
  if seg.key==key: return true
 return false

func zone_point(row) -> Vector2:
 return point_at(start_x+(span-start_x)*row[0]/100.0,row[2])

func place_zone():
 var index=0
 for row in Book.MAP[id].slice(1):
  var k=row[1]
  var xy=zone_point(row)
  if k in ["H","T","L"]:
   index+=1
   if layout in [2,4] and k=="H": xy.y-=row[2]*.65
   var uid=id+"."+k+str(index)
   if k=="T": blocks.append({"p":xy,"r":10})
   if state.kills.has(uid):
    if k=="T": spots.append({"p":xy,"k":"dead_tree"})
   else: add_foe(k,xy,uid)
  else:
   spots.append({"k":k,"p":xy,"zone":id})
   if k=="double": arena=Vector2(xy.x-158,lane(xy.x-82)-184)
 decorate()

func decorate():
 var rng=RandomNumberGenerator.new()
 rng.seed=id.hash() if id not in ["C3.02","C3.04"] else 281
 # Inner landmarks leave a bypass on both sides. Outer belts are scenery.
 # Continue a neutral belt of trees beyond branch markers before events spawn.
 var shared_exit=id=="C1.05" or Book.EXTEND.has(id)
 var shared_entry=id in ["C2.01","C2.X","C3.X","C4.X"] or (id in ["C3.01","C3.05","C4.05"] and not segments[-2].key.ends_with(".X"))
 var left=-480 if start_x==0 else int(start_x)+(120 if shared_entry else 0)
 var right=int(span)+(120 if shared_exit else 0)
 if id=="C5.03": right=int(arena.x)-60
 for x in range(left,right,48):
  var n=absi(x/48)
  var width=width_at(x)
  var trees=CANOPIES[chapter]
  var undergrowth=ROADSIDES[chapter]
  for side in [-1,1]:
   var xy=point_at(x+rng.randf_range(-14,14),side*(width+rng.randf_range(17,55)))
   var tree_index=posmod(n+2*side+(n/trees.size())%3,trees.size())
   var texture=trees[tree_index]
   var height=rng.randf_range(117,183)
   if side==1 and n%4!=0:
    texture=undergrowth[posmod(n*2+n/9,undergrowth.size())]
    height=rng.randf_range(19,43)
   if side<0:
    if chapter==2 and n%6==0:
     texture=["settlement1","settlement2","settlement3","settlement4"][posmod(n/6,4)]
     height=rng.randf_range(102,132)
    elif chapter==4 and n%8==0:
     texture="settlement7" if n%16==0 else "village3"
     height=111
    elif chapter==5 and n%7==0:
     texture="settlement0" if n%2==0 else "settlement5"
     height=131
   props.append([xy,texture,height,1.0])
   if n%3==0:
    var far_texture=trees[posmod(tree_index+3,trees.size())]
    var far_pos=xy+Vector2(rng.randf_range(-19,18),side*rng.randf_range(67,116))
    props.append([far_pos,far_texture,rng.randf_range(137,205),.67])
   if n%4==1:
    var shrub=point_at(x+rng.randf_range(-11,14),side*(width+rng.randf_range(-11,13)))
    props.append([shrub,undergrowth[posmod(n+3,undergrowth.size())],rng.randf_range(17,32),1.0])

  if n%13==0 and x>0: props.append([point_at(x,-82),"forest15",43,1.0])
  if n%17==3: props.append([point_at(x,-110),"interface12",26,1.0])
  if n%10==4 and x>start_x+200 and x<span-260:
   var free=true
   for row in Book.MAP[id].slice(1):
    if absf(start_x+(span-start_x)*row[0]/100.0-x)<155: free=false
   if id in FORKS and x-start_x<790: free=false
   if free:
    var q=point_at(x,rng.randf_range(-56,56))
    var tree=rng.randf()>.64
    blocks.append({"p":q,"r":10 if tree else 23})
    props.append([q,"forest2" if tree else "forest9",127 if tree else 33,1.0])
 if id in FORKS:
  var fork_x=int(start_x)+int((span-start_x)*.29)
  if id=="C2.03": fork_x=int(start_x)+730
  if id=="C1.04": fork_x=int(start_x)+408
  for x in range(fork_x,fork_x+185,44):
   if Book.MAP[id].slice(1).any(func(r):return absf(start_x+(span-start_x)*r[0]/100.0-x)<66): continue
   var q=point_at(x,0)
   blocks.append({"p":q,"r":26})
   props.append([q,"forest9" if x%3 else "forest5",31 if x%3 else 105,1.0])
 if id=="C1.01":
  spots.append({"k":"chimney","p":point_at(214,-112)})
  props.append([point_at(214,-112),"settlement3",71,1.0])
  props.append([point_at(-57,-51),"forest0",172,1.0])
 if shared_exit: props.append([point_at(span-50,-60),"forest15",52,1.0])
 props.sort_custom(func(a,b):return a[0].y<b[0].y)

func focus_at():
 var nearest={}
 var best=63.0
 for s in spots:
  if s.k=="axe" and state.facts.has("axe"): continue
  if s.k=="door" and state.facts.has("opened"): continue
  if not can_inspect(s.k): continue
  var d=p.distance_to(s.p)
  if d<best and clear_line(p,s.p):
   nearest=s
   best=d
 return nearest

func can_inspect(key: String)->bool:
 return Book.SIGNS.has(key) or key.begins_with("F") or key in ["axe","door"] or Book.DETAILS.has(key) or Book.FACTS.has(key)

func verb(k):
 if k=="axe": return "拿起斧头"
 if k=="door": return "推门"
 if k.begins_with("F"): return "保存进度" if state.fires.has(k) else "靠近篝火"
 if Book.SIGNS.has(k): return "读路牌"
 if Book.DETAILS.has(k): return "查看"+Book.DETAILS[k][0]
 if Book.FACT_TITLES.has(k): return "查看"+Book.FACT_TITLES[k]
 return "查看"

func interact():
 var k=target.k
 if k.begins_with("F"):
  for e in foes:
   if p.distance_to(e.p)<168 or (e.ai!="idle" and p.distance_to(e.p)<230):
    message("暂时无法休息")
    return
  pending_save=k
  return
 if k=="door":
  if state.facts.has("axe"):
   state.facts.opened=true
   play("door",-6)
   cut("open",45)
  else:
   flash_time=200
   play("hit",-15,.71)
   message("炉边有什么东西在发亮。")
  return
 if k=="axe":
  state.facts.axe=true
  cut("take",35)
  play("pick",-8)
  return
 reading_sign=Book.SIGNS.has(k)
 reading_illustration=ILLUSTRATIONS.get(k,-1)
 if reading_sign:
  var sign=Book.SIGNS[k]
  var key=target.get("zone",id)+"."+k
  if tier<2 or (k=="S7" and tier<4):
   sign=Book.SIGN_ALTERNATES.get(key,sign)
  if target.get("echo",false):
   sign=["折回来的路牌","前方就是家了。\n跟先前那块一样，连钉孔都在同一个地方。"]
  reading_title=sign[0]
  reading=sign[1]
  state.facts[key]=k
 elif Book.DETAILS.has(k):
  reading_title=Book.DETAILS[k][0]
  reading=Book.DETAILS[k][1]
 elif Book.FACTS.has(k):
  reading_title=Book.FACT_TITLES.get(k,"")
  reading=Book.FACTS[k][1]
 play("turn",-10)

func cut(key,duration):
 story=key
 story_t=0
 story_len=duration
 moving=false
 reset_action()
 edges.clear()
 frozen_keys=true
 notice_t=0

func finish_cut():
 var was=story
 story=""
 frozen_keys=true
 edges.clear()
 if Book.FACTS.has(was): state.facts[Book.FACTS[was][0]]=true
 match was:
  "intro":
   intro_hint=260
   state.facts.woke=true
  "fall": enter("R1")
  "good":
   end_text="冬天还没有结束，但她已经醒来了。"
   mode="end"
  "tomorrow":
   enter("C1.01")
   banner_t=0
   cut("again",210)
  "again":
   mode="end"
   end_text="你真的需要那把斧头吗？"
  "death": mode="dead"
  "double":
   # The last doorway and the fight share one coordinate system.
   state.choices[id]="C5.B"
   id="C5.B"
   foes.clear()
   spots=spots.filter(func(s):return s.k!="double")
   target={}
   spawn_boss()
   boss.p=point_at(arena.x+158,0)
   boss.wait_for=90


func mark_story():
 for s in spots:
  if s.get("zone","").ends_with(".X"): continue
  if s.k=="S2" and absf(s.p.x-p.x)<115 and not state.facts.has("tips"):
   state.facts.tips=true
   message("〔 "+key_label("attack")+" 〕"+("按两次出手，间隔越久蓄力越足" if prefs.toggle else "轻按挥动　按住蓄力，松开出手"),180)
  if Book.FACTS.has(s.k) and p.x>=s.p.x-82 and not state.facts.has(Book.FACTS[s.k][0]):
   var beat=Book.FACTS[s.k]
   if s.k=="double":
    cut(s.k,maxi(200,beat[1].length()*10))
    return true
   state.facts[beat[0]]=true
   dialogue_queue.append(beat[1])
   if dialogue_timer.is_stopped(): play_next_dialogue()
   if s.k=="sleep": play("pick",-9,.8)
   return false
 return false

func play_next_dialogue():
 if dialogue_queue.is_empty(): return
 dialogue=dialogue_queue.pop_front()
 dialogue_timer.start(clampf(dialogue.length()*.13,3.2,6.0))

func advance():
 if mark_story(): return
 if chapter==3 and not moving:
  idle_ticks+=1
 else: idle_ticks=0
 if p.x>=world_end-.01 and id!="C5.03":
  var gate=segments.back().key
  var dest=Book.after(gate,state.kills.size())
  state.choices[gate]=dest
  if dest=="R1":
   cut("fall",145)
   return
  grow_road(dest)
  select_zone(gate)
 if p.x<start_x or p.x>=span:
  var old_chapter=chapter
  for seg in segments:
   if p.x>=seg.begin and p.x<seg.end:
    if p.x>=span: state.choices[id]=seg.key
    select_zone(seg.key)
    if chapter!=old_chapter: banner_t=125
    break


func survival():
 var warm=false
 for s in spots:
  if not s.k.begins_with("F"): continue
  if state.fires.has(s.k) and state.fires[s.k]<1200 and p.distance_to(s.p)<=40:
   state.fires[s.k]+=1
   warm=true
   if state.fires[s.k]==720: play("pulse",-9)
  if world_tick%48==0 and p.distance_to(s.p)<105: play("ember",-20)
 if not warm: state.heat=maxi(0,state.heat-(7 if phase==2 else 5))
 if how_cold()>=2 and world_tick%119==0: play("breath",-14)
 if how_cold()==3 and world_tick%47==0: play("pulse",-10)
 for item in loot.duplicate():
  if p.distance_to(item.p)<=20 and clear_line(p,item.p):
   state.meat+=item.amount
   state.picked[item.uid]=item.amount
   loot.erase(item)
   play("pick",-9)
   if not state.facts.has("food"):
    message("〔 "+key_label("eat")+" 〕食用肉块　体温 +25%",180)
    state.facts.food=true

func simulation():
 if story!="":
  story_t+=1
  if story_t>=story_len: finish_cut()
  return
 if fade>0: fade-=1
 if banner_t>0: banner_t-=1
 if flash_time>0: flash_time-=1
 if intro_hint>0: intro_hint-=1
 target=focus_at()
 if push("use") and not target.is_empty() and act=="" and snare==0 and not push("dodge"):
  interact()
  if story!="" or reading!="": return
 world_tick+=1
 for s in sparks: s.left-=1
 sparks=sparks.filter(func(s):return s.left>0)
 if chapter==0:
  var v=motion()
  if v.length_squared()>.1: face=v
  travel(v*112/60.0)
  if id=="R1" and p.y<=169 and state.facts.has("opened"): enter("R2")
  elif id=="R2" and p.y<=129: cut("good",160)
  target=focus_at()
  return
 state.steps+=1
 player_step()
 survival()
 fight_step()
 tier=severity()
 if state.hp==0 or state.heat==0:
  cut("death",50)
  return
 snow_tint=snow_tint.lerp(PALETTE[chapter],.023)
 atmosphere=lerpf(atmosphere,float(tier),.023)
 if phase>0:
  aim_camera(arena)
  if boss.hp<=0:
   shadows.clear()
   summon={}
   foes=[boss]
   cut("tomorrow",220)
  return
 if pending_save!="":
  if not state.fires.has(pending_save): state.fires[pending_save]=0
  checkpoint(pending_save)
  pending_save=""
 target=focus_at()
 var lead=Vector2.ZERO if prefs.calm else face*28.0
 aim_camera(p-Vector2(280,202)+lead)
 advance()

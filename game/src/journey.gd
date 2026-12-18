extends "res://src/combat.gd"

const Archive=preload("res://src/archive.gd")
var saves=[]
var intro_hint=0
var flash_time=0
var screen_wait=0
var dialogue=""
var dialogue_queue: Array[String]=[]
var reading_illustration=-1
var reading_title=""
@onready var dialogue_timer: Timer=$DialogueTimer
const ILLUSTRATIONS={"photo":0,"mirror":1,"ruin":2,"broken":0,"stay":3,"double":3}
const PALETTE=[Color.WHITE,Color("f4f7ff"),Color("dce5f1"),Color("c9cbdc"),Color("d3dbe2"),Color("fff0da")]

func fresh():
 if not Archive.clear_current():
  message("未能替换记录")
  return
 saves=[]
 state={"hp":100,"heat":100000,"meat":0,"eaten":0,"light":0,"heavy":0,"steps":0,"kills":{},"gifts":{},"cleared":{},"picked":{},"fires":{},"facts":{},"choices":{},"run":Time.get_unix_time_from_system()}
 enter("C1.00")
 cut("intro",132)

func close_reading():
 reading=""
 reading_sign=false
 reading_title=""
 reading_illustration=-1
 reading_anchor=Vector2.ZERO
 reading_h=0.0
 reading_k=""
 reading_left=0


var entry={}
var wave=0
var incoming=[]
var wave_timer=0
var drift={}
var drift_cd=0
const FIRE_POS=Vector2(404,217)

func checkpoint(fire):
 var snap={"version":4,"state":state,"fire":fire,"id":id,"loot":loot,"time":Time.get_datetime_string_from_system(false,true).substr(5,11)}
 if Archive.write_file(snap):
  saves=Archive.list_saves()
  message("篝火已保存",95)
  play("chime",-7)
  var fire_pos=FIRE_POS
  for s in spots:
   if s.k==fire and not s.get("decor",false):
    fire_pos=s.p
    break
  # A real successful write emits one soft save halo only; never a phase-style combat ring.
  effect(fire_pos,"save_glow",48)
 else: message("未能保存进度，请在篝火旁重试")

func resume_snap(i):
 var valid=Archive.list_saves()
 if i>=valid.size():
  message("无法读取这份记录")
  return
 restore_snapshot(valid[i])

func restore_snapshot(snap):
 state=snap.state.duplicate(true)
 enter(snap.id,snap.loot)

func enter(level,items=[], arrival={}):
 stop_death_video()
 id=level
 room=Book.ROOMS.get(id,{})
 chapter=0 if id.begins_with("R") else int(id.substr(1,1))
 entry={"id":id,"state":state.duplicate(true),"loot":items.duplicate(true)}
 tier=severity()
 phase_seed=2.3
 world_origin=Vector2.ZERO
 snow_tint=PALETTE[chapter]
 atmosphere=float(tier)
 arena=Vector2.ZERO
 mode="play"
 menu=""
 story=""
 close_reading()
 pending_save=""
 moving=false
 frozen_keys=true
 edges.clear()
 for arr in [spots,blocks,foes,loot,tracks,sparks,shadows]: arr.clear()
 summon={}
 boss={}
 target={}
 phase=0
 reset_action()
 immune=0
 snare=0
 heal_t=0
 shake=0.0
 world_tick=0
 notice_t=0
 dialogue=""
 dialogue_queue.clear()
 dialogue_timer.stop()
 distance_since_step=0.0
 left_foot_next=true
 reset_combat()
 sealed=false
 barrier_progress=Passage.OPEN_STEPS
 entry_passage={}
 wave=0
 incoming.clear()
 gates.clear()
 drift={}
 drift_cd=60
 wave_timer=0
 loot=items.duplicate(true)
 last_uid=""
 flash_time=0
 intro_hint=0
 face=Vector2.RIGHT
 facing_left=false
 move_face=face
 aim_camera(Vector2.ZERO,true)
 fade=12
 if id=="C5.B":
  p=Vector2(320,272)
  face=Vector2.UP
  move_face=face
  if not arrival.is_empty(): p=arrival.p
  spawn_boss()
  return
 if id=="R1":
  p=Vector2(236,264)
  spots=[
   {"k":"axe","p":Vector2(153,216)}, {"k":"door","p":Vector2(493,193)},
   {"k":"cold_stove","p":Vector2(158,168)}, {"k":"frost_window","p":Vector2(320,150)}
  ]
  face=Vector2.LEFT
  facing_left=true
  play("breath",-12)
  cut("wake",102)
  return
 if id=="R2":
  p=Vector2(320,318)
  face=Vector2.UP
  return

 p=Vector2(121,204)
 if id=="C1.00": p=Vector2(385,204)
 if id=="C5.03": p=Vector2(256,213)
 if not arrival.is_empty(): p=arrival.p
 gates=room_gates(id)
 for cover in room.get("cover",[]):
  var center=Vector2(cover[1],cover[2])
  blocks.append({"p":center,"r":cover[3]})
  spots.append({"k":cover[0],"p":center,"decor":true})
 if room.has("note"):
  spots.append({"k":room.note,"p":Vector2(426,156) if id=="C1.00" else Vector2(196,135)})
 for note in room.get("observe",[]):
  spots.append({"k":note[0],"p":Vector2(note[1],note[2])})
 for i in room.get("offers",[]).size():
  var upgrade=room.offers[i]
  spots.append({"k":"reward","p":Vector2(248+i*144,218),"upgrade":upgrade,"room":id})
 if room.has("waves") and not state.cleared.has(id):
  sealed=true
  barrier_progress=0
  play("root",-15,.74)
  queue_wave()
  if room.has("gift"): message("头犬会连扑两次",110)
 else:
  if room.has("fire") and state.fires.has(room.fire): p=FIRE_POS+Vector2(0,22)
  unlock_room(false)

func unlock_room(won):
 sealed=false
 shots.clear()
 axe={}
 snare=0
 if won:
  state.cleared[id]=true
  play("root",-10,1.12)
  for gate in gates: effect(gate.p,"dust",22,.65)
  if room.has("gift"):
   state.gifts[id]=true
   message("获得强化　"+room.gift,153)
   play("chime",-6)
  elif last_uid!="":
   loot.append({"p":last_drop,"amount":1,"uid":last_uid})
   if id=="C1.01": message("霜藤已退　靠近肉块按 "+key_label("eat")+" 回温",130)
 if room.has("fire"):
  state.cleared[id]=true
  spots.append({"k":room.fire,"p":FIRE_POS})
 if id=="C2.02": add_foe("L",Vector2(242,248),"lost")
 for beat in room.get("beats",[]):
  var line=Book.FACTS[beat]
  if not state.facts.has(line[0]):
   state.facts[line[0]]=true
   dialogue_queue.append(line[1])
 if not dialogue_queue.is_empty(): play_next_dialogue()

# Every wave has deterministic slot keys. A missing, uncredited slot is re-telegraphed.
func spawn_point(slot):
 var candidates=[Vector2(363,166),Vector2(486,266),Vector2(496,143),Vector2(340,297),Vector2(86,139),Vector2(183,274),Vector2(255,196),Vector2(552,211)]
 if id=="C1.01": candidates[0]=Vector2(235,174)
 if id=="C1.02": candidates[1]=Vector2(65,303)
 for i in candidates.size():
  var q=candidates[(i+slot+wave*3)%candidates.size()]
  if id=="C3.02": q.x=640-q.x
  if spawn_is_free(q,105.0): return q
 # Fallback when a player and existing foes cover the authored spawn points.
 for x in range(78,570,56):
  for y in range(118,300,45):
   var q=Vector2(x,y)
   if spawn_is_free(q,105.0): return q
 return Vector2.ZERO

func spawn_is_free(q,player_gap,own_uid=""):
 if q.distance_to(p)<player_gap or not slide(q,Vector2.ZERO).is_equal_approx(q): return false
 if incoming.any(func(mark):return mark.uid!=own_uid and mark.p.distance_to(q)<52): return false
 return not foes.any(func(enemy):return enemy.p.distance_to(q)<52)

func queue_wave():
 var kinds=room.waves[wave]
 for i in kinds.length():
  var uid=id+"."+str(wave)+"."+str(i)
  if state.kills.has(uid) or foes.any(func(e):return e.uid==uid): continue
  var q=spawn_point(i)
  if q!=Vector2.ZERO: incoming.append({"k":kinds[i],"uid":uid,"p":q,"slot":i})
 if incoming.is_empty(): return
 wave_timer=48
 play("root",-15)

func tick_wave():
 if not incoming.is_empty():
  wave_timer-=1
  for mark in incoming:
   if wave_timer%12==0: effect(mark.p,"dust",16,.57)
   if wave_timer==0 and spawn_is_free(mark.p,64.0,mark.uid):
    var e=add_foe(mark.k,mark.p,mark.uid)
    e.slot=mark.slot
    e.cd=mark.slot*13
  if wave_timer==0: incoming.clear()
  else: return
 var left=false
 for i in room.waves[wave].length():
  var uid=id+"."+str(wave)+"."+str(i)
  if not state.kills.has(uid):
   if not foes.any(func(e):return e.uid==uid):
    queue_wave()
    return
   left=true
 if left or not foes.is_empty(): return
 if wave+1<room.waves.size():
  wave+=1
  queue_wave()
 else: unlock_room(true)

func room_gates(level: String)->Array:
 var data=Book.ROOMS.get(level,{})
 var paths=[]
 if data.has("next"):
  paths.append(Passage.make(data.get("next_dir","right"),data.next))
 if data.has("alt"):
  paths.append(Passage.make(data.get("alt_dir","up"),data.alt,true))
 return paths

# Rebase the room, camera and player by the same amount at the end of the tunnel.
func cross_gate(gate):
 state.choices[id]=gate.dest
 if gate.dest=="R1":
  drift={}
  if state.kills.is_empty(): cut("fall",125)
  return
 var offset=Passage.offset(gate)
 var next_origin=world_origin+offset
 var previous_tint=snow_tint
 var previous_cam=(camera.get_screen_center_position()-Vector2(640,360))*.5
 var old_tracks=tracks.duplicate(true)
 var old_tick=world_tick
 var old_heading=face
 var old_move_face=move_face
 var old_side=facing_left
 var arrival={"p":p-offset}
 var path_back=gate.duplicate()
 path_back.p=gate.entry
 path_back.direction=-gate.direction
 var link={"level":id,"offset":-offset,"source":gate,"inbound":path_back}
 enter(gate.dest,[],arrival)
 entry_passage=link
 world_origin=next_origin
 snow_tint=previous_tint
 fade=0
 face=old_heading
 move_face=old_move_face
 facing_left=old_side
 moving=true
 for track in old_tracks:
  if track[0].distance_to(p+offset)>310: continue
  tracks.append([track[0]-offset,track[1]-old_tick,track[2],track[3]])
 aim_camera(previous_cam-offset,true)

func update_passage_camera():
 var goal=Vector2.ZERO
 for passage in gates:
  if sealed: break
  var relative: Vector2=p-passage.p
  var along=relative.dot(passage.direction)
  if absf(relative.dot(passage.direction.orthogonal()))>Passage.HALF_WIDTH+24: continue
  var weight=smoothstep(-68.0,42.0,along)
  if weight>.0:
   goal=(p-Vector2(320,180))*weight
   break
 if goal==Vector2.ZERO and not entry_passage.is_empty():
  var entry_gate=entry_passage.inbound
  var depth=(p-entry_gate.p).dot(-entry_gate.direction)
  if depth<175.0:
   goal=(p-Vector2(320,180))*(1.0-smoothstep(14.0,175.0,depth))
 if prefs.calm: goal=cam.lerp(goal,.14)
 aim_camera(goal)

func check_exit()->bool:
 if sealed or barrier_progress<Passage.OPEN_STEPS: return false
 for gate in gates:
  var relative: Vector2=p-gate.p
  if absf(relative.dot(gate.direction.orthogonal()))>Passage.HALF_WIDTH+.1: continue
  var along=relative.dot(gate.direction)
  if gate.dest=="C5.B" and along>=-34.0 and not state.facts.has("home_blocked"):
   cut("double",212)
   return true
  if along>=Passage.LENGTH-.01:
   cross_gate(gate)
   return true
 return false

func reward_state(spot: Dictionary)->String:
 var rid=str(spot.get("room",id))
 var claim_key="reward:"+rid
 var chosen=str(state.facts.get(claim_key,""))
 if chosen!="":
  return "chosen" if str(spot.get("upgrade",""))==chosen else "gone"
 if state.gifts.has(spot.get("upgrade","")): return "chosen"
 return "available"

func reward_available(spot: Dictionary)->bool:
 return reward_state(spot)=="available"

func focus_at():
 if interaction_locked(): return {}
 var nearest={}
 var best=63.0
 for s in spots:
  if s.k=="reward" and not reward_available(s): continue
  if s.get("decor",false) or (sealed and s.k.begins_with("F")): continue
  if s.k=="axe" and state.facts.has("axe"): continue
  if s.k=="door" and state.facts.has("opened"): continue
  if not can_inspect(s.k): continue
  var d=p.distance_to(s.p)
  if d<best and clear_line(p,s.p):
   nearest=s
   best=d
 return nearest

func can_inspect(key: String)->bool:
 return Book.SIGNS.has(key) or key.begins_with("F") or key in ["axe","door","reward"] or Book.DETAILS.has(key) or Book.FACTS.has(key)

func verb(k):
 if k=="reward": return "获得"+Book.gift_name(target.upgrade)
 if k=="axe": return "拿起斧头"
 if k=="door": return "推门"
 if k.begins_with("F"): return "保存进度" if state.fires.has(k) else "保存　生命 +15"
 if Book.SIGNS.has(k): return "读路牌"
 if Book.DETAILS.has(k): return "查看"+Book.DETAILS[k][0]
 if Book.FACT_TITLES.has(k): return "查看"+Book.FACT_TITLES[k]
 return "查看"

func interact():
 if interaction_locked(): return
 var k=target.k
 if reading!="" and reading_k==k and reading_anchor.distance_to(target.p)<.5:
  close_reading()
  return
 if k=="reward":
  if reward_available(target):
   state.gifts[target.upgrade]=true
   state.facts["reward:"+id]=target.upgrade
   play("chime",-6)
   effect(target.p,"warm",34)
   message("获得「"+Book.gift_name(target.upgrade)+"」  "+Book.UPGRADES[target.upgrade][1],180)
  return
 if k.begins_with("F"):
  if not state.fires.has(k):
   state.fires[k]=0
   state.hp=mini(100,state.hp+15)
   effect(p,"warm",24)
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
 reading_anchor=target.p
 reading_k=k
 reading_left=0
 play("turn",-10)

func begin_death():
 if death_active: return
 close_reading()
 story=""
 story_t=0
 moving=false
 reset_action()
 edges.clear()
 frozen_keys=true
 notice_t=0
 shake=0.0
 mode="dead"
 menu=""
 death_active=true
 death_menu_ready=false
 death_done=false
 death_video_finished=false
 death_max_pos=0.0
 death_menu_alpha=0.0
 death_elapsed=0.0
 death_progress=0.0
 death_fallback=false
 if video_player!=null and video_player.stream!=null:
  video_player.visible=true
  video_player.position=Vector2(160,0)
  video_player.size=Vector2(960,720)
  video_player.expand=true
  video_player.position=Vector2(160,0)
  video_player.size=Vector2(960,720)
  video_player.paused=false
  video_player.volume_db=0.0
  video_player.stop()
  video_player.stream_position=0.0
  video_player.play()
 else:
  death_fallback=true
  if video_player!=null: video_player.visible=false



func stop_death_video():
 if video_player!=null:
  video_player.stop()
  video_player.visible=false
  video_player.stream_position=0.0
  video_player.paused=false
 death_active=false
 death_menu_ready=false
 death_done=false
 death_video_finished=false
 death_max_pos=0.0
 death_menu_alpha=0.0
 death_elapsed=0.0
 death_progress=0.0
 death_fallback=false

func on_death_video_finished():
 death_video_finished=true

func cut(key,duration):
 close_reading()
 story=key
 story_t=0
 story_len=duration
 moving=false
 reset_action()
 edges.clear()
 frozen_keys=true
 notice_t=0
 shake=0.0

func finish_cut():
 var was=story
 story=""
 frozen_keys=true
 edges.clear()
 if Book.FACTS.has(was): state.facts[Book.FACTS[was][0]]=true
 match was:
  "intro":
   intro_hint=145
   state.facts.woke=true
  "fall": enter("R1")
  "good":
   end_text="冬天还没有结束，但她已经醒来了。"
   mode="end"
   screen_wait=120
  "tomorrow":
   enter("C1.00")
   cut("again",210)
  "again":
   mode="end"
   screen_wait=120
   end_text="你真的需要那把斧头吗？"
  "death": begin_death()

func play_next_dialogue():
 if dialogue_queue.is_empty(): return
 dialogue=dialogue_queue.pop_front()
 dialogue_timer.start(clampf(dialogue.length()*.13,3.2,6.0))

func survival():
 if room.has("offers") or room.has("observe"): return
 var warm=false
 for s in spots:
  if not s.k.begins_with("F"): continue
  if state.fires.has(s.k) and state.fires[s.k]<1200 and p.distance_to(s.p)<=40:
   state.fires[s.k]+=1
   warm=true
   if state.fires[s.k]==720: play("pulse",-9)
  if world_tick%48==0 and p.distance_to(s.p)<105: play("ember",-20)
 if not warm: state.heat=maxi(0,state.heat-(HEAT_DRAIN_HUNGRY if phase==2 else HEAT_DRAIN))
 if how_cold()>=2 and world_tick%119==0: play("breath",-14)
 if how_cold()==3 and world_tick%47==0: play("pulse",-10)


func snow_drift():
 drift_cd-=1
 if drift_cd==0:
  drift={"p":p,"left":54}
  play("alarm",-11)
  drift_cd=99
 if drift.is_empty(): return
 drift.left-=1
 if drift.left==0:
  if drift.p.distance_to(p)<42: damage=12
  effect(drift.p,"dust",23,1.6)
  drift={}

func simulation():
 if interaction_locked():
  target={}
  if reading!="": close_reading()
 if story!="":
  story_t+=1
  if story_t>=story_len: finish_cut()
  return
 if fade>0: fade-=1
 if flash_time>0: flash_time-=1
 if intro_hint>0: intro_hint-=1
 target=focus_at()
 if reading!="":
  if reading_k=="":
   reading_anchor=p
   reading_left-=1
   if reading_left<=0: close_reading()
  elif target.is_empty() or target.k!=reading_k or target.p.distance_to(reading_anchor)>.5:
   close_reading()
 if push("use") and not target.is_empty() and act=="" and axe.is_empty() and snare==0 and not push("dodge"):
  interact()
  if story!="": return
 if not sealed: barrier_progress=mini(barrier_progress+1,Passage.OPEN_STEPS)
 if dev_health: state.hp=100
 world_tick+=1
 if shake>0: shake=maxf(0.0,shake-.75)
 for s in sparks: s.left-=1
 sparks=sparks.filter(func(s):return s.left>0)
 if chapter==0:
  var v=motion()
  if v.length_squared()>.1:
   face=v
   if absf(v.x)>.08: facing_left=v.x<0
  travel(v*WALK_SPEED/STEP_RATE)
  if id=="R1" and p.y<=169 and state.facts.has("opened"): enter("R2")
  elif id=="R2" and p.y<=129: cut("good",160)
  target=focus_at()
  return
 state.steps+=1
 player_step()
 survival()
 fight_step(snow_drift if id=="C1.S" else Callable())
 tier=severity()
 if state.hp==0 or state.heat==0:
  begin_death()
  return
 if check_exit(): return
 snow_tint=snow_tint.lerp(PALETTE[chapter],.023)
 atmosphere=lerpf(atmosphere,float(tier),.023)
 if phase>0:
  update_passage_camera()
  if boss.hp<=0:
   shadows.clear()
   shots.clear()
   axe={}
   mirror_axe={}
   summon={}
   foes=[boss]
   cut("tomorrow",220)
  return
 if pending_save!="":
  checkpoint(pending_save)
  pending_save=""
 if sealed: tick_wave()
 target=focus_at()
 update_passage_camera()

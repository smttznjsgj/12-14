extends "res://src/base.gd"

# Wind-up, active steps, total steps, range, angle, damage.
const COMBO=[[4,5,17,41,112,10],[4,5,17,44,128,12],[6,6,27,49,146,18]]
const DUR={"roll":12,"eat":36,"hurt":15}
const ROLL_BUFFER_STEPS=3
const STRIKES={
 "light":[30,6,54,34,100,10],
 "heavy":[60,9,78,52,150,18],
 "dash":[42,18,66,144,0,12],
 "cast":[48,54,50,216,0,14]
}
var combo=0
var chain_left=0
var cast_cd=0
var facing_left=false
var last_danger=-100
var mirror_axe={}

func reset_combat():
 combo=0
 chain_left=0
 cast_cd=0
 facing_left=false
 last_danger=-100
 mirror_axe={}
 axe={}
 shots.clear()

func attack_direction():
 if mouse_aim:
  var cursor_pos=get_global_mouse_position()*.5
  for e in foes:
   if e.k=="L": continue
   var center=e.p-Vector2(0,{"C":32,"T":42,"B":20}.get(e.k,14))
   if center.distance_to(cursor_pos)<(35 if e.k=="T" else 24) and e.p.distance_to(p)>1 and clear_line(p,e.p):
    return p.direction_to(e.p)
  var aim=cursor_pos-p
  if aim.length()>3: return aim.normalized()
 if pad:
  for device in Input.get_connected_joypads():
   var aim=Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y))
   if aim.length()>.26: return aim.normalized()
 var best=INF
 var dir=move_face
 for e in foes:
  if e.k=="L" or e.hp<=0: continue
  var delta_pos=e.p-p
  var angle=absf(move_face.angle_to(delta_pos))
  var score=angle*95+delta_pos.length()
  if angle<.62 and delta_pos.length()>1 and delta_pos.length()<184 and score<best and clear_line(p,e.p):
   best=score
   dir=delta_pos.normalized()
 return dir

func roll_immune_start()->int:
 return 1 if state.gifts.has("dash_cycle") else 2

func roll_immune_end()->int:
 return 11 if state.gifts.has("C4.X") else 10

func throw_cooldown()->int:
 return 48 if state.gifts.has("cast_cycle") else 60

func roll_speed()->float:
 return 5.5 if state.gifts.has("dash_range") else 4.0

func player_step():
 moving=false
 var v=motion()
 if v!=Vector2.ZERO: move_face=v
 immune=maxi(0,immune-1)
 cast_cd=maxi(0,cast_cd-1)
 snare=maxi(0,snare-1)
 heal_t=maxi(0,heal_t-1)
 if act=="": chain_left=maxi(0,chain_left-1)
 var duration=COMBO[combo][2] if act=="slash" else DUR.get(act,0)
 var queued=""
 if act!="" and age>=duration:
  if act=="slash": chain_left=18 if combo<2 else 0
  queued=buffered
  reset_action()
 if act=="eat" and age==24 and state.heat<100000:
  for item in loot:
   if item.uid==eat_uid:
    loot.erase(item)
    state.picked[item.uid]=item.amount
    finish_meal(item.amount)
    break
 if act=="" and v!=Vector2.ZERO: face=move_face
 var cancel=act in ["","slash"] or (act=="eat" and age<24)
 if (push("dodge") or queued=="roll" or buffered=="roll") and cancel and snare==0:
  reset_action("roll")
  chain_left=0
  face=move_face
  play("swish",-13)
 elif act=="slash":
  if buffered=="":
   if push("attack"): buffered="attack"
   elif push("cast") and cast_cd<=duration-age: buffered="cast"
 elif act=="roll":
  # Fresh taps in the short tail only; a new dodge has priority and holding never repeats.
  if age>=duration-ROLL_BUFFER_STEPS:
   if push("dodge") and snare==0: buffered="roll"
   elif buffered=="":
    if push("attack"): buffered="attack"
    elif push("cast") and cast_cd<=duration-age: buffered="cast"
 elif act!="" and age>=duration-6:
  # An unavailable dodge or throw should not displace a queued follow-up.
  if push("dodge") and snare==0: buffered="roll"
  elif buffered=="":
   if push("attack"): buffered="attack"
   elif push("cast") and cast_cd<=duration-age: buffered="cast"
 elif act=="" and axe.is_empty() and not snare:
  if not interaction_locked() and push("eat"):
   var item=near_meat()
   if item.is_empty(): message("靠近肉块再进食",64)
   elif state.heat>=100000: message("现在还不冷",64)
   else:
    reset_action("eat")
    eat_uid=item.uid
    chain_left=0
  elif push("cast") or queued=="cast":
   if cast_cd==0:
    face=attack_direction()
    axe={"p":p,"f":face,"t":0,"back":false,"hits":{}}
    chain_left=0
    state.heavy+=1
    play("swish",-5,.84)
  elif push("attack") or queued=="attack" or (prefs.repeat and holding("attack") and not frozen_keys):
   face=attack_direction()
   combo=(combo+1)%3 if chain_left>0 else 0
   reset_action("slash")
   play(["axe_swing_1","axe_swing_2","axe_swing_heavy"][combo],-8)
 if absf(face.x)>.08: facing_left=face.x<0
 if act=="roll" and age<12:
  travel(face*roll_speed())
  if age%3==0: effect(p,"dust",13)
 elif act in ["","slash"] and snare==0:
  travel(v*(CLEAR_ROOM_SPEED if leaving_room() else WALK_SPEED)/STEP_RATE)

func finish_meal(chunks: int):
 state.eaten+=chunks
 state.heat=mini(100000,state.heat+25000*chunks)
 heal_t=35
 play("pick",-7,1.22)
 effect(p,"warm",26)
 if phase==2:
  boss.hp=mini(600,boss.hp+18)
  effect(boss.p,"warm",36)
  play("chime",-10,.65)

func sector(origin,dir,q,r,deg,body=7):
 var diff=q-origin
 if diff.length()>r+body: return false
 if diff.length()<=body: return true
 var angle=absf(dir.angle_to(diff))
 var half=deg_to_rad(deg*.5)
 if angle<=half: return true
 var side=dir.rotated(half*signf(dir.angle_to(diff)))
 return Geometry2D.get_closest_point_to_segment(q,origin,origin+side*r).distance_to(q)<=body

func hit_enemy(e,amount,force):
 if e.k=="T" and e.ai=="rest": amount+=5
 e.hp=0 if dev_damage else maxi(0,e.hp-amount)
 e.flash=12
 effect(e.p,"impact",14,1.4 if force>=10 else 1.0)
 if e.k in ["H","A","B"] and e.ai not in ["warn","pounce","active"]:
  knock(e,force if e.k=="H" else force*.25)
 shake=maxf(shake,5.0 if force>=10 else 2.6)
 play("hit_wood" if e.k=="T" else "hit",-6,.91 if force>8 else 1.08)
 if e.hp==0 and e.k!="B": register_kill(e)

func swing_radius():
 return COMBO[combo][3]+(14 if combo==2 and state.gifts.has("C2.X") else 0)

func strike():
 if act!="slash": return
 var a=COMBO[combo]
 if age<a[0] or age>=a[0]+a[1]: return
 if age==a[0]:
  state.light+=1
  for b in blocks:
   if sector(p,face,b.p,swing_radius(),a[4],b.r):
    play("hit_stone",-10)
    effect(b.p+b.p.direction_to(p)*b.r,"impact",8,.44)
    break
 for e in foes:
  if e.k=="L" or hit_list.has(e.uid) or e.hp<=0: continue
  if sector(p,face,e.p,swing_radius(),a[4],12 if e.k=="T" else 9) and clear_line(p,e.p):
   hit_list[e.uid]=true
   hit_enemy(e,a[5],15 if combo==2 else 2)

func fly_axe():
 if axe.is_empty(): return
 var start=axe.p
 axe.t+=1
 var range_boost=state.gifts.has("cast_range")
 var dest=start.move_toward(p,15.0 if range_boost else 12.0) if axe.back else start+axe.f*(10.0 if range_boost else 8.0)
 var end=ray_end(start,dest) if not axe.back else dest
 var wall=not end.is_equal_approx(dest)
 axe.p=end
 # A returning axe travels through cover but does no damage along the occluded segment.
 if clear_line(start,end):
  for e in foes:
   if e.hp<=0 or e.k=="L" or axe.hits.has(e.uid): continue
   var closest=Geometry2D.get_closest_point_to_segment(e.p,start,end)
   if e.p.distance_to(closest)<=16 and clear_line(closest,e.p):
    axe.hits[e.uid]=true
    hit_enemy(e,20 if axe.back and state.gifts.has("C3.X") else 12,4)
 if not axe.back and (wall or axe.t>=20):
  axe.back=true
  axe.hits.clear()
  play("hit_stone" if wall else "swish",-11,1.23)
 elif axe.back and (axe.p.distance_to(p)<4 or axe.t>=42):
  axe={}
  cast_cd=throw_cooldown()
  if state.gifts.has("catch_guard"): immune=maxi(immune,12)
  play("pick",-15,1.45)

func knock(e,dist: float):
 var away=e.p-p
 if away.length_squared()<.01: away=face
 e.p=slide(e.p,away.normalized()*dist)

func hurt():
 if dev_health or damage==0 or immune>0 or (act=="roll" and age>=roll_immune_start() and age<=roll_immune_end()): return
 state.hp=maxi(0,state.hp-damage)
 immune=48
 shake=maxf(shake,4.0 if damage<15 else 6.5)
 if root_hit: snare=30
 chain_left=0
 reset_action("hurt")
 play("snd_hurt1",-6,.92)
 effect(p,"harm",20)

# Navigate via a short path around the inflated silhouettes of cover pieces.
func approach(e,to,speed):
 var goal=limit(to)
 var offset=goal-e.p
 if offset.length()<1: return
 var dir=offset.normalized()
 var nearest=INF
 var turn=dir
 for b in blocks:
  var toward=b.p-e.p
  var distance=toward.length()
  if distance>=nearest or toward.dot(dir)<=0: continue
  if Geometry2D.get_closest_point_to_segment(b.p,e.p,goal).distance_to(b.p)>=b.r+8: continue
  nearest=distance
  var side=signf(toward.cross(dir))
  if side==0: side=1
  turn=toward.normalized().rotated(side*(asin(minf(1,(b.r+8)/maxf(1,distance)))+.06))
 var move=turn*speed/60.0
 var next=slide(e.p,move)
 if next.distance_squared_to(e.p)<.06:
  next=slide(e.p,move.rotated(1.42))
  if next.distance_squared_to(e.p)<.06: next=slide(e.p,move.rotated(-1.42))
 e.f=turn
 e.p=next

func dash(e,v,r,dmg):
 var before=e.p
 e.p=ray_end(before,before+e.f*v,7.0)
 if not e.hit and p.distance_to(Geometry2D.get_closest_point_to_segment(p,before,e.p))<=r+7 and clear_line(e.p,p):
  damage=maxi(damage,dmg)
  e.hit=true

# Reserve attack windows, including the second jump. No crowd of simultaneous windups.
func can_warn(delay):
 var count=shots.size()
 var due=world_tick+delay
 if abs(due-last_danger)<24: return false
 for other in foes:
  if other.ai in ["warn","pounce","active"]:
   count+=1
   var impact=other.get("due",-1000)
   if abs(due-impact)<24: return false
   if other.k=="B" and other.move_name=="cast" and abs(due-impact-27)<24: return false
 return count<2

func warn(e,delay):
 e.ai="warn"
 e.due=world_tick+delay
 e.t=0
 e.hit=false
 e.aim=p
 e.f=e.p.direction_to(p) if e.p.distance_to(p)>1 else Vector2.RIGHT
 play("bark" if e.k in ["H","A"] else "alarm",-10,1.36 if e.k=="C" else .9)

func hound(e,d):
 var alpha=e.k=="A"
 match e.ai:
  "warn":
   if e.t<e.delay: return
   last_danger=world_tick
   e.ai="pounce"
   e.t=0
   effect(e.p,"dust",13)
   play("swish",-8)
  "rest":
   if e.t<7: e.p=ray_end(e.p,e.p+e.f*(7-e.t)*.38,7.0)
   if e.t>=(78 if alpha else 36): e.ai="chase"
   return
  "turn":
   e.f=e.p.direction_to(p)
   if can_warn(32):
    e.delay=32
    warn(e,32)
   return
 if e.ai=="pounce":
  dash(e,7 if alpha else 6,10,16 if alpha else 15)
  if e.t>=14:
   if alpha and not e.second:
    e.second=true
    e.ai="turn"
   else:
    e.ai="rest"
    e.second=false
    e.cd=113 if alpha else 99
   e.t=0
   effect(e.p,"dust",12)
  return
 e.ai="chase"
 if d<=(94 if alpha else 76) and e.cd==0 and clear_line(e.p,p) and can_warn(42):
  e.delay=42
  warn(e,42)
  return
 var side=1 if e.slot%2==0 else -1
 var leader=true
 for other in foes:
  if other.k in ["H","A"] and other!=e and other.cd==0 and other.p.distance_to(p)<d:
   leader=false
   break
 var goal=p
 if e.cd>25:
  goal=p+p.direction_to(e.p).rotated(side*.72)*116
 elif not leader and d>96:
  goal=p+e.p.direction_to(p).orthogonal()*side*64
 if d>20 or e.cd>25:
  approach(e,goal,117 if alpha else 102)
  if e.cd>25: e.f=e.p.direction_to(p)

func tree_ai(e,d):
 if e.ai=="warn":
  if e.t>=60:
   last_danger=world_tick
   if p.distance_to(e.aim)<=31 and clear_line(e.p,p):
    damage=maxi(damage,10)
    root_hit=true
   effect(e.aim,"root",24)
   shake=maxf(shake,4.5)
   play("root",-6)
   e.ai="rest"
   e.t=0
   e.cd=125
  return
 if e.ai=="rest":
  if e.t>=75: e.ai="idle"
  return
 e.ai="idle"
 if d>70.0:
  approach(e,p,36)
 if e.cd==0 and d<=245 and clear_line(e.p,p) and can_warn(60): warn(e,60)

func crow(e,d):
 if e.ai=="warn":
  if e.t>=39:
   last_danger=world_tick
   shots.append({"p":e.p,"f":e.f,"life":86})
   play("swish",-8,1.7)
   e.ai="rest"
   e.t=0
   e.cd=114
  return
 if e.ai=="rest" and e.t<60: return
 e.ai="fly"
 if d<267 and clear_line(e.p,p) and e.cd==0 and can_warn(39):
  warn(e,39)
  return
 var side=1 if (int(world_tick/83.0)+e.slot)%2==0 else -1
 var goal=p
 if d<230 and clear_line(e.p,p):
  goal=p+p.direction_to(e.p).rotated(side*.61)*171
 approach(e,goal,84)
 e.f=e.p.direction_to(p)

func advance_ice():
 for shard in shots:
  var next=shard.p+shard.f*5.2
  var end=ray_end(shard.p,next)
  shard.life-=1
  var contact=Geometry2D.get_closest_point_to_segment(p,shard.p,end)
  if p.distance_to(contact)<=11 and clear_line(contact,p):
   damage=maxi(damage,9)
   shard.life=0
  elif not end.is_equal_approx(next):
   shard.life=0
   effect(end,"ice",12,.48)
  shard.p=end
 shots=shots.filter(func(a):return a.life>0)

func wanderer(e,d):
 if d<94 and not e.said:
  message("「我想回家。」")
  e.said=true
 e.ai="cover" if d<63 else "idle"

func spawn_boss():
 boss=add_foe("B",arena+Vector2(320,112),"sleeper")
 boss.seq=["cast","cast","heavy","light"] if state.heavy>state.light else ["light","heavy","light","cast"]
 boss.stage_time=0
 boss.wave=0
 boss.index=0
 boss.wait_for=60
 boss.move_name=""
 phase=1

func update_phase():
 if phase==0 or boss.hp<=0: return
 var to=3 if boss.hp<180 else (2 if boss.hp<=420 else 1)
 if to<=phase: return
 phase=to
 boss.ai="idle"
 boss.t=0
 boss.wait_for=60
 boss.stage_time=0
 boss.cd=0
 boss.index=0
 mirror_axe={}
 summon={}
 shadows.clear()
 foes=[boss]
 play("alarm",-4,.73)
 effect(boss.p,"phase",55)

func hunger():
 if not summon.is_empty():
  summon.left-=1
  if summon.left<=0:
   if summon.p.distance_to(p)<64:
    summon.p=Vector2(536 if p.x<320 else 104,248)
    summon.left=48
    return
   add_foe("H",summon.p,"C5.B.wave"+str(boss.wave))
   summon={}
  return
 if boss.wave>=2 or boss.stage_time<[60,2700][boss.wave] or foes.size()>1 or boss.ai=="warn": return
 var q=arena+Vector2(536 if p.x<arena.x+320 else 104,248)
 summon={"p":q,"left":60}
 boss.wave+=1
 play("root",-12)

func projections():
 for offset in [24,60]:
  if boss.t==offset:
   var side=1 if (offset==24)==(boss.index%2==0) else -1
   var start=limit(p+Vector2(side*88,-32 if offset==24 else 32))
   if start.distance_to(p)<58: start=limit(p+Vector2(-side*88,32))
   shadows.append({"p":start,"f":start.direction_to(p),"hit":false,"t":0})
   play("alarm",-12,1.35)
 for s in shadows:
  if s.t>=42 and s.t<54: dash(s,112.0/12,10,8)
  s.t+=1
 shadows=shadows.filter(func(s):return s.t<60)

func boss_step(e,d):
 e.stage_time+=1
 if phase==2: hunger()
 if e.wait_for>0:
  e.wait_for-=1
  return
 if e.ai=="idle":
  var choice="light" if phase==3 else e.seq[e.index%e.seq.size()]
  if choice!="cast" and phase!=3 and d>72 and d<=176 and e.cd==0 and summon.is_empty() and foes.size()==1:
   choice="dash"
  elif d>STRIKES[choice][3]:
   approach(e,p,70)
   return
  if not can_warn(STRIKES[choice][0]): return
  if choice=="cast" and not can_warn(STRIKES[choice][0]+27): return
  e.due=world_tick+STRIKES[choice][0]
  if choice!="dash": e.index+=1
  e.ai="warn"
  e.move_name=choice
  e.t=0
  e.hit=false
  e.f=e.p.direction_to(p) if d>1 else Vector2.DOWN
  if choice=="dash": effect(e.p,"dust",11)
  play("alarm",-10,.74 if choice=="heavy" else 1.1)
 if phase==3: projections()
 var a=STRIKES[e.move_name]
 if e.t>=a[0] and e.t<a[0]+a[1]:
  e.ai="active"
  if e.t==a[0]:
   last_danger=world_tick
   play("swish",-7,.9 if e.move_name=="dash" else 1.06)
   if e.move_name=="dash": effect(e.p,"dust",12)
  if e.move_name=="cast":
   var t=e.t-a[0]
   if t==0:
    mirror_axe={"p":e.p,"hit":false,"tip":ray_end(e.p,e.p+e.f*a[3])}
   if t==27:
    mirror_axe.hit=false
    play("swish",-7,1.28)
   var prev=mirror_axe.p
   mirror_axe.p=e.p.lerp(mirror_axe.tip,mini(t+1,53-t)/27.0)
   if not mirror_axe.hit and Geometry2D.get_closest_point_to_segment(p,prev,mirror_axe.p).distance_to(p)<16:
    mirror_axe.hit=true
    damage=maxi(damage,a[5])
   if t==53: mirror_axe={}
  elif e.move_name=="dash":
   dash(e,8,12,a[5])
   e.cd=300
  elif not e.hit and sector(e.p,e.f,p,a[3],a[4]):
   damage=maxi(damage,a[5])
   e.hit=true
 elif e.t>=a[0]+a[1]:
  if e.t==a[0]+a[1] and e.move_name=="dash": effect(e.p,"dust",12)
  e.ai="rest"
  if e.t>=(180 if phase==3 else a[0]+a[1]+a[2]+36):
   e.ai="idle"
   e.t=0

func fight_step(environment: Callable=Callable()):
 damage=0
 root_hit=false
 if environment.is_valid(): environment.call()
 advance_ice()
 for e in foes.duplicate():
  e.t+=1
  e.cd=maxi(0,e.cd-1)
  e.flash=maxi(0,e.flash-1)
  var d=e.p.distance_to(p)
  match e.k:
   "H","A": hound(e,d)
   "L": wanderer(e,d)
   "T": tree_ai(e,d)
   "C": crow(e,d)
   "B": boss_step(e,d)
  if e.ai in ["chase","fly"]:
   for other in foes:
    if other!=e and other.p.distance_to(e.p)<28:
     e.p=slide(e.p,other.p.direction_to(e.p)*.83)
 strike()
 fly_axe()
 foes=foes.filter(func(e):return e.hp>0 or e.k=="B")
 hurt()
 update_phase()
 age+=1

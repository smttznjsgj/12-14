extends "res://src/base.gd"

const DUR={"light":30,"heavy":48,"roll":20,"eat":36,"hurt":15}
const STRIKES={
 "light":[30,6,54,34,100,10],
 "heavy":[60,9,78,52,150,18],
 "dash":[42,18,66,144,0,12]
}

func player_step():
 moving=false
 var v=motion()
 if immune>0: immune-=1
 if dodge_cd>0: dodge_cd-=1
 if snare>0: snare-=1
 if heal_t>0: heal_t-=1
 var queued=""
 if DUR.has(act) and age>=DUR[act]:
  queued=buffered
  reset_action()
 if act=="eat" and age==24 and state.meat>0 and state.heat<100000:
  state.meat-=1
  state.eaten+=1
  state.heat=mini(100000,state.heat+25000)
  heal_t=35
  play("pick",-7,1.22)
  effect(p,"warm",26)
  if phase==2:
   boss.hp=mini(600,boss.hp+18)
   effect(boss.p,"warm",36)
   play("chime",-10,.65)
 if act in ["","raise"] and v.length_squared()>.1 and not snare: face=v
 var can_roll=act in ["","raise"] or (act=="eat" and age<24) or (act=="light" and age>=22) or (act=="heavy" and age>=38)
 if (push("dodge") or queued=="roll") and can_roll and dodge_cd==0 and snare==0:
  reset_action("roll")
  dodge_cd=54
  if v.length_squared()>.1: face=v
  play("swish",-13)
 elif act=="" and push("eat"):
  if state.meat==0: message("没有肉块",75)
  elif state.heat>=100000: message("现在还不冷",75)
  else: reset_action("eat")
 elif act=="" and not snare and (push("attack") or queued=="attack"):
  reset_action("raise")
 elif DUR.has(act) and age>=DUR[act]-6:
  if push("dodge"): buffered="roll"
  elif push("attack") and buffered=="": buffered="attack"
 if act=="raise":
  if age==36: play("show",-13,1.34)
  if (prefs.toggle and push("attack") and age>0) or (not prefs.toggle and not holding("attack")):
   reset_action("heavy" if age>=36 else "light")
 if act=="roll" and age<12:
  travel(face*4)
  if age%3==0: effect(p,"dust",13)
 elif act in ["","raise"] and snare==0:
  travel(v*112/60.0*(.55 if act=="raise" else 1.0))

func sector(origin,dir,q,r,deg,body=7):
 var diff=q-origin
 if diff.length()>r+body: return false
 if diff.length()<=body: return true
 var angle=absf(dir.angle_to(diff))
 var half=deg_to_rad(deg*.5)
 if angle<=half: return true
 var side=dir.rotated(half*signf(dir.angle_to(diff)))
 return Geometry2D.get_closest_point_to_segment(q,origin,origin+side*r).distance_to(q)<=body

func strike():
 if act not in ["light","heavy"]: return
 var heavy=act=="heavy"
 var begin=12 if heavy else 8
 if age<begin or age>=(20 if heavy else 13): return
 if age==begin:
  state[act]+=1
  play("swish",-6,.69 if heavy else 1.0)
 for e in foes:
  if hit_list.has(e.uid) or e.hp<=0: continue
  if sector(p,face,e.p,40 if heavy else 30,140 if heavy else 100,12 if e.k=="T" else 9) and clear_line(p,e.p):
   hit_list[e.uid]=true
   e.hp=maxi(0,e.hp-(24 if heavy else 10))
   e.flash=9
   effect(e.p,"impact",14)
   play("hit",-5)
   if e.hp==0 and e.k!="B":
    register_kill(e)
    if e.k=="T": spots.append({"p":e.p,"k":"dead_tree"})
 foes=foes.filter(func(e): return e.hp>0 or e.k=="B")

func hurt():
 if damage==0 or immune>0 or (act=="roll" and age>=2 and age<11): return
 state.hp=maxi(0,state.hp-damage)
 immune=48
 if damage==10 and phase==0 and snare==0: snare=90
 reset_action("hurt")
 play("hit",-4,.71)
 effect(p,"harm",20)

func approach(e,to,speed):
 e.f=e.p.direction_to(to)
 var move=e.f*speed/60.0
 var nxt=slide(e.p,move)
 if nxt.distance_squared_to(e.p)<.08:
  nxt=slide(e.p,move.rotated(PI*.45))
 e.p=nxt

func dash(e,v,r,dmg):
 var before=e.p
 e.p=slide(e.p,e.f*v)
 if not e.hit and p.distance_to(Geometry2D.get_closest_point_to_segment(p,before,e.p))<=r+7 and clear_line(e.p,p):
  damage=maxi(damage,dmg)
  e.hit=true

func hound(e,d):
 match e.ai:
  "warn":
   if e.t>=42:
    e.ai="pounce"
    e.t=0
    play("swish",-8)
   else: return
  "rest":
   if e.t>=36: e.ai="chase"
   return
 if e.ai=="pounce":
  dash(e,6,10,15)
  if e.t>=14:
   e.ai="rest"
   e.t=0
   e.cd=120
  return
 if e.ai=="chase" and id!="C5.B" and (d>208 or e.anchor.distance_to(e.p)>256 or not clear_line(e.p,p)): e.ai="idle"
 if e.ai=="idle" and ((d<=144 and clear_line(e.p,p)) or id=="C5.B"): e.ai="chase"
 if e.ai=="chase":
  if d<=72 and e.cd==0 and clear_line(e.p,p):
   e.f=e.p.direction_to(p) if d>1 else Vector2.RIGHT
   e.ai="warn"
   e.hit=false
   e.t=0
   play("bark",-9)
   if not state.facts.has("first_warn"):
    state.facts.first_warn=true
    message("〔 "+key_label("dodge")+" 〕闪避",105)
  elif d>23: approach(e,p,96)
 else:
  var a=e.anchor+Vector2(29*sin(world_tick*.022),12*cos(world_tick*.022))
  if e.p.distance_to(a)>1: approach(e,a,42)

func tree_ai(e,d):
 if e.ai=="warn":
  if e.t>=60:
   if p.distance_to(e.aim)<=31 and clear_line(e.p,p): damage=maxi(damage,10)
   effect(e.aim,"root",24)
   play("root",-6)
   e.ai="idle"
   e.cd=180
 elif d<=112 and e.cd==0 and clear_line(e.p,p):
  e.ai="warn"
  e.t=0
  e.aim=p
  play("alarm",-11)

func wanderer(e,d):
 if tier>=3 and d<134 and not e.said:
  message("「我想回家。」" if state.facts.has("lost") else "「好冷……」")
  state.facts.lost=true
  e.said=true
 if d<=56 and (act=="raise" or (act=="light" and age<13) or (act=="heavy" and age<20)):
  e.ai="cover"
  e.t=0
 if e.ai=="cover" and e.t<30: return
 if d<132 or (e.ai=="run" and d<176):
  e.ai="run"
  var away=p.direction_to(e.p)
  if away==Vector2.ZERO: away=Vector2.RIGHT
  var best=e.p
  for a in [0.0,.785,-.785,1.4,-1.4]:
   var opt=slide(e.p,away.rotated(a)*89.6/60.0)
   if opt.distance_squared_to(p)>best.distance_squared_to(p): best=opt
  e.f=e.p.direction_to(best)
  e.p=best
 else:
  e.ai="idle"
  if e.t%120<28: approach(e,e.anchor+Vector2(40*sin(e.t*.026),0),89.6)

func spawn_boss():
 boss=add_foe("B",arena+Vector2(320,112),"sleeper")
 boss.seq=["light","heavy"]
 if state.light+state.heavy>=4 and state.light!=state.heavy:
  var a="heavy" if state.heavy>state.light else "light"
  var b="light" if a=="heavy" else "heavy"
  boss.seq=[a,a,b,a,b]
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
 boss.seq=["light","heavy"]
 summon={}
 shadows.clear()
 foes=[boss]
 play("alarm",-4,.73)
 effect(boss.p,"phase",55)

func hunger():
 if not summon.is_empty():
  summon.left-=1
  if summon.left<=0:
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
  if phase!=3 and d>72 and d<=176 and e.cd==0 and summon.is_empty() and foes.size()==1:
   choice="dash"
  elif d>STRIKES[choice][3]:
   approach(e,p,70)
   return
  if choice!="dash": e.index+=1
  e.ai="warn"
  e.move_name=choice
  e.t=0
  e.hit=false
  e.f=e.p.direction_to(p) if d>1 else Vector2.DOWN
  play("alarm",-10,.74 if choice=="heavy" else 1.1)
 if phase==3: projections()
 var a=STRIKES[e.move_name]
 if e.t>=a[0] and e.t<a[0]+a[1]:
  e.ai="active"
  if e.t==a[0]: play("swish",-7)
  if e.move_name=="dash":
   dash(e,8,12,a[5])
   e.cd=300
  elif not e.hit and sector(e.p,e.f,p,a[3],a[4]):
   damage=maxi(damage,a[5])
   e.hit=true
 elif e.t>=a[0]+a[1]:
  e.ai="rest"
  if e.t>=(180 if phase==3 else a[0]+a[1]+a[2]+36):
   e.ai="idle"
   e.t=0

func fight_step():
 damage=0
 for e in foes.duplicate():
  e.t+=1
  e.cd=maxi(0,e.cd-1)
  e.flash=maxi(0,e.flash-1)
  var d=e.p.distance_to(p)
  if phase==0 and d>460:
   if e.ai!="idle":
    e.ai="idle"
    e.p=e.anchor
   continue
  match e.k:
   "H": hound(e,d)
   "L": wanderer(e,d)
   "T": tree_ai(e,d)
   "B": boss_step(e,d)
 strike()
 hurt()
 update_phase()
 age+=1

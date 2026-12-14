extends SceneTree
# Geometry & route smoke checks. No user save file is written.
func _init():
 call_deferred("run")

func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 verify_controls(game)
 for count in [0,1,12]:
  game.state={"hp":100,"heat":100000,"meat":0,"eaten":0,"light":0,"heavy":0,"steps":0,"kills":{},"picked":{},"fires":{},"facts":{},"choices":{},"run":0}
  game.enter("C1.01")
  for i in count: game.state.kills[str(i)]=true
  game.fade=0
  var route=[]
  for i in 1200:
   var xy=game.point_at(minf(game.world_end,game.p.x+50),0)
   game.p=xy
   var camera_before=game.cam
   game.advance()
   if game.id not in route: route.append(game.id)
   if game.story=="fall": break
   if game.story!="": game.finish_cut()
   assert(game.p==xy and camera_before==game.cam and game.fade==0)
   if game.phase>0: break
  print("kills=",count," route=",route," final=",game.id," story=",game.story)
  if count==0:
   assert(game.story=="fall" and route.size()==5)
  else:
   assert(game.id=="C5.B" and game.phase==1 and game.boss.hp==600)
   assert(route.size()==(25 if count==12 else 22))
   assert(game.limit(game.p)==game.p)
   if count==12: verify_waypoints(game)
   for tick in 2: game.simulation()
   assert(game.p.distance_to(game.boss.p)<200)
   game.enter("C1.03")
   assert(game.segments.size()==route.size())
   assert(game.spots.filter(func(obj):return obj.k=="F1").size()==1)
   game.p=game.point_at(game.start_x-1,0)
   game.advance()
   assert(game.id=="C1.02")
 verify_snapshot(game)
 verify_footsteps(game)
 print("Road checks complete")
 game.close_game()


func verify_controls(game):
 for pair in [[KEY_LEFT,"left"],[KEY_RIGHT,"right"],[KEY_UP,"up"],[KEY_DOWN,"down"]]:
  var press=InputEventKey.new()
  press.physical_keycode=pair[0]
  press.pressed=true
  assert(press.is_action_pressed("winter_"+pair[1]))
 var hit=InputEventMouseButton.new()
 hit.button_index=MOUSE_BUTTON_LEFT
 hit.pressed=true
 assert(hit.is_action_pressed("winter_attack"))
 print("InputMap keyboard and mouse bindings resolve to the gameplay actions")

func verify_snapshot(game):
 var facts=game.state
 var dead="C1.03.H1"
 facts.kills[dead]=true
 facts.fires.F1=360
 var snap={
  "version":1, "id":"C1.03", "state":facts,
  "layout":1, "fire":"F1", "health":{},
  "loot":[{"p":Vector2(3600,20),"amount":1,"uid":dead}],
  "echo":1500.0
 }
 game.restore_snapshot(snap)
 assert(game.state.fires.F1==360)
 assert(game.foes.all(func(e):return e.uid!=dead))
 assert(game.loot.size()==1 and game.loot[0].uid==dead)
 assert(game.loot[0].p.x>game.start_x and game.loot[0].p.x<game.span)
 assert(game.echo_x>game.start_x and game.echo_x<game.span)
 assert(game.p.distance_to(game.spots.filter(func(s):return s.k=="F1")[0].p)<15)
 var packed_v2=snap.duplicate(true)
 packed_v2.version=2
 packed_v2.zones=game.zone_layouts.duplicate(true)
 var x_v2=(56+84+30)*16.0
 packed_v2.loot[0].p=game.point_at(x_v2,31)
 packed_v2.echo=x_v2
 game.restore_snapshot(packed_v2)
 var expected_x=game.start_x+(game.span-game.start_x)*30.0/90.0
 assert(is_equal_approx(game.loot[0].p.x,expected_x))
 assert(is_equal_approx(game.loot[0].p.y,game.lane(expected_x)+31))
 assert(is_equal_approx(game.echo_x,expected_x))
 var current=packed_v2.duplicate(true)
 current.version=3
 current.zones=game.zone_layouts.duplicate(true)
 current.loot=game.loot.duplicate(true)
 current.echo=game.echo_x
 var original_position=current.loot[0].p
 game.restore_snapshot(current)
 assert(game.loot[0].p==original_position and game.echo_x==current.echo)
 print("Version 1, 2 and 3 fire snapshots restore on the continuous road")

func verify_waypoints(game):
 var book=preload("res://src/atlas.gd")
 var positions=[0.0,game.world_end,game.p.x]
 var seen_signs={}
 var count=0
 for spot in game.spots:
  if not game.can_inspect(spot.k): continue
  positions.append(spot.p.x)
  count+=1
  if book.SIGNS.has(spot.k):
   game.target=spot
   game.interact()
   assert(not game.reading.is_empty() and not game.reading_title.is_empty())
   seen_signs[game.reading]=true
 game.reading=""
 positions.sort()
 var gap=0.0
 for i in range(1,positions.size()):
  gap=maxf(gap,positions[i]-positions[i-1])
 var entry=game.segments[5].begin
 var gate=game.spots.filter(func(spot):return spot.get("zone","")=="C2.01" and spot.k=="gate")[0]
 assert(gate.p.x-entry<55.0)
 assert(count>=95 and seen_signs.size()>=13 and gap<460.0)
 print("Inspect nodes=",count," sign texts=",seen_signs.size()," longest horizontal gap=",roundf(gap)," village gate after boundary=",roundf(gate.p.x-entry))

func verify_footsteps(game):
 game.enter("C1.01")
 game.p=game.point_at(110,0)
 game.face=Vector2.LEFT
 for i in 25: game.travel(Vector2(2,0))
 for i in 30: game.travel(Vector2(0,-2))
 assert(game.tracks.size()==5)
 assert(is_equal_approx(game.tracks[0][2],0.0))
 assert(is_equal_approx(game.tracks[4][2],-PI*.5))
 for i in range(1,game.tracks.size()):
  assert(game.tracks[i][3]!=game.tracks[i-1][3])
 for i in 8: game.travel(Vector2.ZERO)
 assert(game.tracks.size()==5)
 print("Footprints sample the actual path, rotate at turns, alternate feet and stop when stationary")

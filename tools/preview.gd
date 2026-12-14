extends SceneTree

func _init():
 call_deferred("capture")

func capture():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 var output=OS.get_cmdline_user_args()[0]
 for key in ["title","forest","footprints","hound","pounce","village","sign","inspection","roots","boss","pause"]:
  if key=="forest":
   game.state={"hp":100,"heat":98000,"meat":0,"eaten":0,"light":0,"heavy":0,"steps":0,"kills":{},"picked":{},"fires":{},"facts":{},"choices":{},"run":0}
   game.enter("C1.02")
   game.p=game.point_at(game.start_x+(game.span-game.start_x)*.08-22,3)
   game.cam=game.p-Vector2(263,210)
   game.fade=0
   game.simulation()
   game.cam=game.p-Vector2(263,210)
  if key=="footprints":
   game.enter("C1.01")
   game.p=game.point_at(160,24)
   game.fade=0
   for i in 46: game.travel(Vector2(2.12,0))
   for i in 29: game.travel(Vector2(1.4,-1.45))
   for i in 39: game.travel(Vector2(2.1,.62))
   game.cam=game.p-Vector2(407,193)
  if key=="hound":
   game.enter("C1.02")
   game.fade=0
   var e=game.foes[0]
   game.target={}
   game.p=e.p-Vector2(66,-14)
   game.cam=game.p-Vector2(256,207)
   game.state.hp=85
   game.state.heat=67340
   game.state.meat=2
   game.fight_step()
   e.t=32
  if key=="pounce":
   var e=game.foes[0]
   e.t=41
   game.fight_step()
   for i in 6: game.fight_step()
  if key=="village":
   game.state.kills["C1.02.H1"]=true
   game.state.choices["C1.05"]="C2.01"
   game.enter("C2.01")
   game.p=game.point_at(game.start_x+32,15)
   game.fade=0
   game.cam=game.p-Vector2(276,190)
   game.target=game.focus_at()
  if key in ["sign","inspection"]:
   var clue="S8" if key=="sign" else "mailbox"
   var spot=game.spots.filter(func(obj):return obj.k==clue)[0]
   game.p=spot.p-Vector2(29,0)
   game.cam=game.p-Vector2(282,203)
   game.target=spot
   game.interact()
  if key=="roots":
   game.state.kills["C1.02.H1"]=true
   game.state.choices["C1.05"]="C2.01"
   game.enter("C2.02")
   var tree=game.foes.filter(func(e):return e.k=="T")[0]
   game.p=tree.p+Vector2(-82,36)
   game.cam=game.p-Vector2(260,219)
   game.fade=0
   game.fight_step()
   tree.t=39
  if key=="boss":
   game.enter("C5.B")
   game.fade=0
   game.simulation()
  if key=="pause": game.pause_game()
  game.update_hud()
  game.aim_camera(game.cam,true)
  game.queue_redraw()
  game.overlay.queue_redraw()
  await process_frame
  await RenderingServer.frame_post_draw
  var im=root.get_texture().get_image()
  if im!=null: im.save_png(output+"/"+key+".png")
 game.close_game()

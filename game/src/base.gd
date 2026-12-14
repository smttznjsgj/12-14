extends Node2D

const Book=preload("res://src/atlas.gd")
const DEFAULT_KEYS={"left":KEY_A,"right":KEY_D,"up":KEY_W,"down":KEY_S,"attack":KEY_J,"dodge":KEY_SPACE,"eat":KEY_K,"use":KEY_E}
const BUTTONS={"attack":JOY_BUTTON_X,"dodge":JOY_BUTTON_B,"eat":JOY_BUTTON_Y,"use":JOY_BUTTON_A}
const PAD_LABELS={"attack":"X","dodge":"B","eat":"Y","use":"A"}
const DEFAULTS={"music":7,"fx":8,"full":false,"calm":false,"large":false,"contrast":false,"toggle":false,"captions":true}
var prefs=DEFAULTS.duplicate()
var binds=DEFAULT_KEYS.duplicate()
var pad=false
var edges={}
var frozen_keys=false
var mode="title"
var menu="title"
var story=""
var story_t=0
var story_len=0
var reading=""
var reading_sign=false
var notice=""
var notice_t=0
var banner_t=0
var fade=0
var frame=0
var world_tick=0
var id="C1.01"
var chapter=1
var tier=0
var layout=0
var span=0.0
var start_x=0.0
var segments=[]
var arena=Vector2.ZERO
var phase_seed=0.0
var world_end=0.0
var snow_tint=Color.WHITE
var atmosphere=0.0
var state={}
var p=Vector2.ZERO
var face=Vector2.RIGHT
var moving=false
var cam=Vector2.ZERO
@onready var camera: Camera2D=$Camera
@onready var effects_layer: CanvasLayer=$ScreenEffects
@onready var interface_layer: CanvasLayer=$Interface

func aim_camera(top_left: Vector2, snap: bool=false):
 camera.position=top_left*2+Vector2(640,360)
 if snap or prefs.calm:
  camera.reset_smoothing()
  camera.force_update_scroll()
 cam=top_left if snap else (camera.get_screen_center_position()-Vector2(640,360))*.5

var spots=[]
var blocks=[]
var props=[]
var foes=[]
var loot=[]
var tracks=[]
var sparks=[]
var target={}
var act=""
var age=0
var immune=0
var snare=0
var dodge_cd=0
var buffered=""
var hit_list={}
var damage=0
var phase=0
var boss={}
var shadows=[]
var summon={}
var heal_t=0
var sound={}
var music
var wind
var tune=""
var pending_save=""
var echo_x=0.0
var end_text=""
var next_level=""
const FOOTSTEP_SPACING=22.0
const FOOTSTEP_AGE=780
var distance_since_step=0.0
var left_foot_next=true

func start_sound():
 if DisplayServer.get_name()=="headless": return
 for key in ["birch","street","wrong","memory","hearth","mirror","radio","wind","step","swish","hit","root","bark","breath","door","pulse","ember","chime","pick","turn","alarm","show"]:
  var clip=load("res://audio/"+key+".wav")
  sound[key]=clip
  if key in ["birch","street","wrong","memory","hearth","mirror","radio","wind"]:
   clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
   clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
 music=AudioStreamPlayer.new()
 music.bus=&"Music"
 wind=AudioStreamPlayer.new()
 wind.bus=&"Effects"
 add_child(music)
 add_child(wind)
 wind.stream=sound.wind
 wind.volume_db=-26
 wind.play()

func play(key,db=-8.0,pitch=1.0):
 if music==null or prefs.fx==0: return
 var s=AudioStreamPlayer.new()
 s.stream=sound[key]
 s.bus=&"Effects"
 s.volume_db=db
 s.pitch_scale=pitch
 add_child(s)
 s.finished.connect(s.queue_free)
 s.play()

func mix_audio():
 if music==null: return
 var wanted="birch"
 if mode!="title":
  wanted=["","birch","street","wrong","memory","hearth"][chapter]
  if id=="C5.B": wanted="birch" if phase==3 else "mirror"
  if id=="C2.04" and p.x>start_x+(span-start_x)*.66 and not state.facts.has("radio_heard"): wanted="radio"
  if story in ["radio","fall","mirror","good","tomorrow"] or mode in ["dead","end"]: wanted=""
 if wanted!=tune:
  tune=wanted
  music.stop()
  if tune!="":
   music.stream=sound[tune]
   music.play()
 music.stream_paused=mode!="title" and (menu!="" or reading!="")
 wind.stream_paused=music.stream_paused
 wind.volume_db=-17
 music.volume_db=-17 if story!="" else -10
 music.pitch_scale=1.0 if mode=="title" or id=="C5.B" else (1.0-tier*.012)

func apply_audio_levels():
 for key in ["music","fx"]:
  var bus_name="Music" if key=="music" else "Effects"
  var index=AudioServer.get_bus_index(bus_name)
  AudioServer.set_bus_mute(index,prefs[key]==0)
  AudioServer.set_bus_volume_db(index,linear_to_db(maxf(.0001,prefs[key]/10.0)))

func message(s,duration=150):
 notice=s
 notice_t=duration

func key_label(key):
 if pad and PAD_LABELS.has(key): return PAD_LABELS[key]
 return "空格" if binds[key]==KEY_SPACE else OS.get_keycode_string(binds[key])

func push(key):
 return edges.has(key)

func sync_input_bindings():
 for action in binds:
  var action_name="winter_"+action
  for binding in InputMap.action_get_events(action_name):
   if binding is InputEventKey and binding.physical_keycode not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
    InputMap.action_erase_event(action_name,binding)
  var custom_key=InputEventKey.new()
  custom_key.physical_keycode=binds[action]
  InputMap.action_add_event(action_name,custom_key)

func holding(key):
 return Input.is_action_pressed("winter_"+key)

func motion():
 var direction=Input.get_vector("winter_left","winter_right","winter_up","winter_down",.22)
 if direction==Vector2.ZERO: return direction
 var device_ids=Input.get_connected_joypads()
 if not device_ids.is_empty():
  var device=device_ids[0]
  var stick=Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y))
  if stick.length()>.22: pad=true
 return Vector2.RIGHT.rotated(snappedf(direction.angle(),PI/4.0))

# World coordinates persist across every road marker and chapter.
func lane(x):
 return 68*sin(x*.0037+2.3)+31*sin(x*.0081+3.45)+24*sin(x*.00119)

func width_at(x):
 return 111.0+15*sin(x*.006+2.3)+9*cos(x*.0016)

func point_at(x,y):
 return Vector2(x,lane(x)+y)

func limit(q):
 if id=="C5.B": return q.clamp(arena+Vector2(56,48),arena+Vector2(584,320))
 if id=="R1":
  var ymin=166 if state.facts.has("opened") and absf(q.x-493)<39 else 196
  return q.clamp(Vector2(58,ymin),Vector2(585,326))
 if id=="R2": return q.clamp(Vector2(35,110),Vector2(605,338))
 q.x=clampf(q.x,0,world_end)
 var center=lane(q.x)
 var w=width_at(q.x)
 q.y=clampf(q.y,center-w,center+w)
 return q

func slide(q,delta_pos):
 var to=limit(q+delta_pos)
 for b in blocks:
  if absf(b.p.x-to.x)>b.r+8: continue
  var gap=to-b.p
  if gap.length()<b.r+7:
   var n=gap.normalized() if gap.length_squared()>0.01 else Vector2.DOWN
   if absf(n.y)<.06 and absf(delta_pos.x)>0: n=Vector2(n.x,.09).normalized()
   to=limit(b.p+n*(b.r+7))
 return to

func clear_line(a,b):
 for obstacle in blocks:
  if obstacle.p.is_equal_approx(b) or obstacle.p.is_equal_approx(a): continue
  if absf(obstacle.p.x-a.x)>absf(b.x-a.x)+obstacle.r: continue
  if Geometry2D.get_closest_point_to_segment(obstacle.p,a,b).distance_to(obstacle.p)<obstacle.r: return false
 return true

func effect(q,kind,life=20):
 sparks.append({"p":q,"k":kind,"left":life,"total":life})

func travel(v):
 var previous=p
 p=slide(p,v)
 var displacement=p-previous
 moving=displacement.length_squared()>.08
 if displacement.length_squared()<.0001: return
 record_footsteps(previous,displacement)

func record_footsteps(start: Vector2, displacement: Vector2):
 var distance=displacement.length()
 var direction=displacement/distance
 var next_step=FOOTSTEP_SPACING-distance_since_step
 while next_step<=distance:
  if id!="R1":
   var side=-1.0 if left_foot_next else 1.0
   var position_on_snow=start+direction*next_step+direction.orthogonal()*side*4.3
   tracks.append([position_on_snow,world_tick,direction.angle(),left_foot_next])
   if tracks.size()>120: tracks.pop_front()
  left_foot_next=not left_foot_next
  play("step",-20,randf_range(.90,1.10) if id!="R1" else .65)
  next_step+=FOOTSTEP_SPACING
 distance_since_step=FOOTSTEP_SPACING-(next_step-distance)

func add_echo(at_x: float, zone: String):
 echo_x=at_x
 spots.append({"k":"S1","p":point_at(echo_x,-24),"zone":zone,"echo":true})
 state.facts.sign_echo=true

func severity():
 if chapter==0: return 0
 var value=state.kills.size()*4+state.eaten*2
 for t in state.fires.values():
  if t>=720: value+=3
 var raw=int(value>=3)+int(value>=20)+int(value>=45)+int(value>=70)
 return clampi(raw,[0,0,1,3,3,4][chapter],[0,1,2,4,4,4][chapter])

func reset_action(next=""):
 act=next
 age=0
 hit_list.clear()
 buffered=""

func how_cold():
 if state.heat<10000: return 3
 if state.heat<25000: return 2
 if state.heat<50000: return 1
 return 0

func register_kill(e):
 if state.kills.has(e.uid): return
 state.kills[e.uid]=true
 var drop=e.p
 if e.k=="T": drop=slide(e.p,e.p.direction_to(p)*22)
 loot.append({"p":drop,"amount":{"T":2,"L":3,"H":1}[e.k],"uid":e.uid})
 effect(e.p,"death",32)
 if chapter==1 and state.kills.size()==1:
  play("chime",-13,.73)
  if p.x+255<world_end:
   add_echo(p.x+216,id)

func add_foe(k,q,uid):
 var skin=Book.ENEMY_LOOKS.get(id,-1)
 if k=="H" and skin>1: skin=-1
 var max_hp={"H":40,"T":80,"L":20,"B":600}[k]
 var e={"k":k,"p":q,"anchor":q,"uid":uid,"hp":max_hp,"max_hp":max_hp,"f":Vector2.LEFT,"ai":"idle","t":0,"cd":0,"aim":q,"flash":0,"skin":skin,"said":false,"hit":false}
 foes.append(e)
 return e

func _exit_tree():
 # A forced SceneTree shutdown can bypass the regular menu fade-out.
 for node in get_children():
  if node is AudioStreamPlayer:
   node.stream_paused=false
   node.stop()
   node.stream=null
 sound.clear()

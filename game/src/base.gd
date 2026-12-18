extends Node2D

const Passage=preload("res://src/passages.gd")
const Book=preload("res://src/atlas.gd")
const DEFAULT_KEYS={"left":KEY_A,"right":KEY_D,"up":KEY_W,"down":KEY_S,"attack":KEY_J,"cast":KEY_L,"dodge":KEY_SPACE,"eat":KEY_K,"use":KEY_E}
const BUTTONS={"attack":JOY_BUTTON_X,"cast":-1,"dodge":JOY_BUTTON_B,"eat":JOY_BUTTON_Y,"use":JOY_BUTTON_A}
const PAD_LABELS={"attack":"X","cast":"RT","dodge":"B","eat":"Y","use":"A"}
const DEFAULTS={"music":7,"fx":8,"full":false,"calm":false,"large":false,"contrast":false,"repeat":false,"captions":true}
const DEATH_VIDEO_LENGTH=12.45
const DEATH_MENU_AT=DEATH_VIDEO_LENGTH*2.0/3.0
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
var reading_anchor=Vector2.ZERO
var reading_h=0.0
var reading_k=""
var reading_left=0
var notice=""
var notice_t=0
var fade=0
var frame=0
var world_tick=0
var id="C1.00"
var chapter=1
var tier=0
var arena=Vector2.ZERO
var phase_seed=0.0
var snow_tint=Color.WHITE
var atmosphere=0.0
var state={}
var p=Vector2.ZERO
var face=Vector2.RIGHT
var move_face=Vector2.RIGHT
var moving=false
var cam=Vector2.ZERO
var world_origin=Vector2.ZERO
@onready var camera: Camera2D=$Camera
@onready var effects_layer: CanvasLayer=$ScreenEffects
@onready var interface_layer: CanvasLayer=$Interface
var video_player: VideoStreamPlayer
var death_active=false
var death_menu_ready=false
var death_done=false
var death_menu_alpha=0.0
var death_elapsed=0.0
var death_progress=0.0
var death_fallback=false
var death_video_finished=false
var death_max_pos=0.0

func aim_camera(top_left: Vector2, snap: bool=false):
 var jitter=Vector2.ZERO
 if shake>0.05 and not prefs.calm:
  jitter=Vector2(sin(world_tick*2.7),cos(world_tick*3.1))*shake
 camera.position=top_left*2+Vector2(640,360)+jitter
 if snap or prefs.calm:
  camera.reset_smoothing()
  camera.force_update_scroll()
 cam=top_left if snap else (camera.get_screen_center_position()-Vector2(640,360))*.5

var spots=[]
var blocks=[]
var foes=[]
var loot=[]
var tracks=[]
var sparks=[]
var target={}
var act=""
var age=0
var immune=0
var snare=0
var eat_uid=""
var shake=0.0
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
var end_text=""
const WALK_SPEED=132.0
const CLEAR_ROOM_SPEED=208.0
const STEP_RATE=60.0
const HEAT_DRAIN=9
const HEAT_DRAIN_HUNGRY=12
const INVERTED_LEVELS=["C3.01","C3.X"]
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
 for key in ["axe_swing_1","axe_swing_2","axe_swing_heavy","hit_stone","hit_wood","snd_hurt1"]:
  sound[key]=load("res://audio/player_feel/"+key+".wav")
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
  if story in ["radio","fall","mirror","good","tomorrow"] or mode in ["dead","end"]: wanted=""
 if wanted!=tune:
  tune=wanted
  music.stop()
  if tune!="":
   music.stream=sound[tune]
   music.play()
 music.stream_paused=mode!="title" and menu!=""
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
 if not InputMap.has_action("winter_cast"):
  InputMap.add_action("winter_cast")
  var right=InputEventMouseButton.new()
  right.button_index=MOUSE_BUTTON_RIGHT
  InputMap.action_add_event("winter_cast",right)
  var trigger=InputEventJoypadMotion.new()
  trigger.axis=JOY_AXIS_TRIGGER_RIGHT
  trigger.axis_value=1.0
  InputMap.action_add_event("winter_cast",trigger)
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

func limit(q):
 if id=="C5.B": return q.clamp(arena+Vector2(56,48),arena+Vector2(584,320))
 if id=="R1":
  var ymin=166 if state.facts.has("opened") and absf(q.x-493)<39 else 196
  return q.clamp(Vector2(58,ymin),Vector2(585,326))
 if id=="R2": return q.clamp(Vector2(35,110),Vector2(605,338))
 return q.clamp(Passage.FIELD.position,Passage.FIELD.end)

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

func clear_line(a,b,padding=0.0):
 for obstacle in blocks:
  var radius=obstacle.r+padding
  if absf(obstacle.p.x-a.x)>absf(b.x-a.x)+radius: continue
  if Geometry2D.get_closest_point_to_segment(obstacle.p,a,b).distance_to(obstacle.p)<radius: return false
 return true

# Motion and its warning both stop at the first cover piece or room edge.
func ray_end(start: Vector2, end: Vector2, padding: float=0.0)->Vector2:
 if limit(end).is_equal_approx(end) and clear_line(start,end,padding):
  return end
 var low=0.0
 var high=1.0
 for step in 12:
  var mid=(low+high)*.5
  var probe=start.lerp(end,mid)
  if limit(probe).is_equal_approx(probe) and clear_line(start,probe,padding):
   low=mid
  else:
   high=mid
 return start.lerp(end,low)

func effect(q,kind,life=20,power=1.0):
 sparks.append({"p":q,"k":kind,"left":life,"total":life,"power":power})

func level_inverted(level: String)->bool:
 return level in INVERTED_LEVELS

func ui_inverted()->bool:
 return mode=="play" and level_inverted(id)

var world_invert=false

func interaction_locked() -> bool:
 if mode!="play" or story!="" or menu!="": return true
 if chapter==0: return false
 if id=="C5.B": return true
 return room.has("waves") and not state.cleared.has(id)

func handle_scene_click(_pos: Vector2) -> bool:
 return false

func near_meat():
 if interaction_locked(): return {}
 var best={}
 var closest=46.0
 for item in loot:
  var d=p.distance_to(item.p)
  if d<closest and clear_line(p,item.p):
   best=item
   closest=d
 return best

func travel(v):
 var previous=p
 var wanted=p+v
 p=slide(p,v)
 if chapter>0:
  # Only the player can leave the arena bounds. Enemy attacks stay inside.
  var paths: Array=[]
  if not entry_passage.is_empty(): paths.append(entry_passage.inbound)
  if not sealed and barrier_progress>=Passage.OPEN_STEPS: paths.append_array(gates)
  for passage in paths:
   var point=Passage.constrain(previous,wanted,passage)
   if (point-passage.p).dot(passage.direction)>0.0 and absf((point-passage.p).dot(passage.direction.orthogonal()))<=Passage.HALF_WIDTH:
    p=point
    break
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

func severity():
 if chapter==0: return 0
 var pressure=state.gifts.size()*2+state.eaten
 for t in state.fires.values():
  if t>=720: pressure+=2
 return mini(4,chapter-1+int(pressure/4.0))

func reset_action(next=""):
 act=next
 age=0
 hit_list.clear()
 buffered=""
 eat_uid=""

func how_cold():
 if state.heat<10000: return 3
 if state.heat<25000: return 2
 if state.heat<50000: return 1
 return 0

var room={}
var sealed=false
var gates=[]
var barrier_progress=Passage.OPEN_STEPS
var entry_passage={}
var dev_health=false
var dev_damage=false
var last_drop=Vector2.ZERO
var last_uid=""

func leaving_room():
 return not sealed and room.has("waves")
var mouse_aim=false
var axe={}
var shots=[]
var root_hit=false

func register_kill(e):
 if state.kills.has(e.uid): return
 state.kills[e.uid]=true
 last_drop=slide(e.p,Vector2.ZERO)
 last_uid=e.uid
 if phase==2 and e.k=="H":
  loot.append({"p":last_drop,"amount":1,"uid":e.uid})
 effect(e.p,"death",26)
 if id=="C1.01" and state.kills.size()==1:
  play("chime",-13,.73)
  spots.append({"k":"S1","p":Vector2(484,133),"echo":true})

func add_foe(k,q,uid):
 var skin=Book.ENEMY_LOOKS.get(id,-1)
 if k in ["H","A"] and skin>1: skin=-1
 var max_hp={"H":40,"T":80,"L":20,"B":600,"A":100,"C":24}[k]
 var e={"k":k,"p":q,"anchor":q,"uid":uid,"hp":max_hp,"max_hp":max_hp,"f":Vector2.LEFT,"ai":"idle","t":0,"cd":0,"aim":q,"flash":0,"skin":skin,"slot":foes.size(),"second":false,"said":false,"hit":false}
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

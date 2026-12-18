extends "res://src/journey.gd"

const DEV_BUTTON=Rect2(1100,652,154,48)
const LABELS={"left":"向左","right":"向右","up":"向上","down":"向下","attack":"连斩","cast":"回旋投斧","dodge":"闪避","eat":"进食","use":"交互"}
const SETTINGS={"music":"音乐音量","fx":"环境与音效","full":"全屏显示","calm":"减弱动态","large":"大号字幕","contrast":"高对比预警","repeat":"按住连续挥斧","captions":"环境字幕"}
var cursor=0
var stack=[]
var prompt_key=""
var confirm_action=""
var remap=""
var stick_timer=0
var menu_keys=[]
var menu_labels=[]
var closing=false
var rt_down=false

func setup():
 get_tree().auto_accept_quit=false
 var file=ConfigFile.new()
 if file.load("user://settings.cfg")==OK:
  for k in prefs: prefs[k]=file.get_value("options",k,prefs[k])
  for k in binds: binds[k]=file.get_value("bindings",k,binds[k])
 # Migrate a custom legacy L binding without giving two commands the same key.
 if not file.has_section_key("bindings","cast"):
  for key in binds:
   if key!="cast" and binds[key]==binds.cast:
    for free in [KEY_L,KEY_I,KEY_U,KEY_O,KEY_P,KEY_N,KEY_M,KEY_V,KEY_G]:
     if not binds.values().has(free):
      binds.cast=free
      break
 sync_input_bindings()
 apply_audio_levels()
 if prefs.full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
 saves=Archive.list_saves()
 cursor=1 if saves.is_empty() else 0
 Input.joy_connection_changed.connect(controller_change)
 rebuild_menu()

func controller_change(_device,connected):
 if not connected:
  rt_down=false
  if pad:
   pad=false
   pause_game()

func save_settings():
 sync_input_bindings()
 apply_audio_levels()
 var file=ConfigFile.new()
 for k in prefs: file.set_value("options",k,prefs[k])
 for k in binds: file.set_value("bindings",k,binds[k])
 file.save("user://settings.cfg")

func option_label(k):
 if k in ["music","fx"]: return str(prefs[k]*10)+"%"
 return "开" if prefs[k] else "关"

func rebuild_menu():
 menu_labels=[]
 menu_keys=[]
 match menu:
  "title":
   menu_keys=["load","new","settings","quit"]
   menu_labels=["继续旅程" if saves.size()>0 else "继续   ·   暂无记录","新游戏","设置","退出"]
  "pause":
   menu_keys=["resume","settings","developer","retry","back_title"]
   menu_labels=["继续","设置","开发者模式","从篝火重来","返回主菜单"]
  "dead":
   menu_keys.append("restart")
   menu_labels.append("重试本房")
   if saves.size()>0:
    menu_keys.append("slot0")
    menu_labels.append("从篝火继续")
   if saves.size()>1:
    menu_keys.append("slot1")
    menu_labels.append("上一处篝火")
   menu_keys.append("back_title")
   menu_labels.append("返回主菜单")
  "load":
   for i in saves.size():
    menu_keys.append("slot"+str(i))
    menu_labels.append(Book.ROOMS[saves[i].id].name+"    "+saves[i].time)
   menu_keys.append("back")
   menu_labels.append("返回")
  "settings":
   for k in SETTINGS:
    menu_keys.append(k)
    menu_labels.append(SETTINGS[k]+"     "+option_label(k))
   menu_keys.append_array(["keys","defaults","back"])
   menu_labels.append_array(["键盘设置","恢复默认","返回"])
  "keys":
   for k in binds:
    menu_keys.append(k)
    menu_labels.append(LABELS[k]+"      "+OS.get_keycode_string(binds[k]))
   menu_keys.append_array(["defaults","back"])
   menu_labels.append_array(["恢复默认","返回"])
  "developer":
   menu_keys=["dev_health","dev_damage","mapping","back"]
   menu_labels=["无限血量   "+("开" if dev_health else "关"),"无限伤害   "+("开" if dev_damage else "关"),"键位映射","返回"]
  "mapping":
   menu_keys=["back"]
   menu_labels=["返回"]
  "confirm":
   menu_keys=["back","yes"]
   menu_labels=["取消","确定"]
 cursor=clampi(cursor,0,maxi(0,menu_keys.size()-1))

func disabled(i):
 return (menu_keys[i] in ["load","retry"]) and saves.is_empty()

func switch_menu(to,idx=0):
 menu=to
 cursor=idx
 edges.clear()
 frozen_keys=true
 remap=""
 rebuild_menu()

func submenu(to):
 stack.append([menu,cursor])
 switch_menu(to)

func go_back():
 if not stack.is_empty():
  var a=stack.pop_back()
  switch_menu(a[0],a[1])
 elif menu=="pause": switch_menu("")

func pause_game():
 if menu=="" and mode=="play" and story!="death":
  buffered=""
  stack.clear()
  switch_menu("pause")

func back_to_title():
 mode="title"
 story=""
 close_reading()
 notice_t=0
 stack.clear()
 saves=Archive.list_saves()
 switch_menu("title",1 if saves.is_empty() else 0)

func confirm(to,words):
 confirm_action=to
 prompt_key=words
 submenu("confirm")

func change_setting(key,direction):
 if key in ["music","fx"]:
  prefs[key]=clampi(prefs[key]+direction,0,10)
 else: prefs[key]=not prefs[key]
 if key=="full": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if prefs.full else DisplayServer.WINDOW_MODE_WINDOWED)
 save_settings()
 rebuild_menu()

func choose(key):
 if menu=="keys" and binds.has(key):
  remap=key
  return
 if menu=="settings" and SETTINGS.has(key):
  change_setting(key,-10 if key in ["music","fx"] and prefs[key]==10 else 1)
  return
 match key:
  "new":
   if not saves.is_empty(): confirm("fresh","将替换当前旅程的记录。")
   else: choose("fresh")
  "fresh":
   stack.clear()
   fresh()
  "load","settings","keys","developer","mapping": submenu(key)
  "dev_health":
   dev_health=not dev_health
   if dev_health and mode=="play": state.hp=100
   rebuild_menu()
  "dev_damage":
   dev_damage=not dev_damage
   rebuild_menu()
  "quit": close_game()
  "resume","back": go_back()
  "slot0","slot1":
   stack.clear()
   resume_snap(0 if key=="slot0" else 1)
  "restart":
   stack.clear()
   restore_snapshot(entry)
  "retry": confirm("load","未保存的进度将丢失。")
  "back_title":
   if mode=="dead": back_to_title()
   else: confirm("leave","返回主菜单？未保存的进度将丢失。")
  "leave": back_to_title()
  "yes":
   go_back()
   choose(confirm_action)
  "defaults":
   if menu=="keys": binds=DEFAULT_KEYS.duplicate()
   else:
    prefs=DEFAULTS.duplicate()
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
   save_settings()
   rebuild_menu()

func item_rect(i):
 if menu=="title": return Rect2(118,313+i*66,344,58)
 if menu=="mapping": return Rect2(393,593,494,50)
 var h=37 if menu in ["settings","keys"] else 64
 var top=153 if menu in ["settings","keys"] else 368-menu_keys.size()*h*.5+25
 return Rect2(393,top+h*i,494,h-2)

func nav(dir):
 if menu_keys.is_empty(): return
 cursor=posmod(cursor+dir,menu_keys.size())
 if disabled(cursor): cursor=posmod(cursor+dir,menu_keys.size())
 play("turn",-19,1.26)

func accept_input():
 if menu!="":
  if not disabled(cursor):
   play("turn",-10)
   choose(menu_keys[cursor])
 elif mode=="end" and screen_wait==0: back_to_title()
 elif story_t>32 and (Book.FACTS.has(story) or story in ["again","tomorrow","intro"]): finish_cut()

func remap_key(code):
 if code==KEY_ESCAPE:
  remap=""
  return
 if code in [KEY_ENTER,KEY_KP_ENTER,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_SHIFT,KEY_ALT,KEY_CTRL,KEY_META,0]:
  message("这个按键已保留",85)
  return
 for key in binds:
  if binds[key]==code:
   binds[key]=binds[remap]
   break
 binds[remap]=code
 remap=""
 save_settings()
 rebuild_menu()

func close_game():
 if closing: return
 closing=true
 set_physics_process(false)
 set_process_input(false)
 for child in get_children():
  if child is AudioStreamPlayer:
   child.stream_paused=false
   child.stop()
   child.stream=null
 # Give the audio mixer a frame to release detached playbacks before teardown.
 await get_tree().create_timer(.24).timeout
 await get_tree().process_frame
 get_tree().quit()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): close_game()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and is_physics_processing(): pause_game()

func _input(event):
 if event is InputEventMouseMotion:
  if menu!="" and remap=="":
   for i in menu_keys.size():
    if item_rect(i).has_point(event.position) and not disabled(i): cursor=i
  return
 if event is InputEventJoypadMotion:
  if event.axis==JOY_AXIS_TRIGGER_RIGHT:
   if event.axis_value>.55 and not rt_down:
    pad=true
    mouse_aim=false
    rt_down=true
    if menu=="" and story=="" and not frozen_keys: edges.cast=true
   elif event.axis_value<.3: rt_down=false
  if event.axis in [JOY_AXIS_RIGHT_Y,JOY_AXIS_RIGHT_X] and absf(event.axis_value)>.26:
   pad=true
   mouse_aim=false
  if menu!="" and event.axis==JOY_AXIS_LEFT_Y and absf(event.axis_value)>.6 and stick_timer==0:
   nav(1 if event.axis_value>0 else -1)
   stick_timer=14
  return
 if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton): return
 if not event.is_pressed() or event.is_echo(): return
 pad=event is InputEventJoypadButton
 var mouse=event is InputEventMouseButton
 var code=event.physical_keycode if event is InputEventKey else -1
 var btn=event.button_index if pad else -1
 if remap!="":
  if code!=-1: remap_key(code)
  elif btn==JOY_BUTTON_B: remap=""
  return
 if code==KEY_ESCAPE or btn==JOY_BUTTON_START or (btn==JOY_BUTTON_B and menu!=""):
  if menu!="": go_back()
  else: pause_game()
  return
 var click=mouse and event.button_index==MOUSE_BUTTON_LEFT
 if click and DEV_BUTTON.has_point(event.position):
  if menu=="developer":
   go_back()
   return
  if developer_button_visible():
   buffered=""
   submenu("developer")
   play("turn",-10)
   return
 var ok=code in [KEY_ENTER,KEY_KP_ENTER,binds.use] or btn==JOY_BUTTON_A
 if menu!="":
  if click:
   for i in menu_keys.size():
    if item_rect(i).has_point(event.position):
     cursor=i
     accept_input()
     return
  elif code in [KEY_UP,binds.up] or btn==JOY_BUTTON_DPAD_UP: nav(-1)
  elif code in [KEY_DOWN,binds.down] or btn==JOY_BUTTON_DPAD_DOWN: nav(1)
  elif menu=="settings" and SETTINGS.has(menu_keys[cursor]) and (code in [KEY_LEFT,KEY_RIGHT] or btn in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]):
   change_setting(menu_keys[cursor],-1 if code==KEY_LEFT or btn==JOY_BUTTON_DPAD_LEFT else 1)
  elif ok or code==KEY_SPACE: accept_input()
  return
 if story!="" or mode!="play":
  if ok or click or code==KEY_SPACE: accept_input()
  return
 if frozen_keys: return
 for action in BUTTONS:
  if event.is_action_pressed("winter_"+action):
   edges[action]=true
   if action in ["attack","cast"]: mouse_aim=mouse

func developer_button_visible()->bool:
 return menu=="title" or (mode=="play" and menu=="" and story=="")

func tick_game():
 frame+=1
 if stick_timer>0: stick_timer-=1
 if screen_wait>0: screen_wait-=1
 if notice_t>0 and (menu=="" or menu=="keys"): notice_t-=1
 if frozen_keys and not (holding("attack") or holding("cast") or holding("eat") or holding("use") or holding("dodge")): frozen_keys=false
 if menu=="" and mode=="play":
  simulation()
  if mode=="dead":
   stack.clear()
   switch_menu("dead")
 edges.clear()
 mix_audio()

extends "res://src/journey.gd"

const DEV_BUTTON=Rect2(1082,656,178,44)
const TITLE_RECTS=[Rect2(772,224,344,96),Rect2(806,330,344,96),Rect2(778,436,344,96),Rect2(810,542,344,96)]
const TITLE_TILTS=[-0.05,0.038,-0.03,0.045]
const DEATH_BTN_RECT=Rect2(804,340,372,52)
const UI_FONT=preload("res://fonts/NotoSansSC.otf")
const UI_HEAD=preload("res://fonts/NotoSerifSC.otf")
const MENU_TITLES={"pause":"暂　停","dead":"死亡","settings":"设　置","load":"篝火记录","keys":"键盘设置","developer":"开发者模式","confirm":"确认"}
const LABELS={"left":"向左","right":"向右","up":"向上","down":"向下","attack":"攻击","cast":"投掷","dodge":"闪避","eat":"进食","use":"交互"}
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
var press_active=false
var press_time=0.0
var press_item=""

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
   menu_keys=["dev_health","dev_damage","back"]
   menu_labels=["无限血量","无限伤害","返回"]
  "confirm":
   menu_keys=["back","yes"]
   menu_labels=["取消","确定"]
 cursor=clampi(cursor,0,maxi(0,menu_keys.size()-1))

func disabled(i):
 if menu_keys[i]=="load" and saves.is_empty(): return true
 if menu=="title" and menu_keys[i]=="load" and saves.is_empty(): return true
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
 stop_death_video()
 press_active=false
 press_item=""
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

func update_death_video(delta):
 if not death_active: return
 death_elapsed+=delta
 var pos=0.0
 var playing=false
 if video_player!=null and video_player.stream!=null:
  playing=video_player.is_playing()
  pos=maxf(0.0,video_player.get_stream_position())
 else:
  death_fallback=true
 if pos>0.05: death_max_pos=maxf(death_max_pos,pos)
 if not death_done:
  if death_video_finished:
   death_done=true
  elif not playing and death_max_pos>=DEATH_VIDEO_LENGTH-1.0:
   death_done=true
  elif not death_fallback and not playing and death_elapsed>0.30 and pos<0.05:
   death_fallback=true
   if video_player!=null: video_player.visible=false
  elif death_fallback and death_elapsed>=DEATH_VIDEO_LENGTH:
   death_done=true
 if death_fallback:
  pos=minf(death_elapsed,DEATH_VIDEO_LENGTH)
 if death_done and not death_fallback:
  pos=DEATH_VIDEO_LENGTH
 death_progress=clampf(pos/DEATH_VIDEO_LENGTH,0.0,1.0)
 if not death_menu_ready and (death_done or pos>=DEATH_MENU_AT):
  death_menu_ready=true
  press_active=false
  press_item=""
  press_time=0.0
  saves=Archive.list_saves()
  stack.clear()
  switch_menu("dead",0)
  death_menu_alpha=0.0
  frozen_keys=false
 if death_menu_ready:
  death_menu_alpha=minf(1.0,death_menu_alpha+delta/0.45)

func execute_title_choice():
 if menu!="title" or press_item=="": return
 var action=press_item
 press_item=""
 var idx=menu_keys.find(action)
 if idx>=0 and disabled(idx): return
 choose(action)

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
  "load","settings","keys","developer": submenu(key)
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

func menu_panel_rect() -> Rect2:
 var n=menu_keys.size()
 if menu=="settings":
  var maxw=0.0
  for label in menu_labels:
   maxw=maxf(maxw,UI_FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x)
  var w=clampf(maxw+170.0,520.0,680.0)
  var row_h=38.0
  var gap=9.0
  var h=66.0+n*row_h+maxi(0,n-1)*gap+28.0
  return Rect2(640.0-w*.5,maxf(20.0,(720.0-h)*.5),w,h)
 if menu=="keys":
  var maxw=0.0
  for label in menu_labels:
   maxw=maxf(maxw,UI_FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x)
  var w=clampf(maxw+196.0,820.0,980.0)
  var h=64.0+n*40.0+54.0+30.0
  return Rect2(640.0-w*.5,maxf(18.0,(720.0-h)*.5),w,h)
 if menu=="confirm":
  return Rect2(300,196,680,328)
 if menu=="load":
  var rows=maxi(1,n)
  var h=clampf(110.0+rows*58.0,280.0,620.0)
  return Rect2(640.0-390.0,(720.0-h)*.5,780, h)
 if menu=="dead":
  return Rect2(804,330,372,54+maxi(1,n)*60.0)
 if menu=="developer":
  return Rect2(300,174,680,360)
 if menu=="pause":
  return Rect2(344,170,592,380)
 var h=clampf(200.0+n*60.0,360.0,600.0)
 return Rect2(640.0-380.0,(720.0-h)*.5,760, h)

func menu_plaque_rect() -> Rect2:
 var p=menu_panel_rect()
 var words=MENU_TITLES.get(menu,"")
 var w=clampf(UI_HEAD.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x+186.0,250.0,430.0)
 return Rect2(p.get_center().x-w*.5,p.position.y-26.0,w,54.0)

func item_rect(i):
 if menu=="title": return TITLE_RECTS[clampi(i,0,TITLE_RECTS.size()-1)]
 if menu=="dead": return Rect2(DEATH_BTN_RECT.position.x,DEATH_BTN_RECT.position.y+i*60.0,DEATH_BTN_RECT.size.x,DEATH_BTN_RECT.size.y)
 if menu=="confirm":
  var p=menu_panel_rect()
  var w=196.0
  var gap=26.0
  var x=p.get_center().x-(w*2.0+gap)*.5+i*(w+gap)
  return Rect2(x,p.end.y-94.0,w,52.0)
 if menu=="settings":
  var p=menu_panel_rect()
  var row_w=minf(p.size.x-96.0,420.0)
  var row_h=38.0
  var gap=9.0
  var y=p.position.y+66.0+i*(row_h+gap)
  return Rect2(p.get_center().x-row_w*.5,y,row_w,row_h)
 if menu=="developer":
  var p=menu_panel_rect()
  if i<2:
   return Rect2(p.get_center().x-260.0,p.position.y+50.0+i*82.0,520.0,66.0)
  return Rect2(p.get_center().x-110.0,p.end.y-72.0,220.0,46.0)
 if menu=="pause":
  var p=menu_panel_rect()
  var row_h=50.0
  var gap=6.0
  return Rect2(p.get_center().x-160.0,p.position.y+64.0+i*(row_h+gap),320.0,row_h)
 var p=menu_panel_rect()
 var long=menu=="keys"
 var slim=menu=="load"
 var row_h=40.0 if long else (46.0 if slim else 52.0)
 var gap=0.0 if long else 6.0
 var row_w=p.size.x-(120.0 if long else 180.0)
 if not long: row_w=minf(row_w,600.0 if slim else 560.0)
 var y=p.position.y+58.0+i*(row_h+gap)
 return Rect2(p.get_center().x-row_w*.5,y,row_w,row_h)

func menu_item_hit(i,pos):
 if i<0 or i>=menu_keys.size(): return false
 var r=item_rect(i)
 if menu=="title":
  var d=(pos-r.get_center()).rotated(-float(TITLE_TILTS[i%TITLE_TILTS.size()]))
  return absf(d.x)<=r.size.x*.5 and absf(d.y)<=r.size.y*.5
 return r.has_point(pos)

func nav(dir):
 if press_active: return
 if menu_keys.is_empty(): return
 cursor=posmod(cursor+dir,menu_keys.size())
 if disabled(cursor): cursor=posmod(cursor+dir,menu_keys.size())
 play("turn",-19,1.26)

func accept_input():
 if menu!="":
  if not disabled(cursor):
   if menu=="title":
    if press_active: return
    press_active=true
    press_time=0.15
    press_item=menu_keys[cursor]
    play("turn",-10)
    return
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
 stop_death_video()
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
 if death_active and not death_menu_ready: return
 if press_active: return
 if event is InputEventMouseMotion:
  if menu!="" and remap=="":
   for i in menu_keys.size():
    if menu_item_hit(i,event.position) and not disabled(i): cursor=i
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
 if click and DEV_BUTTON.has_point(event.position) and (menu=="developer" or developer_button_visible()):
  if menu=="developer":
   go_back()
   return
  buffered=""
  submenu("developer")
  play("turn",-10)
  return
 var ok=code in [KEY_ENTER,KEY_KP_ENTER,binds.use] or btn==JOY_BUTTON_A
 if menu!="":
  if click:
   for i in menu_keys.size():
    if menu_item_hit(i,event.position):
     cursor=i
     accept_input()
     return
  elif code in [KEY_UP,binds.up] or btn==JOY_BUTTON_DPAD_UP: nav(-1)
  elif code in [KEY_DOWN,binds.down] or btn==JOY_BUTTON_DPAD_DOWN: nav(1)
  elif menu=="settings" and SETTINGS.has(menu_keys[cursor]) and (code in [KEY_LEFT,KEY_RIGHT] or btn in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]):
   change_setting(menu_keys[cursor],-1 if code==KEY_LEFT or btn==JOY_BUTTON_DPAD_LEFT else 1)
  elif menu=="developer" and menu_keys[cursor] in ["dev_health","dev_damage"] and (code in [KEY_LEFT,KEY_RIGHT] or btn in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]):
   choose(menu_keys[cursor])
  elif ok or code==KEY_SPACE: accept_input()
  return
 if story!="" or mode!="play":
  if ok or click or code==KEY_SPACE: accept_input()
  return
 if frozen_keys: return
 if click and handle_scene_click(event.position): return
 for action in BUTTONS:
  if event.is_action_pressed("winter_"+action):
   edges[action]=true
   if action in ["attack","cast"]: mouse_aim=mouse

func developer_button_visible()->bool:
 return mode=="play" and menu=="" and story==""

func tick_game():
 frame+=1
 if stick_timer>0: stick_timer-=1
 if screen_wait>0: screen_wait-=1
 if notice_t>0 and (menu=="" or menu=="keys"): notice_t-=1
 if frozen_keys and not (holding("attack") or holding("cast") or holding("eat") or holding("use") or holding("dodge")): frozen_keys=false
 update_death_video(1.0/60.0)
 if press_active:
  press_time-=1.0/60.0
  if press_time<=0.0001:
   press_active=false
   press_time=0.0
   execute_title_choice()
 if menu=="" and mode=="play":
  simulation()
  if mode=="dead" and not death_active:
   stack.clear()
   switch_menu("dead")
 edges.clear()
 mix_audio()

extends "res://src/world.gd"

const CREAM=Color("f6eed7")
const GOLD=Color("eac06f")
const INK=Color("152126")
const MUTED=Color("b2bfbc")
const font=preload("res://fonts/NotoSansSC.otf")
const heading=preload("res://fonts/NotoSerifSC.otf")
@onready var hud=$Interface/Hud
var roman=SystemFont.new()

func _ready():
 dialogue_timer.timeout.connect(play_next_dialogue)
 roman.font_names=PackedStringArray(["Baskerville","Georgia","Times New Roman"])
 roman.fallbacks=[heading]
 load_art()
 start_sound()
 setup()
 hud.get_node("Survival").scale=Vector2(.8,.8)
 overlay.draw.connect(paint_interface)

func _physics_process(_dt):
 tick_game()
 dialogue_timer.paused=menu!="" or story!=""
 update_hud()
 queue_redraw()
 overlay.queue_redraw()

func _draw():
 render_world()

func box(x,y,w,h,c):
 overlay.draw_rect(Rect2(x,y,w,h),c)

func rule(x,y,w,c):
 overlay.draw_line(Vector2(x,y),Vector2(x+w,y),c,1.5,true)

func text_at(s,x,y,size=24,col=CREAM,style=null,center=false):
 var f=font if style==null else style
 var anchor=Vector2(x,y)
 if center: anchor.x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
 overlay.draw_string(f,anchor.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func middle(s,y,size=24,col=CREAM,style=null):
 text_at(s,640,y,size,col,style,true)

func img(k,x,y,w,h,c=Color.WHITE):
 overlay.draw_texture_rect(art[k],Rect2(x,y,w,h),false,c)

func shade(strength):
 box(0,0,1280,720,Color(.025,.052,.066,clampf(strength,0,1)))

func title_art():
 for i in 100:
  box(i*6,0,6,720,Color(.018,.044,.048,.49*(1-i*.01)))
 text_at("长 冬",110,232,133,Color(.04,.05,.04,.92),heading)
 text_at("长 冬",108,228,133,CREAM,heading)
 text_at("T H E   E N D L E S S   W I N T E R",120,271,19,GOLD,roman)
 rule(119,296,289,Color(GOLD,.58))
 img("interface6",238,55,46,49,Color(CREAM,.83))
 rule(123,80,93,Color(GOLD,.54))
 rule(306,80,98,Color(GOLD,.54))
 text_at("十字键   选择      A   确认" if pad else "↑ ↓   选择      回车   确认",119,665,18,Color(CREAM,.72))
 text_at(ProjectSettings.get_setting("application/config/version"),413,665,17,Color(GOLD,.82),roman)

func menu_art():
 var title=menu=="title"
 if title: title_art()
 else:
  shade(.65)
  var big=menu in ["settings","keys","mapping"]
  var panel_h=676 if big else 514
  var top=(720-panel_h)*.5
  # Keep the snowy engraved caps at their natural proportions on tall menus.
  var plaque=art.brass
  var dims=plaque.get_size()
  for strip in 3:
   var ys=[0,72,panel_h-62,panel_h]
   var cuts=[0,.36,.69,1]
   var dst=Rect2(336,top+ys[strip],608,ys[strip+1]-ys[strip])
   var src=Rect2(0,dims.y*cuts[strip],dims.x,dims.y*(cuts[strip+1]-cuts[strip]))
   overlay.draw_texture_rect_region(plaque,dst,src)

  var labels={"pause":"暂　停","dead":"倒下了" if state.get("hp",0)==0 else "体温耗尽","settings":"设　置","load":"篝火记录","keys":"键盘设置","developer":"开发者模式","mapping":"键位映射","confirm":"确认"}
  middle(labels.get(menu,""),top+100,42,CREAM,heading)
  rule(486,top+122,308,Color(GOLD,.52))
  for x in [456,804]: img("wintermarks15",x,top+112,20,20)
  if menu=="confirm": middle(prompt_key,270,25,CREAM)
  if menu=="pause" and chapter>0:
   middle(key_label("attack")+"  连斩     "+key_label("cast")+"  投斧     "+key_label("eat")+"  进食     "+key_label("use")+"  交互",583,17,MUTED)
  if menu=="mapping": mapping_table()
  if menu=="developer": middle("无限血量只保护生命值，体温照常结算。",562,19,MUTED)
  if menu=="keys": middle("按下新键可替换，重复按键会互换",617,18,MUTED)
 for i in menu_keys.size():
  var rect=item_rect(i)
  var c=rect.get_center()
  var active=cursor==i and not disabled(i)
  var col=GOLD if active else (Color(CREAM,.42) if disabled(i) else CREAM)
  if title:
   if active:
    img("interface4",rect.position.x-4,c.y-14,28,28)
    rule(rect.position.x+178,c.y+1,93,Color(GOLD,.68))
   text_at(menu_labels[i],rect.position.x+44,c.y+10,30 if active else 27,col,heading)
  else:
   if active:
    box(rect.position.x+42,rect.position.y+3,rect.size.x-84,rect.size.y-6,Color(GOLD,.09))
    img("interface5",rect.position.x+50,c.y-10,20,20)
   var size=23 if menu in ["keys","settings","load"] else 27
   middle(menu_labels[i],c.y+size*.36,size,col)
 if remap!="":
  shade(.79)
  middle("为「"+LABELS[remap]+"」按下新的按键",348,33)
  middle("Esc   取消",412,22,GOLD)

func ribbon(s,y=608,large=false):
 var size=(34 if prefs.large else 29) if large else (28 if prefs.large else 23)
 var words=s.split("\n")
 var length=0.0
 for line in words: length=maxf(length,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
 var height=words.size()*(size+11)+20
 var w=length+136
 img("brass",640-w*.5,y-height*.5-17,w,height+28,Color(1,1,1,.96))
 for i in words.size(): middle(words[i],y-height*.5+size+11+i*(size+11),size)

func update_hud():
 hud.visible=mode=="play" and story=="" and chapter>0
 if hud.visible:
  hud.display(state,boss if phase>0 else {},how_cold(),heal_t>0,key_label("eat"),loot.size())

func prompt():
 if act!="" or snare>0 or reading!="" or not axe.is_empty(): return
 if target.is_empty():
  var item=near_meat()
  if item.is_empty(): return
  var mq=(item.p-cam)*2
  var mlabel=key_label("eat")+"   食用肉块"
  var mwidth=font.get_string_size(mlabel,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+66
  var mx=clampf(mq.x,mwidth*.5+20,1260-mwidth*.5)
  var my=clampf(mq.y-70,172,605)
  img("brass",mx-mwidth*.5,my-41,mwidth,62)
  text_at(mlabel,mx,my+1,22,GOLD,null,true)
  return
 var q=(target.p-cam)*2
 var k=target.k
 var label=key_label("use")+"   "+verb(k)
 var width=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+66
 var x=clampf(q.x,width*.5+20,1260-width*.5)
 var y=clampf(q.y-143,172,605)
 if k=="door": y=202
 if k=="axe": y=320
 img("brass",x-width*.5,y-41,width,62)
 text_at(label,x,y+1,22,GOLD,null,true)

func reading_tag():
 var lines=reading.split("\n")
 var body_size=25 if prefs.large else 21
 var max_text=420.0
 for line in lines:
  while body_size>16 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x>max_text:
   body_size-=1
 var title_size=30 if prefs.large else 26
 while title_size>19 and heading.get_string_size(reading_title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>max_text:
  title_size-=1
 var text_w=0.0
 for line in lines:
  text_w=maxf(text_w,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x)
 var title_w=heading.get_string_size(reading_title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x
 var has_art=reading_illustration>=0
 var art_w=280.0 if has_art else 0.0
 var art_h=116.0 if has_art else 0.0
 var pad_x=24.0
 var pad_top=16.0
 var pad_bottom=18.0
 var line_gap=10.0
 var w=ceilf(maxf(maxf(title_w,text_w),art_w)+pad_x*2.0)
 w=maxf(w,190.0)
 var body_h=lines.size()*(body_size+line_gap)
 var h=ceilf(pad_top+title_size+20.0+(art_h+10.0 if has_art else 0.0)+body_h+pad_bottom)
 var lift=reading_h
 if reading_k!="":
  lift=51.0 if Book.SIGNS.has(reading_k) else float(OBJECTS.get(reading_k,["",60])[1])
 var q=(reading_anchor-cam)*2.0
 var cx=clampf(q.x,w*.5+16.0,1264.0-w*.5)
 var bottom=q.y-lift*2.0-22.0
 var top=clampf(bottom-h,12.0,maxf(12.0,708.0-h))
 var left=cx-w*.5
 box(left+3,top+4,w,h,Color(0,0,0,.22))
 box(left,top,w,h,Color("0b201c",.94))
 overlay.draw_rect(Rect2(left,top,w,h),GOLD,false,2.0)
 overlay.draw_rect(Rect2(left+5,top+5,w-10,h-10),Color(GOLD,.28),false,1.0)
 for c in [Vector2(left+1,top+1),Vector2(left+w-1,top+1),Vector2(left+1,top+h-1),Vector2(left+w-1,top+h-1)]:
  overlay.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-3.5),c+Vector2(3.5,0),c+Vector2(0,3.5),c+Vector2(-3.5,0)]),GOLD)
 var tail_x=clampf(q.x,left+24.0,left+w-24.0)
 var tail_y=top+h-2.0
 overlay.draw_colored_polygon(PackedVector2Array([Vector2(tail_x-9,tail_y),Vector2(tail_x+9,tail_y),Vector2(tail_x,tail_y+11)]),Color("0b201c",.97))
 overlay.draw_line(Vector2(tail_x-9,tail_y),Vector2(tail_x,tail_y+11),GOLD,2.0,true)
 overlay.draw_line(Vector2(tail_x+9,tail_y),Vector2(tail_x,tail_y+11),GOLD,2.0,true)
 var baseline=top+pad_top+title_size
 text_at(reading_title,cx,baseline,title_size,GOLD,heading,true)
 rule(left+pad_x,baseline+9.0,w-pad_x*2.0,Color(GOLD,.42))
 var cursor=baseline+21.0
 if has_art:
  var texture=art.visions
  var size=texture.get_size()*.5
  var cell=Vector2(reading_illustration%2,int(reading_illustration/2))*size
  overlay.draw_texture_rect_region(texture,Rect2(cx-art_w*.5,cursor,art_w,art_h),Rect2(cell,size))
  cursor+=art_h+10.0
 for i in lines.size():
  text_at(lines[i],cx,cursor+body_size*(i+1)+line_gap*i,body_size,CREAM,null,true)

func cutscene():
 var t=story_t
 var f=float(t)/story_len
 var skip=false
 if Book.FACTS.has(story):
  var scenes={"photo":0,"mirror":1,"ruin":2,"broken":0,"stay":3,"double":3}
  if scenes.has(story):
   var tex=art.visions
   var sz=tex.get_size()*.5
   var slice=scenes[story]
   var src=Rect2(Vector2(slice%2,int(slice/2))*sz,sz)
   overlay.draw_texture_rect_region(tex,Rect2(0,0,1280,720),src,Color(1,1,1,minf(1,t/25.0)))
  else: shade(.17)
  box(0,0,1280,58,Color("101819"))
  box(0,662,1280,58,Color("101819"))
  ribbon(Book.FACTS[story][1],581,true)
  skip=true
 elif story in ["intro","again"]:
  shade(1-t/53.0)
  if t>=(96 if story=="again" else 47): ribbon("「好冷……」" if story=="again" else "妈妈还在家里等我。",605,true)
  skip=true
 elif story=="death": shade(f*.78)
 elif story=="fall": shade((t-32)/69.0)
 elif story=="wake": shade(1-f)
 elif story=="good": box(0,0,1280,720,Color(.91,.92,.91,f))
 elif story=="tomorrow":
  if t>=77: ribbon("「明天见。」",590,true)
  if t>184: shade((t-184)/15.0)
  skip=true
 if skip and t>39: text_at("A   继续" if pad else "回车   继续",1102,693,18,Color(CREAM,.75))

func paint_interface():
 if mode=="end":
  img("interface6",614,227,52,52)
  middle(end_text,373,44,CREAM,heading)
  if screen_wait==0: middle("A   返回" if pad else "回车   返回",572,21,GOLD)
  return
 if mode=="play":
  if story!="": cutscene()
  else:
   if fade>0: shade(fade/27.0)
   if chapter>0: room_hud()
   if intro_hint>0:
    bottom_hint("用左摇杆沿道路前进　A 调查" if pad else "沿道路走进下一房间　　"+key_label("use")+" 调查")
   if id=="R2" and p.y>275: ribbon("向晨光走去",645)
   if id=="R1" and state.facts.has("opened"): ribbon("走出木屋",645)
   if not dialogue_timer.is_stopped():
    if reading=="": ribbon(dialogue,586 if p.y<215 else 145,false)
   if prefs.captions and phase==0 and chapter>0 and notice_t==0 and dialogue_timer.is_stopped():
    for e in foes:
     if e.ai=="warn":
      bottom_hint({"C":"〔 振翅声 〕","T":"〔 雪下传来断裂声 〕"}.get(e.k,"〔 低吼声 〕"))
      break
   prompt()
   if reading!="": reading_tag()
 if menu!="": menu_art()
 if developer_button_visible() or menu=="developer":
  var hover=DEV_BUTTON.has_point(get_viewport().get_mouse_position())
  var active=dev_health or dev_damage or menu=="developer"
  box(DEV_BUTTON.position.x,DEV_BUTTON.position.y,DEV_BUTTON.size.x,DEV_BUTTON.size.y,Color("102129",.96))
  overlay.draw_rect(DEV_BUTTON,Color(GOLD,.9 if active or hover else .5),false,2.0)
  text_at("开发者模式",DEV_BUTTON.get_center().x,DEV_BUTTON.position.y+31,21,GOLD if active or hover else CREAM,null,true)
 if notice_t>0 and (menu in ["","keys"] or mode=="title") and story=="" and dialogue_timer.is_stopped():
  if menu=="" and chapter>0: bottom_hint(notice)
  else: ribbon(notice,620)

func bottom_hint(line):
 var size=23 if prefs.large else 20
 var width=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+52
 box(640-width*.5,656,width,46,Color("102129",.9))
 rule(640-width*.5,656,width,Color(GOLD,.64))
 middle(line,687,size,CREAM)

func room_hud():
 var label=room.name
 if sealed:
  label+="   ·   第 %d / %d 波" % [wave+1,room.waves.size()]
 elif phase>0:
  label+=["","   ·   模仿","   ·   饥饿","   ·   循环"][phase]
 elif room.has("waves"):
  label+="   ·   "+("霜藤退开中" if barrier_progress<Passage.OPEN_STEPS else "通道已开")
 var w=heading.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+60
 img("brass",1254-w,14,w,64)
 text_at(label,1254-w*.5,54,22,GOLD,heading,true)
 if not state.gifts.is_empty():
  var perks=PackedStringArray()
  for key in state.gifts: perks.append(Book.gift_name(key))
  var gift_text="  ·  ".join(perks)
  var x=1241-font.get_string_size(gift_text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
  box(x-10,80,1251-x+10,29,Color("15242a",.86))
  text_at(gift_text,x,101,17,GOLD)
 if id not in ["C1.00","C1.S","C5.03"]:
  box(24,652,294,51,Color("13232b",.91))
  for i in 2:
   var x=38+i*144
   var key="cast" if i==0 else "dodge"
   var cd=cast_cd if i==0 else dodge_cd
   var total=throw_cooldown() if i==0 else roll_cooldown()
   var ready=1.0-float(cd)/total
   if i==0 and not axe.is_empty(): ready=0
   text_at(key_label(key)+("  投斧" if i==0 else "  闪避"),x,679,19,CREAM if ready==1 else MUTED)
   rule(x,691,118,Color(MUTED,.48))
   rule(x,691,118*ready,GOLD)
 if phase==0:
  for g in gates:
   var dest=Book.ROOMS.get(g.dest,{})
   var arrow="→" if g.direction.x>0 else ("↑" if g.direction.y<0 else "↓")
   var name=dest.get("name","林缘")
   if id=="C1.00" and g.alternate: name="逆行的脚印"
   if dest.has("offers"): name+=" · 奖励"
   if dest.has("gift"): name+=" · 挑战"
   var hint=arrow+" "+name
   if sealed: hint+=" · 霜藤封路"
   elif barrier_progress<Passage.OPEN_STEPS: hint+=" · 藤蔓退开中"
   var label_point=(g.p-cam)*2
   var y=label_point.y+(40 if g.direction.y!=1 else -45)
   if y<158 or y>646 or label_point.x<35 or label_point.x>1245: continue
   var width=font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+24
   var x=clampf(label_point.x,width*.5+16,1264-width*.5)
   box(x-width*.5,y-19,width,27,Color("102129",.88))
   text_at(hint,x,y,17,GOLD if not g.alternate else Color("bde4fb"),null,true)
 if room.has("offers"):
  for spot in spots:
   if spot.k!="reward" or not reward_available(spot): continue
   var reward=Book.UPGRADES[spot.upgrade]
   var point=(spot.p-cam)*2
   var width=maxf(130,font.get_string_size(reward[1],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+22)
   box(point.x-width*.5,point.y+13,width,54,Color("102129",.92))
   text_at(reward[0],point.x,point.y+35,19,GOLD,heading,true)
   text_at(reward[1],point.x,point.y+57,16,CREAM,null,true)

func mapping_table():
 var directions=PackedStringArray()
 for key in ["up","left","down","right"]:
  directions.append(OS.get_keycode_string(binds[key]))
 var movement="/".join(directions)
 var rows=[
  ["移动",movement+" 或方向键","左摇杆／十字键"],
  ["连斩",OS.get_keycode_string(binds.attack)+"／左键","X"],
  ["回旋投斧",OS.get_keycode_string(binds.cast)+"／右键","RT"],
  ["瞄准","鼠标指向","右摇杆"],
  ["闪避",OS.get_keycode_string(binds.dodge),"B"],
  ["就地进食",OS.get_keycode_string(binds.eat),"Y"],
  ["调查、领奖、保存",OS.get_keycode_string(binds.use),"A"],
  ["暂停","Esc","Start"],
 ]
 for i in rows.size():
  var y=188+i*46
  rule(380,y+13,520,Color(GOLD,.26))
  text_at(rows[i][0],399,y,20,CREAM)
  text_at(rows[i][1],678,y,19,GOLD,null,true)
  text_at(rows[i][2],851,y,18,MUTED,null,true)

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
 overlay.draw.connect(paint_interface)

func _physics_process(_dt):
 tick_game()
 dialogue_timer.paused=menu!="" or reading!="" or story!=""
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
  var big=menu in ["settings","keys"]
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

  var labels={"pause":"暂　停","dead":"倒下了" if state.get("hp",0)==0 else "体温耗尽","settings":"设　置","load":"篝火记录","keys":"键盘设置","confirm":"确认"}
  middle(labels.get(menu,""),top+100,42,CREAM,heading)
  rule(486,top+122,308,Color(GOLD,.52))
  for x in [456,804]: img("wintermarks15",x,top+112,20,20)
  if menu=="confirm": middle(prompt_key,270,25,CREAM)
  if menu=="pause" and saves.is_empty(): middle("尚未在篝火旁保存",562,19,MUTED)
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
  hud.display(state,boss if phase>0 else {},how_cold(),heal_t>0,key_label("eat"))

func prompt():
 if target.is_empty() or act!="" or snare>0: return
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

func reading_card():
 shade(.63)
 var rows=reading.split("\n")
 if reading_illustration>=0:
  img("brass",286,104,708,508)
  var texture=art.visions
  var size=texture.get_size()*.5
  var cell=Vector2(reading_illustration%2,int(reading_illustration/2))*size
  overlay.draw_texture_rect_region(texture,Rect2(344,149,592,240),Rect2(cell,size))
  middle(reading_title,419,29,GOLD,heading)
  draw_reading_lines(rows,467,41,580,CREAM)
  middle("A    收起" if pad else "回车    收起",568,21,GOLD)
  return
 if reading_sign:
  img("interface0",281,165,718,386)
 else:
  img("interface2",280,160,720,395)
 middle(reading_title,296,38,Color("27221c"),heading)
 rule(408,321,464,Color(.25,.17,.09,.58))
 draw_reading_lines(rows,370,46,450,Color("27221c"))
 middle("A    收起" if pad else "回车    收起",590,24)

func draw_reading_lines(lines, baseline, spacing, max_width, ink):
 var size=34 if prefs.large else 29
 for line in lines:
  while size>20 and heading.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>max_width:
   size-=1
 for i in lines.size():
  middle(lines[i],baseline+i*spacing,size,ink,heading)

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
  if t>=96: ribbon("「好冷……」" if story=="again" else "妈妈还在家里等我。",605,true)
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
   if banner_t>0:
    var a=minf(1,banner_t*.03)
    img("brass",954,25,292,82,Color(1,1,1,a))
    text_at("第"+["","一","二","三","四","五"][chapter]+"章　"+Book.CHAPTERS[chapter],1100,78,24,Color(CREAM,a),heading,true)
   if intro_hint>0 and p.x<120:
    ribbon("左摇杆   移动" if pad else "方向键  /  "+key_label("up")+" "+key_label("left")+" "+key_label("down")+" "+key_label("right")+"     移动",621)
   if id=="R2" and p.y>275: ribbon("向晨光走去",645)
   if id=="R1" and state.facts.has("opened"): ribbon("走出木屋",645)
   if not dialogue_timer.is_stopped() and reading=="":
    ribbon(dialogue,575,true)
   if prefs.captions and phase==0 and chapter>0 and notice_t==0 and dialogue_timer.is_stopped():
    for e in foes:
     if e.ai=="warn": ribbon("〔 低吼声 〕" if e.k=="H" else "〔 雪下传来断裂声 〕",649)
   prompt()
   if reading!="": reading_card()
 if menu!="": menu_art()
 if notice_t>0 and (menu in ["","keys"] or mode=="title") and reading=="" and story=="" and dialogue_timer.is_stopped(): ribbon(notice,620)

extends "res://src/world.gd"

const PAPER_INK=Color("3a2418")
const PAPER_SOFT=Color("5d4130")
const PAPER_MUTED=Color("8b7767")
const PAPER_RUST=Color("7d2f23")
const DARK_CREAM=Color("f3e6c9")
const DARK_MUTED=Color("d8c4a1")
const BAR_INNER=Rect2(18.0/763.0,19.0/139.0,728.0/763.0,101.0/139.0)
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
 dialogue_timer.paused=menu!="" or story!=""
 update_hud()
 queue_redraw()
 overlay.queue_redraw()

func _draw():
 render_world()

func text_at(s,x,y,size=24,col=PAPER_INK,style=null,center=false):
 var f=font if style==null else style
 var anchor=Vector2(x,y)
 if center: anchor.x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
 overlay.draw_string(f,anchor.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func text_c(s,cx,cy,size=22,col=PAPER_INK,style=null):
 var f=font if style==null else style
 var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 overlay.draw_string(f,Vector2(round(cx-w*.5),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func text_l(s,x,cy,size=22,col=PAPER_INK,style=null):
 var f=font if style==null else style
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 overlay.draw_string(f,Vector2(round(x),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func text_shadow_c(s,cx,cy,size,col,style=null):
 text_c(s,cx+2,cy+3,size,Color(.06,.035,.025,.72),style)
 text_c(s,cx,cy,size,col,style)

func text_shadow_l(s,x,cy,size,col,style=null):
 text_l(s,x+2,cy+3,size,Color(.06,.035,.025,.72),style)
 text_l(s,x,cy,size,col,style)

func fit_size(s,maxw,start,min_size,style=null,size_step=1):
 var f=font if style==null else style
 var sz=start
 while sz>min_size and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>maxw:
  sz-=size_step
 return sz

func img(k,x,y,w,h,c=Color.WHITE):
 overlay.draw_texture_rect(art[k],Rect2(x,y,w,h),false,c)

func draw_three(k,rect,tint=Color.WHITE,cap_frac=0.105):
 var tex: Texture2D=art[k]
 var ts=tex.get_size()
 var cap_src=ts.x*cap_frac
 var sy=rect.size.y/ts.y
 var cap_dst=minf(cap_src*sy,rect.size.x*.42)
 if rect.size.x<=cap_dst*2.0+1.0:
  overlay.draw_texture_rect(tex,rect,false,tint)
  return
 overlay.draw_texture_rect_region(tex,Rect2(rect.position,Vector2(cap_dst,rect.size.y)),Rect2(0,0,cap_src,ts.y),tint)
 overlay.draw_texture_rect_region(tex,Rect2(rect.position.x+cap_dst,rect.position.y,rect.size.x-cap_dst*2.0,rect.size.y),Rect2(cap_src,0,ts.x-cap_src*2.0,ts.y),tint)
 overlay.draw_texture_rect_region(tex,Rect2(rect.end.x-cap_dst,rect.position.y,cap_dst,rect.size.y),Rect2(ts.x-cap_src,0,cap_src,ts.y),tint)

func draw_nine(k,rect,tint=Color.WHITE,frac_x=0.145,frac_y=0.16):
 var tex: Texture2D=art[k]
 var ts=tex.get_size()
 var mx=minf(ts.x*frac_x,ts.x*.45)
 var my=minf(ts.y*frac_y,ts.y*.45)
 var scale=minf(rect.size.x/ts.x,rect.size.y/ts.y)
 var dx=minf(mx*scale,rect.size.x*.45)
 var dy=minf(my*scale,rect.size.y*.45)
 var xs=[rect.position.x,rect.position.x+dx,rect.end.x-dx,rect.end.x]
 var ys=[rect.position.y,rect.position.y+dy,rect.end.y-dy,rect.end.y]
 var sx=[0.0,mx,ts.x-mx,ts.x]
 var sy=[0.0,my,ts.y-my,ts.y]
 for iy in 3:
  for ix in 3:
   var dst=Rect2(xs[ix],ys[iy],xs[ix+1]-xs[ix],ys[iy+1]-ys[iy])
   var src=Rect2(sx[ix],sy[iy],sx[ix+1]-sx[ix],sy[iy+1]-sy[iy])
   overlay.draw_texture_rect_region(tex,dst,src,tint)

func draw_panel(rect,tint=Color.WHITE):
 draw_nine("ui_panel",rect,tint,0.145,0.16)

func draw_bar_progress(frame_key,fill_key,rect,ratio,tint_fill=Color.WHITE):
 overlay.draw_texture_rect(art[frame_key],rect,false)
 var r=clampf(ratio,0.0,1.0)
 if r<=0.001: return
 var inner=Rect2(rect.position.x+rect.size.x*BAR_INNER.position.x,rect.position.y+rect.size.y*BAR_INNER.position.y,rect.size.x*BAR_INNER.size.x,rect.size.y*BAR_INNER.size.y)
 var fill_tex: Texture2D=art[fill_key]
 overlay.draw_texture_rect_region(fill_tex,Rect2(inner.position.x,inner.position.y,inner.size.x*r,inner.size.y),Rect2(0,0,fill_tex.get_width()*r,fill_tex.get_height()),tint_fill)

func draw_chip(text,cx,cy,size=18,opts={}):
 var style=opts.get("style",null)
 var f=font if style==null else style
 var icon=opts.get("icon","")
 var icon_h=opts.get("icon_h",22.0)
 var pad_l=opts.get("pad_l",24.0)
 var pad_r=opts.get("pad_r",24.0)
 var h=opts.get("h",42.0)
 var tw=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var iw=0.0
 if icon!="": iw=icon_h*float(art[icon].get_width())/float(art[icon].get_height())+8.0
 var w=maxf(opts.get("min_w",0.0),tw+iw+pad_l+pad_r)
 var x=clampf(opts.get("x",cx-w*.5),10.0,1270.0-w)
 if opts.has("align_right"): x=clampf(opts["align_right"]-w,10.0,1270.0-w)
 var rect=Rect2(x,cy-h*.5,w,h)
 draw_three(opts.get("bg","ui_btn_normal"),rect,opts.get("tint",Color.WHITE))
 var tx=rect.position.x+pad_l
 if icon!="":
  var ih=icon_h
  img(icon,tx,rect.get_center().y-ih*.5,iw-8.0,ih)
  tx+=iw
 text_l(text,tx,rect.get_center().y,size,opts.get("col",PAPER_INK),style)
 return rect

func key_uses_e_icon(key: String) -> bool:
 return not pad and int(binds.get(key,-1))==KEY_E

func draw_key_part(key: String,x,cy,size=20):
 var label=key_label(key)
 if key_uses_e_icon(key):
  img("ui_key_e",x,cy-16.0,30.0,32.0)
  return 30.0
 var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 text_l(label,x,cy,size,PAPER_RUST)
 return w

func key_part_width(key: String,size=20) -> float:
 if key_uses_e_icon(key): return 30.0
 return font.get_string_size(key_label(key),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func shade(strength):
 overlay.draw_rect(Rect2(0,0,1280,720),Color(.035,.025,.018,clampf(strength,0,1)))

func title_art():
 var cw=342.0
 var ch=cw*float(art["ui_calligraphy"].get_height())/float(art["ui_calligraphy"].get_width())
 img("ui_calligraphy",984.0-cw*.5,100.0-ch*.5,cw,ch)
 var sub="T H E   E N D L E S S   W I N T E R"
 text_c(sub,984,204,15,Color("4a3022"),roman)
 text_l("十字键   选择      A   确认" if pad else "↑ ↓   选择      回车   确认",32,680,16,Color("452e21"))
 text_l(str(ProjectSettings.get_setting("application/config/version")),32,706,15,Color("594031"))

func draw_title_sign(i,rect):
 var key="ui_sign_normal"
 if press_active and press_item==menu_keys[i]: key="ui_sign_pressed"
 elif cursor==i and not disabled(i): key="ui_sign_focus"
 var is_disabled=disabled(i)
 var tint=Color.WHITE if not is_disabled else Color(.84,.81,.77,.96)
 var tilt: float=TITLE_TILTS[i%TITLE_TILTS.size()]
 overlay.draw_set_transform(rect.get_center(),tilt,Vector2.ONE)
 var local=Rect2(-rect.size.x*.5,-rect.size.y*.5,rect.size.x,rect.size.y)
 overlay.draw_texture_rect(art[key],local,false,tint)
 var label=menu_labels[i]
 var col=Color("291911") if not is_disabled else Color("4f3c2d")
 var tsize=27 if (cursor==i and not is_disabled) else 25
 var lsize=fit_size(label,rect.size.x-58.0,tsize,16,heading)
 text_c(label,0,0,lsize,col,heading)
 overlay.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func menu_art():
 var title=menu=="title"
 if title:
  title_art()
  for i in menu_keys.size():
   draw_title_sign(i,item_rect(i))
  return
 else:
  shade(.58)
  var p=menu_panel_rect()
  draw_panel(p)
  var plaque=menu_plaque_rect()
  draw_three("ui_btn_title",plaque)
  var title_words=MENU_TITLES.get(menu,"")
  if menu=="dead":
   title_words="倒下了" if state.get("hp",0)==0 else "体温耗尽"
  var icon=""
  if menu in ["settings","keys","mapping","developer"]: icon="ui_key_settings"
  elif menu=="load": icon="ui_search"
  var title_cx=plaque.get_center().x
  var tsize=30
  if icon!="":
   var ih=27.0
   var iw=ih*float(art[icon].get_width())/float(art[icon].get_height())
   var tw=heading.get_string_size(title_words,HORIZONTAL_ALIGNMENT_LEFT,-1,tsize).x
   var total=iw+10.0+tw
   var x0=title_cx-total*.5
   img(icon,x0,plaque.get_center().y-ih*.5,iw,ih)
   text_c(title_words,x0+iw+10.0+tw*.5,plaque.get_center().y,tsize,PAPER_INK,heading)
  else:
   text_c(title_words,title_cx,plaque.get_center().y,tsize,PAPER_INK,heading)
  if menu=="confirm":
   var psize=fit_size(prompt_key,p.size.x-110.0,25,18)
   text_c(prompt_key,p.get_center().x,p.position.y+106.0,psize,PAPER_INK)
  if menu=="pause" and chapter>0:
   var line=key_label("attack")+"  连斩     "+key_label("cast")+"  投斧     "+key_label("eat")+"  进食     "+key_label("use")+"  交互"
   var lsize=fit_size(line,p.size.x-110.0,17,14)
   text_c(line,p.get_center().x,p.end.y-44.0,lsize,PAPER_SOFT)
  if menu=="developer":
   text_c("无限血量只保护生命值，体温照常结算。",p.get_center().x,p.position.y+282.0,18,PAPER_SOFT)
  if menu=="keys":
   text_c("按下新键可替换，重复按键会互换",p.get_center().x,p.end.y-32.0,16,PAPER_SOFT)
  if menu=="mapping": mapping_table()
 for i in menu_keys.size():
  var rect=item_rect(i)
  var is_disabled=disabled(i)
  var active=cursor==i and not is_disabled
  var bg="ui_btn_focus" if active else "ui_btn_normal"
  var tint=Color.WHITE if not is_disabled else Color(.82,.79,.74,.86)
  draw_three(bg,rect,tint)
  var col=PAPER_INK if not is_disabled else PAPER_MUTED
  if title:
   var tsize=28 if active else 26
   var label=menu_labels[i]
   var lsize=fit_size(label,rect.size.x-46.0,tsize,19,heading)
   text_c(label,rect.get_center().x,rect.get_center().y,lsize,col,heading)
  else:
   var size=21 if menu in ["settings","keys","developer","mapping"] else (20 if menu=="load" else 23)
   if menu=="load":
    var ih=22.0
    var iw=ih*float(art["ui_locator"].get_width())/float(art["ui_locator"].get_height())
    img("ui_locator",rect.position.x+22.0,rect.get_center().y-ih*.5,iw,ih)
    var label=menu_labels[i]
    var lsize=fit_size(label,rect.size.x-88.0,size,15)
    text_c(label,rect.get_center().x+12.0,rect.get_center().y,lsize,col)
   else:
    var label=menu_labels[i]
    var lsize=fit_size(label,rect.size.x-44.0,size,14)
    text_c(label,rect.get_center().x,rect.get_center().y,lsize,col)
 if remap!="":
  shade(.55)
  var rp=Rect2(330,252,620,208)
  draw_panel(rp)
  var plq=Rect2(640-160,rp.position.y-25,320,50)
  draw_three("ui_btn_title",plq)
  text_c("重新绑定按键",640,plq.get_center().y,26,PAPER_INK,heading)
  text_c("为「"+LABELS[remap]+"」按下新的按键",640,rp.position.y+92,24,PAPER_INK)
  text_c("Esc   取消",640,rp.position.y+144,19,PAPER_RUST)

func ribbon(s,y=608,large=false):
 var size=32 if large else 27
 if not large: size=26 if prefs.large else 22
 elif not prefs.large: size=28
 var words=s.split("\n")
 var pad_l=56.0
 var pad_r=88.0
 var pad_v=20.0
 var gap=8.0
 var maxw=0.0
 for line in words: maxw=maxf(maxw,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
 while maxw+pad_l+pad_r>1180.0 and size>15:
  size-=1
  maxw=0.0
  for line in words: maxw=maxf(maxw,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
 var w=maxf(260.0,maxw+pad_l+pad_r)
 var h=words.size()*size+(words.size()-1)*gap+pad_v*2.0
 var rect=Rect2(640.0-w*.5,clampf(y-h*.5,8.0,712.0-h),w,h)
 draw_three("ui_popup",rect,Color.WHITE,0.125)
 var text_cx=rect.position.x+pad_l+(rect.size.x-pad_l-pad_r)*.5
 var top=rect.position.y+pad_v
 for i in words.size():
  text_c(words[i],text_cx,top+size*.5+i*(size+gap),size,PAPER_INK)

func update_hud():
 hud.visible=mode=="play" and story=="" and chapter>0
 if hud.visible:
  hud.display(state,boss if phase>0 else {},how_cold(),heal_t>0,key_label("eat"),loot.size())

func prompt_geometry() -> Dictionary:
 if interaction_locked() or act!="" or snare>0 or reading!="" or not axe.is_empty(): return {}
 var mode="target"
 var key="use"
 var label=""
 var spot_ref={}
 var item_ref={}
 var q=Vector2.ZERO
 if target.is_empty():
  var item=near_meat()
  if item.is_empty(): return {}
  mode="meat"
  key="eat"
  label="食用肉块"
  item_ref=item
  q=(item.p-cam)*2.0
 else:
  spot_ref=target
  key="use"
  label=verb(target.k)
  q=(target.p-cam)*2.0
 var key_w=key_part_width(key,20)
 var text_w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
 var pad_l=24.0
 var pad_r=30.0
 var gap=10.0
 var w=maxf(164.0,pad_l+key_w+gap+text_w+pad_r)
 var cx=clampf(q.x,w*.5+16.0,1264.0-w*.5)
 var cy=clampf(q.y-70.0,176.0,600.0) if mode=="meat" else clampf(q.y-143.0,172.0,600.0)
 if mode=="target":
  if target.k=="door": cy=212.0
  elif target.k=="axe": cy=320.0
 var rect=Rect2(cx-w*.5,cy-26.0,w,52.0)
 var face_box=Rect2()
 if mode=="meat":
  var pq=(p-cam)*2.0
  face_box=Rect2(pq.x-58.0,pq.y-132.0,116.0,140.0)
  if rect.intersects(face_box):
   rect.position.y=face_box.position.y-rect.size.y-8.0
  if rect.position.y<8.0 or rect.intersects(face_box):
   rect.position.y=clampf(face_box.end.y+8.0,8.0,660.0)
  if rect.intersects(face_box):
   var rx=pq.x+68.0
   rect.position.x=rx if rx+rect.size.x<=1268.0 else maxf(12.0,pq.x-68.0-rect.size.x)
  rect.position.x=clampf(rect.position.x,12.0,1268.0-rect.size.x)
 var hud_zone=Rect2(10.0,6.0,360.0,204.0)
 if rect.intersects(hud_zone):
  rect.position.x=minf(1264.0-rect.size.x,hud_zone.end.x+10.0)
 var plaque_zone=Rect2(978.0,6.0,280.0,66.0)
 if rect.intersects(plaque_zone):
  rect.position.x=maxf(12.0,plaque_zone.position.x-10.0-rect.size.x)
  if rect.intersects(plaque_zone):
   rect.position.y=minf(660.0,plaque_zone.end.y+10.0)
 if mode=="meat" and rect.intersects(face_box):
  var pq2=(p-cam)*2.0
  var rx2=pq2.x+68.0
  rect.position.x=rx2 if rx2+rect.size.x<=1268.0 else maxf(12.0,pq2.x-68.0-rect.size.x)
  if rect.intersects(face_box):
   rect.position.y=clampf(face_box.position.y-rect.size.y-8.0,8.0,660.0)
 return {"mode":mode,"rect":rect,"label":label,"key":key,"cx":rect.get_center().x,"cy":rect.get_center().y,"spot":spot_ref,"item":item_ref}

func prompt():
 if interaction_locked(): return
 var layout=prompt_geometry()
 if layout.is_empty(): return
 var rect: Rect2=layout.rect
 draw_three("ui_btn_normal",rect)
 var cy=rect.get_center().y
 var x=rect.position.x+24.0
 if key_uses_e_icon(layout.key):
  img("ui_key_e",x,cy-16.0,30.0,32.0)
  x+=30.0
 else:
  var key_text=key_label(layout.key)
  var kw=font.get_string_size(key_text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
  text_l(key_text,x,cy,20,PAPER_RUST)
  x+=kw
 text_l(layout.label,x+10.0,cy,22,PAPER_INK)

func meat_hit_rect(item: Dictionary) -> Rect2:
 var q=(item.p-cam)*2.0
 return Rect2(q.x-36,q.y-66,72,88)

func spot_hit_rects(spot: Dictionary) -> Array:
 var q=(spot.p-cam)*2.0
 var k=spot.k
 var rects=[]
 if k=="axe":
  rects.append(Rect2(q.x-42,q.y-88,84,100))
 elif k=="door":
  rects.append(Rect2(q.x-54,q.y-114,108,152))
  rects.append(Rect2(1000-24,264-24,48,48))
 elif k in ["cold_stove","frost_window"]:
  rects.append(Rect2(q.x-72,q.y-124,144,148))
 elif k=="reward":
  rects.append(Rect2(q.x-35,q.y-68,70,72))
  rects.append(Rect2(q.x-22,q.y-68-22,44,44))
 elif k.begins_with("F"):
  var fa=float(art["campfire"].get_width())/float(art["campfire"].get_height())
  var fh=92.0
  var fw=fh*fa
  rects.append(Rect2(q.x-fw*.5,q.y-fh,fw,fh))
 elif k.begins_with("S"):
  var sa=float(art["eye_sign"].get_width())/float(art["eye_sign"].get_height())
  var sh=102.0
  var sw=sh*sa
  rects.append(Rect2(q.x-sw*.5,q.y-sh,sw,sh))
  rects.append(Rect2(q.x-22,q.y-110-22,44,44))
 elif k in ["mirror","stay","double"]:
  rects.append(Rect2(q.x-48,q.y-124,96,132))
  rects.append(Rect2(q.x-22,q.y-146,44,44))
 elif k=="sleep":
  rects.append(Rect2(q.x-72,q.y-62,144,74))
  rects.append(Rect2(q.x-20,q.y-104,40,40))
 else:
  var tex=OBJECTS.get(k,["",60])
  if tex[0]=="":
   rects.append(Rect2(q.x-30,q.y-60,60,70))
  else:
   var t=art[tex[0]]
   var a=float(t.get_width())/float(t.get_height())
   var h2=float(tex[1])*2.0
   var w2=h2*a
   rects.append(Rect2(q.x-w2*.5,q.y-h2,w2,h2))
   rects.append(Rect2(q.x-20,q.y-(float(tex[1])+5.0)*2.0-20,40,40))
 return rects

func handle_scene_click(pos: Vector2) -> bool:
 if interaction_locked(): return false
 target=focus_at()
 var layout=prompt_geometry()
 if not layout.is_empty() and layout.rect.has_point(pos):
  if layout.mode=="meat": edges["eat"]=true
  else: edges["use"]=true
  return true
 var item=near_meat()
 if not item.is_empty() and meat_hit_rect(item).has_point(pos):
  edges["eat"]=true
  return true
 for s in spots:
  if s.get("decor",false): continue
  if s.k=="reward" and not reward_available(s): continue
  if s.k=="axe" and state.facts.has("axe"): continue
  if s.k=="door" and state.facts.has("opened"): continue
  if not can_inspect(s.k): continue
  var hit=false
  for rect in spot_hit_rects(s):
   if rect.has_point(pos):
    hit=true
    break
  if not hit: continue
  if not target.is_empty() and s.k==target.k and s.p.distance_to(target.p)<.5:
   edges["use"]=true
  return true
 return false

func reading_tag():
 var lines=reading.split("\n")
 var body_size=24 if prefs.large else 20
 var max_text=420.0
 for line in lines:
  while body_size>15 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x>max_text:
   body_size-=1
 var title_size=28 if prefs.large else 24
 while title_size>18 and heading.get_string_size(reading_title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>max_text:
  title_size-=1
 var text_w=0.0
 for line in lines:
  text_w=maxf(text_w,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x)
 var title_w=heading.get_string_size(reading_title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x
 var has_art=reading_illustration>=0
 var art_w=250.0 if has_art else 0.0
 var art_h=art_w*(470.0/836.0) if has_art else 0.0
 var gap=8.0
 var line_gap=8.0
 var content_w=maxf(title_w,maxf(text_w,art_w))
 var pad_l=54.0
 var pad_r=64.0
 var pad_top=66.0
 var pad_bottom=48.0
 var ratio=515.0/1024.0
 var max_w=720.0
 var w=440.0
 var h=w*ratio
 while true:
  var content_h=title_size+14.0+(art_h+12.0 if has_art else 0.0)+lines.size()*body_size+maxi(0,lines.size()-1)*line_gap
  var need_w=content_w+pad_l+pad_r
  var need_h=content_h+pad_top+pad_bottom
  w=maxf(440.0,need_w)
  h=w*ratio
  if h<need_h:
   w=need_h/ratio
   h=w*ratio
  if w<=max_w or (body_size<=14 and title_size<=17): break
  if title_size>17: title_size-=1
  if body_size>14: body_size-=1
 if w>max_w:
  w=max_w
  h=w*ratio
 var lift=reading_h
 if reading_k!="":
  lift=51.0 if Book.SIGNS.has(reading_k) else float(OBJECTS.get(reading_k,["",60])[1])
 var q=(reading_anchor-cam)*2.0
 var left=clampf(q.x-w*.5,16.0,1264.0-w)
 var bottom=q.y-lift*2.0-24.0
 var top=clampf(bottom-h,10.0,710.0-h)
 var note=Rect2(left,top,w,h)
 var hud_zone=Rect2(10.0,6.0,360.0,204.0)
 if note.intersects(hud_zone):
  left=clampf(maxf(left,hud_zone.end.x+12.0),16.0,1264.0-w)
  note=Rect2(left,top,w,h)
 img("ui_note",note.position.x+4.0,note.position.y+5.0,note.size.x,note.size.y,Color(.08,.05,.03,.22))
 img("ui_note",note.position.x,note.position.y,note.size.x,note.size.y)
 var cx=left+pad_l+(w-pad_l-pad_r)*.5
 var cursor=top+pad_top
 text_c(reading_title,cx,cursor+title_size*.5,title_size,PAPER_RUST,heading)
 var line_y=cursor+title_size+7.0
 overlay.draw_line(Vector2(left+pad_l+16.0,line_y),Vector2(left+w-pad_r-16.0,line_y),Color(PAPER_RUST,.34),1.4,true)
 cursor+=title_size+14.0
 if has_art:
  var texture=art.visions
  var size=texture.get_size()*.5
  var cell=Vector2(reading_illustration%2,int(reading_illustration/2))*size
  overlay.draw_texture_rect_region(texture,Rect2(cx-art_w*.5,cursor,art_w,art_h),Rect2(cell,size))
  cursor+=art_h+12.0
 for i in lines.size():
  text_c(lines[i],cx,cursor+body_size*.5+i*(body_size+line_gap),body_size,PAPER_INK)

func cut_skip_hint():
 var words="A   继续" if pad else "回车   继续"
 var rect=Rect2(1082,668,178,38)
 draw_three("ui_btn_normal",rect)
 text_c(words,rect.get_center().x,rect.get_center().y,16,PAPER_INK)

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
  ribbon(Book.FACTS[story][1],582,true)
  skip=true
 elif story in ["intro","again"]:
  shade(1-t/53.0)
  if t>=(96 if story=="again" else 47): ribbon("「好冷……」" if story=="again" else "妈妈还在家里等我。",606,true)
  skip=true
 elif story=="death": shade(f*.78)
 elif story=="fall": shade((t-32)/69.0)
 elif story=="wake": shade(1-f)
 elif story=="good": overlay.draw_rect(Rect2(0,0,1280,720),Color(.94,.9,.82,f))
 elif story=="tomorrow":
  if t>=77: ribbon("「明天见。」",590,true)
  if t>184: shade((t-184)/15.0)
  skip=true
 if skip and t>39: cut_skip_hint()

func death_overlay():
 if death_done and not death_fallback:
  img("ui_death_end",160,0,960,720)
 var legacy=mode=="dead" and not death_active
 if not death_menu_ready and not legacy:
  return
 var a=1.0 if legacy else clampf(death_menu_alpha,0.0,1.0)
 overlay.draw_texture_rect(glow_tex,Rect2(758,84,468,248),false,Color(.96,.88,.74,.30*a))
 var dw=378.0
 var dh=dw*float(art["ui_death_ink"].get_height())/float(art["ui_death_ink"].get_width())
 overlay.draw_texture_rect(art["ui_death_ink"],Rect2(992.0-dw*.5,209.0-dh*.5,dw,dh),false,Color(1,1,1,a))
 for i in menu_keys.size():
  var rect=item_rect(i)
  var is_disabled=disabled(i)
  var active=cursor==i and not is_disabled
  var bg="ui_btn_focus" if active else "ui_btn_normal"
  draw_three(bg,rect,Color(1,1,1,a))
  var col=PAPER_INK if not is_disabled else PAPER_MUTED
  col=Color(col.r,col.g,col.b,col.a*a)
  var lsize=fit_size(menu_labels[i],rect.size.x-44.0,23,14)
  text_c(menu_labels[i],rect.get_center().x,rect.get_center().y,lsize,col)

func paint_interface():
 if mode=="dead" or death_active:
  death_overlay()
  return
 if mode=="end":
  overlay.draw_rect(Rect2(0,0,1280,720),Color(.06,.04,.028,.30))
  var p=Rect2(300,198,680,326)
  draw_panel(p)
  var plq=Rect2(640-170,p.position.y-25,340,52)
  draw_three("ui_btn_title",plq)
  text_c("长 冬",640,plq.get_center().y,27,PAPER_INK,heading)
  var esize=fit_size(end_text,p.size.x-110.0,36,22,heading)
  text_c(end_text,p.get_center().x,p.position.y+138.0,esize,PAPER_INK,heading)
  overlay.draw_line(Vector2(p.position.x+110.0,p.position.y+186.0),Vector2(p.end.x-110.0,p.position.y+186.0),Color(PAPER_RUST,.36),1.4,true)
  if screen_wait==0: text_c("A   返回" if pad else "回车   返回",p.get_center().x,p.position.y+236.0,21,PAPER_RUST)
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
    if reading=="": ribbon(dialogue,586 if p.y<215 else 150,false)
   if prefs.captions and phase==0 and chapter>0 and notice_t==0 and dialogue_timer.is_stopped():
    for e in foes:
     if e.ai=="warn":
      bottom_hint({"C":"〔 振翅声 〕","T":"〔 雪下传来断裂声 〕"}.get(e.k,"〔 低吼声 〕"))
      break
   prompt()
   if reading!="" and not interaction_locked(): reading_tag()
 if menu!="": menu_art()
 if developer_button_visible() or menu=="developer":
  var hover=DEV_BUTTON.has_point(get_viewport().get_mouse_position())
  var active=dev_health or dev_damage or menu=="developer"
  var bg="ui_btn_focus" if (active or hover) else "ui_btn_normal"
  draw_three(bg,DEV_BUTTON)
  var ih=22.0
  var iw=ih*float(art["ui_key_settings"].get_width())/float(art["ui_key_settings"].get_height())
  img("ui_key_settings",DEV_BUTTON.position.x+16.0,DEV_BUTTON.get_center().y-ih*.5,iw,ih)
  var dev_cx=DEV_BUTTON.position.x+16.0+iw+(DEV_BUTTON.size.x-16.0-iw-12.0)*.5
  text_c("开发者模式",dev_cx,DEV_BUTTON.get_center().y,18,PAPER_INK if (active or hover) else PAPER_SOFT)
 if notice_t>0 and (menu in ["","keys"] or mode=="title") and story=="" and dialogue_timer.is_stopped():
  if menu=="" and chapter>0: bottom_hint(notice)
  elif menu=="keys": ribbon(notice,696,false)
  else: ribbon(notice,636)

func bottom_hint(line):
 var size=22 if prefs.large else 20
 var max_w=660.0
 size=fit_size(line,max_w-52.0,size,15)
 var width=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+52.0
 var rect=Rect2(640.0-width*.5,656.0,width,46.0)
 draw_three("ui_btn_normal",rect)
 text_c(line,640.0,rect.get_center().y,size,PAPER_INK)

func room_hud():
 var label=room.name
 if sealed:
  label+="   ·   第 %d / %d 波" % [wave+1,room.waves.size()]
 elif phase>0:
  label+=["","   ·   模仿","   ·   饥饿","   ·   循环"][phase]
 elif room.has("waves"):
  label+="   ·   "+("霜藤退开中" if barrier_progress<Passage.OPEN_STEPS else "通道已开")
 var tsize=21
 var ih=24.0
 var iw=ih*float(art["ui_locator"].get_width())/float(art["ui_locator"].get_height())
 var tw=heading.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,tsize).x
 var w=clampf(tw+iw+62.0,196.0,436.0)
 var rect=Rect2(1254.0-w,12.0,w,48.0)
 draw_three("ui_btn_title",rect)
 img("ui_locator",rect.position.x+18.0,rect.get_center().y-ih*.5,iw,ih)
 text_c(label,rect.position.x+18.0+iw+10.0+(w-18.0-iw-10.0-24.0)*.5,rect.get_center().y,tsize,PAPER_INK,heading)
 if not state.gifts.is_empty():
  var perks=PackedStringArray()
  for key in state.gifts: perks.append(Book.gift_name(key))
  var gift_text="  ·  ".join(perks)
  var gw=font.get_string_size(gift_text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+36.0
  var grect=Rect2(1241.0-gw,68.0,gw,30.0)
  draw_three("ui_btn_normal",grect)
  text_c(gift_text,grect.get_center().x,grect.get_center().y,16,PAPER_SOFT)
 if id not in ["C1.00","C1.S","C5.03"]:
  for i in 2:
   var key="cast" if i==0 else "dodge"
   var cd=cast_cd if i==0 else dodge_cd
   var total=throw_cooldown() if i==0 else roll_cooldown()
   var ready=1.0-float(cd)/total
   if i==0 and not axe.is_empty(): ready=0.0
   var chip=Rect2(24.0+i*162.0,650.0,154.0,54.0)
   draw_three("ui_btn_normal",chip)
   var words=key_label(key)+("  投斧" if i==0 else "  闪避")
   var sz=fit_size(words,chip.size.x-26.0,17,12)
   text_c(words,chip.get_center().x,chip.position.y+17.0,sz,PAPER_INK if ready>=1.0 else PAPER_MUTED)
   var br=Rect2(chip.position.x+16.0,chip.position.y+29.0,chip.size.x-32.0,20.0)
   draw_bar_progress("ui_bar_heart_frame","ui_bar_cd_fill",br,ready)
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
   var label_point=(g.p-cam)*2.0
   var cy=label_point.y+(40.0 if g.direction.y!=1 else -45.0)
   if g.direction.y<0: cy=minf(cy,106.0)
   cy=clampf(cy,76.0,684.0)
   if label_point.x<35.0 or label_point.x>1245.0: continue
   var ih2=19.0
   var iw2=ih2*float(art["ui_locator"].get_width())/float(art["ui_locator"].get_height())
   var tw2=font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
   var width=tw2+iw2+58.0
   var x=clampf(label_point.x,width*.5+14.0,1266.0-width*.5)
   var lrect=Rect2(x-width*.5,cy-17.0,width,34.0)
   draw_three("ui_btn_normal",lrect)
   img("ui_locator",lrect.position.x+14.0,lrect.get_center().y-ih2*.5,iw2,ih2)
   text_l(hint,lrect.position.x+14.0+iw2+8.0,lrect.get_center().y,17,PAPER_RUST if g.alternate else PAPER_INK)
 if room.has("offers") and not interaction_locked():
  for spot in spots:
   if spot.k!="reward" or not reward_available(spot): continue
   var reward=Book.UPGRADES[spot.upgrade]
   var point=(spot.p-cam)*2.0
   var name_w=heading.get_string_size(reward[0],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
   var desc_w=font.get_string_size(reward[1],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
   var width=maxf(138.0,maxf(name_w,desc_w)+32.0)
   var card=Rect2(clampf(point.x-width*.5,16.0,1264.0-width),point.y-230.0,width,52.0)
   draw_three("ui_btn_normal",card)
   text_c(reward[0],card.get_center().x,card.position.y+19.0,18,PAPER_RUST,heading)
   text_c(reward[1],card.get_center().x,card.position.y+38.0,15,PAPER_INK)

func mapping_table():
 var p=menu_panel_rect()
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
 var top=p.position.y+86.0
 var row_h=40.0
 for i in rows.size():
  var y=top+i*row_h
  overlay.draw_line(Vector2(p.position.x+64.0,y+18.0),Vector2(p.end.x-64.0,y+18.0),Color(PAPER_RUST,.24),1.2,true)
  var s0=fit_size(rows[i][0],210.0,20,15)
  var s1=fit_size(rows[i][1],250.0,19,14)
  var s2=fit_size(rows[i][2],150.0,18,13)
  text_l(rows[i][0],p.position.x+78.0,y,s0,PAPER_INK)
  text_c(rows[i][1],p.position.x+520.0,y,s1,PAPER_RUST)
  text_c(rows[i][2],p.position.x+778.0,y,s2,PAPER_MUTED)

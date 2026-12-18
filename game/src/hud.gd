extends Control

const SANS=preload("res://fonts/NotoSansSC.otf")
const SERIF=preload("res://fonts/NotoSerifSC.otf")
const T_PANEL=preload("res://art/ui_panel.png")
const T_TITLE_BAR=preload("res://art/ui_btn_title.png")
const T_ICON_HEART=preload("res://art/ui_icon_heart.png")
const T_ICON_TEMP=preload("res://art/ui_icon_temp.png")
const T_ICON_MEAT=preload("res://art/ui_icon_meat.png")
const T_HEART_FRAME=preload("res://art/ui_bar_heart_frame.png")
const T_HEART_FILL=preload("res://art/ui_bar_heart_fill.png")
const T_TEMP_FRAME=preload("res://art/ui_bar_temp_frame.png")
const T_TEMP_FILL=preload("res://art/ui_bar_temp_fill.png")
const T_MEAT_BOX=preload("res://art/ui_meat_box.png")

const INK=Color("3a2418")
const SOFT=Color("5d4130")
const RUST=Color("7d2f23")
const MEAT_TEXT=Color("f3e7c8")
const BAR_INNER=Rect2(18.0/763.0,19.0/139.0,728.0/763.0,101.0/139.0)
const PANEL_RECT=Rect2(14,10,352,196)

var data={}
var enemy={}

func display(snapshot: Dictionary, foe: Dictionary, cold: int, glows: bool, eat_key: String, portions: int):
 data={"hp":int(snapshot.hp),"heat":int(snapshot.heat),"portions":int(portions),"eat_key":eat_key,"cold":cold,"glows":glows}
 enemy=foe
 visible=true
 queue_redraw()

func _text_c(s,cx,cy,size,col,style=null):
 var f=SANS if style==null else style
 var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 draw_string(f,Vector2(round(cx-w*.5),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func _text_r(s,rx,cy,size,col,style=null):
 var f=SANS if style==null else style
 var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 draw_string(f,Vector2(round(rx-w),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func _text_l(s,lx,cy,size,col,style=null):
 var f=SANS if style==null else style
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 draw_string(f,Vector2(round(lx),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func _three(tex: Texture2D, rect: Rect2, tint: Color=Color.WHITE, cap_frac: float=0.105):
 var ts=tex.get_size()
 var cap_src=ts.x*cap_frac
 var sy=rect.size.y/ts.y
 var cap_dst=minf(cap_src*sy,rect.size.x*.42)
 if rect.size.x<=cap_dst*2.0+1.0:
  draw_texture_rect(tex,rect,false,tint)
  return
 draw_texture_rect_region(tex,Rect2(rect.position,Vector2(cap_dst,rect.size.y)),Rect2(0,0,cap_src,ts.y),tint)
 draw_texture_rect_region(tex,Rect2(rect.position.x+cap_dst,rect.position.y,rect.size.x-cap_dst*2.0,rect.size.y),Rect2(cap_src,0,ts.x-cap_src*2.0,ts.y),tint)
 draw_texture_rect_region(tex,Rect2(rect.end.x-cap_dst,rect.position.y,cap_dst,rect.size.y),Rect2(ts.x-cap_src,0,cap_src,ts.y),tint)

func _nine(tex: Texture2D, rect: Rect2, frac_x: float=0.145, frac_y: float=0.16):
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
   draw_texture_rect_region(tex,Rect2(xs[ix],ys[iy],xs[ix+1]-xs[ix],ys[iy+1]-ys[iy]),Rect2(sx[ix],sy[iy],sx[ix+1]-sx[ix],sy[iy+1]-sy[iy]))

func _bar(rect: Rect2, ratio: float, frame: Texture2D, fill: Texture2D, tint_fill: Color=Color.WHITE):
 draw_texture_rect(frame,rect,false)
 var r=clampf(ratio,0.0,1.0)
 if r<=0.001: return
 var inner=Rect2(rect.position.x+rect.size.x*BAR_INNER.position.x,rect.position.y+rect.size.y*BAR_INNER.position.y,rect.size.x*BAR_INNER.size.x,rect.size.y*BAR_INNER.size.y)
 draw_texture_rect_region(fill,Rect2(inner.position.x,inner.position.y,inner.size.x*r,inner.size.y),Rect2(0,0,fill.get_width()*r,fill.get_height()),tint_fill)

func _draw():
 if data.is_empty(): return
 _nine(T_PANEL,PANEL_RECT)
 var row_ys=[55.0,109.0,161.0]
 var bar_x=84.0
 var bar_w=194.0
 var bar_h=35.0
 # heart / health
 var heart=Rect2(34.0,row_ys[0]-17.0,39.0,34.0)
 draw_texture_rect(T_ICON_HEART,heart,false)
 _bar(Rect2(bar_x,row_ys[0]-bar_h*.5,bar_w,bar_h),clampf(float(data.hp)/100.0,0.0,1.0),T_HEART_FRAME,T_HEART_FILL)
 _text_r(str(data.hp),342.0,row_ys[0],21,INK)
 # temperature
 var temp=Rect2(43.0,row_ys[1]-21.0,25.0,42.0)
 draw_texture_rect(T_ICON_TEMP,temp,false)
 var warm=float(data.heat)*0.001
 var temp_tint=Color(1.5,1.12,.78) if data.glows else (Color(.82,.92,1.0) if int(data.cold)>0 else Color(1.18,1.05,.9))
 _bar(Rect2(bar_x,row_ys[1]-bar_h*.5,bar_w,bar_h),clampf(warm/100.0,0.0,1.0),T_TEMP_FRAME,T_TEMP_FILL,temp_tint)
 _text_r(str(ceili(warm))+"%",342.0,row_ys[1],19,INK)
 # meat
 var meat=Rect2(36.0,row_ys[2]-16.0,41.0,32.0)
 draw_texture_rect(T_ICON_MEAT,meat,false)
 var box=Rect2(84.0,row_ys[2]-22.5,96.0,45.0)
 draw_texture_rect(T_MEAT_BOX,box,false)
 _text_c(str(data.portions),box.position.x+box.size.x*0.52,box.get_center().y,24,MEAT_TEXT)
 if int(data.portions)>0:
  var hint=str(data.eat_key)+"  进食"
  var hsize=17
  while hsize>12 and SANS.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,hsize).x>144.0:
   hsize-=1
  _text_l(hint,box.end.x+9.0,row_ys[2],hsize,SOFT)
 # boss encounter
 if not enemy.is_empty():
  var plaque=Rect2(640.0-170.0,10.0,340.0,44.0)
  _three(T_TITLE_BAR,plaque)
  _text_c("永 眠 者",plaque.get_center().x,plaque.get_center().y,24,INK,SERIF)
  var bar=Rect2(640.0-170.0,60.0,340.0,62.0)
  var tint=Color(1.18,.92,.82) if data.glows else Color.WHITE
  _bar(bar,clampf(float(enemy.hp)/float(enemy.max_hp),0.0,1.0),T_HEART_FRAME,T_HEART_FILL,tint)

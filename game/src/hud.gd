extends Control

const SANS=preload("res://fonts/NotoSansSC.otf")
const SERIF=preload("res://fonts/NotoSerifSC.otf")
const StatusCard=preload("res://src/hud_card.gd")
const T_TITLE_BAR=preload("res://art/ui_btn_title.png")
const T_HEART_FRAME=preload("res://art/ui_bar_heart_frame.png")
const T_HEART_FILL=preload("res://art/ui_bar_heart_fill.png")

const INK=Color("3a2418")
const BAR_INNER=Rect2(18.0/763.0,19.0/139.0,728.0/763.0,101.0/139.0)
const STATUS_SCALE=0.90
const STATUS_ALPHA=0.90
const CARD_SIZE=Vector2(380,220)
const CARD_OVERSAMPLE=2.0
const CARD_VIEW_SIZE=Vector2i(760,440)

var data={}
var enemy={}
var inverted=false
var card_view: SubViewport
var card_canvas
var card_texture: Texture2D

func _ready():
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 # Render the whole top-left status card offscreen first, then composite it once at 0.90 alpha and 90% scale.
 # This keeps overlapping panel/icon/text layers at the group's final alpha instead of stacking to opaque.
 card_view=SubViewport.new()
 card_view.size=CARD_VIEW_SIZE
 card_view.transparent_bg=true
 card_view.disable_3d=true
 card_view.gui_disable_input=true
 card_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 add_child(card_view)
 card_canvas=StatusCard.new()
 card_canvas.position=Vector2.ZERO
 card_canvas.size=CARD_SIZE
 card_canvas.scale=Vector2(CARD_OVERSAMPLE,CARD_OVERSAMPLE)
 card_canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card_view.add_child(card_canvas)
 card_texture=card_view.get_texture()

func display(snapshot: Dictionary, foe: Dictionary, cold: int, glows: bool, eat_key: String, portions: int):
 data={"hp":int(snapshot.hp),"heat":int(snapshot.heat),"portions":int(portions),"eat_key":eat_key,"cold":cold,"glows":glows}
 enemy=foe
 if card_canvas!=null:
  card_canvas.display(data)
 visible=true
 queue_redraw()

func _text_c(s,cx,cy,size,col,style=null):
 var f=SANS if style==null else style
 var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var by=cy+(f.get_ascent(size)-f.get_descent(size))*.5
 draw_string(f,Vector2(round(cx-w*.5),round(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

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

func _bar(rect: Rect2, ratio: float, frame: Texture2D, fill: Texture2D, tint_fill: Color=Color.WHITE):
 draw_texture_rect(frame,rect,false)
 var r=clampf(ratio,0.0,1.0)
 if r<=0.001: return
 var inner=Rect2(rect.position.x+rect.size.x*BAR_INNER.position.x,rect.position.y+rect.size.y*BAR_INNER.position.y,rect.size.x*BAR_INNER.size.x,rect.size.y*BAR_INNER.size.y)
 draw_texture_rect_region(fill,Rect2(inner.position.x,inner.position.y,inner.size.x*r,inner.size.y),Rect2(0,0,fill.get_width()*r,fill.get_height()),tint_fill)

func _draw():
 if data.is_empty(): return
 if card_texture!=null:
  var card_rect=Rect2(Vector2.ZERO,CARD_SIZE*STATUS_SCALE)
  if inverted:
   var center=card_rect.get_center()
   draw_set_transform(center,0.0,Vector2(1.0,-1.0))
   draw_texture_rect(card_texture,Rect2(card_rect.position-center,card_rect.size),false,Color(1,1,1,STATUS_ALPHA))
   draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
  else:
   draw_texture_rect(card_texture,card_rect,false,Color(1,1,1,STATUS_ALPHA))
 # Boss encounter bar is independent of the status-card scale and alpha.
 if not enemy.is_empty():
  var plaque=Rect2(640.0-170.0,10.0,340.0,44.0)
  _three(T_TITLE_BAR,plaque)
  _text_c("永 眠 者",plaque.get_center().x,plaque.get_center().y,24,INK,SERIF)
  var bar=Rect2(640.0-170.0,60.0,340.0,62.0)
  var tint=Color(1.18,.92,.82) if data.glows else Color.WHITE
  _bar(bar,clampf(float(enemy.hp)/float(enemy.max_hp),0.0,1.0),T_HEART_FRAME,T_HEART_FILL,tint)

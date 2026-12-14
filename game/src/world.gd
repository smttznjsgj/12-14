extends "res://src/menus.gd"

const OBJECTS={
 "smoke":["village1",94],"cart":["forest14",50],"shop":["village2",124],
 "meal":["village8",48],"clock":["village9",53],"shelf":["village12",81],
 "house":["village0",133],"photo":["village10",37],"well":["village5",75],
 "radio":["village11",32],"eye":["forest6",134],"inverse":["village0",118],
 "ghostwindow":["village14",80],"ruin":["village3",97],"broken":["village10",38],
 "logs":["village7",67],"stove":["village13",70],"window":["village14",76],
 "home":["village1",158],"flag":["forest15",48],"dead_tree":["forest7",97],
 "sleep":["poses8",35],"double":["girl0",49],"mirror":["girl0",49],"stay":["girl0",49],
 "axe":["cast15",31],"door":["village15",0],
 "bundle":["birchland13",22],"trail_lamp":["birchland11",31],"stump":["birchland9",36],
 "birch_mark":["birchland0",128],"cord":["birchland10",44],"sled":["birchland12",34],
 "boundary":["birchland14",37],"ribbon_fence":["birchland15",47],"rowan":["birchland8",38],
 "gate":["settlement8",63],"mailbox":["settlement10",49],"porch":["settlement4",125],
 "milk_churns":["settlement11",39],"bottle_stall":["settlement12",77],"blue_home":["settlement0",127],
 "bench":["settlement13",32],"pump":["settlement15",51],"shelter":["settlement6",101],
 "back_stall":["settlement12",74],"chest":["settlement14",32],"mill":["settlement5",133],
 "broken_pump":["settlement15",49],"blind_tree":["birchland7",132],"burnt_home":["settlement7",113],
 "shredded_ribbon":["birchland15",38],"wood_notice":["birchland10",42],"split_branch":["birchland6",83],
 "chalk_fence":["settlement9",42],"shed":["settlement2",105],"frozen_churn":["settlement11",35],
 "cloth_pin":["birchland10",42],"faint_lantern":["interface14",25],"ash_stump":["birchland9",31],
 "shut_window":["settlement3",97],"little_wicket":["settlement8",55]
}
const COMBAT_FRAMES=preload("res://art/combat_frames.tres")
var art={}
var tread: Array[AtlasTexture]=[]
var glow_tex
var snowflakes=[]
var filter_mat
var overlay

func load_art():
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 for name in ["title","snow","room","dawn","trail","visions","brass"]:
  art[name]=load("res://art/"+name+".png")
 for sheet in ["girl","forest","cast","village","poses","interface","wintermarks","wolves","birchland","settlement","strays"]:
  for n in 16:
   var key=sheet+str(n)
   art[key]=load("res://art/"+key+".png")
 # Sample the two boot soles from the existing illustrated print sheet.
 for region in [Rect2(65,96,82,175),Rect2(163,53,101,183)]:
  var sole=AtlasTexture.new()
  sole.atlas=art.interface8
  sole.region=region
  sole.filter_clip=true
  tread.append(sole)
 var grad=Gradient.new()
 grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.29),Color(1,1,1,0)])
 grad.offsets=PackedFloat32Array([0,.47,1])
 glow_tex=GradientTexture2D.new()
 glow_tex.gradient=grad
 glow_tex.fill=GradientTexture2D.FILL_RADIAL
 glow_tex.fill_from=Vector2(.5,.5)
 glow_tex.fill_to=Vector2(1,.5)
 glow_tex.width=128
 glow_tex.height=128
 var dice=RandomNumberGenerator.new()
 dice.seed=141
 for i in 260: snowflakes.append(Vector3(dice.randf_range(0,680),dice.randf_range(0,390),dice.randf_range(.35,1.3)))
 var screen=ColorRect.new()
 screen.size=Vector2(1280,720)
 screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
 filter_mat=ShaderMaterial.new()
 filter_mat.shader=load("res://src/winter.gdshader")
 screen.material=filter_mat
 effects_layer.add_child(screen)
 overlay=Node2D.new()
 interface_layer.add_child(overlay)

func halo(q,w,h,c):
 draw_texture_rect(glow_tex,Rect2(q-Vector2(w,h)*.5,Vector2(w,h)),false,c)

func sprite(key,q,h,flip=false,color=Color.WHITE,invert=false):
 sprite_texture(art[key],q,h,flip,color,invert)

func sprite_texture(texture: Texture2D,q,h,flip=false,color=Color.WHITE,invert=false):
 var w=h*texture.get_width()/float(texture.get_height())
 var box=Rect2(q.x-w*.5,q.y-h,w,h)
 if flip: box.size.x*=-1
 if invert: box.size.y*=-1
 draw_texture_rect(texture,box,false,color)

func flecks(t,density):
 for n in density:
  var f=snowflakes[n]
  var x=fposmod(f.x-t*f.z*.34+8*sin(f.y+t*.016),680)-20
  var y=fposmod(f.y+t*f.z*.51,390)-15
  var size=f.z*1.65
  draw_rect(Rect2(x,y,size,size),Color(.97,.985,1,.22+f.z*.33))

func road():
 var x0=floori(cam.x/320.0)*320
 var y0=floori(cam.y/320.0)*320
 var base=snow_tint
 for x in range(x0,x0+961,320):
  for y in range(y0,y0+641,320):
   draw_texture_rect(art.snow,Rect2(Vector2(x,y)-cam,Vector2(321,321)),false,base)
 # Texture coordinates meet at each strip. Reverse every other tile at the seam.
 var uv=PackedVector2Array()
 var pts=PackedVector2Array()
 var tint=PackedColorArray()
 var x1=floori(cam.x/12.0)*12
 var ice=id=="C1.04" or id=="C2.04"
 for x in range(x1,x1+660,12):
  var opacity=0.0 if phase and arena==Vector2.ZERO else (1.0 if arena==Vector2.ZERO else 1.0-smoothstep(arena.x-220,arena.x+95,x))
  if opacity<=0: continue
  var a=point_at(x,0)-cam
  var b=point_at(x+12,0)-cam
  var w=width_at(x)*1.32
  var w2=width_at(x+12)*1.32
  var u=pingpong(x/504.0,1.0)
  var v=pingpong((x+12)/504.0,1.0)
  for band in range(3):
   var f=[-1.0,-.68,.68,1.0][band]
   var g=[-1.0,-.68,.68,1.0][band+1]
   var top=Color(base,0 if band==0 else .93*opacity)
   var bottom=Color(base,0 if band==2 else .93*opacity)
   pts=PackedVector2Array([a+Vector2(0,f*w),b+Vector2(.25,f*w2),b+Vector2(.25,g*w2),a+Vector2(0,g*w)])
   uv=PackedVector2Array([Vector2(u,.5+.5*f),Vector2(v,.5+.5*f),Vector2(v,.5+.5*g),Vector2(u,.5+.5*g)])
   tint=PackedColorArray([top,top,bottom,bottom])
   draw_polygon(pts,tint,uv,art.trail)
  if ice and sin(x*.005)>.15:
   halo(a,48,136,Color(.52,.78,.92,.28))
 if chapter==3 and not prefs.calm and id=="C3.03":
  var size=art.visions.get_size()*.5
  draw_texture_rect_region(art.visions,Rect2(0,-82,640,360),Rect2(Vector2(size.x,0),size),Color(1,1,1,.18))
 if chapter in [3,4] and not prefs.calm:
  for i in 7:
   var q=point_at(floor(cam.x/160)*160+i*160,-95)-cam
   if chapter==3:
    sprite("village0",q,100,false,Color(.52,.34,.42,.28),true)
   else:
    sprite("interface10",q,56,false,Color(.7,.77,.86,.4))
 draw_tracks()

func draw_tracks():
 for track in tracks:
  var age_ticks=world_tick-track[1]
  if age_ticks>=FOOTSTEP_AGE or absf(track[0].x-p.x)>530: continue
  var alpha=.73*(1.0-age_ticks/float(FOOTSTEP_AGE))
  draw_sole(track,Vector2.ZERO,Color(.43,.45,.47,alpha))
  if tier>0 and chapter>0 and age_ticks>115:
   draw_sole(track,Vector2(38,-20),Color(.31,.36,.41,alpha*.25))

func draw_sole(track,offset: Vector2,tint: Color):
 var sole=tread[0] if track[3] else tread[1]
 world_draw_transform(track[0]+offset-cam,track[2]+PI*.5-(.13 if not track[3] else 0.0))
 draw_texture_rect(sole,Rect2(-3.4,-6.6,6.8,13.2),false,tint)
 world_draw_transform()

func buildings():
 if phase!=3:
  for x in [38,136,503,605]: sprite("forest4",Vector2(x,40),148)
  sprite("village1",Vector2(320,68),128)
  for x in [26,106,186,454,534,614]: sprite("village4",Vector2(x,54),60)
  halo(Vector2(320,22),240,158,Color(1,.63,.23,.24))
 else:
  for x in range(0,680,57): sprite("forest"+str(x%5),Vector2(x,47+15*cos(x)),155)
 for x in [53,583]:
  sprite("forest5",Vector2(x,101),139)
  sprite("interface14",Vector2(x,88),24)
  halo(Vector2(x,76),70,57,Color(1,.63,.18,.43))
 for y in [110,185,260,335]:
  for x in [12,622]: sprite("forest9",Vector2(x,y),38)
 for x in range(0,690,68): sprite("forest11",Vector2(x,371),39)

func draw_spot(s):
 var q=s.p-cam
 var k=s.k
 if k=="chimney":
  for j in 9:
   var u=fposmod(world_tick*.26+j*9,81)
   halo(q+Vector2(18-u*.44+sin(u*.1)*5,-81-u),14+u*.61,21+u*.57,Color(.89,.91,.95,.56-u*.0065))
  return
 if k.begins_with("F"):
  var used=state.fires.get(k,0)
  var pulse=sin(world_tick*.12) if tier<2 or world_tick%90<45 else 0.0
  if used>=1200:
   sprite("interface15",q,27)
  else:
   var tint=Color(.6,.89,1) if tier>=3 else Color(1,.65,.23)
   halo(q-Vector2(0,16),152,113,Color(tint,.42))
   sprite("forest13",q,46+pulse*2,false,Color(.59,.84,1) if tier>=3 else Color.WHITE)
   halo(q-Vector2(0,25),69,66,Color(tint,.39))
   if state.fires.has(k):
    draw_arc(q,40,-PI*.5,TAU*(1-used/1200.0)-PI*.5,48,Color(.89,.57,.17,.86),1.6,true)
 elif k.begins_with("S"):
  halo(q-Vector2(0,24),70,70,Color(1,.77,.31,.25))
  sprite("forest12",q,51,false,Color(1,1,1,.57 if q.distance_to(p-cam)<21 and s.p.y>p.y else 1),k=="S6" and not prefs.contrast)
  if absf(s.p.x-p.x)<250:
   sprite("interface5",q+Vector2(0,-55+sin(world_tick*.08)*2),9)
 else:
  var tex=OBJECTS[k]
  if k=="smoke":
   tex=["settlement1" if s.get("zone","")=="C1.01" else "settlement0",97]
  if k in ["mirror","stay","double"]: halo(q,70,56,Color(.24,.08,.12,.6))
  var alpha=.58 if k=="ghostwindow" else 1.0
  if tex[1]>60 and absf(p.x-s.p.x)<66 and p.y<s.p.y and s.p.y-p.y<tex[1]: alpha=.39
  sprite(tex[0],q,tex[1],false,Color(1,1,1,alpha),k in ["inverse","ghostwindow"])
  if k=="faint_lantern": halo(q-Vector2(0,13),58,49,Color(1,.65,.28,.42))
  if k=="broken": sprite("interface10",q+Vector2(8,0),23)
  if k=="logs": sprite("cast15",q+Vector2(-9,-9),45)
  if k in ["meal","smoke","home","house"]:
   for j in 5:
    var t=fposmod(world_tick*.32+j*10,50)
    var offset=Vector2(0,-41) if k=="meal" else Vector2(19,-tex[1]*.92)
    halo(q+offset+Vector2(sin(.12*t)*5-t*.22,-t),20+t*.7,22+t*.6,Color(1,1,1,.45-t*.008))
  if can_inspect(k) and absf(s.p.x-p.x)<350:
   var hint=Color(1,.92,.66,.92) if target==s else Color(1,.87,.62,.72)
   sprite("interface5",q+Vector2(0,-tex[1]-5+2*sin(world_tick*.09)),9,false,hint)

func walk_tex(f,walking,clock):
 var row=0
 if f.y<-.41: row=8 if absf(f.x)<.4 else 12
 elif absf(f.x)>.45: row=4
 return "girl"+str(row+(int(clock/8.0)%4 if walking else 0))

func draw_player():
 var q=p-cam
 var tex=walk_tex(face,moving,world_tick)
 var h=50.0
 if chapter==0 and not state.facts.has("axe"):
  tex="poses"+str((15 if face.y<-.5 else 13+int(world_tick/10.0)%2) if moving else 12)
 if act=="raise": tex="poses1" if age>12 else "poses0"
 if act in ["light","heavy"]:
  var begin=12 if act=="heavy" else 8
  tex="poses1" if age<begin else ("poses2" if age<begin+5 else "poses3")
  if tex=="poses3": h=38
  if age>=begin and age<begin+10:
   var r=40 if act=="heavy" else 30
   slash(q,face,r,(age-begin)/10.0,false)
 if act=="roll":
  tex="poses4"
  h=34
 if act=="eat": tex="poses7"
 if snare>0: tex="poses6"
 if act=="hurt": tex="poses5"
 if story in ["intro","again","wake"]:
  if story_t<55:
   tex="poses8"
   h=32
  elif story_t<96:
   tex="poses9"
   h=41
  elif story_t<128 and story!="wake":
   tex="poses10"
   h=37
  if story!="wake" and story_t<96: sprite("cast15",q+Vector2(36,3),25)
 if story in ["death","fall"] and story_t>12:
  tex="poses8"
  h=34
 if story=="take":
  tex="poses10"
  h=36
 if story=="open": tex="poses11"
 if moving and act=="" and story=="": q.y-=absf(sin(world_tick*PI/16.0))*2
 halo(q,49,12,Color(.12,.16,.2,.57))
 if immune>0 and not prefs.calm: halo(q-Vector2(0,20),54,71,Color(1,.24,.18,.3))
 if act=="raise":
  draw_arc(q,16,-PI/2,TAU*minf(age/36.0,1)-PI/2,32,Color("854528"),2,true)
  if age>=36: halo(q-Vector2(0,45),37,37,Color(1,.76,.22,.89))
 sprite(tex,q,h,face.x<0,Color(1,1,1,.67 if immune>0 and immune%10<4 and not prefs.calm else 1))
 if chapter>0 and how_cold()>0 and story=="":
  var t=world_tick%90
  if t<37: halo(q+Vector2((10+t*.52)*(-1 if face.x<0 else 1),-29-t*.27),10+t,9+t*.44,Color(1,1,1,.86-t*.022))

func draw_foe(e):
 var q=e.p-cam
 var col=Color(1.6,1.3,1.2) if e.flash>0 and not prefs.calm else Color.WHITE
 var tex=""
 var animated_texture: Texture2D
 var h=45
 match e.k:
  "H":
   var n=1 if e.ai=="chase" and world_tick%18<9 else 0
   tex="cast"+str(n+(4 if tier>=2 else 0))
   h=[32,33][n]
   if e.skin>=0:
    var pose=n
    if e.ai=="warn": pose=2
    if e.ai=="pounce": pose=3
    if e.ai=="rest": pose=1 if e.t<10 else 0
    animated_texture=art["strays"+str(e.skin*4+pose)]
    h=[38,35,28,31][pose]
    if pose==2: h-=2.0*e.t/42.0
   elif e.ai in ["warn","pounce","rest"]:
    var prefix="coat_" if tier>=2 else "wolf_"
    var clip=prefix+("brace" if e.ai=="warn" else "pounce")
    var duration=e.t/60.0
    if e.ai=="rest":
     clip=prefix+("pounce" if e.t<10 else "brace")
     duration=4.0 if e.t<10 else 0.18
    animated_texture=animation_texture(clip,duration)
    h=clampf(57.0*animated_texture.get_height()/animated_texture.get_width(),22,43)
   if e.ai=="pounce":
    q.y-=sin(PI*e.t/15.0)*9
    if not prefs.calm:
     sprite_texture(animated_texture,q-e.f*12,h,e.f.x<0,Color(.56,.19,.14,.38))
     sprite("wintermarks14",q-e.f*23+Vector2(0,6),21,e.f.x>0,Color(1,1,1,.84))
   if e.ai=="warn":
    var eye=q+Vector2(20*signf(e.f.x),-h*.54)
    halo(eye,15,12,Color(1,.18,.05,.82*e.t/42.0))
  "T":
   var alert=e.ai=="warn" or e.p.distance_to(p)<=136
   if e.skin>=0: tex="strays"+str(8+e.skin) if alert else ["birchland1","birchland4","birchland6","birchland7"][e.skin]
   else: tex="forest6" if alert else "forest1"
   h=119
   if e.p.y>p.y and absf(e.p.x-p.x)<36: col.a=.67
  "L":
   tex="cast"+str({"idle":8,"run":9 if world_tick%20<12 else 10,"cover":11}[e.ai])
   if e.skin>=0:
    if e.ai=="run": tex="strays"+str(13 if world_tick%20<15 else 14)
    else: tex="strays"+str(15 if e.ai=="cover" else 12)
   h=32 if e.ai=="cover" else 41
  "B":
   h=51
   tex=walk_tex(e.f,e.ai=="idle",world_tick)
   if e.ai=="warn": tex="poses1" if e.move_name=="heavy" else "poses0"
   elif e.ai=="active":
    tex="poses4" if e.move_name=="dash" else "poses2"
    if e.move_name=="dash":
     h=38
     if not prefs.calm: sprite(tex,q-e.f*20,h,e.f.x<0,Color(.38,.09,.18,.42))
    else:
     var a=STRIKES[e.move_name]
     slash(q,e.f,a[3],(e.t-a[0])/float(a[1]),true)
   if story=="tomorrow":
    tex="poses10" if story_t<83 else "girl0"
    if story_t<83: h=36
   else:
    halo(q-Vector2(0,22),79,91,Color(.32,.07,.1,.67))
    col*=Color(.85,.69,.8)
    sprite("wintermarks4",q+Vector2(0,18),36)
    if not prefs.calm: sprite(tex,q+Vector2(-6,1),h,e.f.x<0,Color(.61,.22,.38,.43))
 halo(q,60,13,Color(.1,.14,.18,.55))
 sprite_texture(animated_texture if animated_texture!=null else art[tex],q,h,e.f.x<0,col)
 if e.hp<e.max_hp and e.k!="B":
  draw_rect(Rect2(q+Vector2(-18,-h-8),Vector2(36,5)),Color("8b6438"))
  draw_rect(Rect2(q+Vector2(-17,-h-7),Vector2(34,3)),Color("152729"))
  draw_rect(Rect2(q+Vector2(-17,-h-7),Vector2(34.0*e.hp/e.max_hp,3)),Color("dc6447"))
  for dx in [-18,18]: sprite("wintermarks15",q+Vector2(dx,-h-2),7)

func world_draw_transform(local_offset: Vector2=Vector2.ZERO, rotation: float=0):
 draw_set_transform((cam+local_offset)*2,rotation,Vector2(2,2))

# Sample natively stored frames against the simulation clock so pause and hit timing stay deterministic.
func animation_texture(clip: String, seconds: float)->Texture2D:
 var index=floori(seconds*COMBAT_FRAMES.get_animation_speed(clip))
 return COMBAT_FRAMES.get_frame_texture(clip,clampi(index,0,COMBAT_FRAMES.get_frame_count(clip)-1))

func slash(q,dir,r,progress,enemy):
 var frame_texture=animation_texture("axe_arc",progress/6.0)
 world_draw_transform(q-Vector2(0,10),dir.angle()+PI)
 var tint=Color(1,.75,.6) if enemy else Color(1,1,.85,.84)
 draw_texture_rect(frame_texture,Rect2(-r-4,-r,r*1.4,r*2),false,tint)
 world_draw_transform()

func warning_band(q,dir,len_px,r,ratio,ghost=false):
 var w=dir.orthogonal()*r
 var b=q+dir*len_px
 var c=Color("482442") if ghost else Color("8e221c")
 if prefs.contrast: c=Color("170c12")
 var brass=Color("ffc372")
 draw_colored_polygon(PackedVector2Array([q+w,b+w,b-w,q-w]),Color(c,.33+ratio*.25))
 for i in [-1,1]:
  draw_line(q+i*w,b+i*w,c,2.5,true)
  draw_line(q+i*w,q+i*w+dir*len_px*ratio,brass,1.15,true)
 for j in range(1,int(len_px/17)):
  var a=q+dir*17*j
  for side in [-1,1]:
   draw_line(a+dir*4,a-dir*2+w*.46*side,brass if j*17<=ratio*len_px else Color(c,.83),1.7,true)
 draw_line(b-w,b+w,c,2)
 halo(b,30,30,Color(1,.37,.1,.35))
 sprite("wintermarks15",b+Vector2(0,8),16)

func hazards():
 if not summon.is_empty():
  sprite("interface8",summon.p-cam,22)
  draw_arc(summon.p-cam,23,0,TAU*summon.left/60.0,32,Color("982526"),2)
 for s in shadows:
  var q=s.p-cam
  sprite("girl4",q,48,s.f.x<0,Color(.38,.2,.47,.63))
  if s.t<42: warning_band(q,s.f,112,10,s.t/42.0,true)
 for e in foes:
  if e.ai!="warn": continue
  var q=e.p-cam
  if e.k=="H": warning_band(q,e.f,90,10,e.t/42.0)
  elif e.k=="T":
   q=e.aim-cam
   draw_circle(q,24,Color(.57,.09,.08,.3))
   sprite_texture(animation_texture("root_warning",e.t/60.0),q+Vector2(0,29),58)
   draw_arc(q,24,0,TAU,44,Color("692020"),2,true)
   draw_arc(q,24*(1-e.t/60.0),0,TAU,44,Color("ffe7ae"),2,true)
  elif e.k=="B":
   var a=STRIKES[e.move_name]
   if e.move_name=="dash": warning_band(q,e.f,a[3],12,e.t/42.0)
   else:
    var ang=deg_to_rad(a[4]*.5)
    var sector_points=PackedVector2Array([q])
    for j in 25: sector_points.append(q+e.f.rotated(-ang+ang*j/12.0)*a[3])
    draw_colored_polygon(sector_points,Color(.62,.15,.12,.29))
    for i in [-1,1]:
     var tip=q+e.f.rotated(i*ang)*a[3]
     draw_line(q,tip,Color("85142c"),2)
     sprite("wintermarks15",tip+Vector2(0,6),12)
    draw_arc(q,a[3],e.f.angle()-ang,e.f.angle()+ang,28,Color("85142c"),2,true)
    draw_arc(q,a[3]*float(e.t)/a[0],e.f.angle()-ang,e.f.angle()+ang,28,Color("e9993e"),3,true)
func surroundings():
 road()
 if phase or (arena!=Vector2.ZERO and cam.x+660>arena.x):
  world_draw_transform(arena-cam)
  buildings()
  world_draw_transform()
 if story=="": hazards()
 var visible_items=[]
 for a in props:
  var q=a[0]-cam
  if q.x< -150 or q.x>790 or q.y< -20 or q.y>360+a[2]: continue
  visible_items.append([a[0].y,0,a])
 for s in spots:
  if absf(s.p.x-p.x)<580: visible_items.append([s.p.y,1,s])
 for e in foes:
  if absf(e.p.x-p.x)<560: visible_items.append([e.p.y,2,e])
 visible_items.append([p.y,3,null])
 visible_items.sort_custom(func(a,b):return a[0]<b[0])
 for entry in visible_items:
  var obj=entry[2]
  match entry[1]:
   0:
    var q=obj[0]-cam
    var tint=Color(.9,.945,.98,obj[3])
    if obj[0].y>p.y and obj[0].y-p.y<obj[2]+26 and absf(obj[0].x-p.x)<obj[2]*.55+25: tint.a*=.27
    if obj[2]>95: halo(q+Vector2(-20,2),117,22,Color(.21,.29,.44,.32))
    if obj[1]=="interface14": halo(q-Vector2(0,12),69,60,Color(1,.69,.24,.42))
    sprite(obj[1],q,obj[2],false,tint)
   1: draw_spot(obj)
   2: draw_foe(obj)
   3: draw_player()
 for item in loot:
  var q=item.p-cam
  halo(q,45,23,Color(1,.84,.49,.92))
  sprite("cast12",q+Vector2(0,3+sin(world_tick*.08)),16)
  sprite("interface5",q-Vector2(0,22),9)
 for e in foes:
  if e.ai=="pounce":
   var claw=e.p+e.f*16-cam
   sprite("wintermarks12",claw+Vector2(0,2),29,e.f.x<0,Color(1,1,1,.88))
 if idle_ticks>720:
  sprite("forest15",p-cam+Vector2(139,-20+sin(world_tick*.11)*3),49)
 for s in sparks:
  var q=s.p-cam
  var t=1.0-float(s.left)/s.total
  if s.k=="root":
   sprite("wintermarks7",q+Vector2(0,32),64,false,Color(1,1,1,1-t))
   sprite("interface9",q+Vector2(0,15),56,false,Color(1,1,1,1-t))
  elif s.k in ["phase","warm"]:
   draw_arc(q,t*(124 if s.k=="phase" else 40),0,TAU,49,Color(1,.76,.39,1-t),2)
  else:
   if s.k in ["impact","harm","dust","death"] and not prefs.calm:
    var size=(32 if s.k=="dust" else 52)*(1+t*.55)
    var mark="wintermarks14" if s.k in ["dust","death"] else "wintermarks13"
    sprite(mark,q+Vector2(0,size*.5-12),size,false,Color(1,1,1,1-t))
   for n in 11:
    var pos=q+Vector2.RIGHT.rotated(n*2.4)*sqrt(t)*(17+n*2)-Vector2(0,12+sin(PI*t)*14)
    draw_rect(Rect2(pos,Vector2(3,3)),Color(1,.82,.53,1-t) if s.k=="impact" else Color(1,1,1,1-t))
 if not prefs.calm and chapter in [1,2,4] and phase==0:
  var t=fposmod(world_tick+phase_seed*115,808)
  if t<280:
   for i in 3:
    var c=Vector2(705-t*3+i*43,73+17*i+sin(t*.044+i)*19)
    sprite("interface11",c,18+sin(t*.31+i)*4,true,Color(.4,.43,.48,.74))
 flecks(world_tick,95+tier*17)

func render_world():
 # Camera2D moves the gameplay canvas. Screen-relative artwork shares its culling origin.
 var offset=get_viewport().get_canvas_transform().affine_inverse()*Vector2.ZERO
 cam=offset*.5
 world_draw_transform()

 var real=chapter==0
 var active=mode!="title" and mode!="end"
 var cold=how_cold() if active and not real else 0
 filter_mat.set_shader_parameter("cold",float(cold))
 filter_mat.set_shader_parameter("corruption",atmosphere if active and not real and story!="again" else 0.0)
 filter_mat.set_shader_parameter("calm",prefs.calm)
 filter_mat.set_shader_parameter("moment",float(world_tick)*.016)
 filter_mat.set_shader_parameter("wound",float(maxi(0,immune-28))*.015 if active else 0.0)
 if mode=="title":
  draw_texture_rect(art.title,Rect2(0,0,640,360),false)
  flecks(frame,183)
 elif mode=="end":
  draw_rect(Rect2(0,0,640,360),Color("10181d"))
  flecks(frame,60)
 elif real:
  draw_texture_rect(art.room if id=="R1" else art.dawn,Rect2(0,0,640,360),false)
  if id=="R1":
   if not state.facts.has("axe"):
    var q=spots[0].p
    halo(q,80,64,Color(.89,.93,1,.86 if flash_time>0 else .45))
    sprite("cast15",q,32)
    sprite("interface5",q-Vector2(0,32),9+sin(world_tick*.08)*4)
   if state.facts.has("opened"):
    draw_texture_rect_region(art.dawn,Rect2(447,50,89,134),Rect2(662,0,347,650))
    halo(Vector2(487,144),247,220,Color(.91,.95,1,.8))
   elif state.facts.has("axe"): sprite("interface5",Vector2(500,132),13)
   for spot in spots:
    if spot.k in ["cold_stove","frost_window"] and p.distance_to(spot.p)<130:
     sprite("interface5",spot.p-Vector2(0,28+sin(world_tick*.08)*2),10)
  else:
   halo(Vector2(323,112),300,165,Color(1,.89,.7,.33))
   flecks(world_tick,62)
   draw_tracks()
  draw_player()
 else: surroundings()

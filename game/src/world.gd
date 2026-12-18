extends "res://src/menus.gd"

const OBJECTS={
 "platform_note":["item_notice",44],"photo":["item_photo",38],"radio":["item_radio",34],
 "mailbox":["item_mailbox",49],"broken":["item_photo",38],"ruin":["arch_ruin",92],
 "window":["item_window",76],"ghostwindow":["item_window",76],"stove":["item_stove",70],
 "mill":["arch_station",140],"shed":["arch_workshop",136],
 "blue_home":["arch_blue_cottage",134],"burnt_home":["arch_burnt",126],
 "logs":["item_logs",46],"axe":["item_axe",32],"door":["item_window",0],
 "snow_rock":["snow_rock",54],"snow_logs":["snow_logs",46],"snow_pile":["snow_pile",40],
 "rock":["rock",38],"stump1":["stump1",34],"stump2":["stump2",38],
 "grass1":["grass1",34],"grass2":["grass2",40],
 "tree1":["tree1",120],"tree2":["tree2",120],"tree3":["tree3",120],
 "eye_sign":["eye_sign",51],"campfire":["campfire",46],
 "item_lantern":["item_lantern",25],"item_birch":["item_birch",120],"item_pine":["item_pine",120]
}
const HERO_ANCHOR=Vector2(320,430)
const HERO_CANVAS=Vector2(640,480)
const HERO_SCALE=0.138
const HERO_FRAMES={"front":3,"back":3,"side":2}
const ROOM_SCENERY={
 "C1.00":{
  "houses":[],
  "trees":[
   ["item_birch",230,86,106,false,false],["tree2",300,76,112,false,false],["tree3",364,88,94,true,false],
   ["tree2",64,336,108,false,false],["item_birch",488,334,104,true,false]
  ],
  "props":[["snow_pile",60,322,30,false,false],["snow_pile",566,316,26,true,false],["grass1",236,330,24,true,false]]
 },
 "C1.S":{
  "houses":[],
  "trees":[["tree1",368,84,96,false,false]],
  "props":[
   ["snow_pile",56,154,40,false,false],["snow_pile",74,190,34,true,false],["snow_pile",50,226,46,false,false],
   ["snow_pile",72,262,36,true,false],["snow_pile",52,298,44,false,false],["snow_pile",72,334,36,true,false],
   ["snow_pile",580,134,34,false,false],["snow_pile",562,122,26,true,false],
   ["snow_pile",584,306,44,true,false],["snow_pile",558,318,32,false,false]
  ]
 },
 "C1.01":{
  "houses":[],
  "trees":[
   ["item_pine",226,96,86,true,false],["tree2",276,72,116,false,false],["tree3",340,98,84,true,false],
   ["tree1",382,78,62,false,false],
   ["tree1",148,326,84,false,false],["tree3",172,330,72,true,false],
   ["tree1",606,300,48,true,false]
  ],
  "props":[
   ["birchland12",466,340,64,false,false],["snow_pile",92,314,24,false,false],
   ["grass1",168,330,22,false,false],["stump2",588,296,28,false,false],["snow_pile",598,112,28,true,false]
  ]
 },
 "C1.02":{
  "houses":[],
  "trees":[
   ["tree2",222,94,102,true,false],["item_birch",268,72,112,false,false],["item_pine",336,96,84,true,false],
   ["tree3",376,84,72,false,false],
   ["tree3",192,338,78,true,false],["tree1",142,326,72,false,false],["item_pine",214,344,62,true,false],
   ["tree1",226,318,58,false,false],
   ["tree2",300,350,82,true,false],["item_birch",438,346,96,true,false],["tree3",474,326,78,false,false],
   ["item_pine",498,354,72,true,false],
   ["tree2",606,320,66,true,false],["tree1",612,114,56,true,false]
  ],
  "props":[
   ["snow_pile",112,322,24,false,false],["grass2",230,338,26,true,false],
   ["snow_pile",566,300,26,true,false],["rock",406,330,26,false,false]
  ]
 },
 "C2.M":{
  "houses":[["arch_station",306,106,122,false,false]],
  "trees":[],
  "props":[["snow_pile",112,310,28,false,false],["snow_pile",588,304,30,true,false]]
 },
 "C2.01":{
  "houses":[],
  "trees":[],
  "props":[
   ["village5",326,104,108,false,false],
   ["arch_fence",150,332,46,false,false],["arch_fence",472,342,42,true,false]
  ]
 },
 "C2.02":{
  "houses":[],
  "trees":[],
  "props":[
   ["settlement6",314,110,118,false,false],
   ["snow_pile",72,312,28,false,false],["snow_pile",588,310,30,true,false]
  ]
 },
 "C2.G":{
  "houses":[["arch_workshop",308,102,122,false,false]],
  "trees":[],
  "props":[
   ["birchland12",158,332,64,false,false],["snow_pile",116,326,26,false,false],["snow_pile",590,302,28,true,false]
  ]
 },
 "C2.X":{
  "houses":[
   ["arch_tall_house",376,98,88,false,false],
   ["settlement4",268,100,84,false,false],
   ["arch_yellow_hut",328,106,68,false,false]
  ],
  "trees":[],
  "props":[["snow_pile",106,312,28,false,false],["snow_pile",592,302,30,true,false]]
 },
 "C3.01":{
  "houses":[["arch_red_cabin",316,104,114,false,false,Color(.38,.44,.56,.96)]],
  "trees":[],
  "props":[["rock",76,310,32,false,false],["snow_rock",586,320,44,false,false]]
 },
 "C3.G":{
  "houses":[["arch_blue_cottage",312,100,118,false,false,Color(.88,.93,1.0,1.0)]],
  "trees":[],
  "props":[["snow_pile",114,318,26,false,false],["grass1",566,304,24,true,false]]
 },
 "C3.02":{
  "houses":[],
  "trees":[],
  "props":[
   ["arch_arch",248,116,58,false,false],["arch_arch",392,116,58,true,false],
   ["snow_pile",118,318,28,false,false],["snow_pile",522,318,28,true,false],
   ["grass1",148,332,24,false,false],["grass1",492,332,24,true,false]
  ]
 },
 "C3.X":{
  "houses":[],
  "trees":[],
  "props":[
   ["arch_gazebo",322,94,124,false,false],
   ["snow_pile",118,318,28,false,false],["snow_pile",586,296,32,true,false]
  ]
 },
 "C4.01":{
  "houses":[["arch_woodshed",312,102,110,false,false]],
  "trees":[],
  "props":[
   ["item_logs",132,332,52,false,false],["item_logs",168,328,44,true,false],["item_logs",196,338,36,false,false],
   ["item_logs",440,346,50,true,false],["item_logs",476,338,42,false,false],["item_logs",506,348,34,false,false]
  ]
 },
 "C4.02":{
  "houses":[["arch_burnt",306,104,112,false,false,Color(.82,.85,.92,1.0)]],
  "trees":[],
  "props":[["snow_pile",118,316,26,false,false],["snow_pile",588,302,30,true,false]]
 },
 "C4.G":{
  "houses":[],
  "trees":[],
  "props":[["snow_pile",108,314,26,false,false],["snow_pile",590,312,28,true,false]]
 },
 "C4.M":{
  "houses":[["arch_red_cabin",346,108,92,false,false,Color(.58,.62,.72,.98)]],
  "trees":[],
  "props":[["snow_pile",116,314,26,false,false],["snow_pile",586,300,28,true,false]]
 },
 "C4.X":{
  "houses":[],
  "trees":[],
  "props":[["snow_pile",590,296,28,true,false]]
 },
 "C5.03":{
  "houses":[["arch_warm_home",312,98,132,false,false]],
  "trees":[],
  "props":[["snow_pile",112,318,26,false,false],["snow_pile",582,302,28,true,false],["grass1",86,300,22,false,false]]
 },
 "C5.B":{"houses":[],"trees":[],"props":[]}
}
const VINE_TEXTURE=preload("res://art/item_thorns.png")
var art={}
var tread: Array[Texture2D]=[]
var glow_tex
var vine_region: Rect2
var snowflakes=[]
var filter_mat
var overlay

func load_art():
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var vine_image=VINE_TEXTURE.get_image()
 if vine_image.is_compressed(): vine_image.decompress()
 vine_region=Rect2(vine_image.get_used_rect())
 for name in ["room","dawn"]:
  art[name]=load("res://art/"+name+".png")
 art["title"]=load("res://art/ui_title.png")
 art["visions"]=load("res://art/ui_visions.png")
 var keys=["tree1","tree2","tree3","snow_logs","snow_pile","rock","snow_rock","stump1","stump2","grass1","grass2","eye_sign","campfire","snowfield","ui_popup","ui_search","ui_key_e","ui_key_settings","ui_locator","ui_panel","ui_btn_normal","ui_btn_focus","ui_btn_title","ui_note","ui_icon_heart","ui_icon_temp","ui_icon_meat","ui_bar_heart_frame","ui_bar_heart_fill","ui_bar_temp_frame","ui_bar_temp_fill","ui_bar_cd_fill","ui_meat_box",
  "item_chest_closed","item_chest_open","item_mailbox","item_lantern","item_radio","item_photo","item_notice","item_stove","item_axe","item_meat","item_window","item_scarf","item_birch","item_pine","item_berry","item_thorns","item_logs",
  "arch_yellow_hut","arch_blue_cottage","arch_woodshed","arch_station","arch_burnt","arch_mill","arch_tall_house","arch_red_cabin","arch_workshop","arch_bell_tower","arch_gazebo","arch_mansion","arch_arch","arch_fence","arch_ruin","arch_warm_home",
  "birchland12","settlement4","settlement6","village5",
  "fx_ice_dart","fx_ice_burst","fx_claw","fx_hit","fx_snow","fx_glow","fx_warn","fx_arrow",
  "act_windup","act_slash","act_slam","act_released","act_dash","act_hurt","act_eat","act_kneel","act_sleep",
  "ui_birch_title","ui_sign_normal","ui_sign_focus","ui_sign_pressed","ui_calligraphy","ui_death_ink","ui_death_backdrop","ui_death_end"]
 for key in keys:
  art[key]=load("res://art/"+key+".png")
 art["logs"]=art["item_logs"]
 for row in ["h","a","c","t"]:
  for i in 4:
   var k="enemy_"+row+"_"+str(i)
   art[k]=load("res://art/"+k+".png")
 for i in 4:
  for key in ["fx_slash_","fx_roots_"]:
   var k=key+str(i)
   art[k]=load("res://art/"+k+".png")
 for dir in ["front","back","side"]:
  for n in range(1,HERO_FRAMES[dir]+1):
   var hero_key="hero_"+dir+"_"+str(n)
   art[hero_key]=load("res://art/"+hero_key+".png")
   art[hero_key+"_noaxe"]=load("res://art/"+hero_key+"_noaxe.png")
 tread=[load("res://art/foot_sole_0.png"),load("res://art/foot_sole_1.png")]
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
 video_player=VideoStreamPlayer.new()
 video_player.position=Vector2(160,0)
 video_player.size=Vector2(960,720)
 video_player.expand=true
 video_player.loop=false
 video_player.volume_db=0.0
 video_player.mouse_filter=Control.MOUSE_FILTER_IGNORE
 video_player.visible=false
 var death_stream=load("res://art/death.ogv")
 if death_stream is VideoStream:
  video_player.stream=death_stream
 interface_layer.add_child(video_player)
 if video_player.has_signal("finished"):
  video_player.finished.connect(on_death_video_finished)
 overlay=Node2D.new()
 interface_layer.add_child(overlay)

func halo(q,w,h,c):
 draw_texture_rect(glow_tex,Rect2(q-Vector2(w,h)*.5,Vector2(w,h)),false,c)

func sprite(key,q,h,flip=false,color=Color.WHITE,invert=false):
 sprite_texture(art[key],q,h,flip,color,invert)

func ui_marker(key,q,h,flip=false,color=Color.WHITE):
 # Search markers are UI: keep them upright even inside inverted rooms.
 sprite_texture(art[key],q,h,flip,color,world_invert)

func sprite_texture(texture: Texture2D,q,h,flip=false,color=Color.WHITE,invert=false):
 var w=h*texture.get_width()/float(texture.get_height())
 var box=Rect2(q.x-w*.5,q.y-h,w,h)
 if flip: box.size.x*=-1
 if invert != world_invert: box.size.y*=-1
 draw_texture_rect(texture,box,false,color)

func flecks(t,density):
 for n in density:
  var f=snowflakes[n]
  var x=fposmod(f.x-t*f.z*.34+8*sin(f.y+t*.016),680)-20
  var y=fposmod(f.y+t*f.z*.51,390)-15
  var size=f.z*1.65
  draw_rect(Rect2(x,y,size,size),Color(.97,.985,1,.22+f.z*.33))

func snowfield():
 # Keep the texture's origin fixed even when the room coordinates are rebased.
 var base=cam+world_origin
 var texture_origin=Vector2(snappedf(base.x,320.0),snappedf(base.y,240.0))-world_origin
 for x in range(-1,3):
  for y in range(-2,2):
   var q=texture_origin+Vector2(x*320,y*240)-cam
   draw_texture_rect(art.snowfield,Rect2(q,Vector2(321,241)),false,snow_tint)

func near_opening(point: Vector2, exits: Array, width: float=0.0, height: float=0.0)->bool:
 var probes=[point]
 if height>0:
  probes.append(point-Vector2(0,height*.82))
 if width>0 and height>0:
  probes.append(point-Vector2(width*.32,height*.82))
  probes.append(point+Vector2(width*.32,-height*.82))
 for gate in exits:
  var along: Vector2=gate.direction
  var across=along.orthogonal()
  for probe in probes:
   var relative: Vector2=probe-gate.p
   if absf(relative.dot(along))<68 and absf(relative.dot(across))<56:
    return true
 return false

func scenery_near_spawn(level: String, point: Vector2)->bool:
 if not Book.ROOMS.get(level,{}).has("waves"): return false
 var candidates=[Vector2(363,166),Vector2(486,266),Vector2(496,143),Vector2(340,297),Vector2(86,139),Vector2(183,274),Vector2(255,196),Vector2(552,211)]
 if level=="C1.01": candidates[0]=Vector2(235,174)
 if level=="C1.02": candidates[1]=Vector2(65,303)
 for i in candidates.size():
  var q: Vector2=candidates[i]
  if level=="C3.02": q.x=640-q.x
  if point.distance_to(q)<46.0: return true
 return false

const GROUND_PROPS=["birchland12"]

func draw_scenery_entry(entry: Array, origin: Vector2, exits: Array, level: String, kind: String)->void:
 var key: String=entry[0]
 var point=Vector2(entry[1],entry[2])
 var h: float=entry[3]
 var flip: bool=entry.size()>4 and entry[4]
 var invert: bool=entry.size()>5 and entry[5]
 var tint: Color=entry[6] if entry.size()>6 else Color.WHITE
 var texture: Texture2D=art[key]
 var w=h*texture.get_width()/float(texture.get_height())
 if near_opening(point,exits,w,h) or scenery_near_spawn(level,point): return
 var q=point+origin
 var inv=invert != world_invert
 if kind=="house":
  if inv: halo(q-Vector2(0,h*.32),w*1.45,h*.62,Color(.62,.68,.82,.15))
  elif tint!=Color.WHITE: halo(q-Vector2(0,h*.28),w*1.4,h*.58,Color(.4,.5,.64,.16))
  else: halo(q-Vector2(0,h*.28),w*1.45,h*.62,Color(1,.68,.28,.24))
  sprite(key,q,h,flip,tint,invert)
 elif kind=="tree":
  sprite(key,q,h,flip,tint,invert)
 elif kind=="ground":
  halo(q-Vector2(0,h*.06),w*1.3,h*.26,Color(.42,.53,.65,.22))
  sprite(key,q,h,flip,tint,invert)
 else:
  if inv: halo(q-Vector2(0,h*.10),w*1.65,h*.55,Color(.62,.68,.82,.18))
  else: halo(q-Vector2(0,h*.10),w*1.65,h*.55,Color(.49,.60,.72,.24))
  halo(q-Vector2(0,h*.06),w*1.35,h*.42,Color(.94,.97,1,.32) if not inv else Color(.82,.86,.94,.20))
  sprite(key,q,h,flip,tint,invert)

func draw_snow_slopes(origin: Vector2):
 var shadow=Color(.42,.56,.72,.16)
 var rim=Color(.96,.985,1,.38)
 draw_colored_polygon(PackedVector2Array([Vector2(0,114)+origin,Vector2(34,114)+origin,Vector2(80,356)+origin,Vector2(0,356)+origin]),shadow)
 draw_line(Vector2(34,114)+origin,Vector2(80,356)+origin,rim,1.6,true)
 draw_colored_polygon(PackedVector2Array([Vector2(640,96)+origin,Vector2(610,96)+origin,Vector2(588,140)+origin,Vector2(640,140)+origin]),shadow)
 draw_line(Vector2(610,96)+origin,Vector2(588,140)+origin,rim,1.4,true)
 draw_colored_polygon(PackedVector2Array([Vector2(640,266)+origin,Vector2(596,266)+origin,Vector2(560,320)+origin,Vector2(640,320)+origin]),shadow)
 draw_line(Vector2(596,266)+origin,Vector2(560,320)+origin,rim,1.4,true)

func draw_sled_skid_marks(origin: Vector2):
 var a=Vector2(374,338)+origin
 var b=Vector2(444,330)+origin
 for i in 2:
  var off=Vector2(0,i*5.0)
  draw_line(a+off,b+off,Color(.27,.35,.45,.30),1.5,true)
  draw_line(a+off+Vector2(0,-1.1),b+off+Vector2(0,-1.1),Color(.94,.97,1,.45),0.9,true)
 draw_arc(Vector2(448,335)+origin,12.0,0.4,2.3,12,Color(.27,.35,.45,.24),1.2,true)

func draw_station_platform(origin: Vector2):
 var wood=Color("4a382c")
 var wood_dark=Color("2f231c")
 var wood_hi=Color("6d5440")
 var rail=Color("4b4d55")
 var rail_hi=Color("9aa6b4")
 draw_colored_polygon(PackedVector2Array([Vector2(168,322)+origin,Vector2(522,322)+origin,Vector2(518,354)+origin,Vector2(172,354)+origin]),Color(.2,.26,.34,.20))
 draw_rect(Rect2(Vector2(172,324)+origin,Vector2(344,13)),wood)
 for i in 11:
  var px=180.0+i*30.0
  draw_line(Vector2(px,325)+origin,Vector2(px+2,336)+origin,Color(wood_dark,.6),0.8,true)
 draw_line(Vector2(172,324)+origin,Vector2(518,324)+origin,wood_hi,1.0,true)
 draw_line(Vector2(172,337)+origin,Vector2(518,337)+origin,wood_dark,1.8,true)
 draw_line(Vector2(170,322)+origin,Vector2(520,322)+origin,Color(.92,.96,1,.55),1.2,true)
 for i in 18:
  var sx=176.0+i*19.0
  draw_line(Vector2(sx,342)+origin,Vector2(sx+2,353)+origin,wood_dark,2.2,true)
 for ry in [345.0,351.0]:
  draw_line(Vector2(170,ry)+origin,Vector2(520,ry)+origin,rail,1.8,true)
  draw_line(Vector2(170,ry-1.0)+origin,Vector2(520,ry-1.0)+origin,rail_hi,0.7,true)
 for i in 4:
  halo(Vector2(194+i*92,325)+origin,36,10,Color(.95,.98,1,.45))

func draw_veranda(origin: Vector2, cx: float, base_y: float, width: float, dark: bool=false):
 var q=Vector2(cx,base_y)+origin
 var wood=Color("3b2a21") if dark else Color("4a3327")
 var edge=Color("2a1d18") if dark else Color("2f2019")
 var hi=Color("5f4635") if dark else Color("765640")
 var snow=Color(.95,.975,1,.92)
 var half=width*.5
 for side in [-1.0,1.0]:
  var px=q.x+side*(half-9.0)
  draw_rect(Rect2(px-2.0,q.y-2.0,4.0,22.0),wood)
 draw_colored_polygon(PackedVector2Array([Vector2(q.x-half,q.y-2.0),Vector2(q.x+half,q.y-2.0),Vector2(q.x+half-6.0,q.y+5.0),Vector2(q.x-half+6.0,q.y+5.0)]),wood)
 draw_line(Vector2(q.x-half,q.y-2.0),Vector2(q.x+half,q.y-2.0),hi,1.2,true)
 draw_line(Vector2(q.x-half+4.0,q.y-4.0),Vector2(q.x+half-4.0,q.y-4.0),snow,2.4,true)
 draw_line(Vector2(q.x-half+10.0,q.y+5.0),Vector2(q.x+half-10.0,q.y+5.0),edge,1.5,true)
 draw_rect(Rect2(q.x-half+10.0,q.y+17.0,width-20.0,5.0),wood)
 draw_line(Vector2(q.x-half+10.0,q.y+17.0),Vector2(q.x+half-10.0,q.y+17.0),hi,1.0,true)

func draw_stove_wall(origin: Vector2):
 halo(Vector2(305,74)+origin,240,110,Color(.12,.08,.06,.34))
 var x0=208.0
 var x1=400.0
 var top=44.0
 var bottom=102.0
 var palette=[Color("3d2e27"),Color("47332a"),Color("33261f")]
 var cw=(x1-x0)/8.0
 var rh=(bottom-top)/3.0-1.0
 for row in 3:
  var ry=top+row*((bottom-top)/3.0)
  for col in 8:
   var bx=x0+col*cw+1.0
   var bw=cw-2.0
   if row%2==1 and col==7: bw=cw*.5
   draw_rect(Rect2(Vector2(bx,ry)+origin,Vector2(bw,rh)),palette[(row+col)%3])
 draw_rect(Rect2(Vector2(x0-4.0,top-7.0)+origin,Vector2(x1-x0+8.0,7.0)),Color("2b1d17"))
 draw_line(Vector2(x0-4.0,top-7.0)+origin,Vector2(x1+4.0,top-7.0)+origin,Color("6a4b37"),1.1,true)
 draw_line(Vector2(x0-2.0,top-8.0)+origin,Vector2(x1+2.0,top-8.0)+origin,Color(.93,.96,1,.72),1.8,true)
 for bx in [248.0,362.0]:
  draw_line(Vector2(bx,top)+origin,Vector2(bx,bottom)+origin,Color("241813"),2.2,true)
 halo(Vector2(305,84)+origin,164,104,Color(1,.58,.26,.32))
 var stove_pos=Vector2(305,106)+origin
 halo(stove_pos-Vector2(0,30),96,86,Color(1,.62,.28,.30))
 sprite("item_stove",stove_pos,90)

func draw_memory_corridor(origin: Vector2):
 sprite("item_window",Vector2(288,94)+origin,52,false,Color(.34,.42,.58,.38))
 sprite("item_window",Vector2(342,100)+origin,42,false,Color(.34,.42,.58,.28))
 sprite("item_window",Vector2(388,92)+origin,34,false,Color(.34,.42,.58,.22))
 sprite("item_window",Vector2(74,304)+origin,40,false,Color(.34,.42,.58,.32))

func draw_cold_chimney_frost(origin: Vector2):
 halo(Vector2(284,30)+origin,48,68,Color(.68,.84,1,.26))
 halo(Vector2(284,14)+origin,26,34,Color(.86,.94,1,.20))

func courtyard_scenery(level: String, offset: Vector2, exits: Array):
 if level=="C5.B":
  var boss_origin=offset-cam
  var faint_trees=[["tree2",210,76,46,true],["tree1",246,70,42,false],["item_birch",282,74,50,true],["tree3",320,68,48,false],["item_pine",356,74,44,true],["tree2",390,78,42,false]]
  for i in faint_trees.size():
   var item=faint_trees[i]
   sprite(item[0],Vector2(item[1],item[2])+boss_origin,item[3],item[4],Color(.30,.34,.45,.25 if i%2==0 else .31))
  return
 var origin=offset-cam
 var data=ROOM_SCENERY.get(level,{})
 if level=="C1.S": draw_snow_slopes(origin)
 for entry in data.get("houses",[]): draw_scenery_entry(entry,origin,exits,level,"house")
 for entry in data.get("trees",[]): draw_scenery_entry(entry,origin,exits,level,"tree")
 if level=="C1.01": draw_sled_skid_marks(origin)
 if level=="C2.M": draw_station_platform(origin)
 for entry in data.get("props",[]):
  var kind="ground" if GROUND_PROPS.has(entry[0]) else "prop"
  draw_scenery_entry(entry,origin,exits,level,kind)
 if level=="C3.G": draw_veranda(origin,312.0,99.0,124.0,false)
 if level=="C4.G": draw_stove_wall(origin)
 if level=="C4.M": draw_veranda(origin,346.0,104.0,96.0,true)
 if level=="C4.X": draw_memory_corridor(origin)
 if level=="C4.02": draw_cold_chimney_frost(origin)
 if level=="C1.00":
  for i in 9:
   var step_pos=Vector2(385-i*29.0,211+i*11.6)
   step_pos.x+=4.5 if i%2==0 else -4.5
   draw_sole([step_pos,0,2.6,i%2==0],offset,Color(.23,.29,.37,.54))
 if level=="C5.03":
  var house=Vector2(312,78)+origin
  halo(house-Vector2(0,8),184,98,Color(1,.70,.30,.22))
  halo(house+Vector2(0,4),96,52,Color(1,.82,.46,.22))
  var figure_pos=Vector2(430,150)+origin
  halo(figure_pos-Vector2(0,21),58,76,Color(.56,.68,.9,.22))
  draw_hero(figure_pos,"side",1,false,true,Color(.88,.92,1))

func draw_passage(gate: Dictionary, offset: Vector2):
 var mouth: Vector2=gate.p+offset-cam
 var direction: Vector2=gate.direction
 var normal=direction.orthogonal()
 # The path is a worn track in the same snowfield. There are no separate floor tiles.
 var trail_length=Passage.LENGTH
 world_draw_transform(mouth,direction.angle())
 halo(Vector2(trail_length*.48,0),trail_length+68,61,Color(.33,.47,.61,.19))
 halo(Vector2(trail_length*.48,-7),trail_length+82,44,Color(.92,.97,1,.67))
 # Fence pieces line both sides of every connection to make the road read clearly.
 var fence_tex: Texture2D=art["arch_fence"]
 var fence_h=25.0
 var fence_w=fence_h*fence_tex.get_width()/float(fence_tex.get_height())
 var side_off=Passage.HALF_WIDTH+12.0
 for side in [-1.0,1.0]:
  var cursor=-16.0
  var fence_idx=0
  while cursor<trail_length+12.0:
   var fx=cursor+fence_w*.5
   var fh=fence_h+(2.0 if fence_idx%2==0 else -2.0)
   var fy=side*side_off+fh*.5
   var flip_f=(fence_idx%2==0) if side<0 else (fence_idx%2!=0)
   sprite("arch_fence",Vector2(fx,fy),fh,flip_f)
   cursor+=fence_w*.94
   fence_idx+=1
 world_draw_transform()
 for i in 7:
  var progress=float(i)/6
  var step_pos: Vector2=gate.p+direction*lerpf(-21.0,trail_length+18.0,progress)
  step_pos+=normal*(4*sin(progress*TAU)+(4 if i%2==0 else -4))
  draw_sole([step_pos,0,direction.angle(),i%2==0],offset,Color(.27,.39,.53,.27))
 var lamp=mouth+direction*74-normal*41
 sprite("item_lantern",lamp,22)
 halo(lamp-Vector2(0,11),42,50,Color(.98,.76,.41,.52))

func draw_vine_barrier(gate: Dictionary, offset: Vector2, fraction: float):
 if fraction>=1.0: return
 var q: Vector2=gate.p+offset-cam
 var transverse: Vector2=gate.direction.orthogonal()
 var eased=smoothstep(.12,1.0,fraction)
 var half_width=Passage.HALF_WIDTH+12.0
 var height=maxf(19.0,half_width*2.0*vine_region.size.y/vine_region.size.x)
 var retreat=half_width*.8*eased
 var opacity=1.0-smoothstep(.64,1.0,fraction)
 # Vertical passages keep the vine upright; horizontal passages lie across the road.
 var angle=0.0 if absf(gate.direction.y)>0.5 else transverse.angle()
 world_draw_transform(q,angle)
 halo(Vector2.ZERO,half_width*2.5,height*1.4,Color(.10,.16,.19,.42*opacity))
 for i in 2:
  var start_x=(-half_width-retreat) if i==0 else retreat
  var source=Rect2(vine_region.position+Vector2(i*vine_region.size.x*.5,0),vine_region.size*Vector2(.5,1))
  var footprint=Rect2(start_x,-height*.5,half_width,height)
  if world_invert: footprint.size.y*=-1
  draw_texture_rect_region(VINE_TEXTURE,footprint,source,Color(1,1,1,opacity))
 world_draw_transform()

func scenery_visible(origin: Vector2)->bool:
 return Rect2(-128,-144,896,625).intersects(Rect2(cam-origin,Vector2(640,360)))

func courtyard():
 snowfield()
 var current_exits=gates.duplicate()
 if not entry_passage.is_empty(): current_exits.append(entry_passage.inbound)
 for gate in gates: draw_passage(gate,Vector2.ZERO)
 if not entry_passage.is_empty():
  var old_inv=world_invert
  world_invert=level_inverted(entry_passage.level)
  draw_passage(entry_passage.source,entry_passage.offset)
  world_invert=old_inv
 var scenery=[{"level":id,"origin":Vector2.ZERO,"openings":current_exits,"current":true}]
 for gate in gates:
  var offset=Passage.offset(gate)
  if not Book.ROOMS.has(gate.dest) or not scenery_visible(offset): continue
  var openings=room_gates(gate.dest)
  var inbound=gate.duplicate()
  inbound.p=gate.entry
  inbound.direction=-gate.direction
  openings.append(inbound)
  scenery.append({"level":gate.dest,"origin":offset,"openings":openings,"current":false})
 if not entry_passage.is_empty() and scenery_visible(entry_passage.offset):
  var old=entry_passage
  scenery.append({"level":old.level,"origin":old.offset,"openings":room_gates(old.level),"current":false})
 # Far-side vegetation never paints over the nearer roofs on vertical passages.
 scenery.sort_custom(func(left,right):return left.origin.y<right.origin.y)
 var current_inv=world_invert
 for scene in scenery:
  world_invert=level_inverted(scene.level)
  courtyard_scenery(scene.level,scene.origin,scene.openings)
  if not scene.current:
   var neighbor=Book.ROOMS[scene.level]
   for piece in neighbor.get("cover",[]):
    draw_spot({"p":scene.origin+Vector2(piece[1],piece[2]),"k":piece[0],"decor":true})
   for i in neighbor.get("offers",[]).size():
    draw_spot({"p":scene.origin+Vector2(248+i*144,218),"k":"reward","upgrade":neighbor.offers[i],"room":scene.level})
 world_invert=current_inv
 if not entry_passage.is_empty() and scenery_visible(entry_passage.offset):
  var old_vine_inv=world_invert
  world_invert=level_inverted(entry_passage.level)
  draw_vine_barrier(entry_passage.source,entry_passage.offset,0.0)
  world_invert=old_vine_inv
 for b in blocks: halo(b.p-cam,b.r*3,b.r*1.25,Color(.14,.24,.31,.64))
 draw_tracks()
 for gate in gates: draw_vine_barrier(gate,Vector2.ZERO,barrier_progress/float(Passage.OPEN_STEPS))

func draw_tracks():
 for track in tracks:
  var age_ticks=world_tick-track[1]
  if age_ticks>=FOOTSTEP_AGE or absf(track[0].x-p.x)>530: continue
  var alpha=.73*(1.0-age_ticks/float(FOOTSTEP_AGE))
  draw_sole(track,Vector2.ZERO,Color(.36,.40,.45,alpha))
  if tier>0 and chapter>0 and age_ticks>115:
   draw_sole(track,Vector2(38,-20),Color(.31,.36,.41,alpha*.25))

func draw_sole(track,offset: Vector2,tint: Color):
 var sole=tread[0] if track[3] else tread[1]
 var size=sole.get_size()
 var height=15.0
 var width=height*size.x/float(size.y)
 world_draw_transform(track[0]+offset-cam,track[2]+PI*.5-(.13 if not track[3] else 0.0))
 var box=Rect2(-width*.5,-height*.5,width,height)
 if world_invert: box.size.y*=-1
 draw_texture_rect(sole,box,false,tint)
 world_draw_transform()

func draw_spot(s):
 var q=s.p-cam
 var k=s.k
 var locked=interaction_locked()
 if k=="reward":
  var status=reward_state(s)
  if status=="gone": return
  if status=="available":
   sprite("item_chest_closed",q,36)
   if not locked:
    halo(q-Vector2(0,28),62,58,Color(.32,.78,1,.55))
    ui_marker("ui_search",q-Vector2(0,38),11,false,Color("cfeaff"))
  else:
   sprite("item_chest_open",q,38,false,Color(.87,.87,.87,.92))
  return
 if k=="chimney":
  for j in 9:
   var u=fposmod(world_tick*.26+j*9,81)
   halo(q+Vector2(18-u*.44+sin(u*.1)*5,-81-u),14+u*.61,21+u*.57,Color(.89,.91,.95,.56-u*.0065))
  return
 if k.begins_with("F"):
  var used=state.fires.get(k,0)
  var pulse=sin(world_tick*.12) if tier<2 or world_tick%90<45 else 0.0
  if used>=1200:
   draw_centered("fx_glow",q-Vector2(0,12),20,0,false,Color(1,.55,.25,.55))
   sprite("campfire",q,30,false,Color(.5,.48,.46,.9))
  else:
   var tint=Color(.6,.89,1) if tier>=3 else Color(1,.65,.23)
   halo(q-Vector2(0,16),152,113,Color(tint,.42))
   sprite("campfire",q,46+pulse*2,false,Color(.59,.84,1) if tier>=3 else Color.WHITE)
   halo(q-Vector2(0,25),69,66,Color(tint,.39))
 elif k.begins_with("S"):
  halo(q-Vector2(0,24),70,70,Color(1,.77,.31,.25))
  sprite("eye_sign",q,51,false,Color(1,1,1,.57 if q.distance_to(p-cam)<21 and s.p.y>p.y else 1))
  if absf(s.p.x-p.x)<250 and not locked:
   ui_marker("ui_search",q+Vector2(0,-55+sin(world_tick*.08)*2),10)
 else:
  if k in ["mirror","stay","double"]:
   halo(q,70,56,Color(.24,.08,.12,.6))
   draw_hero(q,"front",0,false,true,Color(.9,.82,.88))
   if not locked and not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
    var hint=Color(1,1,1,.95) if target==s else Color(1,1,1,.65)
    ui_marker("ui_search",q+Vector2(0,-62+2*sin(world_tick*.09)),10,false,hint)
   return
  if k=="sleep":
   halo(q-Vector2(0,8),48,22,Color(.1,.14,.18,.45))
   draw_action(q,"sleep",false,Color(1,1,1,.97))
   if not locked and not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
    var hint=Color(1,1,1,.95) if target==s else Color(1,1,1,.65)
    ui_marker("ui_search",q+Vector2(0,-44+2*sin(world_tick*.09)),10,false,hint)
   return
  var tex=OBJECTS[k]
  var alpha=.58 if k=="ghostwindow" else 1.0
  if tex[1]>60 and absf(p.x-s.p.x)<66 and p.y<s.p.y and s.p.y-p.y<tex[1]: alpha=.39
  sprite(tex[0],q,tex[1],false,Color(1,1,1,alpha),k in ["inverse","ghostwindow"])
  if not locked and not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
   var hint=Color(1,1,1,.95) if target==s else Color(1,1,1,.65)
   ui_marker("ui_search",q+Vector2(0,-tex[1]-6+2*sin(world_tick*.09)),10,false,hint)

func hero_direction(f: Vector2)->String:
 if absf(f.y)>=absf(f.x)*0.95 and absf(f.y)>.05:
  return "back" if f.y<0 else "front"
 return "side"

func hero_flip(dir: String, f: Vector2, fallback_left: bool)->bool:
 if dir!="side": return false
 if absf(f.x)>.05: return f.x>0
 return not fallback_left

func hero_base_name(dir: String, frame_index: int, with_axe: bool)->String:
 var n=posmod(frame_index,HERO_FRAMES[dir])+1
 return "hero_"+dir+"_"+str(n)+("" if with_axe else "_noaxe")

func draw_hero(q: Vector2, dir: String, frame_index: int, flip: bool, with_axe: bool, tint: Color=Color.WHITE, size_scale: float=1.0, rotation: float=0.0):
 var texture: Texture2D=art[hero_base_name(dir,frame_index,with_axe)]
 var k=HERO_SCALE*size_scale
 draw_set_transform((cam+q)*2,rotation,Vector2(-2.0 if flip else 2.0,2.0))
 draw_texture_rect(texture,Rect2(-HERO_ANCHOR.x*k,-HERO_ANCHOR.y*k,HERO_CANVAS.x*k,HERO_CANVAS.y*k),false,tint)
 world_draw_transform()

const ACTION_ANCHORS={
 "windup":Vector2(200.6,289.4),"slash":Vector2(191.4,284.8),"slam":Vector2(168.4,293.2),
 "released":Vector2(165.4,277.1),"dash":Vector2(137.8,274.8),"hurt":Vector2(153.1,281.7),
 "eat":Vector2(200.6,283.3),"kneel":Vector2(149.3,275.6),"sleep":Vector2(156.9,260.3)
}
const ACTION_SCALE=0.20
const FX_WARN_RADIUS_FRAC=0.44

func draw_action(q: Vector2, name: String, flip: bool=false, tint: Color=Color.WHITE, scale_mult: float=1.0, rotation: float=0.0):
 var texture: Texture2D=art["act_"+name]
 var anchor: Vector2=ACTION_ANCHORS[name]
 var k=ACTION_SCALE*scale_mult
 draw_set_transform((cam+q)*2,rotation,Vector2(-2.0 if flip else 2.0,2.0))
 draw_texture_rect(texture,Rect2(-anchor.x*k,-anchor.y*k,320.0*k,320.0*k),false,tint)
 world_draw_transform()

func draw_centered(key: String, q: Vector2, height: float, rot: float=0.0, flip: bool=false, tint: Color=Color.WHITE):
 var texture: Texture2D=art[key]
 var s=texture.get_size()
 var h=height
 var w=h*s.x/float(s.y)
 draw_set_transform((cam+q)*2,rot,Vector2(-2.0 if flip else 2.0,-2.0 if world_invert else 2.0))
 draw_texture_rect(texture,Rect2(-w*.5,-h*.5,w,h),false,tint)
 world_draw_transform()

func draw_fx_ring(q: Vector2, radius: float, alpha: float=1.0, tint: Color=Color.WHITE):
 var size=radius/FX_WARN_RADIUS_FRAC
 draw_centered("fx_warn",q,size,0.0,false,Color(tint.r,tint.g,tint.b,tint.a*alpha))

func draw_player():
 var q=p-cam
 halo(q,49,12,Color(.12,.16,.2,.57))
 if immune>0 and not prefs.calm: halo(q-Vector2(0,20),54,71,Color(1,.24,.18,.3))
 var action_name=""
 var flip=face.x<-0.05 or (absf(face.x)<=0.05 and facing_left)
 if state.hp<=0 or mode=="dead" or story=="death":
  action_name="kneel"
 elif act=="slash":
  var attack=COMBO[combo]
  if age>=attack[0] and age<attack[0]+attack[1]:
   slash(q,face,swing_radius(),(age-attack[0])/float(attack[1]),false)
  if age<attack[0]: action_name="windup"
  elif age<attack[0]+attack[1]: action_name="slam" if combo==2 else "slash"
  else: action_name="slam"
 elif act=="roll": action_name="dash"
 elif act=="cast": action_name="released"
 elif act=="eat": action_name="eat"
 elif act=="hurt": action_name="hurt"
 elif not axe.is_empty() and not moving: action_name="released"
 var alpha=.63 if immune>0 and immune%10<4 and not prefs.calm else 1.0
 if action_name!="":
  if act=="eat" and age>0 and age<24:
   draw_arc(q-Vector2(0,-6),16.0,-PI*.5,-PI*.5+TAU*age/24.0,24,Color(1,.82,.5,.85),1.5,true)
  draw_action(q,action_name,flip,Color(1,1,1,alpha))
 else:
  var dir=hero_direction(face)
  var hflip=hero_flip(dir,face,facing_left)
  var frame_index=int(world_tick/8.0)%HERO_FRAMES[dir] if moving else 0
  var with_axe=axe.is_empty()
  if chapter==0 and not state.facts.has("axe"): with_axe=false
  draw_hero(q,dir,frame_index,hflip,with_axe,Color(1,1,1,alpha))
 if chapter>0 and how_cold()>0 and story=="":
  var t=world_tick%90
  if t<37: halo(q+Vector2((10+t*.52)*(-1 if facing_left else 1),-29-t*.27),10+t,9+t*.44,Color(1,1,1,.86-t*.022))

func draw_foe(e):
 var q=e.p-cam
 var col=Color(1.75,1.5,1.32) if e.flash>0 and not prefs.calm else Color.WHITE
 if e.flash>0 and e.k in ["H","L","B"] and not prefs.calm:
  q.x+=sin(world_tick*2.6)*1.4*e.flash/12.0
 var top_h=42.0
 match e.k:
  "H","A":
   var alpha=e.k=="A"
   var pose=0
   if e.ai=="warn": pose=1
   elif e.ai=="pounce": pose=2
   elif e.ai=="rest": pose=3
   var hh=50.0 if alpha else 40.0
   top_h=hh
   if e.ai=="pounce":
    q.y-=sin(PI*e.t/15.0)*9
    if not prefs.calm:
     sprite("enemy_"+("a" if alpha else "h")+"_2",q-e.f*12,hh,e.f.x<0,Color(.5,.22,.2,.35))
   if e.ai=="warn":
    var eye=q+Vector2(20*signf(e.f.x),-hh*.54)
    halo(eye,15,12,Color(1,.18,.05,.82*e.t/42.0))
   if alpha: halo(q-Vector2(0,16),90,68,Color(.94,.18,.06,.38))
   sprite("enemy_"+("a" if alpha else "h")+"_"+str(pose),q,hh,e.f.x<0,col)
  "C":
   top_h=40.0
   var resting=e.ai=="rest"
   var pose=0
   if e.ai=="warn": pose=2
   elif resting: pose=3
   else: pose=0 if world_tick%20<10 else 1
   halo(q,51,14,Color(.09,.14,.24,.64))
   var qq=q
   if not resting: qq.y-=15+sin(world_tick*.16)*3
   sprite("enemy_c_"+str(pose),qq,40.0,e.f.x<0,col)
   if e.ai=="warn": halo(qq+Vector2(19*signf(e.f.x),-23),26,24,Color(.28,1,1,.85))
  "T":
   top_h=110.0
   var pose=0
   if e.ai=="warn": pose=1 if e.t<45 else 2
   elif e.ai=="rest": pose=3
   var tcol=col
   if e.p.y>p.y and absf(e.p.x-p.x)<36: tcol.a=.78
   if e.ai=="rest": halo(q-Vector2(0,44),48,56,Color(1,.38,.08,.62))
   sprite("enemy_t_"+str(pose),q,110.0,e.f.x<0,tcol)
  "L":
   top_h=46.0
   var dir=hero_direction(e.f)
   var lf=hero_flip(dir,e.f,true)
   var fi=int(world_tick/8.0)%HERO_FRAMES[dir] if e.ai=="run" else 0
   halo(q,44,11,Color(.12,.16,.2,.45))
   draw_hero(q,dir,fi,lf,false,Color(.84,.88,.97,.95))
  "B":
   var dir=hero_direction(e.f)
   var flip=hero_flip(dir,e.f,false)
   var bcol=col*Color(.86,.70,.84,1.0)
   if story=="tomorrow":
    halo(q-Vector2(0,22),79,91,Color(.32,.07,.1,.58))
    var kframe=1 if story_t<83 else 0
    draw_hero(q,"front",kframe,false,true,bcol)
   else:
    var act_name=""
    var aflip=e.f.x<-0.05
    if e.ai=="warn":
     act_name="windup"
    elif e.ai=="active":
     if e.move_name=="cast": act_name="released"
     elif e.move_name=="dash": act_name="dash"
     elif e.move_name=="heavy": act_name="slam"
     else: act_name="slash"
     if e.move_name in ["light","heavy"]:
      var a=STRIKES[e.move_name]
      slash(q,e.f,a[3],(e.t-a[0])/float(a[1]),true)
     if e.move_name=="dash" and not prefs.calm:
      draw_action(q-e.f*20,"dash",aflip,Color(.38,.09,.18,.42))
    elif e.ai=="rest":
     if e.move_name in ["light","heavy"]: act_name="slam"
     elif e.move_name=="dash": act_name="dash"
     else: act_name="released"
    halo(q-Vector2(0,22),79,91,Color(.32,.07,.1,.62))
    draw_fx_ring(q-Vector2(0,3),20.0,.8,Color(.72,.34,.52,.65))
    if act_name!="":
     if not prefs.calm:
      draw_action(q-e.f*20 if act_name=="dash" else q-Vector2(6,1),act_name,aflip,Color(.61,.22,.38,.42))
     draw_action(q,act_name,aflip,bcol)
    else:
     var frame_index=int(world_tick/8.0)%HERO_FRAMES[dir] if e.ai=="idle" else 0
     var with_axe=mirror_axe.is_empty()
     if not prefs.calm:
      draw_hero(q-Vector2(6,1),dir,frame_index,flip,with_axe,Color(.61,.22,.38,.43))
     draw_hero(q,dir,frame_index,flip,with_axe,bcol)
 if e.k!="B" and e.hp<e.max_hp:
  var bw=44.0
  var bh=bw*93.0/512.0
  draw_world_bar(Rect2(q.x-bw*.5,q.y-top_h-8.0-bh,bw,bh),float(e.hp)/float(e.max_hp))

const WORLD_BAR_INNER=Rect2(18.0/763.0,19.0/139.0,728.0/763.0,101.0/139.0)

func draw_world_bar(rect: Rect2, ratio: float, frame_key: String="ui_bar_heart_frame", fill_key: String="ui_bar_heart_fill", tint: Color=Color.WHITE):
 draw_texture_rect(art[frame_key],rect,false)
 var r=clampf(ratio,0.0,1.0)
 if r<=0.001: return
 var inner=Rect2(rect.position.x+rect.size.x*WORLD_BAR_INNER.position.x,rect.position.y+rect.size.y*WORLD_BAR_INNER.position.y,rect.size.x*WORLD_BAR_INNER.size.x,rect.size.y*WORLD_BAR_INNER.size.y)
 var fill_tex: Texture2D=art[fill_key]
 draw_texture_rect_region(fill_tex,Rect2(inner.position.x,inner.position.y,inner.size.x*r,inner.size.y),Rect2(0,0,fill_tex.get_width()*r,fill_tex.get_height()),tint)

func world_draw_transform(local_offset: Vector2=Vector2.ZERO, rotation: float=0):
 draw_set_transform((cam+local_offset)*2,rotation,Vector2(2,2))

func slash(q,dir,r,progress,enemy):
 var idx=clampi(int(progress*4.0),0,3)
 var size=r*2.15
 var center=q+dir*(r*.40)
 var tint=Color(1,.72,.8,1) if enemy else Color(1,1,1,1)
 if enemy and not prefs.calm:
  draw_centered("fx_slash_"+str(idx),center+dir*3,size*1.12,dir.angle(),false,Color(.65,.25,.45,.35))
 draw_centered("fx_slash_"+str(idx),center,size,dir.angle(),false,tint)

func warning_band(q,dir,len_px,r,ratio,ghost=false):
 if len_px<1.0: return
 var core=Color("6f2a5b") if ghost else Color("8e221c")
 if prefs.contrast: core=Color("1a0a12")
 var hot=Color("ffe2a8") if not prefs.contrast else Color("fff7e0")
 var b=q+dir*len_px
 var front=q+dir*len_px*ratio
 var step_len=maxf(12.0,r*2.2)
 var count=maxi(2,int(ceil(len_px/step_len)))
 for i in count:
  var t=(float(i)+.5)/float(count)
  var p0=q+dir*(len_px*t)
  var lit=t<=ratio
  var ga=(.12+.10*ratio)*(1.0 if lit else .50)
  halo(p0,r*3.3,r*3.3,Color(core.r,core.g,core.b,ga))
  if lit: halo(p0,r*1.6,r*1.6,Color(hot.r,hot.g,hot.b,.08+.10*ratio))
 var arrow_step=maxf(24.0,r*2.1)
 var adist=arrow_step*.5
 while adist<len_px-2.0:
  var lit=adist<=len_px*ratio
  var ah=minf(22.0,maxf(13.0,r*1.85))
  draw_centered("fx_arrow",q+dir*adist,ah,dir.angle(),false,Color(hot if lit else core,.92 if lit else .28))
  adist+=arrow_step
 draw_centered("fx_glow",front,r*2.5,dir.angle(),false,Color(hot.r,hot.g,hot.b,.26+.30*ratio))
 draw_centered("fx_claw",front,r*1.7,dir.angle(),false,Color(core.r,core.g,core.b,.20+.18*ratio))
 draw_fx_ring(b,r*1.1,.55+ratio*.35,Color(1,.45,.32,1) if not prefs.contrast else Color(1,.92,.82,1))
 draw_fx_ring(front,r*.55,.30+ratio*.35,Color(hot.r,hot.g,hot.b,.75))

func flying_weapons():
 for shard in shots:
  var q=shard.p-cam
  var f=shard.f
  halo(q,24,18,Color(.3,.72,1,.5))
  draw_centered("fx_ice_dart",q,18,f.angle(),false,Color(1,1,1,.98))
 for item in [axe,mirror_axe]:
  if item.is_empty(): continue
  var q=item.p-cam
  var enemy=item==mirror_axe
  var tint=Color(1,.62,.68) if enemy else Color.WHITE
  halo(q,42,42,Color(.95,.4,.42,.5) if enemy else Color(1,.84,.52,.55))
  draw_centered("item_axe",q,30,world_tick*.42,false,tint)

func hazards():
 for slot in incoming:
  var q=slot.p-cam
  halo(q,64,32,Color(.24,.29,.37,.55))
  draw_fx_ring(q,22.0+wave_timer*.22,.5+.2*sin(world_tick*.2),Color(.86,.9,.98,.85))
  draw_centered("fx_snow",q+Vector2(0,2),16,0,false,Color(1,1,1,.45))
 if not drift.is_empty():
  var q=drift.p-cam
  var ratio=clampf(drift.left/54.0,0.0,1.0)
  draw_fx_ring(q,42.0,.55,Color(.52,.78,1,.85))
  draw_fx_ring(q,42.0*maxf(.25,ratio),.9,Color(.92,.97,1,.95))
  draw_centered("fx_snow",q,22,0,false,Color(.84,.93,1,.55))
 if not mirror_axe.is_empty() and mirror_axe.p.distance_to(boss.p)>2:
  warning_band(mirror_axe.p-cam,mirror_axe.p.direction_to(boss.p),mirror_axe.p.distance_to(boss.p),14,.65,true)
 if not summon.is_empty():
  var q=summon.p-cam
  var ratio=summon.left/60.0
  draw_fx_ring(q,23.0,.45+.4*ratio,Color(1,.55,.42,.92))
  draw_centered("fx_snow",q,20,0,false,Color(1,1,1,.5))
 for s in shadows:
  var q=s.p-cam
  if s.t>=42:
   draw_action(q,"dash",s.f.x<0,Color(.44,.24,.52,.68))
  else:
   var dir=hero_direction(s.f)
   var flip=hero_flip(dir,s.f,false)
   draw_hero(q,dir,int(world_tick/8.0)%HERO_FRAMES[dir],flip,true,Color(.38,.2,.47,.63))
  if s.t<42:
   var end=ray_end(s.p,s.p+s.f*112,7.0)
   warning_band(q,s.f,s.p.distance_to(end),10,s.t/42.0,true)
 for e in foes:
  if e.ai!="warn": continue
  var q=e.p-cam
  var ratio=0.0
  if e.k in ["H","A"]: ratio=float(e.t)/e.delay
  elif e.k=="C": ratio=e.t/39.0
  elif e.k=="T": ratio=e.t/60.0
  elif e.k=="B": ratio=e.t/float(STRIKES[e.move_name][0])
  ratio=clampf(ratio,0.0,1.0)
  var hot=Color(1,.92,.66,.55+.35*ratio) if prefs.contrast else Color(1,.52,.32,.45+.4*ratio)
  if e.k in ["H","A"]:
   draw_fx_ring(q,17.0+ratio*5.0,.8,hot)
   var reach=105 if e.k=="A" else 90
   var end=ray_end(e.p,e.p+e.f*reach,7.0)
   warning_band(q,e.f,e.p.distance_to(end),10,ratio)
   if not prefs.calm and e.t%8<4:
    draw_centered("fx_snow",q+e.f*8+Vector2(0,4),14,0,false,Color(1,1,1,.6))
  elif e.k=="C":
   draw_fx_ring(q,18.0+ratio*5.0,.8,hot)
   var end=ray_end(e.p,e.p+e.f*447)
   warning_band(q,e.f,e.p.distance_to(end),6,ratio,true)
  elif e.k=="T":
   var aim=e.aim-cam
   draw_fx_ring(aim,31.0,.75,Color(1,.88,.64,.92) if prefs.contrast else Color(1,.44,.3,.92))
   draw_fx_ring(aim,31.0*maxf(.25,ratio),.95,Color(1,.95,.78,.95))
   draw_centered("fx_roots_0",aim+Vector2(0,8),34.0*(.5+ratio*.5),0,false,Color(1,1,1,.55+.35*ratio))
  elif e.k=="B":
   var a=STRIKES[e.move_name]
   if e.move_name in ["dash","cast"]:
    var end=ray_end(e.p,e.p+e.f*a[3],7.0 if e.move_name=="dash" else 0.0)
    warning_band(q,e.f,e.p.distance_to(end),12,ratio)
   else:
    var ang=deg_to_rad(a[4]*.5)
    var sector_points=PackedVector2Array([q])
    for j in 25: sector_points.append(q+e.f.rotated(-ang+ang*j/12.0)*a[3])
    var fillc=Color(.62,.15,.12,.18+ratio*.2) if not prefs.contrast else Color(.12,.04,.06,.35+ratio*.35)
    draw_colored_polygon(sector_points,fillc)
    var linec=Color("5a1022") if prefs.contrast else Color("85142c")
    var rim=Color("8b3a44") if prefs.contrast else Color("e9993e")
    for side in [-1,1]:
     var tip=q+e.f.rotated(side*ang)*a[3]
     draw_line(q,tip,linec,2.2,true)
     draw_centered("fx_arrow",tip,18,e.f.rotated(side*ang).angle(),false,Color(rim,.9))
    draw_arc(q,a[3],e.f.angle()-ang,e.f.angle()+ang,28,linec,2,true)
    draw_arc(q,a[3]*maxf(.15,ratio),e.f.angle()-ang,e.f.angle()+ang,28,rim,3,true)

func surroundings():
 courtyard()
 if story=="": hazards()
 var visible_items=[]
 for s in spots:
  if absf(s.p.x-p.x)<580: visible_items.append([s.p.y,1,s])
 for e in foes:
  visible_items.append([e.p.y,2,e])
 visible_items.append([p.y,3,null])
 visible_items.sort_custom(func(a,b):return a[0]<b[0])
 for entry in visible_items:
  var obj=entry[2]
  match entry[1]:
   1: draw_spot(obj)
   2: draw_foe(obj)
   3: draw_player()
 var locked=interaction_locked()
 for item in loot:
  var q=item.p-cam
  if not locked:
   halo(q,44,22,Color(1,.84,.49,.85))
   draw_fx_ring(q,13.0,.65,Color(1,.86,.55,.85))
  draw_centered("item_meat",q+Vector2(0,1+sin(world_tick*.08)),18,0,false,Color.WHITE)
  if not locked: ui_marker("ui_search",q-Vector2(0,24),10,false,Color(1,1,1,.95))
 for e in foes:
  if e.ai=="pounce":
   var claw=e.p+e.f*16-cam
   draw_centered("fx_claw",claw+Vector2(0,2),34 if e.k=="A" else 28,e.f.angle(),false,Color(1,1,1,.9))
 flying_weapons()
 for s in sparks:
  var q=s.p-cam
  var t=1.0-float(s.left)/s.total
  var power=float(s.get("power",1.0))
  if s.k=="root":
   var idx=clampi(int(t*4.0),0,3)
   draw_centered("fx_roots_"+str(idx),q+Vector2(0,18),80.0*(.82+t*.28),0,false,Color(1,1,1,1-t))
   if t<.4: draw_fx_ring(q,31.0,.9*(1-t/0.4),Color(1,.74,.46,.9))
  elif s.k=="phase":
   # Boss phase transition combat ring; never emitted by campfire saves.
   draw_fx_ring(q,26.0+t*84.0,1.0-t,Color(1,.78,.42,1))
   draw_centered("fx_glow",q,30+t*48,0,false,Color(1,.84,.56,(1-t)*.8))
  elif s.k=="warm":
   draw_centered("fx_glow",q+Vector2(0,-12-t*10),26+t*34,0,false,Color(1,.86,.55,1-t))
  elif s.k=="save_glow":
   # Soft warm halo only from a real successful save; no draw_fx_ring / hard circle here.
   var spread=0.58 if prefs.calm else 1.0
   var fade=pow(maxf(0.0,1.0-t),1.6)
   halo(q-Vector2(0,18),lerpf(82.0,250.0,t)*spread,lerpf(64.0,186.0,t)*spread,Color(1.0,.68,.32,.58*fade))
   draw_centered("fx_glow",q-Vector2(0,17),lerpf(36.0,108.0,t)*spread,0,false,Color(1.0,.80,.52,.44*fade))
  elif s.k in ["impact","hit"]:
   draw_centered("fx_hit",q+Vector2(0,-6),(34+t*24)*power,0,false,Color(1,1,1,1-t))
  elif s.k=="harm":
   draw_centered("fx_claw",q+Vector2(0,-5),(34+t*10)*power,t*.5,false,Color(1,1,1,1-t))
  elif s.k=="ice":
   draw_centered("fx_ice_burst",q,(28+t*24)*power,0,false,Color(1,1,1,1-t))
  else:
   draw_centered("fx_snow",q+Vector2(0,6+t*8),(32+t*20)*power,0,false,Color(1,1,1,(1-t)*.9))
 if not prefs.calm and chapter in [1,2,4] and phase==0:
  var t=fposmod(world_tick+phase_seed*115,808)
  if t<280:
   for i in 3:
    var c=Vector2(705-t*3+i*43,73+17*i+sin(t*.044+i)*19)
    draw_centered("enemy_c_0",c,15.0+sin(t*.31+i)*3,0,true,Color(.35,.38,.46,.76))
 flecks(world_tick,95+tier*17)

func render_world():
 # Camera2D moves the gameplay canvas. Screen-relative artwork shares its culling origin.
 var offset=get_viewport().get_canvas_transform().affine_inverse()*Vector2.ZERO
 cam=offset*.5
 world_invert=level_inverted(id) and mode=="play"
 world_draw_transform()

 var real=chapter==0
 var active=mode!="title" and mode!="end"
 var cold=how_cold() if active and not real else 0
 filter_mat.set_shader_parameter("cold",float(cold))
 filter_mat.set_shader_parameter("corruption",atmosphere if active and not real and story!="again" else 0.0)
 filter_mat.set_shader_parameter("calm",prefs.calm)
 filter_mat.set_shader_parameter("moment",float(world_tick)*.016)
 filter_mat.set_shader_parameter("wound",float(maxi(0,immune-28))*.015 if active else 0.0)
 if mode=="dead" or death_active:
  filter_mat.set_shader_parameter("cold",0.0)
  filter_mat.set_shader_parameter("corruption",0.0)
  filter_mat.set_shader_parameter("wound",0.0)
  draw_texture_rect(art["ui_death_backdrop"],Rect2(0,0,640,360),false)
  return
 if mode=="title":
  draw_texture_rect(art["ui_birch_title"],Rect2(0,0,640,360),false)
  flecks(frame,183)
 elif mode=="end":
  draw_texture_rect(art.title,Rect2(0,0,640,360),false)
  flecks(frame,60)
 elif real:
  draw_texture_rect(art.room if id=="R1" else art.dawn,Rect2(0,0,640,360),false)
  if id=="R1":
   var locked=interaction_locked()
   if not state.facts.has("axe"):
    var q=spots[0].p
    halo(q-Vector2(0,12),64,50,Color(.96,.9,.78,.85 if flash_time>0 else .42))
    draw_centered("item_axe",q-Vector2(0,12),30,.16,false,Color.WHITE)
    if not locked:
     halo(q-Vector2(0,34),34,34,Color(1,.92,.72,.42))
     ui_marker("ui_search",q-Vector2(0,34),10+sin(world_tick*.08)*3)
   if state.facts.has("opened"):
    draw_texture_rect_region(art.dawn,Rect2(446,54,82,132),Rect2(560,130,420,676))
    halo(Vector2(487,122),185,170,Color(.95,.97,1,.34))
   elif state.facts.has("axe") and not locked:
    halo(Vector2(500,132),34,34,Color(1,.92,.72,.38))
    ui_marker("ui_search",Vector2(500,132),13)
   for spot in spots:
    if spot.k in ["cold_stove","frost_window"] and p.distance_to(spot.p)<130 and not locked:
     var hp=spot.p-Vector2(0,28+sin(world_tick*.08)*2)
     halo(hp,32,32,Color(1,.92,.72,.38))
     ui_marker("ui_search",hp,10)
  else:
   halo(Vector2(323,112),300,165,Color(1,.89,.7,.33))
   flecks(world_tick,62)
   draw_tracks()
  draw_player()
 else: surroundings()

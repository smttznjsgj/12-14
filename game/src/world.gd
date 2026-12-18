extends "res://src/menus.gd"

const OBJECTS={
 "platform_note":["birchland10",42],
 "cart":["forest14",50],"shop":["village2",124],
 "meal":["village8",48],"clock":["village9",53],"shelf":["village12",81],
 "house":["village0",133],"photo":["village10",37],"well":["village5",75],
 "radio":["village11",32],"eye":["forest6",134],"inverse":["village0",118],
 "ghostwindow":["village14",80],"ruin":["village3",97],"broken":["village10",38],
 "logs":["snow_logs",46],"stove":["village13",70],"window":["village14",76],
 "home":["village1",158],"flag":["forest15",48],"dead_tree":["forest7",97],
 "axe":["cast15",31],"door":["village15",0],
 "bundle":["birchland13",22],"trail_lamp":["birchland11",31],"stump":["birchland9",36],
 "birch_mark":["birchland0",128],"cord":["birchland10",44],"sled":["birchland12",34],
 "boundary":["birchland14",37],"ribbon_fence":["birchland15",47],"rowan":["birchland8",38],
 "gate":["settlement8",63],"mailbox":["settlement10",49],"porch":["settlement4",125],
 "milk_churns":["settlement11",39],"bottle_stall":["settlement12",77],"blue_home":["settlement0",127],
 "bench":["settlement13",32],"pump":["settlement15",51],"shelter":["settlement6",101],
 "back_stall":["settlement12",74],"mill":["settlement5",133],
 "broken_pump":["settlement15",49],"blind_tree":["birchland7",132],"burnt_home":["settlement7",113],
 "shredded_ribbon":["birchland15",38],"wood_notice":["birchland10",42],"split_branch":["birchland6",83],
 "chalk_fence":["settlement9",42],"shed":["settlement2",105],"frozen_churn":["settlement11",35],
 "cloth_pin":["birchland10",42],"faint_lantern":["interface14",25],"ash_stump":["birchland9",31],
 "shut_window":["settlement3",97],"little_wicket":["settlement8",55],
 "snow_rock":["snow_rock",54],
 "snow_logs":["snow_logs",46],"snow_pile":["snow_pile",40],"rock":["rock",38],
 "stump1":["stump1",34],"stump2":["stump2",38],"grass1":["grass1",34],"grass2":["grass2",40],
 "tree1":["tree1",120],"tree2":["tree2",120],"tree3":["tree3",120],
 "eye_sign":["eye_sign",51],"campfire":["campfire",46]
}
const HERO_ANCHOR=Vector2(320,430)
const HERO_CANVAS=Vector2(640,480)
const HERO_SCALE=0.138
const HERO_FRAMES={"front":3,"back":3,"side":2}
const NEW_TREES=["tree1","tree2","tree3"]
const REGION_PROPS={
 1:["snow_logs","snow_pile","stump1","stump2","grass1","grass2","snow_rock","rock"],
 2:["snow_pile","snow_rock","stump1","grass1","grass2","rock","snow_logs"],
 3:["rock","snow_rock","stump2","grass2","snow_pile","snow_logs"],
 4:["snow_logs","stump1","snow_pile","grass1","grass2","rock","snow_rock"],
 5:["snow_pile","snow_rock","stump2","grass2","snow_logs","stump1"]
}
const PROP_HEIGHTS={"snow_logs":48,"snow_pile":40,"rock":38,"snow_rock":54,"stump1":34,"stump2":38,"grass1":34,"grass2":40,"forest8":46,"forest9":44,"forest10":54,"forest11":56}
const COMBAT_FRAMES=preload("res://art/combat_frames.tres")
const VINE_TEXTURE=preload("res://art/vine_barrier.png")
const CROW=preload("res://art/winter_crow.png")
var art={}
var tread: Array[ImageTexture]=[]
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
 var cell=CROW.get_size()*.5
 for i in 4:
  var cutout=AtlasTexture.new()
  cutout.atlas=CROW
  cutout.region=Rect2(Vector2(i%2,int(i/2))*cell,cell)
  art["crow"+str(i)]=cutout
 for name in ["title","snow","room","dawn","trail","visions","brass"]:
  art[name]=load("res://art/"+name+".png")
 for sheet in ["forest","cast","village","interface","wintermarks","wolves","birchland","settlement","strays"]:
  for n in 16:
   var key=sheet+str(n)
   art[key]=load("res://art/"+key+".png")
 for key in ["tree1","tree2","tree3","snow_logs","snow_pile","rock","snow_rock","stump1","stump2","grass1","grass2","eye_sign","campfire","ice1","ice2","snowfield","ui_popup","ui_bars_full","ui_bars_empty","ui_search","ui_key_e","ui_key_settings","ui_locator"]:
  art[key]=load("res://art/"+key+".png")
 for dir in ["front","back","side"]:
  for n in range(1,HERO_FRAMES[dir]+1):
   var hero_key="hero_"+dir+"_"+str(n)
   art[hero_key]=load("res://art/"+hero_key+".png")
   art[hero_key+"_noaxe"]=load("res://art/"+hero_key+"_noaxe.png")
 # Keep only the dark boot-sole silhouette so footprints carry no snow tile around them.
 var sole_sheet=art.interface8.get_image()
 if sole_sheet.is_compressed(): sole_sheet.decompress()
 for region in [Rect2i(65,96,82,175),Rect2i(163,53,101,183)]:
  var piece=sole_sheet.get_region(region)
  piece.convert(Image.FORMAT_RGBA8)
  var clean=Image.create(piece.get_width(),piece.get_height(),false,Image.FORMAT_RGBA8)
  for py in piece.get_height():
   for px in piece.get_width():
    var c=piece.get_pixel(px,py)
    var luma=c.r*.299+c.g*.587+c.b*.114
    var alpha=clampf((.62-luma)/(.62-.32),0,1)*c.a
    clean.set_pixel(px,py,Color(1,1,1,alpha))
  tread.append(ImageTexture.create_from_image(clean))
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

func snowfield():
 # Keep the texture's origin fixed even when the room coordinates are rebased.
 var base=cam+world_origin
 var texture_origin=Vector2(snappedf(base.x,320.0),snappedf(base.y,240.0))-world_origin
 for x in range(-1,3):
  for y in range(-2,2):
   var q=texture_origin+Vector2(x*320,y*240)-cam
   draw_texture_rect(art.snowfield,Rect2(q,Vector2(321,241)),false,snow_tint)

func draw_region_ice(level: String, exits: Array):
 var section=int(level.substr(1,1))
 var layouts={
  1:[[Vector2(88,318),"ice1",56],[Vector2(548,302),"ice1",48]],
  2:[[Vector2(92,150),"ice1",48],[Vector2(556,322),"ice2",54]],
  3:[[Vector2(92,326),"ice2",58],[Vector2(552,154),"ice2",50]],
  4:[[Vector2(86,160),"ice1",52],[Vector2(554,322),"ice2",56]],
  5:[[Vector2(108,320),"ice2",54],[Vector2(548,160),"ice1",48]]
 }
 for item in layouts.get(section,[]):
  var point: Vector2=item[0]
  if near_opening(point,exits): continue
  halo(point-Vector2(0,item[2]*.32),item[2]*1.55,item[2]*.95,Color(.62,.78,.9,.17))
  sprite(item[1],point,item[2],false,Color(1,1,1,.92))

func near_opening(point: Vector2, exits: Array)->bool:
 for gate in exits:
  var relative: Vector2=point-gate.p
  if absf(relative.dot(gate.direction))<65 and absf(relative.dot(gate.direction.orthogonal()))<53:
   return true
 return false

func courtyard_scenery(level: String, offset: Vector2, exits: Array):
 var origin=offset-cam
 var section=int(level.substr(1,1))
 if level=="C5.B":
  world_draw_transform(origin)
  buildings()
  world_draw_transform()
  return
 var index=Book.ROOMS.keys().find(level)
 var old_trees=CANOPIES[section]
 var trees=[]
 for i in maxi(old_trees.size(),NEW_TREES.size()):
  if i<old_trees.size(): trees.append(old_trees[i])
  if i<NEW_TREES.size(): trees.append(NEW_TREES[i])
 var forest=section==1
 var pool: Array=REGION_PROPS[section]
 var treeline=[18,80,154,222,312,379,455,514,621]
 for i in treeline.size():
  var base=Vector2(treeline[i]+9*sin(index*3+i),63+14*sin(i*2+index))
  if near_opening(base,exits): continue
  sprite(trees[(i*3+index)%trees.size()],base+origin,112+(i*29+index*11)%68,i%3==0)
 if not forest:
  var roofs=[[],[],["settlement0","settlement6","settlement4"],["settlement5","village0","settlement3"],["village3","settlement7","settlement2"],["settlement1","village1","settlement0"]][section]
  for i in 3:
   var base=Vector2(142+i*178,78+i%2*5)
   if near_opening(base,exits): continue
   sprite(roofs[(i+index)%3],base+origin,136,false,Color.WHITE,section==3)
   halo(base+origin-Vector2(0,36),98,70,Color(1,.68,.28,.24))
 # The perimeter reads as uneven drifts and region-specific natural landmarks.
 var edges=[
  [Vector2(31,147),trees[index%trees.size()],139],
  [Vector2(36,207),"forest8",46],
  [Vector2(32,265),pool[0],PROP_HEIGHTS[pool[0]]],
  [Vector2(55,327),pool[1],PROP_HEIGHTS[pool[1]]],
  [Vector2(123,349),"forest11",67],
  [Vector2(230,341),pool[2],PROP_HEIGHTS[pool[2]]],
  [Vector2(303,365),pool[3],PROP_HEIGHTS[pool[3]]],
  [Vector2(393,335),pool[4],PROP_HEIGHTS[pool[4]]],
  [Vector2(487,351),"forest11",67],
  [Vector2(573,345),trees[(index+1)%trees.size()],125],
  [Vector2(622,303),pool[5],PROP_HEIGHTS[pool[5]]],
  [Vector2(614,240),pool[6%pool.size()],PROP_HEIGHTS[pool[6%pool.size()]]],
  [Vector2(618,166),trees[(index+2)%trees.size()],130],
  [Vector2(605,108),"forest9",45],
 ]
 for i in edges.size():
  var prop=edges[i]
  var point: Vector2=prop[0]+Vector2(8*sin(index+i*3),9*sin(index*3+i))
  if near_opening(point,exits): continue
  var q=point+origin
  halo(q,102,38,Color(.49,.60,.72,.37))
  halo(q+Vector2(3,-7),85,41,Color(.94,.97,1,.65))
  sprite(prop[1],q,prop[2],(i+index)%2==0)
 if level=="C1.00":
  for i in 8:
   var q=Vector2(385-i*30,211+i*13)
   draw_sole([q,0,2.6,i%2==0],offset,Color(.23,.29,.37,.54))
 if level=="C5.03":
  var q=Vector2(503,150)+origin
  halo(q-Vector2(0,21),70,90,Color(1,.65,.22,.44))
  draw_hero(q,"side",1,false,true,Color(.88,.92,1))

func draw_passage(gate: Dictionary, offset: Vector2):
 var mouth: Vector2=gate.p+offset-cam
 var direction: Vector2=gate.direction
 var normal=direction.orthogonal()
 # The path is a worn track in the same snowfield. There are no separate floor tiles.
 var trail_length=Passage.LENGTH
 world_draw_transform(mouth,direction.angle())
 halo(Vector2(trail_length*.48,0),trail_length+68,61,Color(.33,.47,.61,.19))
 halo(Vector2(trail_length*.48,-7),trail_length+82,44,Color(.92,.97,1,.67))
 world_draw_transform()
 for i in 7:
  var progress=float(i)/6
  var step_pos: Vector2=gate.p+direction*lerpf(-21.0,trail_length+18.0,progress)
  step_pos+=normal*(4*sin(progress*TAU)+(4 if i%2==0 else -4))
  draw_sole([step_pos,0,direction.angle(),i%2==0],offset,Color(.27,.39,.53,.27))
 var berms=[
  [19,-1,37,"snow_pile",32],
  [55,1,40,"grass2",34],
  [91,-1,42,"stump1",30],
  [114,1,39,"snow_logs",34],
 ]
 for i in berms.size():
  var feature=berms[i]
  var q: Vector2=mouth+direction*feature[0]+normal*feature[1]*feature[2]
  halo(q,61,33,Color(.94,.97,1,.58))
  sprite(feature[3],q,feature[4],i%2==0)
 var lamp=mouth+direction*74-normal*41
 sprite("interface14",lamp,18)
 halo(lamp-Vector2(0,9),48,57,Color(.98,.76,.41,.58))

func draw_vine_barrier(gate: Dictionary, offset: Vector2, fraction: float):
 if fraction>=1.0: return
 var q: Vector2=gate.p+offset-cam
 var transverse: Vector2=gate.direction.orthogonal()
 var eased=smoothstep(.12,1.0,fraction)
 var half_width=Passage.HALF_WIDTH+12.0
 var height=maxf(19.0,half_width*2.0*vine_region.size.y/vine_region.size.x)
 var retreat=half_width*.8*eased
 var opacity=1.0-smoothstep(.64,1.0,fraction)
 # The texture lies on the snow plane across the passage in any direction.
 world_draw_transform(q,transverse.angle())
 halo(Vector2.ZERO,half_width*2.5,height*1.4,Color(.10,.16,.19,.42*opacity))
 for i in 2:
  var start_x=(-half_width-retreat) if i==0 else retreat
  var source=Rect2(vine_region.position+Vector2(i*vine_region.size.x*.5,0),vine_region.size*Vector2(.5,1))
  var footprint=Rect2(start_x,-height*.5,half_width,height)
  draw_texture_rect_region(VINE_TEXTURE,footprint,source,Color(1,1,1,opacity))
 world_draw_transform()

func scenery_visible(origin: Vector2)->bool:
 return Rect2(-128,-144,896,625).intersects(Rect2(cam-origin,Vector2(640,360)))

func courtyard():
 snowfield()
 var current_exits=gates.duplicate()
 if not entry_passage.is_empty(): current_exits.append(entry_passage.inbound)
 draw_region_ice(id,current_exits)
 for gate in gates: draw_passage(gate,Vector2.ZERO)
 if not entry_passage.is_empty(): draw_passage(entry_passage.source,entry_passage.offset)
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
 for scene in scenery:
  courtyard_scenery(scene.level,scene.origin,scene.openings)
  if scene.current: continue
  var neighbor=Book.ROOMS[scene.level]
  for piece in neighbor.get("cover",[]):
   draw_spot({"p":scene.origin+Vector2(piece[1],piece[2]),"k":piece[0],"decor":true})
  if neighbor.has("scenery"):
   draw_spot({"p":scene.origin+Vector2(316,131),"k":neighbor.scenery,"decor":true})
 if not entry_passage.is_empty() and scenery_visible(entry_passage.offset):
  draw_vine_barrier(entry_passage.source,entry_passage.offset,0.0)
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
 draw_texture_rect(sole,Rect2(-width*.5,-height*.5,width,height),false,tint)
 world_draw_transform()

func buildings():
 if phase!=3:
  for i in 4:
   var x=[38,136,503,605][i]
   sprite(["forest4","tree1","forest4","tree2"][i],Vector2(x,40),148)
  sprite("village1",Vector2(320,68),128)
  sprite("stump1",Vector2(193,61),34)
  sprite("forest11",Vector2(451,53),52)
  halo(Vector2(320,22),240,158,Color(1,.63,.23,.24))
 else:
  for x in range(0,680,57): sprite("forest"+str(x%5),Vector2(x,47+15*cos(x)),155)
 for i in 2:
  var x=[53,583][i]
  sprite("tree3" if i==1 else "forest5",Vector2(x,101),139)
  sprite("interface14",Vector2(x,88),24)
  halo(Vector2(x,76),70,57,Color(1,.63,.18,.43))
 for detail in [[Vector2(20,181),"forest9",45],[Vector2(39,294),"snow_rock",52],[Vector2(564,348),"forest11",73],[Vector2(623,234),"snow_pile",40],[Vector2(119,363),"forest10",58]]:
  sprite(detail[1],detail[0],detail[2])

func draw_spot(s):
 var q=s.p-cam
 var k=s.k
 if k=="reward":
  var available=reward_available(s)
  sprite("settlement14",q,33,false,Color.WHITE if available else Color(.63,.72,.74))
  if available:
   sprite("interface5",q-Vector2(0,34),11,false,Color("bde7fc"))
   halo(q-Vector2(0,26),62,62,Color(.27,.78,1,.78))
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
   sprite("interface15",q,27)
  else:
   var tint=Color(.6,.89,1) if tier>=3 else Color(1,.65,.23)
   halo(q-Vector2(0,16),152,113,Color(tint,.42))
   sprite("campfire",q,46+pulse*2,false,Color(.59,.84,1) if tier>=3 else Color.WHITE)
   halo(q-Vector2(0,25),69,66,Color(tint,.39))
   if state.fires.has(k):
    draw_arc(q,40,-PI*.5,TAU*(1-used/1200.0)-PI*.5,48,Color(.89,.57,.17,.86),1.6,true)
 elif k.begins_with("S"):
  halo(q-Vector2(0,24),70,70,Color(1,.77,.31,.25))
  sprite("eye_sign",q,51,false,Color(1,1,1,.57 if q.distance_to(p-cam)<21 and s.p.y>p.y else 1),k=="S6" and not prefs.contrast)
  if absf(s.p.x-p.x)<250:
   sprite("interface5",q+Vector2(0,-55+sin(world_tick*.08)*2),9)
 else:
  if k in ["mirror","stay","double"]:
   halo(q,70,56,Color(.24,.08,.12,.6))
   draw_hero(q,"front",0,false,true,Color.WHITE)
   if not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
    var hint=Color(1,.92,.66,.92) if target==s else Color(1,.87,.62,.72)
    sprite("interface5",q+Vector2(0,-62+2*sin(world_tick*.09)),9,false,hint)
   return
  if k=="sleep":
   halo(q-Vector2(0,8),48,22,Color(.1,.14,.18,.45))
   draw_hero(q,"front",0,false,true,Color(1,1,1,.92),0.62,-PI*.5)
   if not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
    var hint=Color(1,.92,.66,.92) if target==s else Color(1,.87,.62,.72)
    sprite("interface5",q+Vector2(0,-42+2*sin(world_tick*.09)),9,false,hint)
   return
  var tex=OBJECTS[k]
  var alpha=.58 if k=="ghostwindow" else 1.0
  if tex[1]>60 and absf(p.x-s.p.x)<66 and p.y<s.p.y and s.p.y-p.y<tex[1]: alpha=.39
  sprite(tex[0],q,tex[1],false,Color(1,1,1,alpha),k in ["inverse","ghostwindow"])
  if k=="faint_lantern": halo(q-Vector2(0,13),58,49,Color(1,.65,.28,.42))
  if k=="broken": sprite("interface10",q+Vector2(8,0),23)
  if not s.get("decor",false) and can_inspect(k) and absf(s.p.x-p.x)<350:
   var hint=Color(1,.92,.66,.92) if target==s else Color(1,.87,.62,.72)
   sprite("interface5",q+Vector2(0,-tex[1]-5+2*sin(world_tick*.09)),9,false,hint)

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

func draw_player():
 var q=p-cam
 halo(q,49,12,Color(.12,.16,.2,.57))
 if immune>0 and not prefs.calm: halo(q-Vector2(0,20),54,71,Color(1,.24,.18,.3))
 if act=="slash":
  var attack=COMBO[combo]
  if age>=attack[0] and age<attack[0]+attack[1]:
   slash(q,face,swing_radius(),(age-attack[0])/float(attack[1]),false)
   var half_angle=deg_to_rad(attack[4]*.5)
   draw_arc(q,swing_radius(),face.angle()-half_angle,face.angle()+half_angle,28,Color(1,.88,.53,.9),1.7,true)
 if act=="eat" and age>0 and age<24:
  draw_arc(q,16.0,-PI*.5,-PI*.5+TAU*age/24.0,24,Color(1,.8,.44,.88),1.7,true)

 # The new hand-drawn frames cover every state and direction.
 var dir=hero_direction(face)
 var flip=hero_flip(dir,face,facing_left)
 var frame_index=int(world_tick/8.0)%HERO_FRAMES[dir] if moving else 0
 var with_axe=axe.is_empty()
 if chapter==0 and not state.facts.has("axe"): with_axe=false
 var alpha=.63 if immune>0 and immune%10<4 and not prefs.calm else 1.0
 draw_hero(q,dir,frame_index,flip,with_axe,Color(1,1,1,alpha))
 if chapter>0 and how_cold()>0 and story=="":
  var t=world_tick%90
  if t<37: halo(q+Vector2((10+t*.52)*(-1 if facing_left else 1),-29-t*.27),10+t,9+t*.44,Color(1,1,1,.86-t*.022))

func draw_foe(e):
 var q=e.p-cam
 var col=Color(1.75,1.5,1.32) if e.flash>0 and not prefs.calm else Color.WHITE
 if e.flash>0 and e.k in ["H","L","B"] and not prefs.calm:
  q.x+=sin(world_tick*2.6)*1.4*e.flash/12.0
 var tex=""
 var animated_texture: Texture2D
 var h=45
 match e.k:
  "H","A":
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
   if e.k=="A":
    h*=1.35
    col*=Color(1.15,.67,.51)
    halo(q-Vector2(0,16),90,68,Color(.94,.18,.06,.49))
    sprite("wintermarks15",q-Vector2(0,h+8),12)
  "C":
   var resting=e.ai=="rest"
   halo(q,51,14,Color(.09,.14,.24,.64))
   if not resting: q.y-=15+sin(world_tick*.16)*3
   tex="crow2" if resting else ("crow0" if e.ai=="warn" or e.t%20<10 else "crow1")
   h=34 if resting else 47
   if e.ai=="warn": halo(q+Vector2(19*signf(e.f.x),-23),26,24,Color(.28,1,1,.98))
  "T":
   var alert=e.ai=="warn" or e.p.distance_to(p)<=136
   if e.skin>=0: tex="strays"+str(8+e.skin) if alert else ["birchland1","birchland4","birchland6","birchland7"][e.skin]
   else: tex="forest6" if alert else "forest1"
   h=110
   if e.ai=="rest": h-=5*sin(e.t*.2)
   if e.p.y>p.y and absf(e.p.x-p.x)<36: col.a=.67
  "L":
   tex="cast"+str({"idle":8,"run":9 if world_tick%20<12 else 10,"cover":11}[e.ai])
   if e.skin>=0:
    if e.ai=="run": tex="strays"+str(13 if world_tick%20<15 else 14)
    else: tex="strays"+str(15 if e.ai=="cover" else 12)
   h=32 if e.ai=="cover" else 41
  "B":
   h=51
   var dir=hero_direction(e.f)
   var flip=hero_flip(dir,e.f,false)
   var with_axe=mirror_axe.is_empty()
   var frame_index=0
   if story=="tomorrow":
    if story_t<83: frame_index=1
    halo(q-Vector2(0,22),79,91,Color(.32,.07,.1,.67))
    col*=Color(.85,.69,.8)
    sprite("wintermarks4",q+Vector2(0,18),36)
    draw_hero(q,"front",frame_index,false,true,col)
   else:
    if e.ai=="idle": frame_index=int(world_tick/8.0)%HERO_FRAMES[dir]
    elif e.ai=="active":
     frame_index=1
     if e.move_name!="cast":
      var a=STRIKES[e.move_name]
      slash(q,e.f,a[3],(e.t-a[0])/float(a[1]),true)
     if e.move_name=="dash" and not prefs.calm:
      draw_hero(q-e.f*20,dir,frame_index,flip,with_axe,Color(.38,.09,.18,.42))
    halo(q-Vector2(0,22),79,91,Color(.32,.07,.1,.67))
    col*=Color(.85,.69,.8)
    sprite("wintermarks4",q+Vector2(0,18),36)
    if not prefs.calm:
     draw_hero(q-Vector2(6,1),dir,frame_index,flip,with_axe,Color(.61,.22,.38,.43))
    draw_hero(q,dir,frame_index,flip,with_axe,col)
 if e.k!="B":
  halo(q,60,13,Color(.1,.14,.18,.55))
  sprite_texture(animated_texture if animated_texture!=null else art[tex],q,h,e.f.x<0,col)
 if e.k=="T" and e.ai=="rest":
  halo(q-Vector2(0,35),44,55,Color(1,.38,.08,.92))
  sprite("wintermarks15",q-Vector2(0,26),17)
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
 var center=Vector2(-r-4+r*.7,0)
 var size=Vector2(r*1.4,r*2)
 if enemy:
  draw_texture_rect(frame_texture,Rect2(center-size*.62,size*1.24),false,Color(1,.35,.25,.34*(1.0-progress*.35)))
  draw_texture_rect(frame_texture,Rect2(center-size*.5,size),false,Color(1,.88,.74,.96))
 else:
  draw_texture_rect(frame_texture,Rect2(center-size*.61,size*1.22),false,Color(1,.94,.68,.36*(1.0-progress*.4)))
  draw_texture_rect(frame_texture,Rect2(center-size*.5,size),false,Color(1,.98,.86,.95))
 world_draw_transform()

func warning_band(q,dir,len_px,r,ratio,ghost=false):
 if len_px<1.0: return
 var w=dir.orthogonal()*r
 var b=q+dir*len_px
 var c=Color("482442") if ghost else Color("8e221c")
 if prefs.contrast: c=Color("170c12")
 var brass=Color("ffc372")
 draw_colored_polygon(PackedVector2Array([q+w,b+w,b-w,q-w]),Color(c,.22+ratio*.3))
 for i in [-1,1]:
  draw_line(q+i*w,b+i*w,c,2.5,true)
  draw_line(q+i*w,q+i*w+dir*len_px*ratio,brass,1.15,true)
 for j in range(1,int(len_px/17)):
  var a=q+dir*17*j
  for side in [-1,1]:
   draw_line(a+dir*4,a-dir*2+w*.46*side,brass if j*17<=ratio*len_px else Color(c,.83),1.7,true)
 var front=q+dir*len_px*ratio
 var pulse=.5+.5*sin(world_tick*.55)
 draw_line(front-w,front+w,Color(1,.85,.52,.55+.35*pulse),1.8,true)
 draw_line(b-w,b+w,c,2)
 halo(b,30,30,Color(1,.37,.1,.35))
 sprite("wintermarks15",b+Vector2(0,8),16)

func flying_weapons():
 for shard in shots:
  var q=shard.p-cam
  var f=shard.f
  draw_line(q-f*19,q,Color("13395c"),5,true)
  draw_line(q-f*14,q,Color("a4efff"),2.7,true)
  halo(q,23,19,Color(.17,.68,1,.92))
 for item in [axe,mirror_axe]:
  if item.is_empty(): continue
  var q=item.p-cam
  var enemy=item==mirror_axe
  var tint=Color(1,.33,.31) if enemy else Color(1,.92,.64)
  halo(q,51,50,Color(tint,.71))
  world_draw_transform(q,world_tick*.52)
  sprite("crow3",Vector2(0,16),32,false,tint)
  draw_arc(Vector2.ZERO,16,.6,3.6,18,tint,1.6,true)
  world_draw_transform()

func hazards():
 for slot in incoming:
  var q=slot.p-cam
  halo(q,72,41,Color(.24,.29,.37,.65))
  draw_arc(q,11+wave_timer*.31,0,TAU,32,Color("944131"),1.8,true)
  sprite("wintermarks14",q+Vector2(0,14),38)
 if not drift.is_empty():
  var q=drift.p-cam
  draw_circle(q,42,Color(.22,.53,.74,.35))
  draw_arc(q,42,0,TAU,48,Color("184160"),2,true)
  draw_arc(q,42*drift.left/54.0,0,TAU,48,Color.WHITE,2,true)
 if not mirror_axe.is_empty() and mirror_axe.p.distance_to(boss.p)>2:
  warning_band(mirror_axe.p-cam,mirror_axe.p.direction_to(boss.p),mirror_axe.p.distance_to(boss.p),14,.65,true)
 if not summon.is_empty():
  sprite("interface8",summon.p-cam,22)
  draw_arc(summon.p-cam,23,0,TAU*summon.left/60.0,32,Color("982526"),2)
 for s in shadows:
  var q=s.p-cam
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
  var ring_color=Color(1,.9,.6,.22+.5*ratio) if prefs.contrast else Color(1,.66,.38,.22+.5*ratio)
  draw_arc(q,13.0+ratio*11.0,0,TAU,28,ring_color,1.6,true)
  if e.k in ["H","A"]:
   var reach=105 if e.k=="A" else 90
   var end=ray_end(e.p,e.p+e.f*reach,7.0)
   warning_band(q,e.f,e.p.distance_to(end),10,ratio)
   if not prefs.calm:
    for i in 4:
     var dust=q+e.f*9-e.f*fposmod(world_tick*1.1+i*4,16)+Vector2(0,3*sin(i+world_tick*.21))
     halo(dust,10,6,Color(1,1,1,.8))
  elif e.k=="C":
   var end=ray_end(e.p,e.p+e.f*447)
   warning_band(q,e.f,e.p.distance_to(end),6,ratio,true)
  elif e.k=="T":
   var aim=e.aim-cam
   var tip=q-Vector2(0,48)
   var branch=tip+q.direction_to(aim)*32*minf(1,ratio*4)
   draw_line(tip,branch,Color("563d36"),3,true)
   for n in 9:
    var point=q.lerp(aim,(n+1)/9.0)
    var prev=q.lerp(aim,n/9.0)
    if ratio*12>n: draw_line(prev,point+Vector2(0,3 if n%2 else -3),Color("824237"),2,true)
   draw_circle(aim,31,Color(.57,.09,.08,.3))
   sprite_texture(animation_texture("root_warning",e.t/60.0),aim+Vector2(0,29),58)
   draw_arc(aim,31,0,TAU,44,Color("692020"),2,true)
   draw_arc(aim,31*(1-ratio),0,TAU,44,Color("ffe7ae"),2,true)
   draw_arc(aim,32+2*sin(world_tick*.4),0,TAU,44,Color(1,.6,.32,.25+.4*ratio),1.5,true)
  elif e.k=="B":
   var a=STRIKES[e.move_name]
   if e.move_name in ["dash","cast"]:
    var end=ray_end(e.p,e.p+e.f*a[3],7.0 if e.move_name=="dash" else 0.0)
    warning_band(q,e.f,e.p.distance_to(end),12,ratio)
   else:
    var ang=deg_to_rad(a[4]*.5)
    var sector_points=PackedVector2Array([q])
    for j in 25: sector_points.append(q+e.f.rotated(-ang+ang*j/12.0)*a[3])
    draw_colored_polygon(sector_points,Color(.62,.15,.12,.2+ratio*.2))
    for i in [-1,1]:
     var tip=q+e.f.rotated(i*ang)*a[3]
     draw_line(q,tip,Color("85142c"),2)
     sprite("wintermarks15",tip+Vector2(0,6),12)
    draw_arc(q,a[3],e.f.angle()-ang,e.f.angle()+ang,28,Color("85142c"),2,true)
    draw_arc(q,a[3]*ratio,e.f.angle()-ang,e.f.angle()+ang,28,Color("e9993e"),3,true)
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
 for item in loot:
  var q=item.p-cam
  halo(q,45,23,Color(1,.84,.49,.92))
  sprite("cast12",q+Vector2(0,3+sin(world_tick*.08)),16)
  sprite("interface5",q-Vector2(0,22),9)
 for e in foes:
  if e.ai=="pounce":
   var claw=e.p+e.f*16-cam
   sprite("wintermarks12",claw+Vector2(0,2),29,e.f.x<0,Color(1,1,1,.88))
 flying_weapons()
 for s in sparks:
  var q=s.p-cam
  var t=1.0-float(s.left)/s.total
  var power=float(s.get("power",1.0))
  if s.k=="root":
   sprite("wintermarks7",q+Vector2(0,32),64,false,Color(1,1,1,1-t))
   sprite("interface9",q+Vector2(0,15),56,false,Color(1,1,1,1-t))
   draw_arc(q,8+t*40,0,TAU,36,Color(1,.86,.62,(1-t)*.85),2,true)
   draw_arc(q,4+t*24,0,TAU,28,Color(.78,.32,.22,(1-t)*.8),1.5,true)
   for n in 9:
    var dir=Vector2.RIGHT.rotated(n*.7+.4)
    var dist=sqrt(t)*(18+n*2.2)*1.2
    draw_rect(Rect2(q+dir*dist-Vector2(0,sin(PI*t)*12),Vector2(3,3)),Color(1,.9,.72,1-t))
  elif s.k in ["phase","warm"]:
   draw_arc(q,t*(124 if s.k=="phase" else 40),0,TAU,49,Color(1,.76,.39,1-t),2)
  else:
   if s.k=="impact" and not prefs.calm:
    draw_arc(q,6+t*34*power,0,TAU,26,Color(1,.88,.6,(1-t)*.9),2.2*power,true)
   if s.k in ["impact","harm","dust","death"] and not prefs.calm:
    var size=(32 if s.k=="dust" else 52)*power*(1+t*.55)
    var mark="wintermarks14" if s.k in ["dust","death"] else "wintermarks13"
    sprite(mark,q+Vector2(0,size*.5-12),size,false,Color(1,1,1,1-t))
   for n in 11:
    var pos=q+Vector2.RIGHT.rotated(n*2.4)*sqrt(t)*(17+n*2)*power-Vector2(0,12+sin(PI*t)*14)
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

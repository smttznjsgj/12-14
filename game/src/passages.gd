extends RefCounted

const LENGTH=124.0
const HALF_WIDTH=27.0
const OPEN_STEPS=22
const FIELD=Rect2(42,94,556,220)

static func make(side: String, destination: String, alternate: bool=false)->Dictionary:
 var direction=Vector2.RIGHT
 var mouth=Vector2(598,204)
 var entry=Vector2(42,204)
 match side:
  "up":
   direction=Vector2.UP
   mouth=Vector2(507,94)
   entry=Vector2(507,314)
  "down":
   direction=Vector2.DOWN
   mouth=Vector2(170,314)
   entry=Vector2(170,94)
 if destination=="C5.B": entry=Vector2(320,320)
 return {"p":mouth,"direction":direction,"entry":entry,"dest":destination,"alternate":alternate}

static func offset(gate: Dictionary)->Vector2:
 return gate.p+gate.direction*LENGTH-gate.entry

static func constrain(from: Vector2, wanted: Vector2, gate: Dictionary)->Vector2:
 if gate.is_empty(): return wanted
 var along: Vector2=gate.direction
 var across=along.orthogonal()
 var advance=(wanted-gate.p).dot(along)
 if advance<=0: return wanted
 var side=(wanted-gate.p).dot(across)
 var was_inside=(from-gate.p).dot(along)>0.0 and absf((from-gate.p).dot(across))<=HALF_WIDTH+.1
 if not was_inside and absf(side)>HALF_WIDTH: return wanted
 return gate.p+along*minf(advance,LENGTH)+across*clampf(side,-HALF_WIDTH,HALF_WIDTH)

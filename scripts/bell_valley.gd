extends RefCounted

const Motion = preload("res://scripts/world_motion.gd")
const VISTAS: Array[Texture2D] = [
 preload("res://art/mundo/ValleAcueducto.png"),
 preload("res://art/mundo/VallePrado.png"),
 preload("res://art/mundo/VallePuente.png")
]
const ROAD = preload("res://art/mundo/ValleCalzada.png")

const Profiles = preload("res://scripts/horizon_profiles.gd")

static func draw(s:Node2D, top:float, tone:Color, entering:bool, west:bool)->void:
 var district:RefCounted = s.game.realm.world[1]
 var span:float = district.data[2] / 3.
 var distance:float = s.game.cam.x - district.origin
 var boundary:int = clampi(roundi(distance / span), 1, 2)
 var delta:float = distance - boundary * span
 var first:int = boundary if delta >= 16. else boundary - 1
 layer(s, first, distance / span - first, top, tone, entering, west or absf(delta)<16.)
 if absf(delta) < 16.:
  s.stage_ink.set_shader_parameter(&"land_edge", 800. - delta * 90.)
  layer(s, boundary, distance / span - boundary, top, tone, true)

static func layer(s:Node2D, index:int, progress:float, top:float, tone:Color, reveal:bool, west:bool=false)->void:
 var tex:Texture2D = VISTAS[index]
 var height:float = 825.
 var width:float = height * tex.get_size().aspect()
 var x:float = -(width - 1600.) * clampf((progress + .15) / 1.3, 0., 1.)
 var y:float = top - 69.
 s.stage_ink.set_shader_parameter(&"east_profile" if reveal else &"west_profile",Profiles.VALLEY+index)
 var band:float = -6. if west else -4. if reveal else -2.
 var corners:=PackedVector2Array([Vector2(x,y),Vector2(x+width,y),Vector2(x+width,y+height),Vector2(x,y+height)])
 var uv:=PackedVector2Array([Vector2(0,band),Vector2(1,band),Vector2(1,band+1.),Vector2(0,band+1.)])
 s.draw_colored_polygon(corners,tone,uv,tex)

static func air(s:Node2D, floor_y:float, opacity:float)->void:
 var t:float = s.clock
 var cam:float = s.game.cam.x
 var gold:=Color("fff2ae")
 for i:int in 24:
  var phase:float = i * 7.19
  var x:float = fposmod(i*389.5 - cam*58. + t*18. + sin(t+phase)*21., 1700.) - 50.
  var age:float = fposmod(t*.14 + phase, 1.)
  var p:=Vector2(x, floor_y - 40. - age*230. + sin(phase+t)*13.)
  Motion.sparkle(s,p,(2.8+sin(phase))*sin(age*PI),Color(gold,opacity*.85))
 # Bronze bells hung from a sagging cable at each wayside crossing.
 var district:RefCounted = s.game.realm.world[1]
 var pitch:float = district.data[2] / 9.
 var marker:int = roundi((cam-district.origin)/pitch - .5)
 if marker < 0 or marker >= 9: return
 var offset:float = (marker+.5)*pitch + district.origin - cam
 var center:float = 800. + offset*87.
 if center < -400. or center > 2000.: return
 var rope:=PackedVector2Array()
 for i:int in range(-12,13):
  rope.append(Vector2(center+i*32., 62.-i*i*.53))
 s.canvas.draw_polyline(rope,Color("48314a"),4.,true)
 s.canvas.draw_polyline(rope,Color("efc77a"),1.,true)
 for i:int in [-1,0,1]:
  Motion.suspended(s,rope[12+i*7],2,88. if i==0 else 52.,marker*2.7+i*1.6,s.daylight)

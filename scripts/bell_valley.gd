extends RefCounted

const Motion = preload("res://scripts/world_motion.gd")
const VISTAS: Array[Texture2D] = [
 preload("res://art/mundo/ValleAcueducto.png"),
 preload("res://art/mundo/VallePrado.png"),
 preload("res://art/mundo/VallePuente.png")
]
const ROAD = preload("res://art/mundo/ValleCalzada.png")

const Profiles = preload("res://scripts/horizon_profiles.gd")
const Weather = preload("res://scripts/world_weather.gd")
static var panorama:Texture2D = load(Weather.VALLEY_PATH) if ResourceLoader.exists(Weather.VALLEY_PATH) else null
static var mine_edge:Texture2D = load(Weather.MINE_EDGE_PATH) if ResourceLoader.exists(Weather.MINE_EDGE_PATH) else null
const BLEND_DISTANCE:float = 32.
const EDGE_TRAVEL:float = 1440.

static func draw(s:Node2D, top:float, tone:Color, entering:bool, west:bool)->void:
 var district:RefCounted = s.game.realm.world[1]
 var span:float = district.data[2] / 3.
 var distance:float = s.game.cam.x - district.origin
 var boundary:int = clampi(roundi(distance / span), 1, 2)
 var delta:float = distance - boundary * span
 var first:int = boundary if delta >= BLEND_DISTANCE else boundary - 1
 var depth:float = s.game.cam.y - s.game.realm.elevation(s.game.cam.x) - s.game.camera_height()
 var horizon:float = clampf(-17. + depth * 22., top - 75., minf(140.,top + 85.))
 if panorama:
  var width:float = 940. * panorama.get_size().aspect()
  var travel:float = clampf((distance+12.)/(district.data[2]+24.),0.,1.)
  var uv_start:float = travel*(1.-1600./width)
  var band:float = -6. if west else -4. if entering else -2.
  s.stage_ink.set_shader_parameter(&"east_profile" if entering else &"west_profile",Profiles.VALLEY)
  var src:=Rect2(Vector2(uv_start,band)*panorama.get_size(),Vector2(1600./width,1.)*panorama.get_size())
  RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),Rect2(0,horizon-151.,1600,940),panorama.get_rid(),src,tone,false,false)
  return
 layer(s, first, distance-first*span, span, horizon, tone, entering, west)
 if absf(delta) < BLEND_DISTANCE:
  s.stage_ink.set_shader_parameter(&"land_edge", 800. - delta * EDGE_TRAVEL / BLEND_DISTANCE)
  layer(s, boundary, delta, span, horizon, tone, true)

static func layer(s:Node2D, index:int, offset:float, span:float, top:float, tone:Color, reveal:bool, west:bool=false)->void:
 var tex:Texture2D = VISTAS[index]
 var height:float = 940.
 var width:float = height * tex.get_size().aspect()
 var x:float = -(width - 1600.) * clampf((offset + BLEND_DISTANCE) / (span + 2.*BLEND_DISTANCE), 0., 1.)
 var y:float = top - 151.
 s.stage_ink.set_shader_parameter(&"east_profile" if reveal else &"west_profile",Profiles.VALLEY+index)
 var band:float = -6. if west else -4. if reveal else -2.
 var corners:=PackedVector2Array([Vector2(x,y),Vector2(x+width,y),Vector2(x+width,y+height),Vector2(x,y+height)])
 var uv:=PackedVector2Array([Vector2(0,band),Vector2(1,band),Vector2(1,band+1.),Vector2(0,band+1.)])
 s.draw_colored_polygon(corners,tone,uv,tex)

static func air(s:Node2D, floor_y:float, opacity:float)->void:
 var t:float = s.clock
 var cam:float = s.game.cam.x
 var strength:float = s.weather_strength
 var cold:bool = s.climate() in [s.Air.SNOW,s.Air.ICE]
 var density:float = opacity * (1. - strength * (.88 if cold else .52))
 var petals:Color = Color("ffe0d9") * s.daylight
 var gust:float = 48. * sin(t * .81) + s.breeze() * 76.
 for i:int in 52:
  var depth:float = float(i % 3) * .5
  var spin:float = i * 2.4 + t * (2.1 + depth)
  var fall:float = fposmod(i * .618034 + t * (.071 + depth * .054), 1.)
  var drift:float = (t * 42. - cam * 35. + gust) * (1. + depth)
  var x:float = fposmod(i * 613. + drift + sin(spin) * 24., 1660.) - 30.
  var p:Vector2 = Vector2(x, lerpf(-35., floor_y - 20., fall) + cos(spin) * 11.)
  var wing:Vector2 = Vector2.from_angle(.45 + sin(spin)) * (2. + depth * 4.)
  var alpha:float = density * (.48 + .4 * depth) * (1. - smoothstep(.82, 1., fall))
  s.draw_line(p - wing, p + wing, Color(petals, alpha), 1. + absf(cos(spin)) * 3. * depth, true)
 var gold:Color = Color("fff2ae").lerp(Color("acc9ff"),s.dusk)
 for i:int in 24:
  var phase:float = i * 7.19
  var x:float = fposmod(i*389.5 - cam*58. + t*18. + sin(t+phase)*21., 1700.) - 50.
  var age:float = fposmod(t*.14 + phase, 1.)
  var p:=Vector2(x, floor_y - 40. - age*230. + sin(phase+t)*13.)
  Motion.sparkle(s,p,(2.8+sin(phase))*sin(age*PI),Color(gold,density*.72))

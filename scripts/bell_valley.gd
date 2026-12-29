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
# El comienzo del puente queda detrás del último tronco del claro.
const BANK_X:float = 2220.
const OVERLAP:float = 198.

# Distancias desde el último pilar del Refugio. Los claros dejan libres el
# arco central, la estatua del Prado, los dos estribos y la campana.
const NEAR_TREES: Array[Vector2] = [
 Vector2(18.,8.4), Vector2(60.,7.6), Vector2(96.,9.2),
 Vector2(138.,7.5), Vector2(178.,9.4), Vector2(215.,7.1),
 Vector2(268.,8.3), Vector2(297.,8.6)
]
const FAR_TREES: Array[Vector2] = [
 Vector2(29.,5.9), Vector2(71.,4.8), Vector2(91.,6.6),
 Vector2(115.,5.3), Vector2(150.,4.6), Vector2(186.,6.1),
 Vector2(231.,5.2), Vector2(244.,4.1), Vector2(307.,5.7)
]

# Puntos de desprendimiento sobre las copas fijas de la panorámica.
const BLOOMS: Array[Vector2] = [
 Vector2(102,264), Vector2(585,329), Vector2(1194,196), Vector2(1597,294),
 Vector2(1760,375), Vector2(2013,209), Vector2(2190,284), Vector2(2675,302),
 Vector2(2910,234), Vector2(3190,186)
]

static func blossom_fall(s:Node2D, origin:Vector2, ratio:float, tone:Color, fade:float)->void:
 var time:float=s.clock
 var leaf:float=Weather.give(Weather.Body.LEAF,s.climate(),s.weather_strength)
 var drift:float=s.breeze()*leaf
 var tint:Color=tone*Color("ffe0d9")
 for i:int in BLOOMS.size():
  var branch:Vector2=origin+BLOOMS[i]*ratio
  if branch.x< -230. or branch.x>1830.: continue
  for j:int in 4:
   var seed:float=i*4.137+j*2.39
   var age:float=fposmod(time*(.17+.025*sin(seed))+seed,1.)
   var phase:float=time*2.5+seed
   var drop:=Vector2(42.*cos(seed)+age*(48.+80.*tanh(drift))+22.*sin(phase),age*245.+9.*cos(phase))
   var alpha:float=sin(PI*age)*.86*fade*minf(1.,leaf)
   Motion.falling_leaf(s,branch+drop,3.8+1.6*sin(seed),phase,Color(tint,alpha))

# Un cruce como máximo por intervalo, independiente de la posición de cámara.
static func bridge_crossing(s:Node2D)->Vector3:
 var interval:int=floori(s.clock/42.)
 var seed:int=hash(interval+319)
 var elapsed:float=fposmod(s.clock,42.)-float(seed%19)
 var speed:float=48.+float((seed>>8)%12)
 var progress:float=elapsed*speed/704.
 if progress<=0. or progress>=1. or seed%5==0: return Vector3.ZERO
 var direction:float=1. if seed%2==0 else -1.
 var x:float=698.+direction*(progress-.5)*704.
 var light:float=Weather.level(Weather.FAUNA,s.climate(),s.weather_strength)*(1.-s.dusk)
 var fade:float=smoothstep(0.,.12,minf(progress,1.-progress))
 return Vector3(x,direction,fade*light*.84)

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
  # Mantener la escala de los arcos. La cámara descubre la ribera al
  # salir del claro sin separar el tablero de sus apoyos.
  var height:float = 864.
  var width:float = height * panorama.get_size().aspect()
  var river:float = smoothstep(1.55,2.4,distance/span)
  var sky_top:float = minf(-2., horizon-94.-river*32.)
  var travel:float = clampf((distance+12.)/(district.data[2]+24.),0.,1.)
  var uv_start:float = travel*(1.-1600./width)
  var band:float = -6. if west else -4. if entering else -2.
  s.stage_ink.set_shader_parameter(&"east_profile" if entering else &"west_profile",Profiles.VALLEY)
  # Un único espacio de dibujo y de luz. Recortar únicamente lo visible.
  var scale_px:float = height / panorama.get_height()
  var left:float = uv_start * panorama.get_width()
  s.stage_ink.set_shader_parameter(&"valley_left",left)
  var right:float = left + 1600./scale_px
  var bank:Texture2D = VISTAS[2]
  var ratio:float = (panorama.get_width()-BANK_X)/bank.get_width()
  var bank_top:float = (panorama.get_height()-bank.get_height()*ratio)*.5
  s.stage_ink.set_shader_parameter(&"valley_bank",Vector3(BANK_X,bank_top,ratio))
  if left<BANK_X+OVERLAP:
   var extent:float = minf(right,BANK_X+OVERLAP)-left
   var src:=Rect2(left,band*panorama.get_height(),extent,panorama.get_height())
   RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),Rect2(0,sky_top,extent*scale_px,height),panorama.get_rid(),src,tone,false,false)
  if right>BANK_X:
   s.stage_ink.set_shader_parameter(&"crossing",bridge_crossing(s))
   var start:float = maxf(left,BANK_X)
   var src:=Rect2((start-BANK_X)/ratio,band*bank.get_height()-bank_top/ratio,(right-start)/ratio,panorama.get_height()/ratio)
   var dst:=Rect2((start-left)*scale_px,sky_top,(right-start)*scale_px,height)
   RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),dst,bank.get_rid(),src,tone,false,false)
  if not entering and not west:
   var fade:float = smoothstep(17.,25.,minf(distance,district.data[2]-distance))
   blossom_fall(s,Vector2(-left*scale_px,sky_top),scale_px,tone,fade)
  return
 s.stage_ink.set_shader_parameter(&"valley_bank",Vector3.ZERO)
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
 for i:int in 40:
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

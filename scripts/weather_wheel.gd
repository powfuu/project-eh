extends RefCounted

const Air = preload("res://scripts/atmosphere.gd")
const CENTER:=Vector2(1190,435)
const RADIUS:=222.
const GOLD:=Color("ffdf98")
const INNER: float = 146.0
const OUTER: float = 298.0
const SECTOR: float = TAU/8.0
const BACK:=Rect2(1310,806,174,58)
const APPLY:=Rect2(1110,806,170,58)

static func position_of(i:int)->Vector2:
 return CENTER+Vector2.UP.rotated(i*SECTOR)*RADIUS

static func hit(p:Vector2)->int:
 var offset: Vector2 = p-CENTER
 if offset.length_squared()<INNER*INNER or offset.length_squared()>OUTER*OUTER: return -1
 return posmod(roundi(Vector2.UP.angle_to(offset)/SECTOR),8)

static func handle(g:Node,event:InputEvent)->bool:
 var step:int=0
 if event is InputEventMouse:
  var index:=hit(event.position)
  if index>=0: g.focus=index
  if event is InputEventMouseMotion or not event.pressed: return true
  match event.button_index:
   MOUSE_BUTTON_LEFT:
    if BACK.has_point(event.position): g.close_pause_panel()
    elif index>=0 or APPLY.has_point(event.position) or event.position.distance_to(CENTER)<120.: g.choose(g.focus)
   MOUSE_BUTTON_RIGHT: g.close_pause_panel()
   MOUSE_BUTTON_WHEEL_UP: step=-1
   MOUSE_BUTTON_WHEEL_DOWN: step=1
 elif event is InputEventJoypadMotion:
  if event.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]: return false
  if event.axis==JOY_AXIS_LEFT_X: g.weather_stick.x=event.axis_value
  else: g.weather_stick.y=event.axis_value
  if g.weather_stick.length()>.65:
   g.focus=posmod(roundi(Vector2.UP.angle_to(g.weather_stick)*8./TAU),8)
  return true
 elif event is InputEventJoypadButton and event.pressed:
  match event.button_index:
   JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN: step=1
   JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP: step=-1
   JOY_BUTTON_A: g.choose(g.focus)
   JOY_BUTTON_B,JOY_BUTTON_START: g.close_pause_panel()
   _: return false
 elif event is InputEventKey and event.pressed and not event.echo:
  match event.keycode:
   KEY_LEFT,KEY_UP,KEY_A,KEY_W: step=-1
   KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S: step=1
   KEY_V,KEY_ESCAPE,KEY_P: g.close_pause_panel()
   KEY_E,KEY_ENTER,KEY_SPACE: g.choose(g.focus)
   _:
    if event.keycode<KEY_1 or event.keycode>KEY_8: return false
    g.choose(event.keycode-KEY_1)
 else: return false
 if step: g.focus=posmod(g.focus+step,8)
 return true

# Trazos locales en la misma escala que el sol del selector de hora.
static var _drop: PackedVector2Array = PackedVector2Array([Vector2(0,-17),Vector2(9,-2),Vector2(11,4),Vector2(10,9),
 Vector2(6,13),Vector2(0,15),Vector2(-6,13),Vector2(-10,9),Vector2(-11,4),Vector2(-9,-2),Vector2(0,-17)])
static var _flame: PackedVector2Array = PackedVector2Array([Vector2(-3,16),Vector2(-10,12),Vector2(-13,5),Vector2(-10,-5),
 Vector2(-6,1),Vector2(-1,-8),Vector2(-2,-18),Vector2(6,-10),Vector2(8,-1),Vector2(12,-5),
 Vector2(13,5),Vector2(10,12),Vector2(3,16),Vector2(5,9),Vector2(1,3),Vector2(-3,10),Vector2(-3,16)])
static var _crystal: PackedVector2Array = PackedVector2Array([Vector2(0,-17),Vector2(7,-7),Vector2(5,10),Vector2(0,16),
 Vector2(-5,10),Vector2(-7,-7),Vector2(0,-17)])
static var _gust: PackedVector2Array = PackedVector2Array([Vector2(-17,-2),Vector2(-11,1),Vector2(0,2),Vector2(11,1),Vector2(17,-2)])
static var _fork: PackedVector2Array = PackedVector2Array([Vector2(-5,-12),Vector2(0,-8),Vector2(5,-12)])
static var _shard: PackedVector2Array = PackedVector2Array([Vector2(7,-1),Vector2(16,-6),Vector2(13,7),Vector2(1,16)])

static func symbol(s: Node2D, index: int, at: Vector2, ink: Color, scale: float)->void:
 var c: Node2D = s.canvas
 var size: Vector2 = Vector2.ONE*scale
 c.draw_set_transform(at,0.0,size)
 match index:
  Air.CLEAR:
   s.phase_symbol(Vector2.ZERO,2,ink)
  Air.RAIN:
   c.draw_polyline(_drop,ink,1.8,true)
   c.draw_arc(Vector2(0,4),6,1.7,3.2,12,ink,1.5,true)
  Air.BREEZE:
   c.draw_line(Vector2(-17,-5),Vector2(7,-5),ink,1.8,true)
   c.draw_arc(Vector2(7,-10),5,-PI,PI/2,24,ink,1.8,true)
   c.draw_line(Vector2(-11,1),Vector2(17,1),ink,1.6,true)
   c.draw_line(Vector2(-15,7),Vector2(1,7),ink,1.8,true)
   c.draw_arc(Vector2(1,11),4,-PI/2,PI,20,ink,1.8,true)
  Air.GALE:
   for j: int in range(4):
    c.draw_set_transform(at+Vector2(0,j*7-11)*scale,-0.18,size*Vector2(1.0-j*0.19,1.0))
    c.draw_polyline(_gust,ink,1.8,true)
  Air.SNOW:
   for j: int in range(6):
    c.draw_set_transform(at,j*TAU/6.0,size)
    c.draw_line(Vector2.ZERO,Vector2(0,-17),ink,1.7,true)
    c.draw_polyline(_fork,ink,1.6,true)
  Air.EMBERS:
   c.draw_polyline(_flame,ink,1.7,true)
  Air.ICE:
   c.draw_polyline(_crystal,ink,1.7,true)
   c.draw_line(Vector2(0,-16),Vector2(0,15),ink,1.3,true)
   for side: int in [-1,1]:
    c.draw_set_transform(at,0.0,size*Vector2(side,1))
    c.draw_polyline(_shard,ink,1.6,true)
  Air.GALAXY:
   s.phase_symbol(Vector2.ZERO,4,ink)
   s.diamond(Vector2(-10,-12),2.6,ink)
   s.diamond(Vector2(10,11),2.0,ink)
 c.draw_set_transform(Vector2.ZERO)

static func draw(s: Node2D)->void:
 var g: Node = s.game
 var focus: int = g.focus
 var accent: Color = s.UI_ACCENT
 var edge: Color = Color(s.SILVER,0.32)
 var c: Node2D = s.canvas
 s.menu_wash(510,0.05)
 s.wash(Rect2(640,0,960,900),Color(s.OBSIDIAN,0),Color(s.OBSIDIAN,0.85),false)
 s.inscription(s.tr("Clima"),Vector2(971,62),438,32)
 s.middle(g.title,Vector2(1190,112),21,s.SILVER,true)
 c.draw_circle(CENTER,OUTER,Color(s.OBSIDIAN,0.70),true,-1,true)
 c.draw_arc(CENTER,OUTER,0,TAU,192,edge,1.2,true)
 c.draw_arc(CENTER,INNER,0,TAU,128,edge,1.2,true)
 for i: int in range(8):
  var start: float = (i-0.5)*SECTOR-PI/2
  var axis: Vector2 = Vector2.from_angle(start)
  c.draw_line(CENTER+axis*INNER,CENTER+axis*OUTER,Color(s.SILVER,0.20),1.0,true)
  var p: Vector2 = position_of(i)
  var selected: bool = i==focus
  var amount: float = s.ui.weight(800+i,selected)
  if amount>0.001:
   c.draw_arc(CENTER,RADIUS,start,start+SECTOR,32,Color(accent,0.09*amount),OUTER-INNER,true)
   c.draw_arc(CENTER,OUTER,start+0.012,start+SECTOR-0.012,32,Color(accent,amount),2.5,true)
   s.shine(p,94.0,Color(accent,0.13*amount))
  if selected: s.diamond(CENTER+(p-CENTER).normalized()*OUTER,6.0,accent)
  var ink: Color = accent if selected else s.WHITE
  symbol(s,i,p-Vector2(0,13),accent if selected else s.SILVER,1.18+0.15*amount)
  var label: String = s.tr(g.options[i])
  var font_size: int = 22
  while font_size>14 and s.serif.get_string_size(label,0,-1,font_size).x>120.0: font_size-=1
  s.middle(label,p+Vector2(0,36),font_size,ink,true)
 var reveal: float = s.ui.reveal(&"weather_lens",focus,0.18)
 s.heading(s.tr(g.options[focus]),CENTER+Vector2(-126,-12+5*(1.0-reveal)),30,s.WHITE,252,1)
 s.rule(CENTER+Vector2(0,10),180,Color(accent,0.54))
 s.diamond(CENTER+Vector2(0,10),4.0,accent)
 s.middle(s.tr("Activo") if focus==g.weather else s.tr("Vista previa"),CENTER+Vector2(0,44),18,accent)
 if g.tile>=g.realm.Atlas.FIRST_VAULT:
  s.middle(s.tr("El clima se verá al salir al exterior"),Vector2(1190,773),21,s.SILVER,true)
 elif focus!=g.weather:
  s.middle(s.tr("Clima activo")+"   ·   "+s.tr(g.options[g.weather]),Vector2(1190,773),21,s.SILVER,true)
 s.rule(Vector2(1190,797),570,edge)
 var pad:bool=s.hud_device>=0
 s.key_hint(Vector2(990,842),"L" if pad else "← →",s.tr("Explorar"),20,true)
 s.key_hint(APPLY.get_center()+Vector2(0,7),s.hud_binding(&"equipment_confirm") if pad else "E",s.tr("Aplicar"),20,true)
 s.key_hint(BACK.get_center()+Vector2(0,7),s.hud_binding(&"equipment_cancel") if pad else "Esc",s.tr("Cancelar"),20,true)

extends RefCounted

const ART:=preload("res://art/Climas.png")
const CENTER:=Vector2(1190,435)
const RADIUS:=222.
const GOLD:=Color("ffdf98")
const NIGHT:=Color("0c1226")
const LIGHT:=[Color("ffd573"),Color("67cdff"),Color("97ffb9"),Color("c69cff"),
 Color("dbf6ff"),Color("ff9460"),Color("6feaff"),Color("ff9cfc")]
const BACK:=Rect2(1310,806,174,58)
const APPLY:=Rect2(1110,806,170,58)

static func position_of(i:int)->Vector2:
 return CENTER+Vector2.UP.rotated(i*TAU/8.)*RADIUS

static func hit(p:Vector2)->int:
 for i:int in 8:
  var d:=p-position_of(i)
  if d.length()<=56. or Rect2(-57,48,114,30).has_point(d): return i
 return -1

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

# Clip each painted tile to a round lens, leaving a gutter at the cell edges.
static func lens(s:Node2D,p:Vector2,i:int,r:float,tint:Color=Color.WHITE)->void:
 var vertices:=PackedVector2Array()
 var uv:=PackedVector2Array()
 var cell:=Vector2(i%4,i/4)+Vector2(.5,.5)
 for j:int in 48:
  var ray:=Vector2.from_angle(j*TAU/48.)
  vertices.append(p+r*ray)
  uv.append((cell+ray*.49)/Vector2(4,2))
 s.canvas.draw_colored_polygon(vertices,tint,uv,ART)

static func ring(s:Node2D,p:Vector2,r:float,c:Color,w:float=1.)->void:
 s.canvas.draw_arc(p,r,0.,TAU,128,c,w,true)

static func draw(s:Node2D)->void:
 var g:Node=s.game
 var focus:int=g.focus
 var ink:Color=LIGHT[focus]
 var time:float=s.clock
 var pulse:float=.5+.5*sin(time*2.7)
 s.menu_wash(510,.05)
 s.wash(Rect2(640,0,960,900),Color(NIGHT,0),Color(NIGHT,.88),false)
 s.inscription(s.tr("Clima"),Vector2(971,72),438,36,GOLD)
 s.middle(g.title,Vector2(1190,124),21,Color("f4ebdc"),true)
 s.shine(CENTER,420.,Color(ink,.16))
 s.canvas.draw_circle(CENTER,277.,Color(NIGHT,.62),true,-1,true)
 ring(s,CENTER,276.,Color(GOLD,.44))
 ring(s,CENTER,222.,Color(GOLD,.55),1.5)
 ring(s,CENTER,157.,Color(ink,.48))
 for i:int in 96:
  var dir:=Vector2.UP.rotated(i*TAU/96.)
  var a:float=.37+.23*sin(time*1.6+i*.26)
  if i%12==6:
   s.diamond(CENTER+dir*277.,6.,GOLD)
   s.diamond(CENTER+dir*277.,3.,NIGHT)
  elif i%12 not in [0,1,2,10,11]:
   s.canvas.draw_line(CENTER+dir*268.,CENTER+dir*279.,Color(GOLD,a),1.3,true)
 for i:int in 8:
  var p:=position_of(i)
  var selected:bool=i==focus
  var amount:float=s.ui.weight(800+i,selected)
  var radius:float=39.+amount*9.
  var edge:Color=GOLD if selected else Color("ad9676")
  if selected: s.shine(p,105.,Color(ink,.62+.2*pulse))
  s.canvas.draw_circle(p,radius+5.,NIGHT,true,-1,true)
  lens(s,p,i,radius,Color.WHITE if selected else Color("ced0dc"))
  ring(s,p,radius+2.,edge,2. if selected else 1.3)
  if selected:
   for j:int in 4:
    var start:float=j*PI*.5+time*.42
    s.canvas.draw_arc(p,radius+6.,start,start+1.,20,GOLD,2.,true)
   s.diamond(p+(CENTER-p).normalized()*60.,6.,GOLD)
  if i==g.weather:
   var marker:=p+Vector2(.73,-.68)*radius
   s.canvas.draw_circle(marker,11.,NIGHT,true,-1,true)
   ring(s,marker,11.,GOLD)
   s.canvas.draw_polyline(PackedVector2Array([marker+Vector2(-5,0),marker+Vector2(-1,4),marker+Vector2(6,-4)]),GOLD,2.,true)
  s.middle(g.options[i],p+Vector2(0,74 if selected else 66),22 if selected else 20,GOLD if selected else Color.WHITE,true)
 s.canvas.draw_circle(CENTER,124.,Color(NIGHT,.94),true,-1,true)
 ring(s,CENTER,124.,Color(GOLD,.8),1.5)
 ring(s,CENTER,119.,Color(GOLD,.3))
 var reveal:float=s.ui.reveal(&"weather_lens",focus,.18)
 var at:=CENTER+Vector2(0,-35)
 s.shine(at,109.,Color(ink,.44))
 lens(s,at,focus,52.+6.*reveal)
 ring(s,at,53.+6.*reveal,GOLD)
 for i:int in 12:
  var phase:float=time*.38+i*TAU/12.
  var ray:=Vector2.from_angle(phase)
  s.diamond(at+ray*(67.+5.*sin(phase*3.)),2.5+1.6*sin(i+time*3.),ink)
 s.heading(g.options[focus],CENTER+Vector2(-112,62),31,Color.WHITE,224,1)
 s.middle(s.tr("Activo") if focus==g.weather else s.tr("Vista previa"),CENTER+Vector2(0,88),17,ink)
 var status:String=s.tr("Clima activo")+"   ·   "+g.options[g.weather]
 if g.tile>=g.realm.Atlas.FIRST_VAULT: status=s.tr("El clima se verá al salir al exterior")
 s.middle(status,Vector2(1190,773),22,GOLD,true)
 s.rule(Vector2(1190,797),570,Color(GOLD,.4))
 var pad:bool=s.hud_device>=0
 s.key_hint(Vector2(990,842),"L" if pad else "← →",s.tr("Explorar"),20,true)
 s.key_hint(APPLY.get_center()+Vector2(0,7),s.hud_binding(&"equipment_confirm") if pad else "E",s.tr("Aplicar"),20,true)
 s.key_hint(BACK.get_center()+Vector2(0,7),s.hud_binding(&"equipment_cancel") if pad else "Esc",s.tr("Cancelar"),20,true)

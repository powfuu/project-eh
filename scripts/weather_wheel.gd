extends RefCounted

const ICONS:Texture2D=preload("res://art/WheelIcons.svg")
const CENTER:=Vector2(1190,435)
const RADIUS:=194.
const INNER: float = 128.0
const OUTER: float = 260.0
const EXTENSION:float=26.0
const SECTOR: float = TAU/8.0
const BACK:=Rect2(1310,806,174,58)
const APPLY:=Rect2(1110,806,170,58)

static func position_of(i:int)->Vector2:
 return CENTER+Vector2.UP.rotated(i*SECTOR)*RADIUS

static func hit(p:Vector2,focus:int=-1)->int:
 var offset: Vector2 = p-CENTER
 var index:int=posmod(roundi(Vector2.UP.angle_to(offset)/SECTOR),8)
 var limit:float=OUTER+EXTENSION if index==focus else OUTER
 if offset.length_squared()<INNER*INNER or offset.length_squared()>limit*limit: return -1
 return index

const DIRECTIONS:Array[StringName]=[&"ui_up",&"ui_right",&"ui_down",&"ui_left"]
const WHEEL_KEYS:Array[StringName]=[&"wheel_up",&"wheel_right",&"wheel_down",&"wheel_left"]
const SHORTCUTS:Array[StringName]=[&"wheel_1",&"wheel_2",&"wheel_3",&"wheel_4",&"wheel_5",&"wheel_6",&"wheel_7",&"wheel_8"]

static func bind_keys()->void:
 var keys:Array[Key]=[KEY_W,KEY_D,KEY_S,KEY_A]
 for i:int in 4: bind_key(WHEEL_KEYS[i],keys[i])
 for i:int in 8: bind_key(SHORTCUTS[i],(KEY_1+i) as Key)
 bind_key(&"wheel_back",KEY_P)

static func bind_key(action:StringName,code:Key)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 var key:InputEventKey=InputEventKey.new()
 key.keycode=code
 InputMap.action_add_event(action,key)

# Avanza hacia el extremo indicado. Desde el opuesto cruza el centro.
static func neighbor(current:int,target:int)->int:
 var distance:int=posmod(target-current,8)
 if distance==0 or distance==4: return target
 return posmod(current+(1 if distance<4 else -1),8)

static func handle(g:Node,event:InputEvent)->bool:
 if event is InputEventMouseMotion:
  var index:int=hit(event.position,g.focus)
  if index>=0: g.focus=index
  return true
 if event is InputEventMouseButton:
  if not event.pressed: return true
  match event.button_index:
   MOUSE_BUTTON_LEFT:
    var index:int=hit(event.position,g.focus)
    if BACK.has_point(event.position): g.close_pause_panel()
    elif index>=0:
     g.focus=index
     g.choose(index)
    elif APPLY.has_point(event.position) or event.position.distance_to(CENTER)<INNER: g.choose(g.focus)
   MOUSE_BUTTON_RIGHT: g.close_pause_panel()
   MOUSE_BUTTON_WHEEL_UP: g.focus=posmod(g.focus-1,8)
   MOUSE_BUTTON_WHEEL_DOWN: g.focus=posmod(g.focus+1,8)
  return true
 if event is InputEventJoypadMotion:
  if event.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]: return false
  if event.axis==JOY_AXIS_LEFT_X: g.weather_stick.x=event.axis_value
  else: g.weather_stick.y=event.axis_value
  if g.weather_stick.length()>.65:
   var angle:float=Vector2.UP.angle_to(g.weather_stick)
   # Evita oscilaciones del stick en el límite entre dos sectores.
   if absf(angle_difference(g.focus*SECTOR,angle))>SECTOR*0.58:
    g.focus=posmod(roundi(angle/SECTOR),8)
  return true
 if not event.is_pressed() or event.is_echo(): return false
 if event.is_action_pressed(&"equipment_cancel") or event.is_action_pressed(&"pause_game") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"wheel_back"):
  g.close_pause_panel()
 elif event.is_action_pressed(&"equipment_confirm") or event.is_action_pressed(&"ui_accept"):
  g.choose(g.focus)
 elif event.is_action_pressed(&"action_wheel"):
  g.panel=""
 else:
  for i:int in 4:
   if event.is_action_pressed(DIRECTIONS[i]) or event.is_action_pressed(WHEEL_KEYS[i]):
    g.focus=neighbor(g.focus,i*2)
    return true
  for i:int in 8:
   if event.is_action_pressed(SHORTCUTS[i]):
    g.focus=i
    g.choose(i)
    return true
  return false
 return true

const UIAnimation=preload("res://scripts/ui_motion.gd")
const CLIMATE_COLORS:Array[Color]=[
 Color("c9ae78"), # Natural
 Color("799ec5"), # Lluvia
 Color("87b8ac"), # Brisa
 Color("81a373"), # Vendaval
 Color("d7dce5"), # Nieve
 Color("ce896a"), # Ascuas
 Color("83c2d1"), # Hielo
 Color("ac91bc"), # Galaxia
]
const ACTION_COLORS:Array[Color]=[
 CLIMATE_COLORS[0], # Inventario
 CLIMATE_COLORS[1], # Personaje
 CLIMATE_COLORS[5], # Criaturas
 CLIMATE_COLORS[7], # Sonido
 CLIMATE_COLORS[6], # Clima
 CLIMATE_COLORS[4], # Hora
 CLIMATE_COLORS[2], # Accesos
 CLIMATE_COLORS[3], # Mapa
]

# La capa reinicia su animación al cambiar de panel. Ambas vistas comparten aro.
class WheelMotion extends UIAnimation:
 var frame:int=-2
 var opening:float=0.0
 var climate:float=0.0
 var actions:Array=[]
 var climates:Array=[]

 func advance(s:Node2D,general:bool)->float:
  var now:int=Engine.get_process_frames()
  var target:float=0.0 if general else 1.0
  instant=s.ui.instant
  if now-frame>1 or instant:
   reset()
   climate=target
  else:
   climate=move_toward(climate,target,(s.ui.time-time)/.28)
   if s.opening_progress<opening:
    s.opening_progress=minf(1.0,opening+s.opening_progress)
    var rest:float=pow(1.0-s.opening_progress,3)
    s.menu_layer.modulate.a=1.0-rest
  frame=now
  time=s.ui.time
  opening=s.opening_progress
  if general: actions=s.game.options
  else: climates=s.game.options
  return smoothstep(0.0,1.0,climate)

static func selection_angle(ui:UIAnimation,focus:int)->float:
 var target:float=focus*SECTOR
 var track:UIAnimation.Slide=ui.slides.get(&"wheel_arc")
 if track!=null:
  # Al invertir el giro, partir del punto visible y tomar el arco más corto.
  if ui.values[&"wheel_sector"]==focus:
   return track.sample(ui.time).position.x
  var current:float=track.sample(ui.time).position.x
  target=current+angle_difference(current,target)
 ui.values[&"wheel_sector"]=focus
 return ui.slide(&"wheel_arc",Rect2(target,0,0,0),.19).position.x

static func selection_lift(ui:UIAnimation,focus:int)->float:
 if ui.instant: return 1.0
 # Si cambia de dirección a mitad del despliegue, conservar la altura visible.
 if ui.values.get(&"rim_focus",-1)!=focus:
  ui.values[&"rim_origin"]=ui.values.get(&"rim_height",0.0)
 var elapsed:float=ui.age(&"rim_focus",focus)
 if elapsed>=.33:
  ui.values[&"rim_height"]=1.0
  return 1.0
 var origin:float=ui.values[&"rim_origin"]
 var low:float=minf(origin,.38)
 var height:float=lerpf(origin,low,smoothstep(0.,.08,elapsed))
 height=lerpf(height,1.075,smoothstep(.08,.215,elapsed))
 height=lerpf(height,1.,smoothstep(.215,.33,elapsed))
 ui.values[&"rim_height"]=height
 return height

static func draw(s: Node2D)->void:
 var g: Node = s.game
 var focus: int = g.focus
 var accent: Color = s.UI_ACCENT
 var edge: Color = Color(s.SILVER,0.32)
 var c: Node2D = s.canvas
 s.menu_wash(510,0.05)
 s.wash(Rect2(640,0,960,900),Color(s.OBSIDIAN,0),Color(s.OBSIDIAN,0.85),false)
 s.menu_embers(.68,true)
 var general:bool=g.panel=="wheel"
 var motion:WheelMotion=c.get_meta(&"wheel_motion",null) if c.has_meta(&"wheel_motion") else null
 if motion==null:
  motion=WheelMotion.new()
  c.set_meta(&"wheel_motion",motion)
 var blend:float=motion.advance(s,general)
 var show_actions:bool=blend<.5
 var opacity:float=smoothstep(.0,.5,absf(blend-.5))
 s.inscription(s.tr("Acciones") if show_actions else s.tr("Clima"),Vector2(971,62),438,32,Color(s.IVORY,opacity))
 s.middle(g.title,Vector2(1190,112),21,s.SILVER,true)
 c.draw_circle(CENTER,OUTER,Color(s.OBSIDIAN,0.70),true,-1,true)
 var contour:Color=Color(s.SILVER,.24)
 c.draw_arc(CENTER,INNER,0,TAU,128,contour,.65,true)
 var angle:float=selection_angle(motion,focus)
 var leading:float=angle-PI/2-SECTOR*.5
 var direction:Vector2=Vector2.UP.rotated(angle)
 var lift:float=selection_lift(motion,focus)
 var extra:float=EXTENSION*lift
 var rim:float=OUTER+extra
 c.draw_arc(CENTER,OUTER,leading+SECTOR,leading+TAU,169,contour,.65,true)
 if extra>0.01:
  c.draw_arc(CENTER,OUTER+extra*.5,leading,leading+SECTOR,32,Color(s.OBSIDIAN,.70),extra,true)
  for side:int in 2:
   var ray:Vector2=Vector2.from_angle(leading+side*SECTOR)
   c.draw_line(CENTER+ray*OUTER,CENTER+ray*rim,contour,.65,true)
 c.draw_arc(CENTER,(INNER+rim)*.5,leading,leading+SECTOR,32,Color(accent,.09),rim-INNER,true)
 c.draw_arc(CENTER,INNER,leading,leading+SECTOR,32,Color(accent,.55),.7,true)
 c.draw_arc(CENTER,rim-5.,leading+.04,leading+SECTOR-.04,32,Color(accent,.34),.6,true)
 c.draw_arc(CENTER,rim,leading,leading+SECTOR,32,accent,1.,true)
 s.diamond(CENTER+direction*rim,8.,s.OBSIDIAN)
 s.diamond(CENTER+direction*rim,5.,accent)
 for i: int in range(8):
  var start: float = (i-0.5)*SECTOR-PI/2
  var axis: Vector2 = Vector2.from_angle(start)
  c.draw_line(CENTER+axis*(INNER+7.),CENTER+axis*(OUTER-7.),Color(s.SILVER,.16),.6,true)
  var weight:float=motion.slide(800+i,Rect2(float(i==focus),0,0,0),.32 if i==focus else .16,true).position.x
  var amount:float=smoothstep(0.,1.,weight)
  var p:Vector2=CENTER+Vector2.UP.rotated(i*SECTOR)*(RADIUS+EXTENSION*.5*amount)
  var ink:Color=s.WHITE.lerp(accent,amount)
  var size:Vector2=Vector2.ONE*(42.0+16.0*amount)
  var rect:Rect2=Rect2(p-Vector2(0,12+3*amount)-size*0.5,size)
  if blend<1.0:
   var column:int=8 if i==3 and AudioServer.is_bus_mute(0) else i
   if i==3:
    var changed:bool=motion.values.has(&"sound_icon")
    var elapsed:float=motion.age(&"sound_icon",column)
    if not changed: motion.starts[&"sound_icon"]-=1.
    elif elapsed<.22: rect=rect.grow(4.*sin(PI*elapsed/.22))
   var tint:Color=ACTION_COLORS[i].lightened(.20*amount)
   c.draw_texture_rect_region(ICONS,rect,Rect2(column*128,0,128,128),Color(tint,1.0-blend))
  if blend>0.0:
   var hue:Color=CLIMATE_COLORS[i].lightened(.20*amount)
   c.draw_texture_rect_region(ICONS,rect,Rect2(i*128,128,128,128),Color(hue,blend))
  var label:String=s.tr(motion.actions[i] if show_actions else motion.climates[i])
  if show_actions:
   match i:
    1: label=s.tr("Personaje")
    2: label=s.tr("Criaturas")
    3: label=s.tr("Sonido")
    4: label=s.tr("Clima")
    5: label=s.tr("Hora")
    6: label=s.tr("Accesos")
  var font_size:int=roundi(20+3*amount)
  while font_size>14 and s.serif.get_string_size(label,0,-1,font_size).x>106.0+8*amount: font_size-=1
  s.middle(label,p+Vector2(0,31+4*amount),font_size,Color(ink,opacity),true)
 var reveal: float = motion.reveal(&"weather_lens",focus,0.18)
 s.heading(s.tr(g.options[focus]),CENTER+Vector2(-109,-12+5*(1.0-reveal)),30,s.WHITE,218,1)
 s.rule(CENTER+Vector2(0,10),180,Color(accent,0.54))
 s.diamond(CENTER+Vector2(0,10),4.0,accent)
 var action:String=s.tr("Elegir") if general else s.tr("Aplicar")
 if general:
  s.middle(g.line if not g.line.is_empty() else action,CENTER+Vector2(0,44),18,accent)
 else:
  s.middle(s.tr("Activo") if focus==g.weather else s.tr("Vista previa"),CENTER+Vector2(0,44),18,accent)
 if not general and g.tile>=g.realm.Atlas.FIRST_VAULT:
  s.middle(s.tr("El clima se verá al salir al exterior"),Vector2(1190,773),21,s.SILVER,true)
 elif not general and focus!=g.weather:
  s.middle(s.tr("Clima activo")+"   ·   "+s.tr(g.options[g.weather]),Vector2(1190,773),21,s.SILVER,true)
 s.rule(Vector2(1190,797),570,edge)
 var pad:bool=s.hud_device>=0
 s.key_hint(Vector2(990,842),"L" if pad else "← ↑ ↓ →",s.tr("Explorar"),20,true)
 s.key_hint(APPLY.get_center()+Vector2(0,7),s.hud_binding(&"equipment_confirm"),action,20,true)
 s.key_hint(BACK.get_center()+Vector2(0,7),s.hud_binding(&"equipment_cancel") if pad else "Esc",s.tr("Cancelar"),20,true)

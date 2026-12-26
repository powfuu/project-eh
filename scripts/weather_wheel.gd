extends RefCounted

const ICONS:Texture2D=preload("res://art/WheelIcons.svg")
const CENTER:=Vector2(1190,435)
const RADIUS:=194.
const INNER: float = 128.0
const OUTER: float = 260.0
const SECTOR: float = TAU/8.0
const BACK:=Rect2(1310,806,174,58)
const APPLY:=Rect2(1110,806,170,58)

static func position_of(i:int)->Vector2:
 return CENTER+Vector2.UP.rotated(i*SECTOR)*RADIUS

static func hit(p:Vector2)->int:
 var offset: Vector2 = p-CENTER
 if offset.length_squared()<INNER*INNER or offset.length_squared()>OUTER*OUTER: return -1
 return posmod(roundi(Vector2.UP.angle_to(offset)/SECTOR),8)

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
  var index:int=hit(event.position)
  if index>=0: g.focus=index
  return true
 if event is InputEventMouseButton:
  if not event.pressed: return true
  match event.button_index:
   MOUSE_BUTTON_LEFT:
    var index:int=hit(event.position)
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
 s.inscription(s.tr("Acciones") if general else s.tr("Clima"),Vector2(971,62),438,32)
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
  var tint:Color=accent if selected else s.SILVER
  var column:int=8 if general and i==3 and AudioServer.is_bus_mute(0) else i
  var source:Rect2=Rect2(column*128,0 if general else 128,128,128)
  var size:Vector2=Vector2.ONE*(42.0+4.0*amount)
  c.draw_texture_rect_region(ICONS,Rect2(p-Vector2(0,12)-size*0.5,size),source,tint)
  var label:String=s.tr(g.options[i])
  if general:
   match i:
    1: label=s.tr("Personaje")
    2: label=s.tr("Criaturas")
    3: label=s.tr("Sonido")
    4: label=s.tr("Clima")
    5: label=s.tr("Hora")
    6: label=s.tr("Accesos")
  var font_size: int = 20
  while font_size>14 and s.serif.get_string_size(label,0,-1,font_size).x>106.0: font_size-=1
  s.middle(label,p+Vector2(0,31),font_size,ink,true)
 var reveal: float = s.ui.reveal(&"weather_lens",focus,0.18)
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

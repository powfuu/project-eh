extends Node
const Book = preload("res://scripts/content.gd")
const SAVE := "user://refugio.cfg"
const NAMES := ["Errante","La Enmascarada","Eva","Sélene","Nara","Cayn"]
const ENEMY := ["Enmascarada","Duende","Verdugo","Espectro","Rey de ceniza"]
const FORMS:=[0,2,3,4,1]
const Atlas=preload("res://scripts/world_map.gd")
const PEOPLE:=Atlas.REFUGE.people
const MERCHANT:=Atlas.REFUGE.merchant
var atlas:=Atlas.new()
var vitals:=preload("res://scripts/vital_motion.gd").new()
var hero := 0
var roster := 0
var souls := 0
# Development wallet is deliberately absent from the save schema.
var unlimited_souls:=true
var female:=false

func balance()->String:
 return "∞" if unlimited_souls else str(souls)

func pay(price:int)->bool:
 if unlimited_souls: return true
 if souls<price: return false
 souls-=price
 return true

var max_life:=100
var life:=max_life
var drinks := 3
var energy := 100.0
var x := -1.53
var y := 0.0
var vy := 0.0
var side := 1
var grounded := true
var tile := 0
var moving := 0
var elapsed := 0.0
const DAY_START := 360.0
const DAY_LENGTH := 1440.0
const DAY_PHASES := ["Temprano","Día","Mediodía","Tarde","Noche"]
const PHASE_HOURS := [6,9,12,18,22]
var day_offset:float=0.0

func day_minutes()->float:
 return fposmod(DAY_START+elapsed+day_offset,DAY_LENGTH)

func day_phase()->int:
 var minutes:float=day_minutes()
 if minutes<300 or minutes>=1200: return 4
 if minutes<480: return 0
 if minutes<720: return 1
 if minutes<900: return 2
 return 3
const CYCLE:=2.08
const WALK_SPEED:=CYCLE*112.0/120.0
const RUN_SPEED:=8.40
const RUN_CYCLE:=3.50
const TOGGLE_GAIT:=&"toggle_gait"
var running:bool=true
var run_blend:float=1.0

func stride_length()->float:
 return lerpf(CYCLE,RUN_CYCLE,run_blend)
var follow_attack:=false
var buffered_heavy:=false
const LAUNCH_TIME:=0.22
var push_time:=0.0

func launch_drive()->float:
 var t:=1.0-push_time/LAUNCH_TIME
 return smoothstep(0,0.19,t)*(1-smoothstep(0.26,1,t))

var air_time:=0.0
var contact_arc:=1.0
var stride := 0.0
var pace:=0.0
var gait:=0.0
var rest_time:=2.0

func parrying()->bool:
 return remaining("guard_raise")>0 or remaining("riposte")>0

func toggle_axe()->void:
 if hero!=0 or parrying() or remaining("draw")+remaining("attack")+remaining("flinch")+remaining("dash")+remaining("heal")+remaining("broken")>0: return
 if remaining("armed")>0:
  timers.armed=0
  axe_out=false
  timers.draw=DRAW_TIME*0.68
 else:
  axe_out=not axe_out
  timers.draw=DRAW_TIME

func start_parry()->void:
 if not grounded or remaining("attack")+remaining("dash")+remaining("parry_cd")+remaining("draw")>0: return
 if not spend(PARRY_COST): return
 settle()
 moving=0
 guarding=true
 timers.jump=0
 timers.parry_cd=PARRY_COOLDOWN
 timers.parry=PARRY_WINDOW
 timers.guard_raise=PARRY_MOTION
 timers.buffer=0

func deflect()->void:
 vitals.parry=1
 guarding=false
 timers.parry=0
 timers.guard_raise=0
 timers.riposte=0.245
 energy=minf(100,energy+item(hero,2))
 pulse(x,y+1,Color.AQUAMARINE)

func settle()->void:
 push_time=0
 air_time=0
 pace=0
 gait=0
 stride=0

func travel_step(dt:float)->float:
 if grounded:
  run_blend=move_toward(run_blend,1.0 if running else 0.0,dt*6.0)
 if parrying(): return 0.0
 if remaining("dash")>0:
  settle()
  return dt*side*(3.0+9.0*sin(PI*remaining("dash")/0.32)**2)
 var busy:=guarding or remaining("attack")+remaining("heal")+remaining("broken")+remaining("flinch")>0
 if not grounded:
  push_time=0
  # Retain horizontal momentum at takeoff. Braking and reversals stay controllable.
  pace=move_toward(pace,float(moving),dt*(9.0 if moving else 12.0))
  if air_time>0.135: gait=move_toward(gait,absf(pace),dt*6.6)
  return pace*dt*lerpf(RUN_SPEED,4.85,smoothstep(0.06,0.42,air_time))
 if busy:
  push_time=0
  pace=moving*1.0
  gait=0.0
  return moving*dt*5.7*0.38
 var pivot:=moving*pace<0
 if moving==0 or pivot:
  push_time=0
 elif pace==0 and gait==0 and (focus_enemy.is_empty() or moving==side):
  push_time=LAUNCH_TIME
 push_time=maxf(0,push_time-dt)
 var rate:float=11.0 if pivot or moving==0 else 6.5
 pace=move_toward(pace,moving,dt*rate)
 if moving and focus_enemy.is_empty() and pace*moving>=0: side=moving
 gait=move_toward(gait,1.0 if moving and not pivot else 0.0,dt*(15.0 if pivot else (10.2 if moving else 8.5)))
 var dx:float=pace*lerpf(WALK_SPEED,6.3,run_blend)*dt
 # One step per half cycle. Preserve the support leg through a stop.
 if gait>0: stride=fposmod(stride+dx*side/stride_length(),1.0)
 else: stride=0.0
 return dx

var cam := Vector2(0,2.05)
var camera_lead:float=0.65
const REFUGE_UNIT:=84.0
var unit:=REFUGE_UNIT

func camera_height()->float:
 return 2.30

var foes: Array[Dictionary] = []
var fx: Array[Dictionary] = []
var practice := 0
var timers: Dictionary = {}
var strong := false
const PARRY_WINDOW:=0.14
const PARRY_MOTION:=0.27
const PARRY_COOLDOWN:=0.65
const PARRY_COST:=22
const STUN_TIME:=1.75
const DRAW_TIME:=0.42
var axe_out:=false
var guarding := false
var combo := 0
var hits := 0
var serial := 0
var status := ""
var panel := ""
var title := ""
var line := ""
var options: Array = []
var talker := 0
var speaker := 0
var focus := 0
var boxes: Array[Rect2] = []
var test_mode := false
var auto_move := 0

func _bind_direction(action:StringName,letter:Key,arrow:Key,button:JoyButton,axis_value:float)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 for code:Key in [letter,arrow]:
  var key:=InputEventKey.new()
  key.keycode=code
  InputMap.action_add_event(action,key)
 var pad:=InputEventJoypadButton.new()
 pad.button_index=button
 InputMap.action_add_event(action,pad)
 var axis:=InputEventJoypadMotion.new()
 axis.axis=JOY_AXIS_LEFT_X
 axis.axis_value=axis_value
 InputMap.action_add_event(action,axis)

func _ready() -> void:
 if not InputMap.has_action(&"pause_game"):
  InputMap.add_action(&"pause_game")
  var start:=InputEventJoypadButton.new()
  start.button_index=JOY_BUTTON_START
  InputMap.action_add_event(&"pause_game",start)
 _bind_direction(&"move_left",KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT,-1.0)
 _bind_direction(&"move_right",KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT,1.0)
 if not InputMap.has_action(TOGGLE_GAIT):
  InputMap.add_action(TOGGLE_GAIT)
  var control:=InputEventKey.new()
  control.keycode=KEY_CTRL
  InputMap.action_add_event(TOGGLE_GAIT,control)
  var stick:=InputEventJoypadButton.new()
  stick.button_index=JOY_BUTTON_LEFT_STICK
  InputMap.action_add_event(TOGGLE_GAIT,stick)
 var window:Window=get_window()
 if DisplayServer.get_name()!="headless" and window.mode==Window.MODE_WINDOWED and not window.is_embedded() and window.size==Vector2i(1280,720):
  var available:Rect2i=DisplayServer.screen_get_usable_rect(window.current_screen)
  var units:int=clampi(floori(minf(available.size.x/16.0,available.size.y/9.0)*0.95),80,240)
  window.size=Vector2i(16,9)*units
  window.position=available.get_center()-window.size/2
 Engine.physics_ticks_per_second=120
 if profile: upgrade(profile.look)
 if draft:
  upgrade(draft.look)
  if baseline: upgrade(baseline)
  for look:Array in previous_looks: upgrade(look)
 test_mode = "--verify" in OS.get_cmdline_user_args()
 if test_mode or not restore():
  spawn()
 if test_mode:
  call_deferred("verify")

func save_progress() -> void:
 if test_mode: return
 var cfg := ConfigFile.new()
 for key: String in ["hero","souls","weather","owned","outfit","female","profile"]:
  cfg.set_value("vigilia",key,get(key))
 cfg.save(SAVE)

func restore() -> bool:
 var cfg := ConfigFile.new()
 if cfg.load(SAVE)!=OK and cfg.load("user://ascension.cfg")!=OK: return false
 for key: String in ["hero","souls","weather","owned","outfit","female","profile"]:
  set(key,cfg.get_value("vigilia",key,get(key)))
 if profile: female=upgrade(profile.look)[0]==1
 spawn()
 return true

var focus_enemy:Dictionary={}
var locked:=false

func target_lock()->void:
 focus_enemy={}
 if not locked: return
 var best:=5.6
 for e:Dictionary in foes:
  if e.hp>0 and e.tile==tile and absf(e.x-x)<best:
   best=absf(e.x-x)
   focus_enemy=e
 if not focus_enemy.is_empty() and remaining("attack")+remaining("dash")==0:
  side=1 if focus_enemy.x>x else -1

func drink()->void:
 if parrying() or remaining("draw")>0: return
 if drinks>0 and life<max_life and grounded and remaining("heal")+remaining("attack")+remaining("dash")+remaining("flinch")+remaining("broken")==0:
  drinks-=1
  timers.heal=0.94
  timers.armed=0
  timers.buffer=0
  energy=minf(100,energy+item(hero,1)*8)
  timers.sip=0.64

func add_minion(kind:int,loc:int,start:float)->void:
 var hp:=12
 foes.append({"x":start,"base":start,"tile":loc,"kind":kind,"hp":hp,"max":hp,"side":-1,"cool":0.65,"clock":0.0,"stun":0.0,"guard":0.0,"opened":0.0,"last":-1,"flash":0.0,"fade":0.0,"spent":false,"lunge":0.0,"lift":0.0,"step":0,"lag":float(hp)})

func spawn()->void:
 axe_out=false
 rest_time=2.0
 settle()
 panel=""
 tile=0
 x=-1.53
 y=0.0
 vy=0
 side=1
 unit=REFUGE_UNIT
 cam=Vector2(x+0.9,y+camera_height())
 camera_lead=0.65
 grounded=true
 energy=100
 life=max_life
 drinks=3
 guarding=false
 practice=0
 hits=0
 timers.clear()
 fx.clear()
 focus_enemy={}
 foes.clear()
 add_minion(roster,0,-10.9)
 notify("←  Entrenamiento      ·      E  Conversar      ·      Tienda  →")

func remaining(key:String)->float:
 return timers.get(key,0.0)

func notify(text:String)->void:
 status=text
 timers.notice=1.8

func resident(slot:int)->int:
 # The active hero occupies the central spawn. Cayn stands by the entrance.
 return slot

func words(id:int)->Array:
 if id==5:
  return ["Al otro lado del puente hay una campana. De niños la tocábamos para avisar de que volvíamos a casa.", "¿Quién la toca ahora?", "¿Me acompañas?", "Ayer oí dos golpes. Mi hermana era la única que llamaba así.", "Claro. Déjame ir delante esta vez."]
 return Book.VOICES[str(id)]

func person()->int:
 for i:int in range(PEOPLE.size()):
  if i==hero and i!=0: continue
  if absf(x-PEOPLE[i])<1.49: return 5 if resident(i)==0 else FORMS[resident(i)]
 return 0

func hint()->String:
 if grounded and (absf(x-MERCHANT)<1.6 or person()): return ""
 if remaining("notice")>0: return status
 if x < -5: return "T    Cambiar rival      ·      E    Reiniciar práctica"
 return ""

func menu(kind:String,heading:String,body:String,choices:Array)->void:
 panel=kind
 focus=0
 title=heading
 line=body
 options=choices
 boxes.clear()

func transform_into(id:int)->void:
 axe_out=false
 rest_time=2.0
 settle()
 if person():
  x=-1.53
  side=1
 hero=id
 panel=""
 timers.clear()
 moving=0
 guarding=false
 focus_enemy={}
 pulse(x,y+1,Color.AQUAMARINE)
 notify("Ahora juegas como "+hero_name(hero))
 save_progress()

func conversation(id:int)->void:
 talker=id
 speaker=id
 var q:Array=words(id)
 if id==5 and hero==0:
  menu("chat",NAMES[id],q[0],[q[1],q[2],"Despedirme"])
  return
 menu("chat",NAMES[id],q[0],[q[1],q[2],"Volver a ser "+hero_name(0) if id==5 or FORMS[hero]==id else "Convertirme en "+NAMES[id]])

func interact()->void:
 if not grounded: return
 if absf(x-MERCHANT)<1.6:
  shop(0)
  return
 elif person(): conversation(person())
 elif x < -5:
  var before:=x
  spawn()
  x=before
  cam.x=x

func pause_game()->void:
 menu("pause","Refugio","A D   Mover      Espacio   Saltar      E   Interactuar      I   Inventario      H   Héroe\nJ   Combo      K   Fuerte      F   Desvío      Mayús   Esquivar      L   Fijar      Q   Curar\nC   Hacha      V   Clima      T   Rival      M   Mapa      F6   Probar HUD",["Continuar","Editar personaje" if profile else "Crear personaje"])

 options.append(tr("Cambiar hora"))

func close_pause_panel()->void:
 if panel=="day_phase":
  pause_game()
  focus=2
 else:
  panel=""

var answer:=0
func choose(n:int)->void:
 if n<0 or n>=options.size(): return
 match panel:
  "weather":
   weather=n
   panel=""
   save_progress()
  "inventory":
   var variant_id:=equipment_ids[n]
   if variant_id!=0 and not owned.has(stock(variant_id)): return
   outfit[str(hero)+"/"+str(slot)]=variant_id
   focus=n
   save_progress()
  "shop":
   var price:=cost(n)
   if not pay(price):
    line="Te faltan %d almas."%(price-souls)
    return
   owned[stock(n)]=true
   outfit[str(hero)+"/"+str(slot)]=n
   shop(slot)
   line="Ya es tuyo. Que te traiga de vuelta."
   save_progress()
  "chat":
   if n==2:
    if talker==5 and hero==0: panel=""; return
    transform_into(0 if talker==5 or FORMS[hero]==talker else FORMS.find(talker))
    return
   answer=n
   speaker=0
   menu("reply",hero_name(hero),options[n],["Continuar"])
  "reply":
   speaker=talker
   menu("answer",NAMES[talker],words(talker)[3+answer],["Otra pregunta","Nos vemos en el refugio."])
  "answer":
   if n==0: conversation(talker)
   else: panel=""
  "pause":
   if n==0: panel=""
   elif n==1: edit_profile()
   elif n==2:
    var labels:Array[String]=[]
    for i:int in range(DAY_PHASES.size()):
     labels.append("%02d:00   ·   %s"%[PHASE_HOURS[i],tr(DAY_PHASES[i])])
    menu("day_phase",tr("Cambiar hora"),"",labels)
    focus=day_phase()
  "day_phase":
   day_offset=PHASE_HOURS[n]*60.0-DAY_START-elapsed
   panel=""

static func store_tab(j:int)->Rect2:
 return Rect2(710+j*130,179,128,82)

func _unhandled_input(event:InputEvent)->void:
 if panel.is_empty() and event.is_action_pressed(&"pause_game"):
  pause_game()
  get_viewport().set_input_as_handled()
  return
 if event is InputEventJoypadButton and panel in ["pause","day_phase"]:
  if event.is_action_pressed(&"ui_down"): focus=(focus+1)%options.size()
  elif event.is_action_pressed(&"ui_up"): focus=posmod(focus-1,options.size())
  elif event.is_action_pressed(&"ui_accept"): choose(focus)
  elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause_game"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(TOGGLE_GAIT,false):
  running=not running
  if gait==0.0: run_blend=1.0 if running else 0.0
  get_viewport().set_input_as_handled()

func _input(event:InputEvent)->void:
 if panel=="map":
  if atlas.handle(event,x): panel=""
  return
 if panel=="creator":
  creator_input(event)
  return
 if event is InputEventMouseMotion or event is InputEventMouseButton:
  if panel.is_empty(): return
  var pos:Vector2=get_viewport().get_mouse_position()
  if panel in ["shop","inventory"] and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   for j:int in range(6):
    if store_tab(j).has_point(pos):
     shop(j,panel=="inventory")
     return
  for i:int in range(boxes.size()):
   if boxes[i].has_point(pos):
    focus=i
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: choose(i)
    return
 if not event is InputEventKey or not event.pressed or event.echo: return
 var key:int=event.keycode
 if key==KEY_F11:
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
  return
 if panel!="":
  if key==KEY_ESCAPE or key==KEY_P or (panel=="inventory" and key==KEY_I):
   close_pause_panel()
  elif panel=="shop" and hero==0 and profile.is_empty() and key==KEY_B:
   female=not female
   save_progress()
  elif panel in ["inventory","shop"] and key in [KEY_A,KEY_D]:
   shop(posmod(slot+(1 if key==KEY_D else -1),6),panel=="inventory")
  elif panel in ["inventory","shop"] and key in [KEY_LEFT,KEY_RIGHT]:
   focus=posmod(focus+(1 if key==KEY_RIGHT else -1),options.size())
  elif key==KEY_DOWN: focus=(focus+1)%options.size()
  elif key==KEY_UP: focus=posmod(focus-1,options.size())
  elif key in [KEY_SPACE,KEY_ENTER,KEY_E]: choose(focus)
  elif key>=KEY_1 and key<=KEY_4: choose(key-KEY_1)
  return
 if parrying() and key in [KEY_SPACE,KEY_UP,KEY_W,KEY_Q,KEY_J,KEY_K,KEY_SHIFT,KEY_C,KEY_H,KEY_E]: return
 match key:
  KEY_F6: vitals.toggle_preview()
  KEY_M:
   boxes.clear()
   atlas.open(x)
   panel="map"
  KEY_I: shop(slot,true)
  KEY_P,KEY_ESCAPE: pause_game()
  KEY_E: interact()
  KEY_V:
   menu("weather","El cielo del refugio","",CLIMATES.duplicate())
   focus=weather
  KEY_C: toggle_axe()
  KEY_H:
   transform_into((hero+1)%FORMS.size())
  KEY_T:
   roster=(roster+1)%5
   practice=0
   foes[0].kind=roster
   notify("Patio   ·   "+ENEMY[roster])
  KEY_SPACE,KEY_W,KEY_UP: timers.jump=0.15
  KEY_J:
   if remaining("attack")>0 and remaining("attack")<0.24:
    timers.buffer=0.26
    buffered_heavy=false
   else: attack(false)
  KEY_K:
   if hero==0 and remaining("attack")>0 and remaining("attack")<0.28:
    timers.buffer=0.31
    buffered_heavy=true
   else: attack(true)
  KEY_F: start_parry()
  KEY_L:
   locked=not locked
   notify("Fijación activada" if locked else "Cámara libre")
  KEY_Q: drink()
  KEY_SHIFT:
   if remaining("dash_cd")<=0 and remaining("attack")<0.17 and spend(22):
    timers.guard_raise=0
    timers.riposte=0
    timers.parry=0
    timers.dash=0.32
    timers.armed=0
    timers.buffer=0
    timers.dash_cd=0.55
    timers.attack=0
    timers.inv=maxf(remaining("inv"),0.26)
    if direction(): side=direction()

func direction()->int:
 if test_mode: return auto_move
 return int(Input.is_action_pressed(&"move_right"))-int(Input.is_action_pressed(&"move_left"))

func spend(cost:int)->bool:
 if remaining("flinch")>0 or energy<cost or remaining("broken")>0 or remaining("heal")>0: return false
 energy-=cost
 timers.rest_energy=0.52
 return true

func attack(big:bool)->void:
 if parrying() or remaining("attack")>0 or remaining("dash")>0 or not spend(34 if big else 16): return
 follow_attack=hero==0 and (remaining("armed")>0.31 or (axe_out and remaining("draw")<DRAW_TIME*0.62))
 timers.draw=0
 strong=big
 combo=0 if big else (combo%3+1 if remaining("chain")>0 else 1)
 serial+=1
 timers.chain=0.9
 timers.attack=0.82 if big else 0.48
 if hero==0 and not axe_out: timers.armed=timers.attack+0.63
 timers.buffer=0
 timers.parry=0
 timers.guard_raise=0
 timers.riposte=0

func phase()->float:
 return 1-remaining("attack")/(0.82 if strong else 0.48)

func pulse(px:float,py:float,color:Color,text:String="")->void:
 fx.append({"p":Vector2(px,py),"age":0.0,"duration":0.51,"color":color,"text":text,"value":0})

func collect(all:bool=false)->void:
 for i:int in range(fx.size()-1,-1,-1):
  var o:Dictionary=fx[i]
  if all or o.age>=o.duration:
   fx.remove_at(i)

func hurt(amount:int)->void:
 vitals.impact(amount)
 timers.sip=0
 timers.heal=0
 timers.buffer=0
 timers.parry=0
 timers.guard_raise=0
 timers.riposte=0
 timers.inv=0.92+item(hero,5)*0.045
 timers.flinch=0.32
 timers.armed=0
 timers.buffer=0
 timers.attack=0
 timers.shake=0.19
 hits=0
 pulse(x,y+1,Color.SALMON,"−"+str(amount))

func strike(e:Dictionary,damage:int)->void:
 hits=hits+1 if remaining("hits")>0 else 1
 timers.hits=1.42
 timers.freeze=0.084 if damage>=6 else (0.07 if strong else 0.04)
 timers.shake=0.21 if strong else 0.11
 practice+=mini(damage,e.hp)
 e.hp=maxi(0,e.hp-damage)
 e.flash=0.16
 pulse(e.x,0.0+1.4,Color.GOLD if damage>=5 else Color.WHITE,str(damage))
 if e.hp==0:
  e.fade=1.62

func update_enemy(e:Dictionary,dt:float)->void:
 if e.hp<=0:
  e.fade-=dt
  if e.fade<=0:
   e.hp=e.max
   e.lag=float(e.max)
   e.x=e.base
   e.clock=0.0
   e.cool=0.72
   e.stun=0.0
   e.dazed=0.0
   e.opened=0.0
   e.guard=0.0
  return
 e.flash=maxf(0,e.flash-dt)
 e.lag=maxf(e.hp,e.lag-dt*e.max*0.68)
 e.cool-=dt
 e.opened-=dt
 e.stun=maxf(0,e.stun-dt)
 e.dazed=maxf(0,e.get("dazed",0.0)-dt)
 e.guard=maxf(0,e.guard-0.42*dt)
 var dist:float=x-e.x
 var far:=absf(dist)
 var high:float=0.0
 var ready:bool=e.stun<=0 and far<2.6 and x < -8.0
 if e.stun>0: e.clock=0.0
 if e.clock<=0:
  e.side=1 if dist>0 else -1
  if ready and far<(3.4 if e.kind==3 else 2.48) and e.cool<=0:
   e.step+=1
   e.clock=0.001
   e.cool=1.94
   e.lunge=clampf(far-0.68,0,2.55 if e.kind==3 else 1.6)
   e.spent=false
  elif ready and far>0.92: e.x+=e.side*dt*(1.55 if e.kind==1 else 1.08)
  elif not ready and e.stun<=0: e.x=move_toward(e.x,e.base,dt)
 var fast:bool=e.kind==1 or (e.kind!=2 and e.step%2==0)
 if e.clock>0:
  var old:float=e.clock
  e.clock+=dt*(0.68 if e.kind==2 and e.clock<0.44 else (1.28 if fast else 1.0))
  e.x+=e.side*e.lunge*(smoothstep(0.34,0.88,e.clock)-smoothstep(0.34,0.88,old))
  if e.clock>1.16: e.clock=0.0
 var leap:=clampf((e.clock-0.34)/0.54,0,1)
 e.lift=leap*(1-leap)*(0.66 if fast else 3.64)
 var left:=-12.4
 var right:=-9.2
 e.x=clampf(e.x,left,right)
 dist=x-e.x
 if absf(high+e.lift-y)>1.65: return
 if phase()>(0.43 if strong else 0.345) and phase()<0.65 and e.last!=serial and -dist*side > -0.36 and absf(dist)<(2.36 if strong else 2.06):
  e.last=serial
  var back:bool=e.clock>0.72 and dist*e.side< -0.24 and strong
  var crit:bool=back or e.opened>0 or remaining("perfect")>0
  timers.perfect=0
  e.guard+=5.0 if strong else (3.0 if combo==3 else 1.6)
  if e.guard>=5:
   e.stun=maxf(e.stun,0.95)
   e.opened=0.95
   e.guard=0.0
  elif e.clock<0.26: e.stun=maxf(e.stun,0.16)
  if crit:
   energy=minf(100,energy+14)
   timers.rest_energy=0.12
   e.opened=0.0
   notify("Golpe por la espalda" if back else "Contraataque crítico")
  e.x=clampf(e.x+side*(0.42 if strong else 0.16),left,right)
  var damage:=4 if strong else (3 if combo==3 else 2)
  strike(e,damage+weapon_damage()+(item(hero,4) if combo==3 and not strong else 0)+4*int(crit)+int(not grounded and vy<0))
 if e.hp==0 or e.stun>0 or e.spent or e.clock<0.655 or e.clock>0.9 or dist*e.side < -0.24 or absf(dist)>1.48 or absf(y-high-e.lift)>1.26: return
 if remaining("dash")>0 and remaining("inv")>0:
  e.spent=true
  timers.perfect=0.74
  timers.slow=0.22
  energy=minf(100,energy+24)
  notify("Esquiva perfecta")
 elif remaining("inv")<=0:
  e.spent=true
  if remaining("parry")>0 and dist*side<=0.15:
   deflect()
   e.stun=STUN_TIME
   e.dazed=STUN_TIME
   e.opened=STUN_TIME
   e.guard=0.0
   e.lift=0.0
   e.clock=0.0
   notify("Desvío perfecto   ·   Contraataca")
  else: hurt(3 if e.kind==2 else 2)

func _physics_process(dt:float)->void:
 if panel!="": return
 if remaining("freeze")>0:
  timers.freeze-=dt
  return
 if remaining("slow")>0: dt*=0.5
 elapsed+=dt
 var sipping:=remaining("sip")>0
 for k:String in timers.keys(): timers[k]=maxf(0,timers[k]-dt)
 for o:Dictionary in fx: o.age+=dt
 collect()
 if sipping and remaining("sip")==0:
  var healed:=mini(max_life-life,50)
  life+=healed
  timers.sip=0
  pulse(x,y+1,Color.AQUAMARINE,"+%d HP"%healed)
 if remaining("buffer")>0:
  var link:=hero==0 and not strong and phase()>=0.76
  if link or remaining("attack")<=0:
   var tail:=remaining("attack")
   timers.attack=0
   attack(buffered_heavy)
   if remaining("attack")==0: timers.attack=tail

 guarding=remaining("parry")>0
 if remaining("rest_energy")+remaining("attack")+remaining("broken")<=0:
  energy=minf(100,energy+dt*(35+item(hero,3)*2))
 moving=0 if parrying() or remaining("broken")+remaining("heal")>0 else direction()
 if not parrying(): target_lock()
 if moving and focus_enemy.is_empty() and remaining("attack")+remaining("dash")<=0 and (not grounded or guarding or pace*moving>=0): side=moving
 if grounded: timers.coyote=0.1
 if not parrying() and remaining("attack")+remaining("heal")+remaining("broken")+remaining("flinch")+remaining("dash")==0 and remaining("jump")>0 and remaining("coyote")>0:
  vy=9.9
  grounded=false
  timers.coyote=0
  timers.jump=0
 var dx:=travel_step(dt)
 x=clampf(x+dx,atlas.bounds().x,atlas.bounds().y)
 atlas.update_arrival(x,dt)

 var was:=grounded
 vy-=(29.0 if vy<0 else 23.0)*dt
 y+=vy*dt
 grounded=false
 grounded=y<=0
 if grounded:
  air_time=0
  if not was: contact_arc=clampf((9.9-vy)/19.8,0,1)
  y=0.0
  vy=0
  if not was:
   timers.land=0.18
   stride=0.0
   gait=absf(pace)
 else:
  air_time+=dt
 var close:=false
 for e:Dictionary in foes:

  update_enemy(e,dt)
  if panel!="": return
  if e.hp>0:
   if absf(e.x-x)<3.3: close=true
 var idle_now:=grounded and not moving and gait==0 and not guarding and focus_enemy.is_empty()
 if idle_now and not close and remaining("attack")+remaining("dash")+remaining("flinch")+remaining("guard_raise")+remaining("heal")==0:
  rest_time+=dt
 else: rest_time=0.0
 var lead_target:float=side*0.65+(0.0 if close else lerpf(0.36,1.13,run_blend)*pace)
 camera_lead=lerpf(camera_lead,lead_target,1.0-exp(-6.5*dt))
 var aim:float=x+camera_lead
 if not focus_enemy.is_empty(): aim=lerpf(x,focus_enemy.x,0.42)
 cam.x=lerpf(cam.x,clampf(aim,-6.0,13.0),1-exp(-6.2*dt))
 var rise:float=maxf(0.0,y-0.18)*0.37
 cam.y=lerpf(cam.y,camera_height()+rise,1-exp(-4.4*dt))
 unit=REFUGE_UNIT

func verify()->void:
 var original_time:float=elapsed
 var original_panel:String=panel
 for minute:int in [300,480,720,900,1200]:
  elapsed=minute-DAY_START+DAY_LENGTH
  assert(day_phase()==[300,480,720,900,1200].find(minute))
 elapsed=DAY_LENGTH-DAY_START
 panel="map"
 _physics_process(1.0)
 assert(day_minutes()==0.0 and day_phase()==4)
 panel=original_panel
 elapsed=original_time
 for i:int in range(DAY_PHASES.size()):
  pause_game()
  choose(2)
  assert(panel=="day_phase" and focus==day_phase())
  choose(i)
  assert(panel.is_empty() and day_phase()==i and elapsed==original_time)
 pause_game()
 choose(2)
 close_pause_panel()
 assert(panel=="pause" and focus==2 and day_phase()==4)
 day_offset=0.0
 panel=original_panel
 var toggle:=InputEventKey.new()
 toggle.keycode=KEY_CTRL
 toggle.pressed=true
 toggle.ctrl_pressed=true
 assert(running)
 _unhandled_input(toggle)
 assert(not running)
 toggle.echo=true
 _unhandled_input(toggle)
 assert(not running)
 for hz:int in [60,120]:
  settle()
  moving=1
  for tick:int in range(hz): travel_step(1.0/hz)
  var start_phase:float=stride
  var distance:float=0.0
  for tick:int in range(hz): distance+=travel_step(1.0/hz)
  assert(is_equal_approx(distance,WALK_SPEED))
  assert(absf(stride-fposmod(start_phase+distance/CYCLE,1.0))<0.0001)
  moving=0
  for tick:int in range(hz): travel_step(1.0/hz)
  assert(pace==0.0 and gait==0.0 and stride==0.0)
 var stick:=InputEventJoypadButton.new()
 stick.button_index=JOY_BUTTON_LEFT_STICK
 stick.pressed=true
 _unhandled_input(stick)
 assert(running)
 moving=1
 for tick:int in range(120): travel_step(1.0/120.0)
 assert(is_equal_approx(travel_step(1.0/120.0)*120.0,6.3))
 moving=0
 settle()
 var key:=InputEventKey.new()
 key.pressed=true
 key.keycode=KEY_F6
 _input(key)
 assert(vitals.demo==0)
 for i:int in range(420):
  vitals.advance(1.0/60,1,1)
  if i==70: assert(vitals.hit>0 and vitals.trail>vitals.hp)
  if i==155: assert(vitals.hp<0.2 and vitals.stamina<0.15)
  if i==259: assert(vitals.heal>0 and vitals.hp>0.5)
 assert(vitals.demo<0 and vitals.hp>0.99 and life==100 and energy==100)
 vitals.impact(2)
 vitals.advance(0.1,1,1)
 assert(vitals.hp<0.9 and life==100)
 vitals.advance(1.6,1,1)
 assert(vitals.hp>0.99)
 _input(key)
 _input(key)
 assert(vitals.demo<0)
 print("PASS HUD animado, daño temporal, recuperación y F6")
 key.keycode=KEY_M
 _input(key)
 assert(panel=="map" and life==100)
 await get_tree().process_frame
 var click:=InputEventMouseButton.new()
 click.position=Vector2(atlas.screen_x(MERCHANT),430)
 click.button_index=MOUSE_BUTTON_LEFT
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(is_equal_approx(atlas.pins[atlas.region],MERCHANT))
 atlas.magnify(4,800)
 atlas.pan(MERCHANT)
 assert(is_equal_approx(atlas.world_x(Atlas.PLAN.end.x),atlas.bounds().y))
 await get_tree().process_frame
 atlas.pan(-12)
 assert(is_equal_approx(atlas.world_x(Atlas.PLAN.position.x),atlas.bounds().x))
 await get_tree().process_frame
 atlas.magnify(0.25,800)
 _input(key)
 assert(panel=="")
 atlas.update_arrival(x,0.01)
 assert(atlas.arrival_time==0)
 atlas.update_arrival(MERCHANT,0.01)
 assert(atlas.arrival_time==Atlas.MESSAGE_DURATION and not atlas.pins.has(atlas.region))
 atlas.update_arrival(MERCHANT,3.0)
 assert(atlas.arrival_time==0)
 atlas.update_arrival(x,0.01)
 atlas.update_arrival(MERCHANT,0.01)
 assert(atlas.arrival_time==0)
 await get_tree().process_frame
 _input(key)
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(atlas.pins.has(atlas.region))
 click.button_index=MOUSE_BUTTON_RIGHT
 click.pressed=true
 _input(click)
 assert(atlas.pins.is_empty() and atlas.arrival_time==0)
 print("PASS Aviso de llegada")
 _input(key)
 print("PASS Atlas, zoom, límites, destino y HUD")
 transform_into(1)
 shop(0)
 choose(3)
 shop(0,true)
 assert(equipment_ids==[0,3] and focus==1)
 key.keycode=KEY_LEFT
 _input(key)
 assert(focus==0)
 key.keycode=KEY_RIGHT
 _input(key)
 key.keycode=KEY_E
 _input(key)
 assert(item(1,0)==3)
 key.keycode=KEY_D
 _input(key)
 assert(slot==1 and equipment_ids==[0])
 key.keycode=KEY_A
 _input(key)
 assert(slot==0 and focus==1)
 panel=""
 print("PASS Equipo, pestañas y variantes filtradas")
 for id:int in range(5):
  transform_into(id)
  await get_tree().process_frame
  for category:int in range(6):
   shop(category)
   assert(panel=="shop")
   choose(1)
   await get_tree().process_frame
   shop(category,true)
   assert(panel=="inventory" and item(id,category)==1)
   await get_tree().process_frame
  panel=""
  auto_move=1
  _physics_process(0.05)
  await get_tree().process_frame
  auto_move=0
  attack(false)
  await get_tree().process_frame
  panel=""
 spawn()
 for i:int in range(5):
  x=PEOPLE[i]
  if person():
   await get_tree().process_frame
   assert(hint().is_empty())
   interact()
   await get_tree().process_frame
   assert(panel=="chat")
   choose(0)
   choose(0)
   assert(panel=="answer")
   choose(1)
 x=MERCHANT
 await get_tree().process_frame
 assert(hint().is_empty())
 interact()
 assert(panel=="shop")
 spawn()
 assert(foes.size()==1)
 for i:int in range(120): _physics_process(1.0/120)
 cam.x=-6
 for rival:int in range(5):
  foes[0].kind=rival
  for t:float in [0.0,0.1,0.42,0.75]:
   foes[0].clock=t
   await get_tree().process_frame
 cam.x=13
 await get_tree().process_frame
 for i:int in range(CLIMATES.size()):
  menu("weather","El cielo del refugio","",CLIMATES.duplicate())
  focus=i
  await get_tree().process_frame
  choose(i)
  assert(weather==i)
 pause_game()
 await get_tree().process_frame
 choose(2)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(boxes.size()==DAY_PHASES.size())
 close_pause_panel()
 choose(1)
 assert(panel=="creator")
 for i:int in range(PAGES.size()):
  select_page(i)
  await get_tree().process_frame
 select_page(0)
 var stage:=get_node("Stage")
 stage.open_skin_dialog()
 await get_tree().process_frame
 stage.close_skin_dialog(false)
 print("PASS Pausa, clima, editor y selector de piel")
 print("PASS Refugio")
 get_tree().quit()

var weather:=0
var owned:Dictionary={}
var outfit:Dictionary={}
var slot:=0
const CLIMATES:=["Natural","Lluvia","Brisa","Vendaval","Nieve","Ascuas","Hielo","Galaxia"]
const SLOTS:=["Arma","Capucha","Coraza","Pantalón","Guantes","Botas"]
const WEAPONS:=["Hacha","Espadón","Cetro lunar","Báculo","Vara de hueso"]
const BOONS:=["Potencia de ataque","Energía al beber","Aguante al desviar","Recuperación de energía","Daño del tercer golpe","Inmunidad tras recibir daño"]

func item(id:int,s:int)->int:
 return int(outfit.get(str(id)+"/"+str(s),0))

func weapon_damage()->int:
 return maxi(0,item(hero,0)-1)

func stock(n:int)->String:
 return "%d/%d/%d"%[hero,slot,n]

func cost(n:int)->int:
 return 0 if owned.has(stock(n)) else [0,0,45,95][n]

# Focus is a visible row. Item IDs stay stable when unowned rows are hidden.
var equipment_ids:Array[int]=[]

func shop(s:int,inventory:bool=false)->void:
 slot=s
 var choices:Array[String]=[]
 equipment_ids.clear()
 for i:int in range(4):
  if inventory and i!=0 and not owned.has(stock(i)): continue
  equipment_ids.append(i)
  var label:String=["Original","Carmesí","Escarcha","Amatista"][i]
  var state:="Equipado" if item(hero,s)==i else ("%d almas"%cost(i) if not unlimited_souls and cost(i)>0 else "Equipar")
  choices.append(label+"     ·     "+state)
 if inventory:
  menu("inventory","Inventario","",choices)
 else:
  menu("shop","Osario","¿Qué buscas? Mi espalda agradecerá cualquier venta.",choices)
 focus=maxi(0,equipment_ids.find(item(hero,s)))

# One appearance slot. Indices correspond to the selectors below.
const PAGES:=["Base","Cuerpo","Cabello","Rostro","Barba","Marcas","Linaje"]
const FIELDS:=[[0,1,13,3],[14,15,16,17,18,19],[4,5,12,25],[6,7,8,20,21,22],[10,11],[9,23,24],[26,30,31]]
const LABELS:=["Sexo","Complexión","Estatura","Piel","Peinado","Color","Ojos","Iris","Cejas","Diseño","Estilo","Color","Tono de cejas","Altura","Pecho","Cintura","Glúteos","Brazos","Muslos","Definición","Mandíbula","Nariz","Tamaño de ojos","Pigmento","Intensidad","Mechas","Linaje","","","","Orejas","Cuernos"]
const HAIR:=["802222","201c24","51332b","99502b","dca65e","f3dfb2","b9bdcc","e0edfa","364877","683a74","32615b"]
const VALUES:=[
 ["Masculino","Femenino"],["Atlética","Esbelta","Media","Robusta"],["Media","Baja","Alta"],
 ["fffefa","ffe5ce","efc39d","d29470","ac7154","805345","5c3933"],
 ["Ondas","Degradado","Coleta","Melena","Recogido","Coleta larga","Ondas largas","Corte alto","Calvo","Rapado","Cresta"],HAIR,
 ["Naturales","Almendrados","Abiertos"],["614332","7caeee","5ecca1","ffbf53","a492fa","e54b43","cceaff"],
 ["Naturales","Rectas","Angulares","Pobladas"],["Ninguna","Ceja","Mejilla","Doble","Banda de guerra","Ceniza","Pecas","Lunares","Cruz","Lágrimas","Constelación","Media luna","Diamante","Garras","Eclipse","Tríada","Rayo"],
 ["Sin barba","Perilla","Bigote","Recortada","Larga","Bigote y perilla","Barba media","Barba tupida","Sombra","Candado","Patillas","Punta"],HAIR,HAIR,
 [],[],[],[],[],[],[],[],[],[],["752825","c3423d","282535","ebdab9","456a94","749688","87517f","e39845"],[],[],["Humano","Elfo","Goblin","Demonio","Elfo lunar","Orco"],[],[],[],["Humanas","Élficas","Goblin","Infernales","Largas","Orcas"],["Ninguno","Curvos","Estriados","Marfil"]]
const LIMITS:={13:[150,205],14:[0,100],15:[0,100],16:[0,100],17:[0,100],18:[0,100],19:[0,100],20:[0,100],21:[0,100],22:[0,100],24:[0,100],25:[0,100],27:[0,255],28:[0,255],29:[0,255]}
const PALETTES:=[3,5,7,11,12,23]
var profile:Dictionary={}
const BASE_LOOK:=[0,0,0,0,0,2,0,2,0,0,0,2,2,175,50,50,50,50,50,50,50,50,50,0,80,0,0,255,209,171,0,0]
var draft:Dictionary={}
const DESIGN_NAMES:=["Bruma","Ascua","Noche","Alba","Umbral","Acero"]
# Hair, dye, iris, marking, height, chest, waist, hip, arms, thighs, definition.
const STYLE_LINEAGE:=[4,3,0,0,1,5]
const DESIGNS:=[
 [2,7,5,4,190,84,48,57,88,68,95],
 [0,0,3,3,178,65,41,58,66,74,78],
 [3,1,4,9,167,42,37,41,24,36,37],
 [5,5,1,6,171,61,42,63,38,53,52],
 [6,9,6,10,183,47,38,54,49,56,61],
 [1,6,2,2,196,74,69,67,81,76,88]]
var mirror_preview:=false
func apply_design(i:int,record:bool=true)->void:
 if record: remember()
 var ids:=[4,5,7,9,13,14,15,16,17,18,19]
 for j:int in range(ids.size()): draft.look[ids[j]]=DESIGNS[i][j]
 draft.look[1]=[0,0,1,2,2,3][i]
 draft.look[10]=0 if draft.look[0] else [4,1,0,0,2,3][i]
 draft.look[11]=draft.look[5]
 draft.look[12]=1 if i==0 else draft.look[5]
 draft.look[23]=[1,0,4,0,3,2][i]
 draft.look[24]=80
 draft.look[25]=15
 draft.look[26]=STYLE_LINEAGE[i]
 lineage_changed()
 # Silhouette, facial structure and hair highlights for each portrait.
 var variants:Array=[
  [[186,72,48,53,75,64,78,66,56,46,24],[180,59,46,56,62,64,69,57,51,48,26]],
  [[179,62,43,51,66,64,75,57,53,49,21],[172,54,41,57,53,59,69,48,46,53,24]],
  [],[],
  [[181,50,43,48,45,48,49,44,52,54,32],[178,52,43,55,43,51,50,42,49,56,30]],
  [[193,74,63,59,81,73,83,72,59,45,18],[184,65,56,62,72,70,80,61,55,47,19]]]
 if variants[i]:
  var values:Array=variants[i][draft.look[0]]
  for j:int in range(10): draft.look[13+j]=values[j]
  draft.look[25]=values[10]
  draft.look[8]=[3,2,0,0,1,2][i]
  draft.look[6]=[0,1,0,0,2,1][i]
 else:
  for k:int in [6,8,20,21,22]: draft.look[k]=BASE_LOOK[k]

const RULER:=Rect2(24,32,184,706)
var ruler_drag:=false

func ruler_value(y_pos:float)->void:
 draft.look[13]=clampi(roundi((738-y_pos)*175/576),150,205)

var dragging:=-1
var bare_preview:=false
var baseline:Array=[]
var previous_looks:Array=[]

const SKIN_SWATCHES:=["ffd1ab","f4b994","d59370","ad6a4b","855039","573426","392220"]
static func set_skin(a:Array,hex:String)->void:
 var c:=Color(hex)
 a[27]=c.r8
 a[28]=c.g8
 a[29]=c.b8

static func complexion(a:Array)->Color:
 return Color8(a[27],a[28],a[29])

func lineage_changed()->void:
 var a:Array=draft.look
 var id:int=a[26]
 a[30]=[0,1,2,3,4,5][id]
 a[31]=1 if id==3 else 0
 set_skin(a,[SKIN_SWATCHES[a[3]],"eab996","84af5b","bc4842","9599d5","66856c"][id])

static func upgrade(a:Array)->Array:
 var legacy:=a.size()<32
 if a.size()==12: a.append(a[5])
 if a.size()==13: a.append([175,165,182][a[2]])
 while a.size()<BASE_LOOK.size(): a.append(BASE_LOOK[a.size()])
 if a[4]==11: a[4]=2 # Retired half ponytail.
 if legacy: set_skin(a,SKIN_SWATCHES[a[3]])
 return a

func remember()->void:
 if previous_looks.size()>0 and previous_looks.back()==draft.look: return
 previous_looks.append(draft.look.duplicate())
 if previous_looks.size()>64: previous_looks.pop_front()

func slide_value(k:int,x_pos:float)->void:
 var lim:Array=LIMITS[k]
 draft.look[k]=roundi(lerpf(lim[0],lim[1],clampf((x_pos-959)/414,0,1)))

func roll_look()->void:
 remember()
 for k:int in range(VALUES.size()):
  if LIMITS.has(k):
   draft.look[k]=randi_range(LIMITS[k][0],LIMITS[k][1])
  else: draft.look[k]=randi_range(0,VALUES[k].size()-1)
 lineage_changed()
 draft.look[12]=draft.look[5]
 if draft.look[0]==1: draft.look[10]=0
 dragging=-1

var page:=0
var row:=0
var typing:=false
var select_name:=false
var closeup:=false
var missing_name:=false

func hero_name(id:int)->String:
 return profile.label if id==0 and not profile.is_empty() else NAMES[FORMS[id]]

func edit_profile()->void:
 draft=profile.duplicate(true) if profile else {"label":"","look":BASE_LOOK.duplicate()}
 upgrade(draft.look)
 if not profile:
  draft.look[0]=int(female)
  apply_design(2+draft.look[0])
 baseline=draft.look.duplicate()
 previous_looks.clear()
 bare_preview=false
 mirror_preview=false
 dragging=-1
 panel="creator"
 boxes.clear()
 page=0
 row=0
 typing=false
 missing_name=false
 closeup=false

func commit_profile()->void:
 draft.label=draft.label.strip_edges()
 if draft.label.is_empty():
  typing=true
  missing_name=true
  return
 profile=draft.duplicate(true)
 female=profile.look[0]==1
 if hero!=0:
  hero=0
  axe_out=false
 panel=""
 save_progress()
 notify("Perfil guardado  ·  "+profile.label)

func select_page(j:int)->void:
 page=posmod(j,PAGES.size())
 row=0
 dragging=-1
 closeup=page>=2
 typing=false

func adjust_feature(step:int)->void:
 var k:int=FIELDS[page][row]
 remember()
 if LIMITS.has(k):
  draft.look[k]=clampi(draft.look[k]+step,LIMITS[k][0],LIMITS[k][1])
  return
 draft.look[k]=posmod(draft.look[k]+step,VALUES[k].size())
 if k==0:
  apply_design(2+draft.look[0],false)
 if k==26: lineage_changed()
 if k==3: set_skin(draft.look,SKIN_SWATCHES[draft.look[3]])

static func gallery(tab:int)->Rect2:
 if tab==0: return Rect2(713,596,780,126)
 return Rect2(713,456,780,266) if tab==4 else Rect2(713,572,780,150)

static func gallery_count(tab:int)->int:
 return DESIGN_NAMES.size() if tab==0 else VALUES[4 if tab==2 else 10].size()

static func gallery_cell(tab:int,i:int)->Rect2:
 var area:=gallery(tab)
 var h:=area.size.y/(1 if tab==0 else 2)
 var w:=area.size.x/mini(6,gallery_count(tab)-6*(i/6))
 return Rect2(area.position+Vector2(w*(i%6),h*(i/6)),Vector2(w-4,h-5))

static func skin_chip(tab:int)->Rect2:
 if tab==0: return Rect2(1300,493,191,70)
 return Rect2()

func creator_input(event:InputEvent)->void:
 var stage:=get_node("Stage")
 if stage.skin_dialog:
  if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
   stage.close_skin_dialog(false)
   get_viewport().set_input_as_handled()
  return
 upgrade(draft.look)
 if event is InputEventMouseMotion and dragging>=0:
  if event.button_mask&MOUSE_BUTTON_MASK_LEFT:
   var pointer:=get_viewport().get_mouse_position()
   if ruler_drag: ruler_value(pointer.y)
   else: slide_value(dragging,pointer.x)
  else: dragging=-1
  return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  dragging=-1
  ruler_drag=false
  if not event.pressed: return
  var p:Vector2=event.position
  if skin_chip(page).has_point(p):
   typing=false
   select_name=false
   stage.open_skin_dialog()
   get_viewport().set_input_as_handled()
   return
  typing=Rect2(713,121,781,54).has_point(p)
  select_name=false
  if typing: return
  if not closeup and RULER.has_point(p):
   remember()
   dragging=13
   ruler_drag=true
   ruler_value(p.y)
   return
  if Rect2(206,844,300,48).has_point(p): mirror_preview=not mirror_preview
  if page in [0,2,4] and gallery(page).has_point(p):
   for i:int in range(gallery_count(page)):
    if not gallery_cell(page,i).has_point(p): continue
    if page==0: apply_design(i)
    else:
     remember()
     draft.look[4 if page==2 else 10]=i
    return
  if Rect2(85,780,360,56).has_point(p): closeup=p.x>=265
  if Rect2(455,780,170,56).has_point(p): bare_preview=not bare_preview; closeup=false
  if Rect2(713,196,780,56).has_point(p): select_page(int((p.x-713)*7/780))
  if Rect2(713,756,155,56).has_point(p): pause_game()
  if Rect2(880,756,155,56).has_point(p): roll_look()
  if Rect2(1047,756,155,56).has_point(p):
   if previous_looks: draft.look=previous_looks.pop_back()
  if Rect2(1214,756,280,56).has_point(p): commit_profile()
  if Rect2(1340,55,154,50).has_point(p):
   remember()
   draft.look=baseline.duplicate()
  for i:int in range(FIELDS[page].size()):
   if Rect2(713,270+i*75,780,70).has_point(p):
    row=i
    var k:int=FIELDS[page][i]
    if k in PALETTES:
     var j:=roundi((p.x-965)/48)
     if j>=0 and j<VALUES[k].size():
      remember()
      draft.look[k]=j
      if k==3: set_skin(draft.look,SKIN_SWATCHES[j])
    elif LIMITS.has(k):
     if p.x>=935:
      remember()
      dragging=k
      slide_value(k,p.x)
    else: adjust_feature(-1 if p.x<1210 else 1)
  return
 if not event is InputEventKey or not event.pressed: return
 var key:int=event.keycode
 if event.echo and key not in [KEY_BACKSPACE,KEY_LEFT,KEY_RIGHT]: return
 if typing:
  if key in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE,KEY_TAB]: typing=false; select_name=false
  elif key==KEY_A and (event.ctrl_pressed or event.meta_pressed): select_name=true
  elif key==KEY_BACKSPACE:
   draft.label="" if select_name else draft.label.left(-1)
   select_name=false
  elif event.unicode>=32 and not event.ctrl_pressed and not event.meta_pressed:
   if select_name: draft.label=""
   select_name=false
   if draft.label.length()<16: draft.label+=String.chr(event.unicode)
  missing_name=false
  return
 match key:
  KEY_N:
   typing=true
   select_name=true
  KEY_ESCAPE: pause_game()
  KEY_Q: select_page(page-1)
  KEY_E,KEY_TAB: select_page(page+1)
  KEY_UP,KEY_DOWN: row=posmod(row+(1 if key==KEY_DOWN else -1),FIELDS[page].size())
  KEY_A,KEY_LEFT: adjust_feature(-1)
  KEY_D,KEY_RIGHT: adjust_feature(1)
  KEY_R: mirror_preview=not mirror_preview
  KEY_Z:
   if event.ctrl_pressed or event.meta_pressed:
    if previous_looks: draft.look=previous_looks.pop_back()
   else: closeup=not closeup
  KEY_ENTER,KEY_KP_ENTER: commit_profile()

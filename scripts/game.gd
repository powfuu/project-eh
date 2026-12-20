extends Node
const Book = preload("res://scripts/content.gd")
const SAVE := "user://refugio.cfg"
const NAMES := ["Errante","La Enmascarada","Eva","Sélene","Nara","Cayn"]
const ENEMY := ["Ratero de la cripta","Homúnculo","Viuda del velo","Verdugo de hierro","Devorador de escarcha","Caballero del ocaso","Serafín caído","Rey de las cenizas"]
const RANKS := ["F","C","B","A","A+","S","S+","S++"]
const ENEMY_HP := [7,12,16,22,28,36,46,60]
const ENEMY_POWER := [1,2,3,5,6,8,10,12]
const ENEMY_HEIGHT := [1.72,2.38,2.26,2.65,2.57,2.62,2.82,2.93]
const LOCK_RANGE := 10.0
const FORMS:=[0,2,3,4,1]
const Atlas=preload("res://scripts/world_map.gd")
const PEOPLE:=Atlas.REFUGE.people
const MERCHANT:=Atlas.REFUGE.merchant
var atlas:=Atlas.new()
var vitals:=preload("res://scripts/vital_motion.gd").new()
var hero := 0
const START_SOULS:=90000
const PAGES_BAG:=["Inventario","Bendiciones","Stats"]
const ATTRIBUTES:=["Vitalidad","Fuerza","Destreza","Inteligencia","Resistencia"]
const EFFECTS:=["Vida máxima","Daño adicional del golpe fuerte","Energía recuperada por segundo","Curación por bebida","Energía máxima"]
const STAT_CAP:=99
const LEVEL_BUTTON:=Rect2(988,745,578,62)
var souls:int=START_SOULS
var ranks:=PackedInt32Array([0,0,0,0,0])
var bag_page:int=0
var stat_cursor:int=0
var pending_ranks:PackedInt32Array=ranks.duplicate()
var preview_steps:int=0
var preview_cost:int=0
var item_hint:bool=false
var reviewing:bool=false
var save_failed:bool=false

func level()->int:
 var total:int=1
 for rank:int in ranks: total+=rank
 return total

func level_price(offset:int=0)->int:
 var n:int=level()-1+offset
 return 700+45*n+5*n*n+floori(n*n*n*.02)

func guard_bonus(extra:int=0)->int:
 return 2*mini(STAT_CAP,ranks[1]+extra)

func effect(index:int,extra:int=0)->int:
 var rank:int=mini(STAT_CAP,ranks[index]+extra)
 var power:int=mini(rank,30)*2+maxi(0,rank-30)
 match index:
  0: return 100+power*2
  1: return ceili(power/6.0)
  2: return 35+rank+item(hero,3)*2+2*arm_points().w
  3: return 50+power
  4: return 100+power
 return 0

func set_bag_page(page:int)->void:
 bag_page=posmod(page,PAGES_BAG.size())
 item_hint=false
 pending_ranks.fill(0)
 preview_steps=0
 preview_cost=0
 reviewing=false
 save_failed=false
 boxes.clear()

static func bag_tab(index:int)->Rect2:
 return Rect2(975+index*136,4,134,42)

static func stat_row(index:int)->Rect2:
 return Rect2(988,155+index*79,578,73)

static func stat_step(index:int,step:int)->Rect2:
 return Rect2(stat_row(index).position+Vector2(374 if step<0 else 530,13),Vector2(46,46))

func preview_rank(index:int,step:int)->void:
 if not seated or panel!="camp_stats": return
 stat_cursor=index
 reviewing=false
 save_failed=false
 if step>0 and ranks[index]+pending_ranks[index]<STAT_CAP:
  var next_price:int=level_price(preview_steps)
  if seated and preview_cost+next_price>souls: return
  preview_cost+=next_price
  preview_steps+=1
  pending_ranks[index]+=1
 elif step<0 and pending_ranks[index]>0:
  pending_ranks[index]-=1
  preview_steps-=1
  preview_cost-=level_price(preview_steps)

func confirm_level()->void:
 if not seated or panel!="camp_stats": return
 if preview_steps==0: preview_rank(stat_cursor,1)
 if preview_steps==0 or souls<preview_cost: return
 if not reviewing:
  reviewing=true
  save_failed=false
  return
 reviewing=false
 if not pay(preview_cost): return
 for i:int in range(ranks.size()): ranks[i]+=pending_ranks[i]
 save_failed=save_progress()!=OK
 if save_failed:
  for i:int in range(ranks.size()): ranks[i]-=pending_ranks[i]
  souls+=preview_cost
  return
 var previous:int=max_life
 max_life=effect(0)
 life+=max_life-previous
 set_bag_page(2)

var female:=false

func balance()->String:
 return str(souls)

func pay(price:int)->bool:
 if price<0 or souls<price: return false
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

const PHASE_STARTS := [300.0,480.0,720.0,900.0,1200.0]

func day_phase()->int:
 var minutes:float=day_minutes()
 for i:int in range(PHASE_STARTS.size()-1,-1,-1):
  if minutes>=PHASE_STARTS[i]: return i
 return PHASE_STARTS.size()-1

func phase_progress(phase:int)->float:
 var start:float=PHASE_STARTS[phase]
 var finish:float=PHASE_STARTS[(phase+1)%PHASE_STARTS.size()]
 return fposmod(day_minutes()-start,DAY_LENGTH)/fposmod(finish-start,DAY_LENGTH)

const CYCLE:=2.08
const WALK_SPEED:=CYCLE*192.0/120.0
const RUN_SPEED:=8.40
const RUN_CYCLE:=3.50
const TOGGLE_GAIT:=&"toggle_gait"
var running:bool=false
var run_blend:float=0.0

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
 energy=minf(effect(4),energy+item(hero,2))
 pulse(x,y+1,Color.AQUAMARINE)

func settle()->void:
 push_time=0
 air_time=0
 pace=0
 gait=0
 stride=0

# Ground travel and its animation start on the same physics tick.
func stride_visible()->bool:
 return gait>=0.8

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
 # A released direction cancels the grounded step before another tap.
 if moving==0:
  settle()
  return 0.0
 if moving*pace<0:
  settle()
 if pace==0 and gait==0 and (focus_enemy.is_empty() or moving==side):
  push_time=LAUNCH_TIME
 push_time=maxf(0,push_time-dt)
 pace=move_toward(pace,moving,dt*6.5)
 if focus_enemy.is_empty(): side=moving
 gait=move_toward(gait,1.0,dt*10.2)
 if not stride_visible(): return 0.0
 var dx:float=pace*lerpf(WALK_SPEED,6.3,run_blend)*dt
 # One step per half cycle.
 stride=fposmod(stride+dx*side/stride_length(),1.0)
 return dx

var cam := Vector2(0,2.05)
var camera_lead:float=0.65
const REFUGE_UNIT:=84.0
var unit:=REFUGE_UNIT

func camera_height()->float:
 return 2.30

var foes: Array[Dictionary] = []
var fx: Array[Dictionary] = []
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
var panel := "":
 set(value):
  if (panel=="map") != (value=="map") and is_inside_tree():
   get_window().content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND if value=="map" else Window.CONTENT_SCALE_ASPECT_KEEP
  panel=value

func atlas_offset()->Vector2:
 return (get_viewport().get_visible_rect().size-Vector2(1600,900)).max(Vector2.ZERO)*0.5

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

func _bind_preview(action:StringName,code:Key,axis:JoyAxis,direction:float)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 var key:=InputEventKey.new()
 key.keycode=code
 InputMap.action_add_event(action,key)
 var stick:=InputEventJoypadMotion.new()
 stick.axis=axis
 stick.axis_value=direction
 InputMap.action_add_event(action,stick)

func bind_equipment_button(action:StringName,button:JoyButton,code:Key=KEY_NONE)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 if code!=KEY_NONE:
  var key:=InputEventKey.new()
  key.keycode=code
  InputMap.action_add_event(action,key)
 var event:=InputEventJoypadButton.new()
 event.button_index=button
 InputMap.action_add_event(action,event)

func _ready() -> void:
 bind_equipment_button(&"wait_until_night",JOY_BUTTON_RIGHT_SHOULDER,KEY_5)
 bind_equipment_button(&"wait_until_dawn",JOY_BUTTON_LEFT_SHOULDER,KEY_1)
 bind_equipment_button(&"interact",JOY_BUTTON_A,KEY_E)
 bind_equipment_button(&"practice_next",JOY_BUTTON_DPAD_DOWN,KEY_T)
 bind_equipment_button(&"target_lock",JOY_BUTTON_RIGHT_STICK,KEY_L)
 bind_equipment_button(&"target_next",JOY_BUTTON_RIGHT_SHOULDER,KEY_TAB)
 bind_equipment_button(&"use_flask",JOY_BUTTON_DPAD_UP,KEY_Q)
 bind_equipment_button(&"bag_prev",JOY_BUTTON_LEFT_SHOULDER,KEY_Q)
 bind_equipment_button(&"bag_next",JOY_BUTTON_RIGHT_SHOULDER,KEY_R)
 bind_equipment_button(&"bag_toggle",JOY_BUTTON_BACK,KEY_I)
 bind_equipment_button(&"equipment_confirm",JOY_BUTTON_A,KEY_E)
 bind_equipment_button(&"equipment_cancel",JOY_BUTTON_B)
 _bind_preview(&"preview_in",KEY_EQUAL,JOY_AXIS_RIGHT_X,1.)
 _bind_preview(&"preview_out",KEY_MINUS,JOY_AXIS_RIGHT_X,-1.)
 _bind_preview(&"preview_up",KEY_PAGEUP,JOY_AXIS_RIGHT_Y,-1.)
 _bind_preview(&"preview_down",KEY_PAGEDOWN,JOY_AXIS_RIGHT_Y,1.)
 if not InputMap.has_action(&"creator_color"):
  InputMap.add_action(&"creator_color")
  var color_key:=InputEventKey.new()
  color_key.keycode=KEY_SPACE
  InputMap.action_add_event(&"creator_color",color_key)
  var color_pad:=InputEventJoypadButton.new()
  color_pad.button_index=JOY_BUTTON_Y
  InputMap.action_add_event(&"creator_color",color_pad)
 if not InputMap.has_action(&"creator_outfit"):
  InputMap.add_action(&"creator_outfit")
  var outfit_key:=InputEventKey.new()
  outfit_key.keycode=KEY_V
  InputMap.action_add_event(&"creator_outfit",outfit_key)
  var outfit_pad:=InputEventJoypadButton.new()
  outfit_pad.button_index=JOY_BUTTON_LEFT_SHOULDER
  InputMap.action_add_event(&"creator_outfit",outfit_pad)
 if not InputMap.has_action(&"rotate_creator"):
  InputMap.add_action(&"rotate_creator")
  var turn_key:=InputEventKey.new()
  turn_key.keycode=KEY_R
  InputMap.action_add_event(&"rotate_creator",turn_key)
  var turn_pad:=InputEventJoypadButton.new()
  turn_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
  InputMap.action_add_event(&"rotate_creator",turn_pad)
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

func save_progress() -> Error:
 if test_mode: return OK
 var cfg := ConfigFile.new()
 for key: String in ["hero","souls","weather","owned","outfit","female","profile"]:
  cfg.set_value("vigilia",key,get(key))
 cfg.set_value("vigilia","ranks",ranks)
 return cfg.save(SAVE)

func restore() -> bool:
 var cfg := ConfigFile.new()
 if cfg.load(SAVE)!=OK and cfg.load("user://ascension.cfg")!=OK: return false
 for key: String in ["hero","souls","weather","owned","outfit","female","profile"]:
  set(key,cfg.get_value("vigilia",key,get(key)))
 restore_ranks(cfg)
 if profile: female=upgrade(profile.look)[0]==1
 spawn()
 return true

func restore_ranks(cfg:ConfigFile)->void:
 ranks.fill(0)
 if not cfg.has_section_key("vigilia","ranks"):
  if souls<=0: souls=START_SOULS
 else:
  var data:Variant=cfg.get_value("vigilia","ranks")
  if data is PackedInt32Array:
   for i:int in range(mini(data.size(),ranks.size())):
    ranks[i]=clampi(data[i],0,STAT_CAP)
 max_life=effect(0)

var focus_enemy:Dictionary={}
var lock_blend:float=0.
var lock_offset:float=0.

func select_target(cycle:bool=false)->void:
 var previous:Dictionary=focus_enemy
 var best:float=LOCK_RANGE
 var chosen:Dictionary={}
 var after:bool=false
 for e:Dictionary in foes:
  if is_same(e,previous):
   after=true
   continue
  var distance:float=absf(e.x-x)
  if e.hp<=0 or e.tile!=tile or distance>=LOCK_RANGE: continue
  if cycle:
   if chosen.is_empty() or after: chosen=e
   if after: break
  elif distance<best:
   best=distance
   chosen=e
 if cycle and chosen.is_empty() and not previous.is_empty(): return
 focus_enemy=chosen
 lock_blend=0.

func target_lock(dt:float)->void:
 if focus_enemy.is_empty(): return
 if focus_enemy.hp<=0 or focus_enemy.tile!=tile or absf(focus_enemy.x-x)>LOCK_RANGE+.5:
  select_target()
  if focus_enemy.is_empty(): return
 lock_blend=minf(1.,lock_blend+dt*5.)
 if not parrying() and remaining("attack")+remaining("dash")==0 and absf(focus_enemy.x-x)>.05:
  side=1 if focus_enemy.x>x else -1

func drink()->void:
 if parrying() or remaining("draw")>0: return
 if drinks>0 and grounded and remaining("heal")+remaining("attack")+remaining("dash")+remaining("flinch")+remaining("broken")==0:
  drinks-=1
  timers.heal=0.94
  timers.armed=0
  timers.buffer=0
  energy=minf(effect(4),energy+item(hero,1)*8)
  timers.sip=0.64

const ASH_SECONDS:=[1.5,1.8,2.1,2.5,2.9,3.4,4.1,5.0]
const RESPAWN_DELAY:=0.12
const ARRIVAL_SECONDS:=0.75

static func ash_progress(foe:Dictionary)->float:
 return clampf(1.-(foe.fade-RESPAWN_DELAY)/ASH_SECONDS[foe.kind],0.,1.)
const FOE_REACH:=1.85
const FOE_SPEED:=1.72
const FOE_RANGE:=2.85
const CLAW_START:=.655
const CLAW_END:=.9

func add_minion(kind:int,loc:int,start:float)->void:
 var hp:int=ENEMY_HP[kind]
 foes.append({"x":start,"base":start,"tile":loc,"kind":kind,"hp":hp,"max":hp,"side":-1,"cool":0.65,"clock":0.0,"stun":0.0,"guard":0.0,"opened":0.0,"last":-1,"flash":0.0,"fade":0.0,"arrival":ARRIVAL_SECONDS,"spent":false,"lunge":0.0,"lift":0.0,"step":0,"stride":0.0,"motion":0.0,"lag":float(hp)})

func next_rival()->void:
 if foes.size()!=1 or foes[0].tile!=tile: return
 var old:Dictionary=foes[0]
 var locked:bool=is_same(old,focus_enemy)
 var kind:int=(old.kind+1)%ENEMY.size()
 foes.clear()
 add_minion(kind,tile,old.base)
 foes[0].x=old.x
 foes[0].side=1 if x>old.x else -1
 if locked:
  focus_enemy=foes[0]
  lock_blend=0.0
 notify("%s  ·  %s"%[tr(ENEMY[kind]),RANKS[kind]])

func spawn()->void:
 seated=false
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
 lock_offset=camera_lead
 grounded=true
 energy=effect(4)
 life=max_life
 drinks=3
 guarding=false
 hits=0
 timers.clear()
 fx.clear()
 focus_enemy={}
 foes.clear()
 add_minion(1,0,-10.9)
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
 if x < -5: return tr("E    Reiniciar práctica")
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

const CAMP_X:float=1.875
const CAMP_REACH:float=2.24
var seated:bool=false

func near_fire()->bool:
 var distance:float=absf(x-CAMP_X)
 if not grounded or distance>CAMP_REACH: return false
 for i:int in range(PEOPLE.size()):
  if i==hero and i!=0: continue
  if absf(x-PEOPLE[i])<minf(distance,1.49): return false
 return true

func camp_menu()->void:
 menu("camp",tr("Hoguera del refugio"),"",[tr("Descansar"),tr("Subir de nivel"),tr("Esperar hasta…"),tr("Levantarse")])

func interact()->void:
 if not grounded or parrying(): return
 if near_fire():
  if remaining("attack")+remaining("dash")+remaining("heal")+remaining("flinch")+remaining("draw")+remaining("broken")>0: return
  seated=true
  side=1 if x<=CAMP_X else -1
  moving=0
  settle()
  guarding=false
  timers.jump=0.
  timers.land=0.
  timers.riposte=0.
  timers.guard_raise=0.
  timers.buffer=0.
  camp_menu()
  return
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
 menu("pause",tr("Refugio"),"",[tr("Continuar"),tr("Editar personaje") if profile else tr("Crear personaje")])

func close_pause_panel()->void:
 if panel in ["inventory","camp_stats"]: set_bag_page(0)
 if seated:
  if panel=="camp":
   seated=false
   panel=""
  else:
   var previous_panel:String=panel
   camp_menu()
   focus=2 if previous_panel=="day_phase" else 1
  return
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
   slot=inventory_slots[n]
   var variant_id:=equipment_ids[n]
   if variant_id!=0 and not owned.has(stock(variant_id)): return
   outfit[str(hero)+"/"+str(slot)]=variant_id
   shop(slot,true)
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
  "camp":
   match n:
    0:
     life=max_life
     energy=effect(4)
     drinks=3
     vitals.demo=-1.
     line=tr("Vida, energía y frascos restaurados")
    1:
     menu("camp_stats",tr("Atributos"),"",[])
     set_bag_page(2)
    2: open_day_menu()
    3: close_pause_panel()
  "pause":
   if n==0: panel=""
   elif n==1: edit_profile()
  "day_phase":
   day_offset=PHASE_HOURS[n]*60.0-DAY_START-elapsed
   if seated: close_pause_panel()
   else: panel=""

func open_day_menu()->void:
 var labels:Array[String]=[]
 for i:int in range(DAY_PHASES.size()):
  labels.append("%02d:00   ·   %s"%[PHASE_HOURS[i],tr(DAY_PHASES[i])])
 menu("day_phase",tr("El paso del tiempo"),"",labels)
 focus=day_phase()

static func store_tab(j:int)->Rect2:
 return Rect2(710+j*130,179,128,82)

func _unhandled_input(event:InputEvent)->void:
 if panel.is_empty() and event.is_action_pressed(&"practice_next"):
  next_rival()
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and (event.is_action_pressed(&"target_lock") or event.is_action_pressed(&"target_next")):
  if focus_enemy.is_empty(): select_target()
  elif event.is_action_pressed(&"target_next"): select_target(true)
  else: focus_enemy={}
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(&"interact"):
  interact()
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(&"use_flask"):
  drink()
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and typing:
  name_input(event)
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and not typing and event.is_action_pressed(&"creator_outfit") and not get_node("Stage").skin_dialog:
  bare_preview=not bare_preview
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and not typing and event.is_action_pressed(&"rotate_creator") and not get_node("Stage").skin_dialog:
  rotate_preview()
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(&"pause_game"):
  pause_game()
  get_viewport().set_input_as_handled()
  return
 if event is InputEventJoypadButton and panel=="creator" and not get_node("Stage").skin_dialog:
  if event.is_action_pressed(&"ui_left"): adjust_feature(-1)
  elif event.is_action_pressed(&"ui_right"): adjust_feature(1)
  elif event.is_action_pressed(&"ui_up"): row=posmod(row-1,creator_fields().size())
  elif event.is_action_pressed(&"ui_down"): row=posmod(row+1,creator_fields().size())
  elif event.is_action_pressed(&"ui_accept"): creator_step(1,true)
  elif event.is_action_pressed(&"ui_cancel"): creator_step(-1)
  elif event.is_action_pressed(&"pause_game"): creator_step(1,true)
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel=="inventory" and bag_page!=0: return
 if event is InputEventJoypadButton and panel in ["inventory","shop"]:
  if event.is_action_pressed(&"ui_left"): move_equipment(-1,0)
  elif event.is_action_pressed(&"ui_right"): move_equipment(1,0)
  elif event.is_action_pressed(&"ui_up"): move_equipment(0,-1)
  elif event.is_action_pressed(&"ui_down"): move_equipment(0,1)
  elif event.is_action_pressed(&"equipment_confirm"): choose(focus)
  elif event.is_action_pressed(&"equipment_cancel"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel=="day_phase":
  var handled:bool=true
  if event.is_action_pressed(&"wait_until_night"): choose(PHASE_HOURS.size()-1)
  elif event.is_action_pressed(&"wait_until_dawn"): choose(0)
  elif event.is_action_pressed(&"ui_right"): focus=PHASE_HOURS.size()-1
  elif event.is_action_pressed(&"ui_left"): focus=0
  else: handled=false
  if handled:
   get_viewport().set_input_as_handled()
   return
 if event is InputEventJoypadButton and panel in ["pause","day_phase","camp"]:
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

func bag_input(event:InputEvent)->bool:
 if not seated and (event.is_action_pressed(&"bag_prev") or event.is_action_pressed(&"bag_next")):
  set_bag_page(bag_page+(-1 if event.is_action_pressed(&"bag_prev") else 1))
  return true
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if click and not seated:
  for i:int in range(PAGES_BAG.size()):
   if bag_tab(i).has_point(event.position):
    set_bag_page(i)
    return true
 if bag_page==0:
  if event is InputEventMouseMotion or click: item_hint=false
  return false
 if event.is_action_pressed(&"equipment_cancel") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause_game"):
  if reviewing: reviewing=false
  else: close_pause_panel()
 elif panel=="camp_stats" and seated:
  if click:
   if seated and LEVEL_BUTTON.has_point(event.position): confirm_level()
   else:
    for i:int in range(ATTRIBUTES.size()):
     if stat_row(i).has_point(event.position):
      var step:int=int(stat_step(i,1).has_point(event.position))-int(stat_step(i,-1).has_point(event.position))
      preview_rank(i,step)
      break
  elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
   preview_rank(posmod(stat_cursor+(-1 if event.is_action_pressed(&"ui_up") else 1),ATTRIBUTES.size()),0)
  elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
   preview_rank(stat_cursor,1 if event.is_action_pressed(&"ui_right") else -1)
  elif seated and (event.is_action_pressed(&"equipment_confirm") or event.is_action_pressed(&"ui_accept")):
   confirm_level()
 return true

func _input(event:InputEvent)->void:
 if (panel.is_empty() or panel=="inventory") and event.is_action_pressed(&"bag_toggle"):
  if panel.is_empty(): shop(slot,true)
  else: close_pause_panel()
  get_viewport().set_input_as_handled()
  return
 if panel in ["inventory","camp_stats"] and bag_input(event):
  get_viewport().set_input_as_handled()
  return
 if panel=="map":
  if event is InputEventMouse:
   event=event.xformed_by(Transform2D(0.0,-atlas_offset()))
  if atlas.handle(event,x): panel=""
  return
 if panel=="creator":
  if not typing:
   creator_input(event)
   if typing: get_viewport().set_input_as_handled()
  return
 if event is InputEventMouseMotion or event is InputEventMouseButton:
  if panel.is_empty(): return
  var pos:Vector2=event.position if panel=="day_phase" else get_viewport().get_mouse_position()
  if panel=="shop" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   for j:int in range(6):
    if store_tab(j).has_point(pos):
     shop(j)
     return
  for i:int in range(boxes.size()):
   if boxes[i].has_point(pos):
    if panel=="inventory": item_hint=true
    focus=i
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: choose(i)
    return
 if not event is InputEventKey or not event.pressed or event.echo: return
 var key:int=event.keycode
 if key==KEY_F11:
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
  return
 if panel!="":
  if key==KEY_ESCAPE or key==KEY_P:
   close_pause_panel()
  elif panel=="shop" and hero==0 and profile.is_empty() and key==KEY_B:
   female=not female
   save_progress()
  elif panel in ["inventory","shop"] and key in [KEY_A,KEY_D]:
   move_equipment(1 if key==KEY_D else -1,0)
  elif panel=="inventory" and key in [KEY_LEFT,KEY_RIGHT]:
   move_equipment(1 if key==KEY_RIGHT else -1,0)
  elif panel=="inventory" and key in [KEY_UP,KEY_DOWN]:
   move_equipment(0,1 if key==KEY_DOWN else -1)
  elif panel=="shop" and key in [KEY_LEFT,KEY_RIGHT]:
   focus=posmod(focus+(1 if key==KEY_RIGHT else -1),options.size())
  elif key==KEY_DOWN: focus=(focus+1)%options.size()
  elif key==KEY_UP: focus=posmod(focus-1,options.size())
  elif key in [KEY_SPACE,KEY_ENTER,KEY_E]:
   get_viewport().set_input_as_handled()
   choose(focus)
  elif key>=KEY_1 and key<=KEY_4: choose(key-KEY_1)
  return
 if parrying() and key in [KEY_SPACE,KEY_UP,KEY_W,KEY_J,KEY_K,KEY_SHIFT,KEY_C,KEY_H,KEY_E]: return
 match key:
  KEY_F6: vitals.toggle_preview()
  KEY_M:
   boxes.clear()
   atlas.open(x)
   panel="map"
  KEY_P,KEY_ESCAPE: pause_game()
  KEY_V:
   menu("weather","El cielo del refugio","",CLIMATES.duplicate())
   focus=weather
  KEY_C: toggle_axe()
  KEY_H:
   transform_into((hero+1)%FORMS.size())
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
 if panel=="inventory": return 0
 if test_mode: return auto_move
 return int(Input.is_action_pressed(&"move_right"))-int(Input.is_action_pressed(&"move_left"))

func spend(cost:int)->bool:
 if remaining("flinch")>0 or energy<cost or remaining("broken")>0 or remaining("heal")>0: return false
 energy-=cost
 timers.rest_energy=0.52
 return true

func attack(big:bool)->void:
 if parrying() or remaining("attack")>0 or remaining("dash")>0 or not spend(attack_cost(big)): return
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

enum Feedback { PULSE, HEAL, HIT, HURT }

func pulse(px:float,py:float,color:Color,kind:Feedback=Feedback.PULSE,value:int=0)->void:
 var label:String=str(value)
 if kind==Feedback.HEAL: label="+"+label
 elif kind==Feedback.HURT: label="−"+label
 fx.append({"p":Vector2(px,py),"age":0.0,"duration":0.86 if kind==Feedback.HEAL else (0.51 if kind==Feedback.PULSE else 0.68),
  "color":color,"kind":kind,"text":label,"value":value,"side":side,"lane":hits%2 if kind==Feedback.HIT else 0})

func collect(all:bool=false)->void:
 for i:int in range(fx.size()-1,-1,-1):
  var o:Dictionary=fx[i]
  if all or o.age>=o.duration:
   fx.remove_at(i)

func hurt(amount:int)->void:
 if absf(x-CAMP_X)<1.25: return
 var damage:int=clampi(amount,0,life-1)
 life-=damage
 vitals.impact()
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
 if damage>0: pulse(x,y+1,Color.SALMON,Feedback.HURT,damage)

func strike(e:Dictionary,damage:int)->void:
 hits=hits+1 if remaining("hits")>0 else 1
 timers.hits=1.42
 timers.freeze=0.084 if damage>=6 else (0.07 if strong else 0.04)
 timers.shake=0.21 if strong else 0.11
 e.hp=maxi(0,e.hp-damage)
 e.flash=0.16
 pulse(e.x,e.lift+1.4,Color.GOLD if damage>=5 else Color.WHITE,Feedback.HIT,damage)
 if e.hp==0:
  e.fade=ASH_SECONDS[e.kind]+RESPAWN_DELAY

func update_enemy(e:Dictionary,dt:float)->void:
 if e.hp<=0:
  e.fade-=dt
  if e.fade<=0:
   e.hp=e.max
   e.lag=float(e.max)
   e.x=e.base
   e.arrival=ARRIVAL_SECONDS
   e.lift=0.0
   e.flash=0.0
   e.side=1 if x>e.x else -1
   e.clock=0.0
   e.step=0
   e.motion=0.0
   e.cool=0.72
   e.stun=0.0
   e.dazed=0.0
   e.opened=0.0
   e.guard=0.0
  return
 if e.arrival>0.:
  e.arrival=maxf(0.,e.arrival-dt)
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
 var ready:bool=e.stun<=0 and far<3.65 and x < -8.0
 var start_x:float=e.x
 if e.stun>0: e.clock=0.0
 if e.clock<=0:
  e.side=1 if dist>0 else -1
  if ready and far<(3.18 if e.kind==3 else FOE_RANGE) and e.cool<=0:
   e.step+=1
   e.clock=0.001
   e.cool=(1.57 if e.step%2 else 1.94)-0.055*(e.kind-1)
   e.lunge=clampf(far-1.08,0.,FOE_RANGE-1.08)
   e.spent=false
  elif ready and far>0.92:
   e.x+=e.side*minf(far-0.92,dt*FOE_SPEED*(0.94+0.06*e.kind))
  elif not ready and e.stun<=0: e.x=move_toward(e.x,e.base,dt)
 var walking:float=absf(clampf(e.x,-12.4,-9.2)-start_x)
 e.motion=move_toward(e.motion,float(walking>0.0001),dt*8.0)
 e.stride=fmod(e.stride+walking*7.0,TAU)
 var fast:bool=e.step%2==0
 if e.clock>0:
  var old:float=e.clock
  e.clock+=dt*(1.18 if fast else 1.0)
  e.x+=e.side*e.lunge*(smoothstep(.48,.75,e.clock)-smoothstep(.48,.75,old))
  if e.clock>1.16: e.clock=0.0
 var leap:=clampf((e.clock-.48)/.31,0,1)
 e.lift=sin(PI*leap)**2*(.09 if fast else .16)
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
  e.guard+=(5.0 if strong else (3.0 if combo==3 else 1.6))*(1.0+guard_bonus()*.01)
  if e.guard>=5:
   e.stun=maxf(e.stun,0.95)
   e.opened=0.95
   e.guard=0.0
  elif e.clock<0.26: e.stun=maxf(e.stun,0.16)
  if crit:
   energy=minf(effect(4),energy+14+3*arm_points().z)
   timers.rest_energy=0.12
   e.opened=0.0
   notify("Golpe por la espalda" if back else "Contraataque crítico")
  e.x=clampf(e.x+side*(0.42 if strong else 0.16),left,right)
  var damage:=4+effect(1) if strong else (3 if combo==3 else 2)
  strike(e,damage+weapon_damage()+(item(hero,4) if combo==3 and not strong else 0)+4*int(crit)+int(not grounded and vy<0))
 if e.hp==0 or e.stun>0 or e.spent or e.clock<CLAW_START or e.clock>CLAW_END or dist*e.side < -0.24 or absf(dist)>FOE_REACH or absf(y-high-e.lift)>1.26: return
 if remaining("dash")>0 and remaining("inv")>0:
  e.spent=true
  timers.perfect=0.74
  timers.slow=0.22
  energy=minf(effect(4),energy+24)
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
  else: hurt(ENEMY_POWER[e.kind])

func world_running()->bool:
 return not seated and (panel.is_empty() or panel=="inventory")

func _physics_process(dt:float)->void:
 if panel=="creator" and not typing and not get_viewport().gui_get_focus_owner() is LineEdit:
  var magnify:float=Input.get_axis(&"preview_out",&"preview_in")
  var shift:float=Input.get_axis(&"preview_down",&"preview_up")
  if magnify!=0. or shift!=0.: move_preview(exp(magnify*dt*1.35),380.,shift*dt*760.)
 if not world_running(): return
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
  var healed:=mini(max_life-life,effect(3))
  life+=healed
  timers.sip=0
  if healed>0: pulse(x,y+1,Color.AQUAMARINE,Feedback.HEAL,healed)
 if remaining("buffer")>0:
  var link:=hero==0 and not strong and phase()>=0.76
  if link or remaining("attack")<=0:
   var tail:=remaining("attack")
   timers.attack=0
   attack(buffered_heavy)
   if remaining("attack")==0: timers.attack=tail

 guarding=remaining("parry")>0
 if remaining("rest_energy")+remaining("attack")+remaining("broken")<=0:
  energy=minf(effect(4),energy+dt*effect(2))
 moving=0 if parrying() or remaining("broken")+remaining("heal")>0 else direction()
 target_lock(dt)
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
  if not world_running(): return
  if e.hp>0:
   if absf(e.x-x)<3.3: close=true
 var idle_now:=grounded and not moving and gait==0 and not guarding and focus_enemy.is_empty()
 if idle_now and not close and remaining("attack")+remaining("dash")+remaining("flinch")+remaining("guard_raise")+remaining("heal")==0:
  rest_time+=dt
 else: rest_time=0.0
 var lead_target:float=side*0.65+(0.0 if close or (grounded and gait>0.0 and not stride_visible()) else lerpf(0.36,1.13,run_blend)*pace)
 camera_lead=lerpf(camera_lead,lead_target,1.0-exp(-6.5*dt))
 var framing:float=camera_lead if focus_enemy.is_empty() else (focus_enemy.x-x)*.42
 lock_offset=framing if focus_enemy.is_empty() else lerpf(lock_offset,framing,1.-exp(-12.*dt))
 var aim:float=x+lock_offset
 cam.x=lerpf(cam.x,clampf(aim,-6.0,13.0),1-exp(-6.2*dt))
 var rise:float=maxf(0.0,y-0.18)*0.37
 cam.y=lerpf(cam.y,camera_height()+rise,1-exp(-4.4*dt))
 unit=REFUGE_UNIT

func verify()->void:
 var original_time:float=elapsed
 var original_panel:String=panel
 for minute:int in [300,480,720,900,1200]:
  elapsed=minute-DAY_START+DAY_LENGTH
  assert(is_zero_approx(phase_progress(day_phase())))
  assert(day_phase()==[300,480,720,900,1200].find(minute))
 elapsed=DAY_LENGTH-DAY_START
 panel="map"
 _physics_process(1.0)
 assert(is_equal_approx(phase_progress(day_phase()),4.0/9.0))
 assert(day_minutes()==0.0 and day_phase()==4)
 panel=original_panel
 elapsed=original_time
 seated=true
 camp_menu()
 for i:int in range(DAY_PHASES.size()):
  choose(2)
  assert(panel=="day_phase" and focus==day_phase())
  choose(i)
  assert(panel=="camp" and day_phase()==i and elapsed==original_time)
 choose(2)
 close_pause_panel()
 assert(panel=="camp" and focus==2 and day_phase()==4)
 close_pause_panel()
 day_offset=0.0
 panel=original_panel
 var toggle:=InputEventKey.new()
 toggle.keycode=KEY_CTRL
 toggle.pressed=true
 toggle.ctrl_pressed=true
 assert(not running and run_blend==0.0)
 _unhandled_input(toggle)
 assert(running and run_blend==1.0)
 toggle.echo=true
 _unhandled_input(toggle)
 toggle.echo=false
 toggle.pressed=false
 _unhandled_input(toggle)
 assert(running)
 toggle.pressed=true
 _unhandled_input(toggle)
 assert(not running and run_blend==0.0)
 var motion_stage:Node=get_node("Stage")
 for hz:int in [60,120]:
  settle()
  moving=1
  for tick:int in range(hz): travel_step(1.0/hz)
  assert(motion_stage.player_frame()==28)
  var start_phase:float=stride
  var distance:float=0.0
  for tick:int in range(hz): distance+=travel_step(1.0/hz)
  assert(is_equal_approx(distance,WALK_SPEED))
  assert(absf(stride-fposmod(start_phase+distance/CYCLE,1.0))<0.0001)
  moving=0
  var stopped:float=travel_step(1.0/hz)
  assert(stopped==0.0 and pace==0.0 and gait==0.0 and stride==0.0)
  for tap:int in range(36):
   moving=-1 if tap<12 else (1 if tap<24 or tap%2==0 else -1)
   for tick:int in range((1+tap%4)*int(hz/60.0)):
    var adjustment:float=travel_step(1.0/hz)
    assert(adjustment==0.0 and motion_stage.player_frame()==0)
   assert(gait>0.0 and stride==0.0)
   moving=0
   stopped=travel_step(1.0/hz)
   assert(motion_stage.player_frame()==0)
   assert(stopped==0.0 and pace==0.0 and gait==0.0 and stride==0.0 and push_time==0.0)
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
 hurt(3)
 assert(life==97)
 hurt(max_life)
 hurt(2)
 assert(life==1)
 for tick:int in range(120):
  _physics_process(1./60.)
  vitals.advance(1./60.,float(life)/max_life,1.)
 assert(life==1 and vitals.hp<.02 and vitals.heal==0.)
 var flask_event:=InputEventAction.new()
 flask_event.action=&"use_flask"
 flask_event.pressed=true
 _unhandled_input(flask_event)
 drink()
 assert(drinks==2 and life==1)
 for tick:int in range(60): _physics_process(1./60.)
 assert(life==51)
 drink()
 for tick:int in range(60): _physics_process(1./60.)
 assert(life==max_life and drinks==1)
 _unhandled_input(flask_event)
 assert(drinks==0 and remaining("heal")>0 and remaining("sip")>0)
 for tick:int in range(60): _physics_process(1./60.)
 drink()
 assert(life==max_life and drinks==0 and remaining("heal")==0)
 drinks=3
 _input(key)
 _input(key)
 assert(vitals.demo<0)
 print("PASS HUD animado, daño persistente, mínimo de 1 HP, frascos y F6")
 key.keycode=KEY_M
 _input(key)
 assert(panel=="map" and life==100)
 await get_tree().process_frame
 var click:=InputEventMouseButton.new()
 click.position=Vector2(atlas.screen_x(MERCHANT),430)+atlas_offset()
 click.button_index=MOUSE_BUTTON_LEFT
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(is_equal_approx(atlas.pins[atlas.region],MERCHANT))
 await get_tree().process_frame
 var merchant_icon:Vector2=atlas.targets.find_key(MERCHANT)
 click.position=merchant_icon+Vector2(16,0)+atlas_offset()
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(atlas.pins[atlas.region]==MERCHANT)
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
 var inventory_time:float=elapsed
 var saved_move:int=auto_move
 auto_move=1
 _physics_process(1.0/60.0)
 auto_move=saved_move
 assert(elapsed>inventory_time and moving==0 and panel=="inventory")
 assert(equipment_ids.size()==7 and focus==0 and equipment_ids[0]==3)
 key.keycode=KEY_DOWN
 _input(key)
 assert(focus==2 and item_hint)
 _input(key)
 assert(focus==4)
 _input(key)
 assert(focus==6 and inventory_slots[6]==0 and equipment_ids[6]==0)
 key.keycode=KEY_E
 _input(key)
 assert(item(1,0)==0 and equipment_ids[6]==3 and focus==0)
 var shop_pad:=InputEventJoypadButton.new()
 shop_pad.pressed=true
 shop_pad.button_index=JOY_BUTTON_DPAD_RIGHT
 _unhandled_input(shop_pad)
 assert(focus==1 and inventory_slots[focus]==1)
 shop_pad.button_index=JOY_BUTTON_DPAD_DOWN
 _unhandled_input(shop_pad)
 _unhandled_input(shop_pad)
 _unhandled_input(shop_pad)
 assert(focus==6 and item(1,0)==0)
 shop_pad.button_index=JOY_BUTTON_A
 _unhandled_input(shop_pad)
 assert(item(1,0)==3 and focus==0)
 panel=""
 print("PASS Equipo, pestañas y variantes filtradas")
 shop(0,true)
 var wallet:int=souls
 shop_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
 _input(shop_pad)
 assert(bag_page==1)
 await get_tree().process_frame
 _input(shop_pad)
 assert(bag_page==2)
 await get_tree().process_frame
 var price:int=level_price()
 var plus:=InputEventMouseButton.new()
 plus.pressed=true
 plus.button_index=MOUSE_BUTTON_LEFT
 plus.position=stat_step(0,1).get_center()
 _input(plus)
 shop_pad.button_index=JOY_BUTTON_DPAD_RIGHT
 _input(shop_pad)
 shop_pad.button_index=JOY_BUTTON_A
 _input(shop_pad)
 key.keycode=KEY_RIGHT
 _input(key)
 preview_rank(0,1)
 confirm_level()
 assert(not reviewing and level()==1 and souls==wallet and preview_cost==0 and preview_steps==0)
 await get_tree().process_frame
 set_bag_page(2)
 assert(preview_steps==0 and preview_cost==0)
 seated=true
 panel="camp_stats"
 confirm_level()
 assert(reviewing and souls==wallet)
 confirm_level()
 assert(level()==2 and max_life==104 and souls==wallet-price and level_price()>price)
 var record:=ConfigFile.new()
 record.set_value("vigilia","ranks",ranks.duplicate())
 var decoded:=ConfigFile.new()
 assert(decoded.parse(record.encode_to_text())==OK)
 ranks.fill(0)
 restore_ranks(decoded)
 assert(level()==2 and max_life==104)
 ranks.fill(STAT_CAP)
 confirm_level()
 assert(not reviewing and souls==wallet-price)
 restore_ranks(record)
 confirm_level()
 assert(reviewing)
 var cancel_event:=InputEventJoypadButton.new()
 cancel_event.pressed=true
 cancel_event.button_index=JOY_BUTTON_B
 _input(cancel_event)
 assert(not reviewing and souls==wallet-price and panel=="camp_stats")
 souls=0
 confirm_level()
 assert(not reviewing and level()==2)
 restore_ranks(record)
 assert(souls==0 and level()==2)
 restore_ranks(ConfigFile.new())
 assert(souls==START_SOULS and level()==1)
 seated=false
 souls=wallet
 life=max_life
 set_bag_page(0)
 panel=""
 print("PASS Progresión, saldo y migración")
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
 for direction:int in [-1,1]:
  x=CAMP_X+direction*(CAMP_REACH+0.01)
  assert(not near_fire())
  x=CAMP_X+direction*1.5
  interact()
  assert(seated and panel=="camp" and side==-direction)
  close_pause_panel()
 x=CAMP_X-CAMP_REACH
 assert(near_fire())
 if hero!=1:
  x=PEOPLE[1]-1.0
  assert(not near_fire() and person()!=0)
 x=CAMP_X
 life=1
 drinks=0
 interact()
 assert(seated and panel=="camp" and not world_running())
 await get_tree().process_frame
 choose(0)
 hurt(10)
 assert(life==max_life and drinks==3)
 choose(1)
 assert(panel=="camp_stats" and bag_page==2 and not world_running())
 await get_tree().process_frame
 shop_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
 _input(shop_pad)
 assert(bag_page==2)
 var total_price:int=0
 for n:int in range(12):
  total_price+=level_price(n)
  preview_rank(0 if n<3 else 2,1)
 assert(pending_ranks[0]==3 and pending_ranks[2]==9 and preview_cost==total_price)
 preview_rank(0,-1)
 assert(preview_steps==11 and pending_ranks[2]==9 and preview_cost==total_price-level_price(11))
 preview_rank(0,1)
 var before_level:int=level()
 var before_souls:int=souls
 var before_ranks:PackedInt32Array=ranks.duplicate()
 confirm_level()
 assert(reviewing and souls==before_souls)
 confirm_level()
 assert(level()==before_level+12 and souls==before_souls-total_price)
 assert(ranks[0]==before_ranks[0]+3 and ranks[2]==before_ranks[2]+9 and preview_steps==0)
 ranks=before_ranks
 souls=before_souls
 max_life=effect(0)
 life=max_life
 close_pause_panel()
 choose(2)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(panel=="day_phase" and boxes.size()==DAY_PHASES.size())
 choose(0)
 assert(day_minutes()==360.0)
 choose(2)
 var night_jump:=InputEventAction.new()
 night_jump.action=&"wait_until_night"
 night_jump.pressed=true
 _unhandled_input(night_jump)
 assert(day_minutes()==1320.0)
 assert(day_phase()==4 and panel=="camp")
 choose(3)
 assert(not seated and world_running())
 day_offset=0.
 print("PASS Hoguera, descanso, atributos y espera")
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
 select_target()
 var cycle_rival:=InputEventAction.new()
 cycle_rival.action=&"practice_next"
 cycle_rival.pressed=true
 for rival:int in range(ENEMY.size()):
  _unhandled_input(cycle_rival)
  assert(foes.size()==1 and foes[0].kind==(rival+2)%ENEMY.size())
  assert(is_same(focus_enemy,foes[0]))
  lock_blend=1.
  assert(foes[0].arrival==ARRIVAL_SECONDS)
  for i:int in range(6):
   update_enemy(foes[0],ARRIVAL_SECONDS/6.)
   await get_tree().process_frame
  assert(foes[0].arrival==0.)
  for t:float in [0.0,0.1,0.42,0.75,0.86,1.05]:
   foes[0].clock=t
   await get_tree().process_frame
  var fallen:Dictionary=foes[0]
  fallen.hp=0
  for progress:float in [.02,.18,.36,.59,.88,1.]:
   fallen.fade=ASH_SECONDS[fallen.kind]*(1.-progress)+RESPAWN_DELAY
   await get_tree().process_frame
  update_enemy(fallen,RESPAWN_DELAY+.01)
  assert(fallen.hp==fallen.max and fallen.arrival==ARRIVAL_SECONDS)
  focus_enemy=fallen
 cam.x=13
 await get_tree().process_frame
 var weather_stage:=get_node("Stage")
 for i:int in range(CLIMATES.size()):
  menu("weather","El cielo del refugio","",CLIMATES.duplicate())
  focus=i
  weather_stage.advance_weather(5.)
  assert(weather_stage.climate()==i and weather_stage.weather_strength==0.)
  if i!=0:
   weather_stage.advance_weather(.5)
   var partial:float=weather_stage.weather_strength
   assert(partial>0. and partial<1.)
   focus=0
   weather_stage.advance_weather(.1)
   assert(weather_stage.weather_strength>0. and weather_stage.weather_strength<partial)
   focus=i
   weather_stage.advance_weather(5.)
   assert(weather_stage.weather_strength==1.)
  await get_tree().process_frame
  choose(i)
  assert(weather==i)
 pause_game()
 await get_tree().process_frame
 await get_tree().process_frame
 assert(boxes.size()==2 and line.is_empty())
 assert(not boxes[0].intersects(boxes[1]))
 choose(2)
 assert(panel=="pause" and options.size()==2)
 choose(0)
 assert(panel.is_empty())
 pause_game()
 choose(1)
 assert(panel=="creator")
 var saved_look:Array=draft.look.duplicate()
 draft.look[0]=1
 apply_design(2,false)
 assert(draft.look[7]==4 and draft.look[1]==1 and draft.look[4]==3 and draft.look[5]==7)
 assert(draft.look[33]==1 and draft.look[34]==1 and draft.look[25]==100)
 var bruma:Array=design_look(0,draft.look)
 assert(bruma[5]==BRUMA_ORANGE and bruma[33]==7 and bruma[34]==0 and bruma[25]==0)
 assert(complexion(bruma)==Color(SKIN_SWATCHES[1]))
 assert(design_look(4,bruma)[5]==8)
 var stage:=get_node("Stage")
 var cuts:Dictionary={}
 for cut:int in range(VALUES[4].size()):
  draft.look[4]=cut
  for hood:int in range(2):
   var face:Array=stage.face_layer(Vector3i(1,hood,0),draft.look)
   assert(face[1].size.x>40 and face[1].size.y>120)
   if hood==0: cuts[hash(face[0].get_image().get_data())]=true
 assert(cuts.size()==VALUES[4].size())
 var blue:Array=upgrade(draft.look.slice(0,33))
 assert(blue[33]==AUTO_STREAK)
 blue[4]=5
 blue[5]=8
 blue[25]=100
 var key_streak:=Vector3i(1,0,0)
 var plain:int=hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())
 blue[33]=1
 assert(hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())!=plain)
 stage.front.present(blue,true,VALUES)
 assert(stage.front.ink.get_shader_parameter("streak")==Color(HAIR[1]))
 assert(upgrade(blue.slice(0,34))[34]==0)
 var streak_hash:int=hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())
 blue[34]=1
 assert(hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())!=streak_hash)
 stage.front.present(blue,true,VALUES)
 assert(stage.front.ink.get_shader_parameter("roots"))
 for preset:int in range(DESIGNS.size()):
  apply_design(preset,false)
  stage.front_details(draft.look,stage.front)
  stage.front.present(draft.look,true,VALUES)
  assert(stage.front.ink.get_shader_parameter("eye_origin")==stage.front.EYES[draft.look[4]])
  var portrait:Array=stage.face_layer(Vector3i(1,0,0),draft.look)
  assert(portrait[2]==complexion(draft.look))
 for armored:bool in [false,true]:
  stage.bind_skin(true,armored)
  for piece:int in [2,3,5,6,7,8,9,10,11,14]:
   assert(stage.skins.has(Vector3i(1,int(armored),piece)))
  var boot:Rect2=stage.skins[Vector3i(1,int(armored),8)][1]
  assert(boot.has_point(Vector2(219,1635)) and absf(boot.end.y-1790)<=5)
  var fist:Rect2=stage.skins[Vector3i(1,int(armored),14)][1]
  assert(fist.has_point(Vector2(356,918)))
 assert(creator_tabs()==[0,6,5,1,3,2,7])
 select_page(0)
 assert(closeup and creator_fields()==[0,CLOTHING,4])
 assert(feature_rect(0,1).end.y<gallery(0,true).position.y)
 assert(gallery(0,true).end.y<NEXT_BUTTON.position.y)
 var saved_clothing:int=draft.look[CLOTHING]
 row=creator_fields().find(CLOTHING)
 draft.look[CLOTHING]=0
 var arrow_click:=InputEventMouseButton.new()
 arrow_click.button_index=MOUSE_BUTTON_LEFT
 arrow_click.pressed=true
 var original_history:int=previous_looks.size()
 for field_index:int in [0,1]:
  var y:float=feature_rect(0,field_index).get_center().y
  for x_pos:float in [750.,949.,981.,1210.,1429.,1461.]:
   arrow_click.position=Vector2(x_pos,y)
   creator_input(arrow_click)
   assert(draft.look[0]==1 and draft.look[CLOTHING]==0 and previous_looks.size()==original_history)
 for x_pos:float in [ARROW_RIGHT_X,ARROW_LEFT_X]:
  arrow_click.position=Vector2(x_pos,feature_rect(0,1).get_center().y)
  creator_input(arrow_click)
  assert(draft.look[CLOTHING]==(1 if x_pos==ARROW_RIGHT_X else 0))
 for next_style:int in [1,2,3,0]:
  adjust_feature(1)
  assert(draft.look[CLOTHING]==next_style and not closeup and not bare_preview)
 draft.look[CLOTHING]=saved_clothing
 select_page(1)
 assert(not closeup and bare_preview and 13 in creator_fields() and 1 in creator_fields())
 var saved_height:int=draft.look[13]
 ruler_value(RULER.position.y)
 assert(draft.look[13]==200)
 ruler_value(RULER.end.y)
 assert(draft.look[13]==148)
 draft.look[13]=saved_height
 var wheel_event:=InputEventMouseButton.new()
 wheel_event.position=Vector2(350,400)
 wheel_event.button_index=MOUSE_BUTTON_WHEEL_UP
 wheel_event.pressed=true
 creator_input(wheel_event)
 assert(preview_scale>1. and is_equal_approx(preview_foot,400.+338.*preview_scale))
 wheel_event.button_index=MOUSE_BUTTON_LEFT
 creator_input(wheel_event)
 var motion:=InputEventMouseMotion.new()
 motion.relative=Vector2(0,-24)
 motion.button_mask=MOUSE_BUTTON_MASK_LEFT
 var start_foot:float=preview_foot
 creator_input(motion)
 assert(is_equal_approx(preview_foot,start_foot-24.))
 wheel_event.position=Vector2(1100,450)
 wheel_event.pressed=false
 creator_input(wheel_event)
 assert(not preview_drag)
 move_preview(1.,0.,-5000.)
 assert(preview_foot<=738.)
 move_preview(.01,400.,0.)
 assert(is_equal_approx(preview_scale,.9))
 move_preview(1.14,400.,0.)
 for tick:int in range(3):
  move_preview(1.14,400.,0.)
  assert(ruler_visible())
 move_preview(1.14,400.,0.)
 assert(not ruler_visible())
 move_preview(.01,400.,0.)
 for factor:float in [1.,100.]:
  move_preview(factor,400.,0.)
  var scale_before:float=preview_scale
  var foot_before:float=preview_foot
  wheel_event.position=Vector2(103,738.-PREVIEW_HEIGHT)
  wheel_event.pressed=true
  creator_input(wheel_event)
  if factor==1.:
   assert(ruler_visible() and ruler_drag and not preview_drag and draft.look[13]==175)
  else:
   assert(not ruler_visible() and preview_drag and not ruler_drag and draft.look[13]==saved_height)
  assert(preview_scale==scale_before and preview_foot==foot_before)
  wheel_event.pressed=false
  creator_input(wheel_event)
  assert(not ruler_drag and not preview_drag)
  draft.look[13]=saved_height
 select_page(1)
 assert(not custom_view())
 var style_click:=InputEventMouseButton.new()
 style_click.button_index=MOUSE_BUTTON_LEFT
 style_click.pressed=true
 for button:Rect2 in [VIEW_BUTTON,OUTFIT_BUTTON]:
  style_click.position=button.get_center()
  creator_input(style_click)
  assert(closeup==(button==VIEW_BUTTON) and bare_preview==(button==VIEW_BUTTON))
  creator_input(style_click)
  assert(not closeup and bare_preview)
 style_click.position=VIEW_BUTTON.get_center()
 creator_input(style_click)
 var outfit_action:=InputEventAction.new()
 outfit_action.action=&"creator_outfit"
 outfit_action.pressed=true
 for base_view:bool in [false,true]:
  style_click.position=OUTFIT_BUTTON.get_center()
  creator_input(style_click)
  assert(closeup and bare_preview==base_view)
 for base_view:bool in [false,true]:
  _unhandled_input(outfit_action)
  assert(closeup and bare_preview==base_view)
 style_click.position=VIEW_BUTTON.get_center()
 creator_input(style_click)
 select_page(0)
 assert(not bare_preview)
 assert(RANDOM_BUTTON.position.x>RESET_BUTTON.end.x)
 assert(ROTATE_BUTTON.position.x>OUTFIT_BUTTON.end.x)
 for i:int in range(DESIGN_NAMES.size()):
  style_click.position=gallery_cell(0,i,true).get_center()
  creator_input(style_click)
  assert(selected_design()==i and row==2)
 style_click.position=NEXT_BUTTON.get_center()
 creator_input(style_click)
 assert(page==6)
 style_click.position=PREVIOUS_BUTTON.get_center()
 creator_input(style_click)
 assert(page==0 and selected_design()==5)
 assert(skin_chip(5).has_point(Vector2(1325,feature_rect(5,0).get_center().y)))
 for tab:int in MALE_TABS:
  assert(feature_rect(tab,0).position.y==CREATOR_CONTENT_TOP)
  assert(feature_rect(tab,0).position.y>step_rect(0,MALE_TABS.size()).end.y)
 for step:int in [6,5,1,3,2,7]:
  creator_step(1)
  assert(page==step and not typing)
 creator_step(-1)
 assert(page==2)
 draft.look[0]=0
 select_page(4)
 assert(page==4 and creator_tabs().size()==8)
 draft.look[0]=1
 restore_visible_page()
 assert(page==2)
 for tab:int in [0,2,4]:
  for index:int in range(gallery_count(tab)):
   var icon:Texture2D=stage.anime_icon(tab,index)
   assert(icon==stage.anime_icon(tab,index) and icon.get_width()==160)
  select_page(tab)
  await get_tree().process_frame
 apply_design(2,false)
 closeup=true
 await get_tree().process_frame
 await get_tree().process_frame
 assert(stage.front.visible and stage.front.zoomed)
 assert(stage.front.texture==(preload("res://art/BaseSaten.png") if draft.look[CLOTHING]<4 else preload("res://art/TunicaFrontal.png")))
 closeup=false
 await get_tree().process_frame
 await get_tree().process_frame
 assert(stage.front.visible and not stage.front.zoomed)
 var previous_arm:int=draft.look[17]
 for view:int in [0,1,-1]:
  for amount:int in [0,50,100]:
   draft.look[17]=amount
   stage.front.present(draft.look,false,VALUES,view)
   var limbs:Vector3=stage.front.ink.get_shader_parameter("limbs")
   assert(is_equal_approx(limbs.x,(amount-50)*.005))
 draft.look[17]=previous_arm
 stage.front.present(draft.look,false,VALUES)
 assert(upgrade(draft.look.slice(0,35))[35]==0)
 var legacy_clothes:Array=upgrade(draft.look.slice(0,CLOTHING))
 assert(legacy_clothes[CLOTHING]==4 and choice_count(CLOTHING)==4)
 for style:int in range(4):
  legacy_clothes[CLOTHING]=style
  stage.front.present(legacy_clothes,false,VALUES)
  assert(stage.front.ink.get_shader_parameter("garb")==style)
  assert(stage.front.texture==preload("res://art/BaseSaten.png"))
  assert(stage.front.ink.get_shader_parameter("travel")==preload("res://scripts/travel_clothes.gd").sheet(style))
 stage.front.present(draft.look,false,VALUES)
 draft.look[9]=2
 var face_key:=Vector3i(1,0,0)
 var marked:Texture2D=stage.face_layer(face_key,draft.look,1)[0]
 var clear_face:Texture2D=stage.face_layer(face_key,draft.look,-1)[0]
 assert(hash(marked.get_image().get_data())!=hash(clear_face.get_image().get_data()))
 draft.look[35]=1
 assert(stage.face_layer(face_key,draft.look,-1)[0]==marked)
 assert(stage.face_layer(face_key,draft.look,1)[0]==clear_face)
 for direction:int in [1,-1,0]:
  rotate_preview()
  stage._process(0.)
  assert(stage.preview_side==direction)
  assert(stage.front.visible and stage.front.direction==direction)
  assert(stage.front.profile.visible==(direction!=0))
  var fixed_pose:Transform2D=stage.front.global_transform
  stage._process(.5)
  assert(stage.front.global_transform.is_equal_approx(fixed_pose))
  assert(stage.preview_step==-1)
  assert(stage.front.ink.get_shader_parameter("mark_right"))
  if direction!=0:
   var original_look:Array=draft.look.duplicate()
   Input.action_press(TOGGLE_GAIT)
   for cel:int in range(24):
    stage.preview_cycle=(cel+.5)/24.
    stage._process(0.)
    assert(stage.preview_step==cel and stage.preview_side==direction and not stage.front.visible)
    await get_tree().process_frame
   Input.action_release(TOGGLE_GAIT)
   stage._process(0.)
   assert(stage.front.visible and stage.preview_step==-1 and draft.look==original_look)
  bare_preview=true
  await get_tree().process_frame
  await get_tree().process_frame
  assert(stage.front.texture==preload("res://art/BaseSaten.png"))
  assert(stage.front.ink.get_shader_parameter("fitted"))
  bare_preview=false
  await get_tree().process_frame
  await get_tree().process_frame
  assert(not stage.front.fitted)
  assert((stage.front.transform.x.x<0)==(direction<0))
 rotate_preview()
 rotate_preview()
 stage._process(0.)
 assert(stage.front.direction==-1)
 rotate_preview()
 stage._process(0.)
 assert(stage.front.direction==0)
 draft.look=saved_look
 for i:int in range(PAGES.size()):
  select_page(i)
  await get_tree().process_frame
 select_page(7)
 assert(upgrade(BASE_LOOK.slice(0,32))[32]==1)
 draft.look[0]=1
 assert(stage.ARM_GUIDE.size()==ARMS.size())
 assert(ARM_ORDER.size()==ARMS.size() and ARM_ORDER[0]==9)
 for i:int in range(ARMS.size()):
  var arm:int=ARM_ORDER[i]
  assert(ARM_ORDER.find(arm)==i)
  var points:Vector4i=ARM_POINTS[arm]
  assert(points.x+points.y+points.z+points.w==3)
  draft.look[32]=ARM_ORDER[i-1]
  adjust_feature(1)
  apply_design(2,false)
  assert(draft.look[32]==arm and draft.look[4]==3)
  roll_look()
  assert(draft.look[32]==arm)
  draft.look=previous_looks.pop_back()
  assert(Rect2(Vector2.ZERO,stage.ORIGIN_ARMS.get_size()).encloses(stage.ARM_REGIONS[arm]))
  await get_tree().process_frame
 select_page(0)
 stage.open_skin_dialog()
 await get_tree().process_frame
 assert(Rect2(700,0,900,900).encloses(stage.skin_dialog.get_rect()))
 var prior_skin:Color=complexion(draft.look)
 var prior_side:int=preview_direction
 var prior_zoom:bool=closeup
 var prior_outfit:bool=bare_preview
 stage.skin_hex.text_changed.emit("#47B6E9")
 for control:Rect2 in [VIEW_BUTTON,OUTFIT_BUTTON,ROTATE_BUTTON]:
  style_click.position=control.get_center()
  creator_input(style_click)
  assert(stage.skin_dialog and stage.dialog_color().to_html(false)=="47b6e9")
 assert(closeup!=prior_zoom and bare_preview!=prior_outfit and preview_direction!=prior_side)
 closeup=prior_zoom
 bare_preview=prior_outfit
 preview_direction=prior_side
 stage.close_skin_dialog(false)
 assert(complexion(draft.look)==prior_skin)
 for field:int in CUSTOM_DYES:
  var previous:int=draft.look[field]
  stage.open_skin_dialog(field)
  stage.skin_hex.text_changed.emit("#47B6E9")
  assert(stage.dialog_color().to_html(false)=="47b6e9")
  stage.close_skin_dialog(false)
  assert(draft.look[field]==previous)
  stage.open_skin_dialog(field)
  stage.skin_hex.text_changed.emit("#000000")
  stage.close_skin_dialog(true)
  assert(draft.look[field]==-1)
  var saved:=ConfigFile.new()
  saved.set_value("vigilia","profile",draft)
  var loaded:=ConfigFile.new()
  assert(loaded.parse(saved.encode_to_text())==OK)
  assert(upgrade(loaded.get_value("vigilia","profile").look)[field]==-1)
  draft.look=previous_looks.pop_back()
  assert(draft.look[field]==previous)
 draft.look[0]=1
 apply_design(2,false)
 draft.look[INITIAL_WEAPON_INDEX]=-1
 draft.label=" "
 var count:int=creator_tabs().size()
 style_click.position=step_rect(count,count).get_center()
 creator_input(style_click)
 assert(page==0 and not typing)
 select_page(7)
 roll_look()
 assert(not arm_ready())
 draft.look=previous_looks.pop_back()
 creator_input(style_click)
 creator_step(1,true)
 assert(page==7 and not typing and not arm_ready())
 await get_tree().process_frame
 adjust_feature(-1)
 assert(draft.look[32]==ARM_ORDER.back())
 draft.look=previous_looks.pop_back()
 assert(not arm_ready())
 adjust_feature(1)
 assert(draft.look[32]==ARM_ORDER.front())
 creator_input(style_click)
 assert(typing and arm_ready() and not can_save_profile())
 draft.label="Vigilia"
 var steps:Array=creator_tabs()
 for i:int in range(steps.size()):
  style_click.position=step_rect(i,steps.size()).get_center()+Vector2(0,19)
  if typing: name_input(style_click)
  else: creator_input(style_click)
  assert(not typing and page==steps[i] and draft.label=="Vigilia")
 style_click.position=step_rect(steps.size(),steps.size()).get_center()
 creator_input(style_click)
 assert(typing and draft.label=="Vigilia")
 draft.label=" "
 var hidden_click:=InputEventMouseButton.new()
 hidden_click.button_index=MOUSE_BUTTON_LEFT
 hidden_click.pressed=true
 hidden_click.position=NAME_SAVE.get_center()
 name_input(hidden_click)
 assert(typing and not missing_name)
 await get_tree().process_frame
 commit_profile()
 assert(typing and missing_name and panel=="creator")
 var back:=InputEventAction.new()
 back.action=&"ui_cancel"
 back.pressed=true
 name_input(back)
 assert(not typing and panel=="creator" and page==7 and arm_ready())
 draft.label=DESIGN_NAMES[2]
 outfit.clear()
 var enter:=InputEventKey.new()
 enter.keycode=KEY_ENTER
 enter.pressed=true
 get_viewport().push_input(enter)
 assert(typing and panel=="creator" and can_save_profile())
 await get_tree().process_frame
 var submit:=InputEventAction.new()
 submit.action=&"ui_text_submit"
 submit.pressed=true
 name_input(submit)
 assert(not typing and profile.label==DESIGN_NAMES[2])
 assert(hero==0 and female)
 for inventory:bool in [true,false]:
  shop(0,inventory)
  await get_tree().process_frame
  await get_tree().process_frame
  assert(stage.fitting_front.visible and stage.fitting_front.direction==0)
  assert(stage.fitting_front.last==profile.look and not stage.fitting_front.zoomed)
 panel=""
 await get_tree().process_frame
 await get_tree().process_frame
 assert(not stage.fitting_front.visible)
 var saved_arm:int=profile.look[32]
 profile.look[32]=5
 assert(arm_points().y==3 and attack_cost(false)==13 and attack_cost(true)==34)
 profile.look[32]=9
 assert(attack_cost(false)==14 and attack_cost(true)==32)
 profile.look[32]=saved_arm
 auto_move=1
 for tick:int in range(12): _physics_process(1.0/120.0)
 assert(gait>0)
 await get_tree().process_frame
 auto_move=0
 attack(false)
 await get_tree().process_frame
 assert(profile.look[0]==1)
 assert(stage.hud_face.visible and stage.hud_face.direction==0 and stage.hud_face.last==profile.look)
 profile.look[4]=1
 await get_tree().process_frame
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

var equipment_ids:Array[int]=[]
const BAG_COLUMNS:=9
var inventory_slots:Array[int]=[]

func move_equipment(dx:int,dy:int)->void:
 if panel=="shop":
  if dx: shop(posmod(slot+dx,SLOTS.size()))
  else: focus=posmod(focus+dy,options.size())
  return
 item_hint=true
 var slots:int=SLOTS.size()
 var spare:int=options.size()-slots
 if focus<slots:
  if dx:
   focus=focus^1
  elif spare>0 and focus+2*dy>=slots:
   focus=slots+mini(spare-1,4+4*(focus%2))
  else:
   focus=posmod(focus+2*dy,slots)
  return
 var index:int=focus-slots
 if dx:
  focus=slots+posmod(index+dx,spare)
 elif index<BAG_COLUMNS and dy<0:
  focus=slots-2+int(index>=6)
 else:
  focus=slots+clampi(index+dy*BAG_COLUMNS,0,spare-1)

func shop(s:int,inventory:bool=false)->void:
 slot=s
 var choices:Array[String]=[]
 equipment_ids.clear()
 inventory_slots.clear()
 if inventory:
  set_bag_page(0)
  for category:int in range(SLOTS.size()):
   inventory_slots.append(category)
   equipment_ids.append(item(hero,category))
   choices.append(tr(SLOTS[category]))
  for category:int in range(SLOTS.size()):
   for variant:int in range(4):
    if variant==item(hero,category): continue
    if variant!=0 and not owned.has("%d/%d/%d"%[hero,category,variant]): continue
    inventory_slots.append(category)
    equipment_ids.append(variant)
    choices.append(tr(SLOTS[category]))
  menu("inventory",tr("Inventario"),"",choices)
  focus=s
  return
 for i:int in range(4):
  equipment_ids.append(i)
  var label:String=["Original","Carmesí","Escarcha","Amatista"][i]
  var state:="Equipado" if item(hero,s)==i else ("%d almas"%cost(i) if cost(i)>0 else "Equipar")
  choices.append(label+"     ·     "+state)
 menu("shop","Osario","¿Qué buscas? Mi espalda agradecerá cualquier venta.",choices)
 focus=maxi(0,equipment_ids.find(item(hero,s)))

# One appearance slot. Indices correspond to the selectors below.
# Presentation order is independent of the IDs stored in look[32].
const ARM_ORDER:=[9,2,5,7,4,10,3,1,11,8,6,0]
# Strength, dexterity, intelligence, endurance. Indexed by saved weapon ID.
const ARM_POINTS:=[
 Vector4i(1,0,0,2),Vector4i(3,0,0,0),Vector4i(2,0,0,1),Vector4i(0,2,1,0),
 Vector4i(1,1,0,1),Vector4i(0,3,0,0),Vector4i(0,0,3,0),Vector4i(0,0,0,3),
 Vector4i(0,1,2,0),Vector4i(1,2,0,0),Vector4i(0,0,2,1),Vector4i(1,0,2,0)]
const ARM_ATTRIBUTES:=["FUE","DEX","INT","RES"]

func arm_points()->Vector4i:
 if hero!=0 or profile.is_empty(): return Vector4i.ZERO
 return ARM_POINTS[profile.look[INITIAL_WEAPON_INDEX]]

func attack_cost(big:bool)->int:
 var points:Vector4i=arm_points()
 return 34-2*points.x if big else 16-points.y

const ARMS:=["Puños con guantes","Hacha a dos manos","Espadón gigante","Daga a una mano","Espada a una mano","Arco","Libro de hechicería","Espada y escudo","Revólver y daga","Katana","Magia oscura","Hechicería de sangre"]
const PAGES:=["Estilo inicial","Cuerpo","Cabello","Rostro","Barba","Piel","Linaje","Arma principal"]
const CLOTHING:=36
const CLOTH_FIELDS:=[0,CLOTHING,4]

func creator_fields()->Array:
 return CLOTH_FIELDS if page==0 and draft.look[0]==1 else FIELDS[page]

const FIELDS:=[[0,4],[1,13,14,15,16,17,18,19],[4,5,34,33,25,12],[6,7,8,20,21,22],[10,11],[3,9,23,24,35],[26,30,31],[32]]
const LABELS:=["Sexo","Complexión","Estatura","Piel","Peinado","Color del pelo","Ojos","Iris","Cejas","Marcas","Estilo","Color","Color de cejas","Altura","Pecho","Cintura","Glúteos","Brazos","Muslos","Definición","Mandíbula","Nariz","Tamaño de ojos","Pigmento","Intensidad","Intensidad","Linaje","","","","Orejas","Cuernos","Arma principal","Color de mechas","Distribución","Lado","Ropa inicial"]
const HAIR:=["802222","201c24","51332b","99502b","dca65e","f3dfb2","b9bdcc","e0edfa","364877","683a74","32615b"]
const AUTO_STREAK:=11
const CUSTOM_DYES:=[5,33,12,7,23]
const DYE_START:=951.
const DYE_STEP:=39.

static func dye_button(y:float)->Rect2:
 return Rect2(1406,y-21,87,42)

const VALUES:=[
 ["Masculino","Femenino"],["Atlética","Esbelta","Media","Robusta"],["Media","Baja","Alta"],
 ["fffefa","ffe5ce","efc39d","d29470","ac7154","805345","5c3933"],
 ["Ondas","Degradado","Coleta","Melena","Recogido","Coleta larga","Ondas largas","Corte alto","Calvo","Rapado","Cresta"],HAIR,
 ["Naturales","Almendrados","Abiertos"],["614332","7caeee","5ecca1","ffbf53","a492fa","e54b43","cceaff","82cdd0"],
 ["Naturales","Rectas","Angulares","Pobladas"],["Ninguna","Ceja","Mejilla","Doble","Banda de guerra","Ceniza","Pecas","Lunares","Cruz","Lágrimas","Constelación","Media luna","Diamante","Garras","Eclipse","Tríada","Rayo"],
 ["Sin barba","Perilla","Bigote","Recortada","Larga","Bigote y perilla","Barba media","Barba tupida","Sombra","Candado","Patillas","Punta"],HAIR,HAIR,
 [],[],[],[],[],[],[],[],[],[],["752825","c3423d","282535","ebdab9","456a94","749688","87517f","e39845"],[],[],["Humano","Elfo","Goblin","Demonio","Elfo lunar","Orco"],[],[],[],["Humanas","Élficas","Goblin","Infernales","Largas","Orcas"],["Ninguno","Curvos","Estriados","Marfil"],ARMS,HAIR,["Mechas","Raíces"],["Izquierda","Derecha"],["Rastreadora","Curtidora","Caminante","Vigía","Original"]]
const MIN_HEIGHT_CM:=148
const MAX_HEIGHT_CM:=200
const LIMITS:={13:[MIN_HEIGHT_CM,MAX_HEIGHT_CM],14:[0,100],15:[0,100],16:[0,100],17:[0,100],18:[0,100],19:[0,100],20:[0,100],21:[0,100],22:[0,100],24:[0,100],25:[0,100],27:[0,255],28:[0,255],29:[0,255]}
const PALETTES:=[3,5,7,11,12,23,33]
var profile:Dictionary={}
const BASE_LOOK:=[0,0,0,0,0,2,0,2,0,0,0,2,2,175,50,50,50,50,50,50,50,50,50,0,80,0,0,255,209,171,0,0,1,AUTO_STREAK,0,0,4]
var draft:Dictionary={}
const DESIGN_NAMES:=["Bruma","Ascua","Noche","Alba","Umbral","Acero"]
# Hair, dye, iris, marking, height, chest, waist, hip, arms, thighs, definition.
const BRUMA_ORANGE:=-1-0xd57638
const FEMALE_DYES:=[BRUMA_ORANGE,0,7,5,8,6]
const STYLE_LINEAGE:=[4,3,0,0,1,5]
const DESIGNS:=[
 [2,7,5,4,190,84,48,57,88,68,95],
 [0,0,3,3,178,65,41,58,66,74,78],
 [3,1,4,9,167,42,37,41,24,36,37],
 [5,5,1,6,171,61,42,63,38,53,52],
 [6,9,6,10,183,47,38,54,49,56,61],
 [1,6,2,2,196,74,69,67,81,76,88]]
var preview_direction:int=0

func rotate_preview()->void:
 if draft.look[0]==1 and draft.look[10]==0:
  preview_direction=1 if preview_direction==0 else (-1 if preview_direction==1 else 0)
 else:
  preview_direction=-1 if preview_direction>=0 else 1

func choice_count(k:int)->int:
 if k==CLOTHING: return VALUES[CLOTHING].size()-1
 if k==33: return AUTO_STREAK+1
 return VALUES[k].size()-int(k==7 and draft.look[0]==0)

const ICON_LOOK:=[1,1,0,0,3,1,0,7,0,0,0,1,1,171,61,37,58,24,52,37,50,50,50,4,80,15,0,255,209,171,0,0,1,AUTO_STREAK,0,0,4]

func apply_design(i:int,record:bool=true)->void:
 if record: remember()
 draft.look=design_look(i,draft.look)

static func design_look(i:int,base:Array)->Array:
 var look:=base.duplicate()
 var ids:=[4,5,7,9,13,14,15,16,17,18,19]
 for j:int in range(ids.size()): look[ids[j]]=DESIGNS[i][j]
 look[1]=[0,0,1,2,2,3][i]
 look[10]=0 if look[0] else [4,1,0,0,2,3][i]
 look[11]=look[5]
 if look[0]==1:
  look[5]=FEMALE_DYES[i]
  look[33]=AUTO_STREAK
  look[34]=0
  if i==2:
   look[9]=0
   look[33]=1
   look[34]=1
  elif i==0:
   look[3]=1
   look[33]=7
 look[12]=1 if i==0 else look[5]
 look[23]=[1,0,4,0,3,2][i]
 look[24]=80
 look[25]=100 if i==2 and look[0]==1 else 15
 look[26]=STYLE_LINEAGE[i]
 apply_lineage(look)
 if i==0 and look[0]==1: set_skin(look,SKIN_SWATCHES[1])
 # Silhouette, facial structure and hair highlights for each portrait.
 var variants:Array=[
  [[186,72,48,53,75,64,78,66,56,46,24],[180,61,36,64,36,57,39,57,51,48,0]],
  [[179,62,43,51,66,64,75,57,53,49,21],[172,54,41,57,53,59,69,48,46,53,24]],
  [],[],
  [[181,50,43,48,45,48,49,44,52,54,32],[178,56,34,62,31,54,34,42,49,56,30]],
  [[193,74,63,59,81,73,83,72,59,45,18],[184,65,56,62,72,70,80,61,55,47,19]]]
 if variants[i]:
  var values:Array=variants[i][look[0]]
  for j:int in range(10): look[13+j]=values[j]
  look[25]=values[10]
  look[8]=[3,2,0,0,1,2][i]
  look[6]=[0,1,0,0,2,1][i]
 else:
  for k:int in [6,8,20,21,22]: look[k]=BASE_LOOK[k]
  if i==3 and look[0]==1:
   look[15]=34
   look[16]=66
   look[17]=30
   look[19]=32
 return look

const PREVIEW_HEIGHT:float=preload("res://scripts/creator_front.gd").PREVIEW_HEIGHT
const MIN_PREVIEW_SCALE:=0.9
const RULER_MAX_SCALE:=1.6
const RULER:=Rect2(24,32,184,706)
var ruler_drag:=false

func ruler_visible()->bool:
 if closeup and not custom_view(): return false
 return preview_scale<=RULER_MAX_SCALE

func ruler_value(y_pos:float)->void:
 draft.look[13]=clampi(roundi((738-y_pos)*175/PREVIEW_HEIGHT),MIN_HEIGHT_CM,MAX_HEIGHT_CM)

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
 apply_lineage(draft.look)

static func apply_lineage(a:Array)->void:
 var id:int=a[26]
 a[30]=[0,1,2,3,4,5][id]
 a[31]=1 if id==3 else 0
 set_skin(a,[SKIN_SWATCHES[a[3]],"eab996","84af5b","bc4842","9599d5","66856c"][id])

static func upgrade(a:Array)->Array:
 var legacy:=a.size()<32
 if a.size()==12: a.append(a[5])
 if a.size()==13: a.append([175,165,182][a[2]])
 while a.size()<BASE_LOOK.size(): a.append(BASE_LOOK[a.size()])
 if a[CLOTHING]<0 or a[CLOTHING]>4: a[CLOTHING]=4
 if a[4]==11: a[4]=2 # Retired half ponytail.
 if legacy: set_skin(a,SKIN_SWATCHES[a[3]])
 return a

func remember()->void:
 if previous_looks.size()>0 and previous_looks.back()==draft.look: return
 previous_looks.append(draft.look.duplicate())
 if previous_looks.size()>64: previous_looks.pop_front()

const CREATOR_CONTENT_TOP:=222
const ARROW_LEFT_X:=965.
const ARROW_RIGHT_X:=1445.
const ARROW_HALF_SIZE:=Vector2(12,15)

static func feature_rect(tab:int,i:int)->Rect2:
 if tab==2:
  if i==0: return gallery(tab)
  return Rect2(713,CREATOR_CONTENT_TOP+199+(i-1)*52,780,48)
 var spacing:int=65 if tab==1 else 75
 return Rect2(713,CREATOR_CONTENT_TOP+i*spacing,780,spacing-5)

func slide_value(k:int,x_pos:float)->void:
 var lim:Array=LIMITS[k]
 draft.look[k]=roundi(lerpf(lim[0],lim[1],clampf((x_pos-959)/414,0,1)))

const INITIAL_WEAPON_INDEX:=32

func roll_look()->void:
 remember()
 for k:int in range(VALUES.size()):
  if k==INITIAL_WEAPON_INDEX: continue
  if LIMITS.has(k):
   draft.look[k]=randi_range(LIMITS[k][0],LIMITS[k][1])
  else: draft.look[k]=randi_range(0,choice_count(k)-1)
 lineage_changed()
 draft.look[12]=draft.look[5]
 if draft.look[0]==1: draft.look[10]=0
 restore_visible_page()
 dragging=-1

var page:=0
var row:=0
var typing:=false
var select_name:=false
const PREVIEW_AREA:=Rect2(0,0,700,770)
var preview_scale:float=1.
var preview_foot:float=738.
var preview_drag:bool=false
var closeup:=false:
 set(value):
  closeup=value
  preview_scale=1.
  preview_foot=738.
  preview_drag=false

func custom_view()->bool:
 return preview_scale!=1. or preview_foot!=738.

func move_preview(factor:float,anchor:float,shift:float)->void:
 var height:float=PREVIEW_HEIGHT*draft.look[13]/175.
 var frontal:bool=draft.look[0]==1 and draft.look[10]==0
 var limit:float=(.77*3120. if frontal else 2250.)/height
 if closeup and not custom_view():
  preview_scale=limit
  preview_foot=622.+2580.*.77 if frontal else 2250.+(129. if draft.look[31] else 100.)
 var previous:float=preview_scale
 preview_scale=clampf(previous*factor,MIN_PREVIEW_SCALE,limit)
 var span:float=height*preview_scale
 var target:float=anchor+(preview_foot-anchor)*preview_scale/previous+shift
 preview_foot=clampf(target,minf(738.,span+90.),maxf(738.,span+170.))
 if closeup and not custom_view(): closeup=false
 if ruler_drag and not ruler_visible():
  ruler_drag=false
  dragging=-1

func preview_mouse(event:InputEvent)->bool:
 if event is InputEventMouseMotion and preview_drag:
  preview_drag=bool(event.button_mask&MOUSE_BUTTON_MASK_LEFT)
  if preview_drag: move_preview(1.,0.,event.relative.y)
  return true
 if not event is InputEventMouseButton: return false
 if event.button_index==MOUSE_BUTTON_LEFT: preview_drag=false
 if not event.pressed or not PREVIEW_AREA.has_point(event.position): return false
 if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  var steps:float=event.factor if event.factor>0 else 1.
  move_preview(pow(1.14,steps if event.button_index==MOUSE_BUTTON_WHEEL_UP else -steps),event.position.y,0.)
  return true
 if event.button_index==MOUSE_BUTTON_LEFT and (not ruler_visible() or not RULER.has_point(event.position)):
  preview_drag=true
  return true
 return false
var missing_name:=false

func hero_name(id:int)->String:
 return profile.label if id==0 and not profile.is_empty() else NAMES[FORMS[id]]

func edit_profile()->void:
 draft=profile.duplicate(true) if profile else {"label":"","look":BASE_LOOK.duplicate()}
 upgrade(draft.look)
 draft.look[13]=clampi(draft.look[13],MIN_HEIGHT_CM,MAX_HEIGHT_CM)
 if not profile:
  draft.look[CLOTHING]=0
  draft.look[0]=int(female)
  draft.look[INITIAL_WEAPON_INDEX]=-1
  apply_design(2)
 baseline=draft.look.duplicate()
 previous_looks.clear()
 bare_preview=false
 preview_direction=0
 dragging=-1
 panel="creator"
 boxes.clear()
 page=0
 row=0
 typing=false
 missing_name=false
 closeup=true

const NAME_BACK:=Rect2(815,500,220,56)
const NAME_SAVE:=Rect2(1100,500,300,56)
const NAME_CHARS:="ABCDEFGHIJKLMNOPQRSTUVWXYZÑÁÉÍÓÚabcdefghijklmnopqrstuvwxyzñáéíóú0123456789 "
var name_index:int=-1

const UNDO_BUTTON:=Rect2(1124,55,116,50)
const RESET_BUTTON:=Rect2(1248,55,136,50)
const RANDOM_BUTTON:=Rect2(1392,55,102,50)
const VIEW_BUTTON:=Rect2(85,780,150,56)
const OUTFIT_BUTTON:=Rect2(245,780,170,56)
const ROTATE_BUTTON:=Rect2(425,780,200,56)
const PREVIOUS_BUTTON:=Rect2(713,756,180,56)
const NEXT_BUTTON:=Rect2(1214,756,280,56)

func arm_ready()->bool:
 var arm:int=draft.look[INITIAL_WEAPON_INDEX]
 return arm>=0 and arm<ARMS.size()

func can_save_profile()->bool:
 return arm_ready() and not draft.label.strip_edges().is_empty()

func begin_name(pad:bool=false)->void:
 if not arm_ready(): return
 if page==1: bare_preview=false
 typing=true
 dragging=-1
 ruler_drag=false
 missing_name=false
 select_name=not draft.label.is_empty()
 name_index=0 if pad else -1

func name_input(event:InputEvent)->void:
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if click and navigate_creator(event.position): return
 var pad:=event is InputEventJoypadButton
 if event.is_action_pressed(&"ui_cancel") or (click and NAME_BACK.has_point(event.position)):
  typing=false
  if page==1: bare_preview=true
  missing_name=false
  select_name=false
  return
 if event.is_action_pressed(&"ui_text_submit") or (pad and event.is_action_pressed(&"ui_accept")) or (click and NAME_SAVE.has_point(event.position) and can_save_profile()):
  commit_profile()
  return
 var letter:String=""
 var erase:=event.is_action_pressed(&"ui_text_backspace",true)
 if pad and event.pressed:
  name_index=maxi(name_index,0)
  if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
   name_index=posmod(name_index+(1 if event.is_action_pressed(&"ui_down") else -1),NAME_CHARS.length())
  elif event.is_action_pressed(&"ui_right"): letter=NAME_CHARS[name_index]
  elif event.is_action_pressed(&"ui_left"): erase=true
 elif event is InputEventKey and event.pressed:
  name_index=-1
  if event.is_action_pressed(&"ui_text_select_all"): select_name=true
  elif event.unicode>=32 and not event.ctrl_pressed and not event.meta_pressed and not event.echo:
   letter=String.chr(event.unicode)
 if erase or not letter.is_empty():
  if select_name: draft.label=""
  select_name=false
  if erase: draft.label=draft.label.left(-1)
  elif draft.label.length()<16: draft.label+=letter
  missing_name=false

func commit_profile()->void:
 if not typing or not arm_ready(): return
 draft.label=draft.label.strip_edges()
 if draft.label.is_empty():
  typing=true
  missing_name=true
  return
 typing=false
 select_name=false
 profile=draft.duplicate(true)
 female=profile.look[0]==1
 if hero!=0:
  hero=0
  axe_out=false
 panel=""
 save_progress()
 notify("Perfil guardado  ·  "+profile.label)

const FEMALE_TABS:=[0,6,5,1,3,2,7]
const MALE_TABS:=[0,6,5,1,3,2,4,7]

func creator_tabs()->Array:
 return FEMALE_TABS if draft.look[0]==1 else MALE_TABS

func restore_visible_page()->void:
 if page not in creator_tabs(): select_page(2)
 row=mini(row,creator_fields().size()-1)

const STEP_LABELS:=["Estilo","Cuerpo","Cabello","Rostro","Barba","Piel","Linaje","Arma"]

static func step_rect(index:int,count:int)->Rect2:
 var spacing:float=780./count
 return Rect2(713.+(index-.5)*spacing,137.,spacing,76.)

func navigate_creator(point:Vector2)->bool:
 var steps:Array=creator_tabs()
 for i:int in range(steps.size()+1):
  if not step_rect(i,steps.size()).has_point(point): continue
  if i==steps.size():
   if not typing: begin_name()
  elif typing or page!=steps[i]:
   missing_name=false
   select_name=false
   select_page(steps[i])
  return true
 return false

func creator_step(delta:int,pad:bool=false)->void:
 var steps:Array=creator_tabs()
 var next:int=steps.find(page)+delta
 if next<0:
  pause_game()
 elif next>=steps.size():
  begin_name(pad)
 else:
  select_page(steps[next])

func select_page(j:int)->void:
 var target:=posmod(j,PAGES.size())
 if target not in creator_tabs(): target=2
 if target==1 and (page!=1 or typing): bare_preview=true
 elif page==1 and target!=1: bare_preview=false
 page=target
 row=0
 dragging=-1
 closeup=page not in [1,7]
 typing=false

func selected_design()->int:
 for i:int in range(DESIGN_NAMES.size()):
  var dye:int=FEMALE_DYES[i] if draft.look[0]==1 else DESIGNS[i][1]
  if draft.look[4]==DESIGNS[i][0] and draft.look[5]==dye and draft.look[26]==STYLE_LINEAGE[i]:
   return i
 return -1

func adjust_feature(step:int)->void:
 if page==0 and creator_fields()[row]==4:
  apply_design(posmod(maxi(0,selected_design())+step,DESIGN_NAMES.size()))
  return
 var k:int=creator_fields()[row]
 remember()
 if LIMITS.has(k):
  draft.look[k]=clampi(draft.look[k]+step,LIMITS[k][0],LIMITS[k][1])
  return
 if k==INITIAL_WEAPON_INDEX:
  var position:int=ARM_ORDER.find(draft.look[k])
  if position<0 and step<0: position=0
  draft.look[k]=ARM_ORDER[posmod(position+step,ARM_ORDER.size())]
  return
 if k in CUSTOM_DYES and draft.look[k]<0:
  draft.look[k]=0 if step>0 else choice_count(k)-1
  return
 if k==CLOTHING and draft.look[k]==4:
  draft.look[k]=0 if step>0 else 3
 else:
  draft.look[k]=posmod(draft.look[k]+step,choice_count(k))
 if k==CLOTHING:
  bare_preview=false
  closeup=false
 if k==0:
  apply_design(2,false)
 if k==26: lineage_changed()
 if k==3: set_skin(draft.look,SKIN_SWATCHES[draft.look[3]])

static func gallery(tab:int,with_clothing:bool=false)->Rect2:
 if tab==2: return Rect2(713,CREATOR_CONTENT_TOP,780,194)
 if tab==0: return Rect2(713,CREATOR_CONTENT_TOP+(158 if with_clothing else 92),780,364)
 return Rect2(713,CREATOR_CONTENT_TOP+186,780,266) if tab==4 else Rect2(713,572,780,150)

static func gallery_count(tab:int)->int:
 return DESIGN_NAMES.size() if tab==0 else VALUES[4 if tab==2 else 10].size()

static func gallery_cell(tab:int,i:int,with_clothing:bool=false)->Rect2:
 var area:=gallery(tab,with_clothing)
 if tab==0: return Rect2(area.position+Vector2(260*(i%3),182*(i/3)),Vector2(256,177))
 var h:=area.size.y/2
 var w:=area.size.x/mini(6,gallery_count(tab)-6*(i/6))
 return Rect2(area.position+Vector2(w*(i%6),h*(i/6)),Vector2(w-4,h-5))

static func skin_chip(tab:int)->Rect2:
 if tab==5: return Rect2(1300,feature_rect(tab,0).position.y,191,70)
 return Rect2()

func creator_input(event:InputEvent)->void:
 if dragging<0 and preview_mouse(event):
  get_viewport().set_input_as_handled()
  return
 var stage:=get_node("Stage")
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not typing:
  var point:Vector2=event.position
  if VIEW_BUTTON.has_point(point) or OUTFIT_BUTTON.has_point(point) or ROTATE_BUTTON.has_point(point):
   dragging=-1
   ruler_drag=false
   if VIEW_BUTTON.has_point(point): closeup=not closeup
   elif OUTFIT_BUTTON.has_point(point): bare_preview=not bare_preview
   else: rotate_preview()
   get_viewport().set_input_as_handled()
   return
 if stage.skin_dialog:
  if event.is_action_pressed(&"ui_cancel"):
   stage.close_skin_dialog(false)
   get_viewport().set_input_as_handled()
  elif stage.color_navigation(event):
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed(&"creator_color") and creator_fields()[row] in CUSTOM_DYES:
  stage.open_skin_dialog(creator_fields()[row])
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
  if navigate_creator(p): return
  if skin_chip(page).has_point(p):
   typing=false
   select_name=false
   stage.open_skin_dialog()
   get_viewport().set_input_as_handled()
   return
  if ruler_visible() and RULER.has_point(p):
   remember()
   dragging=13
   ruler_drag=true
   ruler_value(p.y)
   return
  if page in [0,2,4] and gallery(page,draft.look[0]==1).has_point(p):
   for i:int in range(gallery_count(page)):
    if not gallery_cell(page,i,draft.look[0]==1).has_point(p): continue
    if page!=0: row=0
    if page==0:
     row=creator_fields().find(4)
     apply_design(i)
    else:
     remember()
     draft.look[4 if page==2 else 10]=i
    return
   return
  if PREVIOUS_BUTTON.has_point(p):
   creator_step(-1)
   return
  if RANDOM_BUTTON.has_point(p): roll_look()
  if UNDO_BUTTON.has_point(p):
   if previous_looks: draft.look=previous_looks.pop_back()
   restore_visible_page()
  if NEXT_BUTTON.has_point(p):
   creator_step(1)
   return
  if RESET_BUTTON.has_point(p):
   remember()
   draft.look=baseline.duplicate()
   restore_visible_page()
  for i:int in range(creator_fields().size()):
   if page==0 and creator_fields()[i]==4: continue
   var field:=feature_rect(page,i)
   if field.has_point(p):
    var k:int=creator_fields()[i]
    if k not in PALETTES and not LIMITS.has(k):
     var center_y:float=field.get_center().y
     for direction:int in [-1,1]:
      var center:=Vector2(ARROW_LEFT_X if direction<0 else ARROW_RIGHT_X,center_y)
      if Rect2(center-ARROW_HALF_SIZE,ARROW_HALF_SIZE*2.).has_point(p):
       row=i
       adjust_feature(direction)
       return
     return
    row=i
    if k in PALETTES:
     if k in CUSTOM_DYES and dye_button(feature_rect(page,i).get_center().y).has_point(p):
      stage.open_skin_dialog(k)
      get_viewport().set_input_as_handled()
      return
     var j:=roundi((p.x-DYE_START)/DYE_STEP) if k in CUSTOM_DYES else roundi((p.x-965)/48)
     if j>=0 and j<choice_count(k):
      remember()
      draft.look[k]=j
      if k==3: set_skin(draft.look,SKIN_SWATCHES[j])
    elif LIMITS.has(k):
     if p.x>=935:
      remember()
      dragging=k
      slide_value(k,p.x)
  return
 if not event is InputEventKey or not event.pressed: return
 var key:int=event.keycode
 if event.echo and key not in [KEY_BACKSPACE,KEY_LEFT,KEY_RIGHT]: return
 match key:
  KEY_ESCAPE: pause_game()
  KEY_Q: creator_step(-1)
  KEY_E,KEY_TAB: creator_step(1)
  KEY_UP,KEY_DOWN: row=posmod(row+(1 if key==KEY_DOWN else -1),creator_fields().size())
  KEY_A,KEY_LEFT: adjust_feature(-1)
  KEY_D,KEY_RIGHT: adjust_feature(1)
  KEY_Z:
   if event.ctrl_pressed or event.meta_pressed:
    if previous_looks: draft.look=previous_looks.pop_back()
    restore_visible_page()
   else: closeup=not closeup
  KEY_ENTER,KEY_KP_ENTER: creator_step(1)

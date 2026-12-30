extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics

class Arena extends Game:
 func _ready()->void:
  test_mode=true
  for action:StringName in [&"pause_game",&"move_down"]:
   if not InputMap.has_action(action): InputMap.add_action(action)
  set_physics_process(false)
  prepare_combo()
  select_starting_hero()

var g:Arena
var failures:int=0
var checks:int=0
var hz:int
var side:int
var dt:float

func _initialize()->void:
 call_deferred("run")

func check(ok:bool,what:String)->void:
 checks+=1
 if ok: return
 failures+=1
 push_error("%s, %d Hz, lado %d"%[what,hz,side])

func reset()->void:
 g.spawn()
 g.x=-13.
 g.auto_move=0
 g.side=side
 g.foes.clear()

func add(id:int,distance:float)->Dictionary:
 g.add_creature(id,0,g.x+distance*side,Vector2(-24.,-2.))
 var enemy:Dictionary=g.foes.back()
 enemy.arrival=0.
 enemy.cool=8.
 enemy.side=-side
 return enemy

# Las entradas se evalúan sobre el AnimationPlayer y la forma de contacto reales.
func facing()->void:
 for defense:bool in [false,true]:
  reset()
  g.side=-side
  g.auto_move=side
  g.perform_action(&"parry" if defense else &"light_attack")
  check(g.side==side,"Dirección y acción en el mismo paso")
  g.auto_move=-side
  g._physics_process(dt)
  check(g.side==side,"Mantener el perfil elegido durante la acción")
  reset()
  var target:=add(T.SOLDIER,1.52)
  g.toggle_target()
  g.perform_action(&"dodge_roll")
  for i:int in hz:
   if g.remaining("dash")<.07: break
   g._physics_process(dt)
  check((target.x-g.x)*side<0.,"Cruce real durante la rodada")
  g.perform_action(&"parry" if defense else &"light_attack")
  var wait_time:float=.15 if defense else .09+Game.Combo.TIMES[0].x
  for i:int in ceili(wait_time*hz): g._physics_process(dt)
  check(g.side==-side and (g.guarding if defense else target.hp<target.max),"Acción reservada contra el blanco tras el cruce")

func arena_boundary()->void:
 reset()
 var target:Dictionary=add(T.SOLDIER,1.8)
 g.toggle_target()
 check(is_same(g.focus_enemy,target),"Fijar un rival de la misma arena")
 target.arena=Vector2(target.x-.5,target.x+.5)
 g.target_lock(dt)
 check(g.focus_enemy.is_empty(),"Soltar el blanco fuera de la arena")
 g.toggle_target()
 check(g.focus_enemy.is_empty(),"No fijar un rival de otra arena")
 g.duel.target=target
 g.timers.counter=.25
 g.side=-side
 g.request_attack(false)
 check(g.side==-side and g.duel.cut!=Game.Duel.Cut.REPLY,"La respuesta no atraviesa el límite")

func inputs()->void:
 for heavy:bool in [false,true]:
  reset()
  var before:int=g.serial
  g.start_parry()
  g.request_attack(heavy)
  check(g.remaining("buffer")==0.,"El desvío activo exige confirmar el choque")
  for i:int in ceili((Game.PARRY_WINDOW+.02)*hz): g._physics_process(dt)
  g.request_attack(heavy)
  check(g.remaining("buffer")>0. and g.serial==before,"Reserva durante la recogida")
  for i:int in ceili(.2*hz):
   g._physics_process(dt)
   if g.remaining("guard_raise")>0.: check(g.serial==before,"Respetar la pose de guardia")
  check(g.serial==before+1 and g.strong==heavy and g.stamina==Game.STAMINA_MAX,"Una única salida de guardia")
  reset()
  before=g.serial
  g.start_parry()
  for i:int in ceili((Game.PARRY_WINDOW+.02)*hz): g._physics_process(dt)
  g.request_attack(heavy)
  g.hurt(1)
  for i:int in ceili(.55*hz): g._physics_process(dt)
  check(g.serial==before and g.remaining("buffer")==0.,"Una herida descarta la orden en reserva")
 reset()
 var serial:int=g.serial
 g.perform_action(&"light_attack")
 g._physics_process(Game.Combo.link_at(0)-Game.Combo.BUFFER)
 g.perform_action(&"light_attack")
 for i:int in ceili(Game.Combo.BUFFER*hz): g._physics_process(dt)
 check(g.combo==2 and g.serial==serial+2,"Primer instante válido del enlace")
 reset()
 serial=g.serial
 g.timers.land=.085
 g.perform_action(&"heavy_attack")
 check(g.serial==serial and g.energy==g.effect(4),"Mantener la recepción y el coste")
 for i:int in ceili(.11*hz): g._physics_process(dt)
 check(g.serial==serial+1 and g.strong and g.energy==g.effect(4)-g.attack_cost(true),"Ataque reservado al aterrizar")
 for action:StringName in [&"parry",&"jump",&"dodge_roll"]:
  reset()
  g.perform_action(&"light_attack")
  g._physics_process(Game.Combo.TIMES[0].x+.001)
  g.request_attack(false)
  g.perform_action(action)
  check(g.cut_active() and g.remaining("attack")>0. and g.grounded,"No cortar el contacto con "+action)
  for i:int in ceili(.105*hz): g._physics_process(dt)
  var replied:bool=g.guarding if action==&"parry" else (not g.grounded if action==&"jump" else g.remaining("dash")>0.)
  check(replied and g.remaining("buffer")==0. and not g.cut_active(),"Prioridad defensiva "+action)
  reset()
  g.perform_action(&"light_attack")
  g._physics_process(Game.Combo.TIMES[0].x+.001)
  g.perform_action(action)
  g.hurt(1)
  for i:int in ceili(.53*hz): g._physics_process(dt)
  check(not g.parrying() and g.grounded and g.remaining("dash")==0. and g.stamina==Game.STAMINA_MAX,"Descartar orden interrumpida "+action)
 reset()
 g.perform_action(&"heavy_attack")
 g.perform_action(&"jump")
 for i:int in hz: g._physics_process(dt)
 check(g.grounded and not g.jump_pending,"Sin salto tardío tras un golpe pesado")

func stop_at_contact()->void:
 for id:int in [T.THIEF,T.JAILER]:
  reset()
  var attacker:=add(id,1.54)
  var other:=add(T.PORTER,3.8)
  other.stun=1.
  T.begin(attacker,id,T.PRIMARY[id],g.x,Game.creature_gap(attacker)+Game.FOE_APPROACH_MARGIN)
  attacker.clock=Game.CLAW_START
  g.update_enemy(attacker,.001)
  var pause:float=.082 if id==T.JAILER else .045
  var pose:float=attacker.clock
  var life:int=g.life
  check(life<g.max_life and is_equal_approx(g.remaining("freeze"),pause),"Pausa de impacto")
  var t:float=0.
  while t+dt<pause:
   g._physics_process(dt)
   t+=dt
   check(attacker.clock==pose and is_equal_approx(g.remaining("flinch"),.32),"Conservar las dos poses del choque")
  g._physics_process(dt)
  t+=dt
  check(is_equal_approx(other.stun,1.-t) and g.life==life,"El tercer rival conserva su reloj")
  check(is_equal_approx(g.remaining("flinch"),.32-(t-pause)),"Consumir la fracción de paso tras el impacto")
  reset()
  g.dev_max_life=true
  attacker=add(id,1.54)
  T.begin(attacker,id,T.PRIMARY[id],g.x,Game.creature_gap(attacker)+Game.FOE_APPROACH_MARGIN)
  attacker.clock=Game.CLAW_START
  g.update_enemy(attacker,.001)
  check(g.life==g.max_life and is_equal_approx(g.remaining("freeze"),pause),"La ayuda de vida conserva el impacto")
  g.dev_max_life=false

func press(action:StringName)->void:
 var event:=InputEventAction.new()
 event.action=action
 event.pressed=true
 g._unhandled_input(event)

func priority()->void:
 # Dos eventos en el mismo paso. La defensa ya aceptada no se pierde
 # aunque el botón de ataque siga recibiendo pulsaciones.
 for action:StringName in [&"dodge_roll",&"parry",&"jump"]:
  reset()
  g.attack(false)
  g._physics_process(Game.Combo.TIMES[0].x+.001)
  press(action)
  press(&"light_attack")
  for i:int in ceili(.15*hz): g._physics_process(dt)
  var defended:bool=g.guarding if action==&"parry" else (not g.grounded if action==&"jump" else g.remaining("dash")>0.)
  check(defended and g.combo<2,"Defensa seguida de ataque "+action)
 reset()
 g.timers.dash_cd=.31
 var serial:int=g.serial
 press(&"dodge_roll")
 press(&"light_attack")
 check(g.serial==serial+1 and g.remaining("roll_buffer")==0.,"Una rodada sin tiempo para salir no bloquea el ataque")
 for action:StringName in [&"dodge_roll",&"parry",&"jump",&"light_attack"]:
  reset()
  g.attack(false)
  g._physics_process(Game.Combo.TIMES[0].x+.001)
  var before:int=g.serial
  press(action)
  g.panel="wheel"
  g.panel=""
  for i:int in ceili(.28*hz): g._physics_process(dt)
  check(g.serial==before and not g.parrying() and g.grounded and g.stamina==Game.STAMINA_MAX,"Orden pendiente al cerrar la rueda "+action)

func strike_clock()->void:
 for cut:int in [Game.Duel.Cut.HEAVY,Game.Duel.Cut.LUNGE,Game.Duel.Cut.SUNDER,Game.Duel.Cut.REPLY,Game.Duel.Cut.ECLIPSE]:
  reset()
  var target:=add(T.THIEF,3.8)
  var drive:float=Game.Duel.ADVANCE[cut]
  target.x=g.x+side*(Game.creature_gap(target)+drive+.26)
  if cut>=Game.Duel.Cut.REPLY:
   g.duel.target=target
   g.timers.counter=.392
  else:
   g.combo=cut-Game.Duel.Cut.HEAVY
   g.timers.chain=.4
  g.attack(cut!=Game.Duel.Cut.REPLY)
  # Aislar el avance sin tope corporal ni retroceso.
  g.foes.clear()
  var start:float=g.x
  var paused:bool=false
  for i:int in hz*2:
   if g.remaining("attack")<=0.: break
   g._physics_process(dt)
   if not paused and g.phase()>=Game.Duel.impact(g.strong):
    g.melee_impact(target)
    g.step_velocity=0.
    paused=true
  check(paused and absf((g.x-start)*side-drive)<.0001,"Avance con pausa, corte %d"%cut)
 # La cancelación puede caer a mitad del impacto o en el resto del paso.
 for offset:float in [.00022,.002,.005,.012]:
  reset()
  g.attack(false)
  g._physics_process(Game.Combo.cancel_at(0)-offset)
  g.melee_impact({})
  g.request_parry()
  var elapsed:float=0.
  var expected:float=offset/.05 if offset<=.045*.05 else .045*.95+offset
  for i:int in hz:
   if g.parrying(): break
   g._physics_process(dt)
   elapsed+=dt
  var age:float=Game.PARRY_WINDOW-g.remaining("parry")
  check(g.parrying() and absf(elapsed-age-expected)<.00001,"Parada reservada en la pausa del arma")

# El mando activo puede cambiar de ranura. La recarga debe respetar una
# asignación explícita de dispositivo y el botón elegido por el jugador.
func controller_slots()->void:
 var actions:Array[StringName]=Game.COMBAT_INPUTS.duplicate()
 actions.append_array([&"move_left",&"move_right",Game.TOGGLE_GAIT,&"target_lock",&"target_next",&"practice_next",&"practice_form",&"practice_kill"])
 g._bind_combat_controls()
 for action:StringName in actions:
  var bindings:Array[InputEvent]=InputMap.action_get_events(action)
  var found:=0
  for binding:InputEvent in bindings:
   if not (binding is InputEventJoypadMotion or binding is InputEventJoypadButton): continue
   found+=1
   var event:InputEvent=binding.duplicate()
   if event is InputEventJoypadButton: event.pressed=true
   for slot:int in [0,1]:
    event.device=slot
    check(event.is_action_pressed(action),"Mando %d, %s"%[slot,action])
  check(found==(2 if action in [&"move_left",&"move_right"] else 1),"Asignación de "+action)
  var personal:=InputEventJoypadButton.new()
  personal.device=1
  personal.button_index=JOY_BUTTON_PADDLE1
  InputMap.action_erase_events(action)
  InputMap.action_add_event(action,personal)
  g._bind_combat_controls()
  check(InputMap.action_get_events(action)==[personal] and personal.device==1,"Reasignación de "+action)
  InputMap.action_erase_events(action)
  for binding:InputEvent in bindings: InputMap.action_add_event(action,binding)

func run()->void:
 g=Arena.new()
 var stage:=Node.new()
 stage.name="Stage"
 g.add_child(stage)
 root.add_child(g)
 controller_slots()
 for rate:int in [30,60,120,144]:
  hz=rate
  dt=1./hz
  for direction:int in [-1,1]:
   side=direction
   facing()
   arena_boundary()
   inputs()
   priority()
   stop_at_contact()
   strike_clock()
 g.free()
 print("Respuesta del combate · %d comprobaciones, %d fallos"%[checks,failures])
 quit(int(failures>0))

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Move=Tactics.Move

class Practice extends Game:
 func restore()->bool:
  return false

var g:Game
var dt:float
var cues:Array[StringName]=[]

func _initialize()->void:
 call_deferred("run")

func run()->void:
 # La pausa coordina el escenario y los dos reproductores de la escena.
 g=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 g.set_script(Practice)
 g.combat_sound.disconnect(g.get_node("CombatAudio").play_cue)
 root.add_child(g)
 g.get_node("RefugeMusic").stop()
 g.set_physics_process(false)
 g.test_mode=true
 g.dev_max_life=false
 g.night_look.clear()
 g.combat_sound.connect(func(cue:StringName,_pitch:float)->void: cues.append(cue))
 for hz:int in [30,60,120,144]:
  dt=1./hz
  for facing:int in [-1,1]:
   for id:int in range(Game.CREATURES.size()):
    for move:int in [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]:
     boundaries(id,move,facing)
   for move:int in Tactics.EXTRA[Tactics.THIEF]: boundaries(Tactics.THIEF,move,facing)
   for move:int in Tactics.EXTRA[Tactics.RODENT]: boundaries(Tactics.RODENT,move,facing)
   for guard:int in [Tactics.WATCHMAN,Tactics.SENTINEL,5,Tactics.ACOLYTE]:
    for move:int in Tactics.EXTRA[guard]: boundaries(guard,move,facing)
   homunculus(facing)
   collisions(facing)
  controls()
  recovery()
  print("PASS Desvíos, %d Hz"%hz)
 g.free()
 quit()

func reset(facing:int=1)->void:
 g.spawn()
 g.x=-13.
 g.realm.update_window(g)
 g.foes.clear()
 g.side=facing
 cues.clear()

func incoming(id:int,move:int,lead:float,distance:float=1.5)->Dictionary:
 g.add_minion(id/3,g.tile,g.x+distance*g.side)
 var e:Dictionary=g.foes.back()
 e.form=id%3
 e.arrival=0.
 e.side=-g.side if distance>0. else g.side
 Tactics.begin(e,id,move,g.x,absf(distance))
 # lead mide el tiempo hasta el contacto. La finta precede al golpe
 # y el virote recorre parte de la distancia después de salir del arma.
 e.bait=0.
 var flight:float=0.
 if Tactics.projectile(move):
  var start:float=Tactics.shot_start(e)
  var travel:float=absf(distance)-start-Tactics.SHOT_RADIUS
  flight=e.active*maxf(0.,travel)/(Tactics.span(move,id)-start)
  e.read.shot_side=e.side
 if lead<flight:
  e.clock=Game.CLAW_START+(flight-lead)*(Game.CLAW_END-Game.CLAW_START)/e.active
 else:
  e.clock=Game.CLAW_START*(1.-(lead-flight)/e.wind)
 return e

func advance(seconds:float)->void:
 for i:int in range(ceili(seconds/dt)): g._physics_process(dt)

func boundaries(id:int,move:int,facing:int)->void:
 for lead:float in [.001,.066,.067,.068,.149,.150,.151,.169,.170,.171]:
  reset(facing)
  var e:Dictionary=incoming(id,move,lead,minf(1.5,Tactics.span(move,id)-.02) if id==Tactics.RODENT else 1.5)
  g.request_parry()
  advance(lead+dt)
  assert(e.spent)
  var spell:bool=(Tactics.ranged(move) or move in [Move.QUAKE,Move.FROST]) and not (id==Tactics.CROSSBOW and move==Move.BOLT)
  if lead>.170 or spell:
   assert(g.life<g.max_life and not g.guarding and g.remaining("counter")==0.)
   assert(cues.count(&"hurt")==1 and e.stun==0.)
   continue
  var precise:bool=lead<=.067
  assert(g.life==g.max_life and is_same(g.duel.target,e) and e.clock==0.)
  assert(g.energy==g.effect(4))
  assert(e.opened==(Game.STUN_TIME if precise else Game.PARRY_STUN))
  assert(cues.count(&"perfect")==int(precise) and cues.count(&"parry")==int(not precise))
  var point:Vector2=g.fx.back().p
  if Tactics.marked(move):
   assert(e.recoil==0. and point.x==e.mark)
  else:
   assert((point.x-g.x)*facing>0. and absf(point.x-g.x)<absf(e.x-g.x))
   var shape:Vector4=Tactics.strike_shape(id,move)
   assert(point.y<=shape.y+shape.z)
   if move!=Move.FROST: assert(e.recoil*facing>0.)

func homunculus(facing:int)->void:
 var hunt:=Tactics.Hunt
 for move:int in [hunt.BITE,hunt.PIN,hunt.SCISSORS]:
  boundaries(Tactics.HOMUNCULUS,move,facing)
 # Resolver el contacto dentro de la zona activa, incluso cuando otra
 # arma acaba de activar el breve choque compartido de la respuesta.
 for move:int in [hunt.GAZE,hunt.HEART,hunt.RIFT]:
  for defense:String in ["precise","normal","riposte","roll"]:
   reset(facing)
   var distance:float=2.23
   var e:=incoming(Tactics.HOMUNCULUS,move,0.,distance)
   var phase:float=.36
   if move==hunt.RIFT:
    phase=inverse_lerp(Tactics.rift_front(0.),Tactics.rift_front(1.),distance)
   e.clock=lerpf(Game.CLAW_START,Game.CLAW_END,phase)
   match defense:
    "roll": g.timers.dash=g.roll_duration(false)-.06
    "riposte": g.timers.riposte=Game.RIPOSTE_MOTION
    "normal": g.start_parry(.12)
    "precise": g.request_parry()
   if defense in ["normal","precise"]: assert(g.guarding and g.remaining("parry")>0.)
   g.update_enemy(e,dt)
   assert(e.spent and e.stun==0. and e.read.parries==0.)
   assert(not cues.has(&"perfect") and not cues.has(&"parry"))
   if defense=="roll":
    assert(g.life==g.max_life and e.evaded)
   else:
    assert(g.life<g.max_life and g.remaining("counter")==0. and cues.has(&"hurt"))

func collisions(facing:int)->void:
 reset(facing)
 var first:Dictionary=incoming(15,Move.THRUST,.02)
 var second:Dictionary=incoming(10,Move.RUSH,.02,1.8)
 g.timers.rest_energy=.5
 g.energy=50.
 g.request_parry()
 advance(.04)
 assert(g.life==g.max_life and first.spent and second.spent and g.energy==50.)
 assert(is_same(g.duel.target,first) and cues.count(&"perfect")==1)
 var at:float=first.x
 advance(.35)
 assert((first.x-at)*facing>0. and absf(first.x-g.x)>=Game.body_gap(first.kind))
 reset(facing)
 incoming(15,Move.THRUST,.02)
 incoming(10,Move.RUSH,.02,-1.6)
 g.request_parry()
 advance(.04)
 assert(g.life<g.max_life and g.remaining("counter")==0. and not g.parrying())
 reset(facing)
 var miss:Dictionary=incoming(0,Move.CUT,.03,2.)
 g.request_parry()
 advance(.18)
 assert(not miss.spent and g.life==g.max_life and g.remaining("counter")==0.)
 reset(facing)
 incoming(15,Move.THRUST,.02)
 g.profile={"look":Game.BASE_LOOK.duplicate()}
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=7
 g.timers.rest_energy=.5
 g.energy=16.
 g.request_parry()
 assert(g.energy==16.)
 advance(.04)
 assert(g.energy==16.)
 g.profile={}

func controls()->void:
 for event:InputEvent in InputMap.action_get_events(&"parry"):
  reset()
  var press:InputEvent=event.duplicate()
  if press is InputEventKey: press.pressed=true
  elif press is InputEventJoypadButton: press.pressed=true
  else: continue
  g._unhandled_input(press)
  assert(g.guarding and g.energy==g.effect(4))
  assert(g.remaining("parry_cd")==Game.PARRY_COOLDOWN and g.parry_progress()==0.)
  assert(g.using_pad==(press is InputEventJoypadButton))
  g.panel="pause"
  advance(.5)
  assert(g.remaining("parry")==Game.PARRY_WINDOW)
  g.panel=""
  advance(.19)
  assert(not g.guarding and g.parrying())
  advance(.08)
  g.dodge_roll()
  g.attack(false)
  assert(not g.action_ready() and g.remaining("dash")+g.remaining("attack")==0.)
  advance(g.remaining("guard_raise"))
  assert(g.action_ready() and g.remaining("parry_cd")>0.)
  g.request_parry()
  assert(g.remaining("parry_buffer")==0.)
  advance(g.remaining("parry_cd")-.06)
  g.request_parry()
  assert(g.remaining("parry_buffer")>0. and g.energy==g.effect(4))
  advance(.07)
  assert(g.guarding and g.energy==g.effect(4) and cues.count(&"guard")==2)
  advance(Game.PARRY_COOLDOWN)
  assert(is_equal_approx(g.parry_progress(),1.))
  advance(Game.PARRY_FADE+dt)
  assert(g.remaining("parry_meter")==0.)
  if press is InputEventKey:
   press.echo=true
   g._unhandled_input(press)
  assert(not g.parrying() and cues.count(&"guard")==2)
 reset()
 g.energy=0.
 g.stamina=0.
 g.exhausted=true
 g.request_parry()
 assert(g.guarding and g.energy==0. and g.stamina==0. and g.remaining("rest_energy")==0.)
 reset()
 g.energy=g.effect(4)
 g.grounded=false
 g.request_parry()
 assert(g.energy==g.effect(4) and not g.parrying())

func recovery()->void:
 reset()
 var foe:Dictionary=incoming(15,Move.THRUST,.15)
 g.request_parry()
 advance(.07)
 var progress:float=g.parry_progress()
 g.deflect(foe,false)
 assert(g.remaining("parry_cd")==Game.PARRY_REARM and is_equal_approx(g.parry_progress(),progress))
 for lead:float in [.099,.101]:
  reset()
  incoming(15,Move.THRUST,.001)
  g.request_parry()
  g._physics_process(dt)
  incoming(10,Move.RUSH,lead)
  advance(.4)
  assert((g.life==g.max_life)==(lead<.1) and cues.count(&"perfect")==1)
 for timer:String in ["dash","land","attack"]:
  reset()
  g.timers[timer]=.055
  g.request_parry()
  assert(g.energy==g.effect(4) and g.remaining("parry_buffer")>0.)
  advance(.08)
  assert(g.guarding and g.energy==g.effect(4))
  assert(is_equal_approx(g.remaining("parry"),Game.PARRY_WINDOW+.055-ceili(.08/dt)*dt))
 for before:bool in [true,false]:
  reset()
  g.timers.parry_cd=dt*.5
  incoming(15,Move.THRUST,dt*(.25 if before else .75))
  g.request_parry()
  g._physics_process(dt)
  assert((g.life<g.max_life)==before and (g.remaining("precision")>0.)!=before)
  assert(g.energy==g.effect(4) and cues.count(&"guard")==int(not before))
 reset()
 incoming(15,Move.THRUST,.01)
 g.request_parry()
 advance(.03)
 g.request_parry()
 assert(g.remaining("parry_buffer")>0.)
 for i:int in range(ceili(.4/dt)):
  g._physics_process(dt)
  if g.guarding: break
 assert(g.guarding and g.remaining("counter")==0. and g.duel.target.is_empty())
 var next:Dictionary=incoming(10,Move.RUSH,.02)
 advance(.06)
 assert(g.life==g.max_life and is_same(g.duel.target,next) and cues.count(&"perfect")==2)
 g.request_parry()
 g.spawn()
 advance(.3)
 assert(g.energy==g.effect(4) and not g.parrying() and g.duel.target.is_empty())

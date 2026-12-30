extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const Lands=preload("res://scripts/territories.gd")

class Arena extends Game:
 func _ready()->void:
  test_mode=true
  _bind_combat_controls()
  for action:StringName in [&"pause_game",&"move_down"]:
   if not InputMap.has_action(action): InputMap.add_action(action)
  set_physics_process(false)
  prepare_combo()
  select_starting_hero()
  realm.build(0)
  spawn()
  realm.prepare(self)

var g:Game
var e:Dictionary
var wait:float=0.
var won:int=0
var runs:int=0
var fought:int=0
var wrong:int=0
var impacts:int=0
var received:int=0
var defended:int=-1

func _initialize()->void:
 call_deferred("run")

func press(action:StringName)->void:
 var event:=InputEventAction.new()
 event.action=action
 event.pressed=true
 g._unhandled_input(event)
 wait=.15

func setup(id:int,side:int,region:int)->void:
 e={}
 seed(70000+id)
 g=Arena.new()
 var stage:=Node.new()
 stage.name="Stage"
 g.add_child(stage)
 g.practice_id=id
 root.add_child(g)
 g.dev_infinite_roll=false
 g.dev_max_life=false
 g.realm.hero_entry=-4.
 # Instanciar en memoria el guardián de cada bóveda, también cuando el
 # juego sólo habilita el patio. Mantener la vida y el límite de su sala.
 if region>=0:
  g.realm.bind_district(g,region)
  var at:float=g.realm.origin+g.realm.data[2]-34.
  if Lands.PRACTICE_ONLY:
   g.realm.pack(g,id,at,Vector2(at-19.,at+17.),false,true)
  g.x=at+side*4.9
  g.realm.update_window(g)
  for guard:Dictionary in g.realm.world[region].foes:
   if guard.get("warden",false) and Game.creature_id(guard)==id:
    e=guard
    break
  g.foes.clear()
  g.foes.append(e)
 else:
  const CENTER:float=(Game.Atlas.WEST_EDGE+Game.PRACTICE_EXIT)*.5
  g.x=CENTER+side*2.35
  g.realm.update_window(g)
  e=g.foes[0]
  e.x=CENTER-side*2.35
  e.base=e.x
  var bounds:Vector2=Game.pursuit_bounds(e)
  assert(e.x>=bounds.x and e.x<=bounds.y)
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.side=-side
 g.rival_mind(e,id).rng.seed=927+id
 g.toggle_target()
 g.timers.erase("hint")
 g.cam=Vector2((e.x+g.x)*.5,g.camera_height()+g.realm.elevation(g.x))
 wait=0.
 defended=-1

# Rival autónomo. El piloto espera el primer ataque y lee su reloj para
# probar las ventanas con precisión. Sólo usa movimiento y acciones del juego.
func respond(id:int,dt:float)->void:
 wait-=dt
 var d:float=absf(e.x-g.x)
 var toward:int=int(signf(e.x-g.x))
 var close:float=maxf(1.43,Game.creature_gap(e)+.19)
 g.auto_move=toward if d>close else 0
 if wait>.000001 or g.remaining("freeze")+g.remaining("flinch")>0.: return
 if g.remaining("buffer")+g.remaining("parry_buffer")>0.: return
 if g.remaining("counter")>0.:
  if d<4.2 and g.energy>=g.attack_cost(true)-12: press(&"heavy_attack")
  elif d<3.5 and g.energy>=g.attack_cost(false)-12: press(&"light_attack")
  return
 var threat:bool=e.clock>0. and e.clock<Game.CLAW_END and not e.spent and e.bait<=0. and e.fence<=0.
 if threat:
  var left:float=e.wind*(1.-e.clock/Game.CLAW_START)
  if e.clock>=Game.CLAW_START: left=(Game.CLAW_START-e.clock)*e.active/(Game.CLAW_END-Game.CLAW_START)
  if T.projectile(e.move):
   var travel:float=d-T.shot_start(e)-T.SHOT_RADIUS
   left+=e.active*maxf(0.,travel)/(T.span(e.move,id)-T.shot_start(e))
  if left<=.06 and e.step!=defended and g.grounded:
   if T.can_deflect(id,e.move,e.get("warden",false)) and g.remaining("parry_cd")<=.04:
    press(&"parry")
   elif g.stamina>=Game.ROLL_COST and g.remaining("dash_cd")<=.06:
    g.auto_move=toward
    press(&"dodge_roll")
   else: press(&"jump")
   defended=e.step
  return
 if e.step==0 and e.stun<=0.: return
 if d>close+.65 or e.fence>0.: return
 if g.energy<g.attack_cost(false)+8: return
 if g.action_ready(true) and g.remaining("attack_recovery")==0.:
  press(&"light_attack")
 elif g.combo_attack() and g.combo<3 and g.duel.connected and g.duel.duration-g.remaining("attack")>=.13:
  press(&"light_attack")

func duel(id:int,side:int,hz:int,region:int=-1)->void:
 setup(id,side,region)
 var dt:=1./hz
 runs+=1
 if e.is_empty() or Game.creature_id(e)!=id or (region>=0 and not Game.is_boss(e)):
  push_error("No se pudo preparar el duelo %d en %d"%[id,region])
  wrong+=1
  g.free()
  return
 var reached:bool=false
 var hits:int=0
 for tick:int in 75*hz:
  var hp:int=e.hp
  var life:int=g.life
  respond(id,dt)
  g._physics_process(dt)
  if e.spent: reached=true
  if e.hp<hp: hits+=1
  if g.life<life: received+=1
  if e.hp<=0 or g.life<=0 or e not in g.foes: break
 impacts+=hits
 if e.hp==0: won+=1
 if reached: fought+=1
 if e.hp>0 or g.life<=0 or hits==0 or not reached or g.dev_max_life or g.dev_infinite_roll:
  wrong+=1
  push_error("Duelo %d en %d, lado %d a %d Hz. Vida %d, rival %d, golpes %d, ataques %d"%[id,region,side,hz,g.life,e.hp,hits,e.step])
 g.free()

func run()->void:
 for action:StringName in Game.COMBAT_INPUTS:
  if not InputMap.has_action(action): InputMap.add_action(action)
 for hz:int in [30,60,120]:
  for side:int in [-1,1]:
   for id:int in Game.CREATURES.size(): duel(id,side,hz)
   for i:int in Lands.VAULTS.size(): duel(Lands.VAULTS[i][4],side,hz,Lands.FIRST_VAULT+i)
 print("Duelos del catálogo y bóvedas · %d/%d victorias, %d con ataque resuelto, %d impactos a favor, %d en contra, %d fallos"%[won,runs,fought,impacts,received,wrong])
 quit(int(wrong>0))

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=Stage.RivalMotion
const Procession=Stage.Procession
const T=Game.Tactics
const ID=T.JAILER

class Arena extends Game:
 func _ready()->void:
  test_mode=true
  set_physics_process(false)
  prepare_combo()
  select_starting_hero()

var game:Arena
var rig:Stage.RivalRig
var skin:Procession
var motion:=Motion.new()
var hz:int
var side:int
var dt:float
var checks:int=0
var failures:int=0

func _initialize()->void:
 call_deferred("run")

func run()->void:
 game=Arena.new()
 var stage:=Node.new()
 stage.name="Stage"
 game.add_child(stage)
 root.add_child(game)
 var sheet:Texture2D=Stage.CRYPT_SHEETS[(ID-Stage.Crypt.FIRST)/6]
 var image:=sheet.get_image()
 if image.is_compressed(): image.decompress()
 var mask:=BitMap.new()
 mask.create_from_image_alpha(image,.5)
 rig=Stage.build_rival_parts(ID,Motion.Cel.REST,sheet,mask)[0]
 skin=rig.guard_skin as Procession
 for rate:int in [30,60,120]:
  hz=rate
  dt=1./hz
  for direction:int in [-1,1]:
   side=direction
   for move:int in [T.PRIMARY[ID],T.SECONDARY[ID]]+T.EXTRA[ID]:
    for distance:float in [T.JAILER_GAP,T.JAILER_APPROACH,T.reach(move,ID),T.reach(move,ID)+.1]:
     check(exchange(move,distance),"Arco %s a %.2f"%[T.Move.keys()[move],distance])
   for arm:int in [0,3]:
    check(approach(arm,false),"Golpe corto con "+Game.ARMS[arm])
   check(approach(0,true),"Rodada completa a la espalda")
 game.free()
 print("Carcelero · %d secuencias, %d fallos"%[checks,failures])
 quit(int(failures>0))

func check(ok:bool,what:String)->void:
 checks+=1
 if ok: return
 failures+=1
 push_error("%s, perfil %d a %d Hz"%[what,side,hz])

func setup(distance:float)->Dictionary:
 game.spawn()
 game.foes.clear()
 game.auto_move=0
 game.side=-side
 game.add_creature(ID,0,-13.,Vector2(-24.,-2.))
 var e:Dictionary=game.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 e.cool=8.
 game.x=e.x+side*distance
 game.rival_mind(e,ID).rng.seed=234
 return e

# Reconstruir las siete púas a partir de la distancia real entre puño y cabeza.
# La punta central del montaje no incluye todo el volumen de la maza.
func leading_edge(e:Dictionary,time:float)->Vector2:
 motion.present(e,ID,time)
 rig.pose(motion)
 var shaft:Vector2=skin.tip-skin.hand
 var original:Vector2=skin.point-skin.wrist
 if not is_equal_approx(shaft.length(),original.length()*skin.unit): return Vector2.INF
 var rotation:float=original.angle_to(shaft)
 var front:=Vector2(-INF,0.)
 for spike:Vector2 in Procession.MACE_SPIKES:
  var tip:Vector2=skin.hand+(spike-skin.wrist).rotated(rotation)*skin.unit*Procession.MACE_SCALE
  if tip.y>.0001: return Vector2.INF
  if tip.x>front.x: front=tip
 return front*Game.ENEMY_HEIGHT[e.kind]

func exchange(move:int,distance:float)->bool:
 var e:=setup(distance)
 var connected:bool=false
 var life:int=game.life
 game.update_enemy(e,dt)
 if distance-leading_edge(e,0.).x<.27: return false
 T.begin(e,ID,move,game.x,T.JAILER_APPROACH)
 for tick:int in range(3*hz):
  game.update_enemy(e,dt)
  var edge:=leading_edge(e,(tick+1)*dt)
  var gap:float=(game.x-e.x)*side-edge.x
  if not edge.is_finite() or gap<-.001: return false
  if game.life<life:
   if connected or e.clock<Game.CLAW_START or e.clock>Game.CLAW_END: return false
   if absf(gap-T.contact_margin(ID,move))>.012: return false
   if not e._flow.maul_contact.is_equal_approx(edge/Game.ENEMY_HEIGHT[e.kind]): return false
   life=game.life
   connected=true
  if e.clock<Game.CLAW_START and e.wind*(1.-e.clock/Game.CLAW_START)>.05 and gap<.26: return false
  if e.clock>=Game.CLAW_END+.26*.2 and gap<.25: return false
  if e.clock==0.: return connected==(distance<=T.reach(move,ID))
 return false

func approach(arm:int,roll:bool)->bool:
 game.profile={"look":game.night_look.duplicate()}
 game.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
 var e:=setup(3.2)
 game.auto_move=-side
 for tick:int in hz*2:
  game._physics_process(dt)
  var gap:float=(game.x-e.x)*side
  if gap-leading_edge(e,game.elapsed).x<.26: return false
  if gap<T.JAILER_GAP-.001: return false
 # El movimiento en tierra se detiene al quedar menos de .012 libres.
 if game.life!=game.max_life or game.free_distance(-side)>=.012: return false
 game.perform_action(&"dodge_roll" if roll else &"light_attack")
 game.auto_move=0
 for tick:int in hz:
  game._physics_process(dt)
  if roll and game.remaining("dash")<=0.: return (game.x-e.x)*side<=-T.JAILER_GAP+.01
  if not roll and e.hp<e.max: return true
 return false

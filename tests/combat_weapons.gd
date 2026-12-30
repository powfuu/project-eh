extends SceneTree

const Game=preload("res://scripts/game.gd")
const Rig=preload("res://scripts/female_motion.gd")
const Stage=preload("res://scripts/stage.gd")
const Weapon=preload("res://scripts/origin_weapon.gd")
const T=Game.Tactics
const Duel=Game.Duel

var game:Game=Game.new()
var rig:Rig=Rig.new()
var failures:int=0
var melee:int=0
var shots:int=0
var onsets:int=0
var short_hits:int=0

func _init()->void:
 game.test_mode=true
 game.auto_move=0
 game.select_starting_hero()
 game.profile={"look":game.night_look.duplicate()}
 for id:int in [T.RODENT,T.WOLF,T.THIEF,T.SOLDIER,T.JAILER]:
  for height:int in [Game.MIN_HEIGHT_CM,167,Game.MAX_HEIGHT_CM]:
   game.profile.look[13]=height
   for arm:int in Game.ARMS.size():
    game.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
    for chain:int in 4:
     for heavy:bool in [false,true]:
      for side:int in [-1,1]:
       check_attack(id,chain,heavy,side)
       if not game.duel.ranged:
        for hz:int in [30,60,120]: first_contact(id,chain,heavy,side,hz)
 game.profile.look[13]=167
 for id:int in Game.CREATURES.size():
  for arm:int in [0,3]:
   game.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
   for side:int in [-1,1]:
    for hz:int in [30,60,120]: short_weapon(id,side,hz)
 game.free()
 print("Armas · %d trayectorias físicas, %d disparos, %d inicios de contacto, %d golpes cortos, %d fallos"%[melee,shots,onsets,short_hits,failures])
 quit(int(failures>0))

# Puños y daga deben alcanzar el cuerpo desde la separación mínima de guardia.
func short_weapon(id:int,side:int,hz:int)->void:
 game.spawn()
 game.foes.clear()
 game.x=-13.
 game.side=side
 game.add_creature(id,0,game.x+side*1.6)
 var e:Dictionary=game.foes[0]
 e.arrival=0.
 e.cool=3.
 e.side=-side
 e.read.side=-side
 e.x=game.x+Game.creature_gap(e)*side
 e.base=e.x
 game.attack(false)
 for frame:int in hz:
  game._physics_process(1./hz)
  if e.hp<e.max or game.remaining("attack")<=0.: break
 if e.hp>=e.max: fail("Arma corta a %d Hz"%hz,id)
 else: short_hits+=1

func prepare(id:int,chain:int,heavy:bool,side:int)->Dictionary:
 game.spawn()
 game.x=-13.
 game.side=side
 game.foes.clear()
 game.add_creature(id,0,game.x+side*(2. if chain==3 else 1.52))
 var enemy:Dictionary=game.foes[0]
 enemy.arrival=0.
 enemy.side=-side
 if chain==3:
  game.duel.target=enemy
  game.timers.counter=.392
 elif chain>0:
  game.combo=chain
  game.timers.chain=.4
 game.attack(heavy)
 return enemy

func first_contact(id:int,chain:int,heavy:bool,side:int,hz:int)->void:
 var enemy:=prepare(id,chain,heavy,side)
 onsets+=1
 # Medir el primer paso activo sin que el blanco frene la embestida.
 game.foes.clear()
 for tick:int in hz:
  game._physics_process(1./hz)
  if game.cut_active(): break
 var contact:float=Duel.impact(heavy)
 var body:=pose(contact,side)
 if not game.cut_active() or absf(rig.weapon.phase-contact)>.0001 or not trail_ok(body,side,Game.creature_height(enemy)):
  fail("Primera pose a %d Hz"%hz,id)

func check_attack(id:int,chain:int,heavy:bool,side:int)->void:
 var enemy:=prepare(id,chain,heavy,side)
 if game.duel.ranged:
  shots+=1
  var target:=game.aim_shot()
  var aim:float=.52*Game.creature_height(enemy)
  var x:float=enemy.x-side*Game.body_extent(enemy,side,aim)
  if not is_same(target,enemy) or game.duel.low_cut!=0. or game.duel.endpoint.distance_to(Vector2(x,aim))>.001:
   fail("Punto de llegada",id)
  return
 melee+=1
 var contact:float=Duel.impact(heavy)
 var dip:float=game.duel.low_cut
 for i:int in 21:
  # Cubrir el primer contacto y el recorrido hasta la última muestra activa.
  if game.combo_attack():
   var t:Vector3=Game.Combo.TIMES[game.duel.cut]
   game.timers.attack=game.duel.duration-t.x-t.y*i*.0499
  else:
   game.timers.attack=game.duel.duration*(1.-lerpf(contact,.649,i/20.))
  if i==1: enemy.x=game.x-side*3.
  var body:=pose(contact,side)
  if game.duel.low_cut!=dip or not joints_ok():
   fail("Anclaje de brazos",id)
   return
  var tip:Vector2=body*weapon_tip()
  if not tip.is_finite() or (i==0 and -tip.y>Game.creature_height(enemy)+.001) or (tip.x*side>game.duel.reach*.5 and tip.y>.001):
   fail("Altura del filo",id)
   return
  if i==0 and not trail_ok(body,side,Game.creature_height(enemy)):
   fail("Alcance de la estela",id)
   return

func pose(contact:float,side:int)->Transform2D:
 var traits:Array=game.profile.look
 rig.solve(game,traits,true,-1.,true,0.,Vector2.ZERO,game.elapsed,Stage.TRAVEL_SOLE)
 var a:float=game.weapon_phase()
 var lunge:float=smoothstep(contact-.09,contact+.08,a)*(1.-smoothstep(.58,.90,a))
 var root_x:float=.14*lunge-.065*sin(PI*minf(1.,a/contact))
 var scale:float=Stage.SIZE[0]/Rig.HEIGHT*traits[13]/175.
 return Transform2D(0.,Vector2(side*scale,scale),0.,Vector2(side*root_x,0.))*rig.roll*rig.torso

func joints_ok()->bool:
 for i:int in 2:
  var socket:=Vector2(420.,411.) if i else Vector2(482.,404.)
  if (rig.upper[i]*Rig.SHOULDER).distance_to(socket)>=42.: return false
  if (rig.upper[i]*Rig.ELBOW).distance_to(rig.lower[i]*Rig.ELBOW)>.002: return false
  var wrist:Vector2=rig.lower[i]*(Rig.FIST if rig.fists[i] else Rig.OPEN)
  if rig.weapon.weight==1. and wrist.distance_to(rig.weapon.hand(i))>.002: return false
 return true

func weapon_tip()->Vector2:
 var w:Weapon=rig.weapon
 if w.id==Weapon.PISTOL: return w.hand(0)+Vector2.UP.rotated(w.knife_angle)*Weapon.EDGE[Weapon.DAGGER]
 if w.id==Weapon.FISTS: return w.hand(0 if w.flip_punch else 1)+Vector2(66.,0.)
 return Vector2(w.grip.x,w.grip.y)+Vector2.UP.rotated(w.grip.z)*Weapon.EDGE[w.id]

func trail_ok(body:Transform2D,side:int,height:float)->bool:
 var w:Weapon=rig.weapon
 var limit:=Vector2(side*game.duel.reach,0.)
 var tip:Vector2
 if w.thrust:
  var origin:Vector2=w.hand(0 if w.flip_punch or w.id==Weapon.PISTOL else 1)
  tip=body*w.thrust_tip(body,origin,limit)
 else:
  var span:float=.127 if w.power else .093
  tip=Weapon.crest(.5,body*w.edge_at(w.phase-span),body*w.edge_at(w.phase),limit)
 return tip.is_finite() and absf(tip.x-limit.x)<.005 and tip.y<=.001 and -tip.y<=height+.001

func fail(reason:String,id:int)->void:
 failures+=1
 push_error("%s, rival %d, altura %d, arma %d, corte %d, lado %d"%[reason,id,game.profile.look[13],game.duel.weapon,game.duel.cut,game.side])

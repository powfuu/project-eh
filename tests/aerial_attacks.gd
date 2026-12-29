extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Rig=preload("res://scripts/female_motion.gd")
const Weapon=preload("res://scripts/origin_weapon.gd")
var g:=Game.new()
var rig:=Rig.new()
var step:float
var foe:Dictionary
var shots:int

func setup(arm:int,direction:int,kind:int=7)->void:
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
 g.spawn()
 g.x=-13.
 g.side=direction
 g.foes.clear()
 g.add_minion(kind,0,g.x+direction*1.52)
 foe=g.foes[0]
 foe.arrival=0.
 foe.stun=5.
 shots=0
 g.jump_pending=true

func check_rig()->void:
 rig.solve(g,g.profile.look,true,-1.,true,0.,Vector2.ZERO,g.elapsed,Stage.TRAVEL_SOLE)
 assert(rig.torso.is_finite() and rig.weapon.aerial)
 for i:int in range(2):
  assert(rig.knees[i].is_finite() and rig.ankles[i].is_finite())
  assert((rig.upper[i]*Rig.ELBOW).distance_to(rig.lower[i]*Rig.ELBOW)<.002)
  var shoulder:Vector2=rig.upper[i]*Rig.SHOULDER
  var socket:=Vector2(420.,411.) if i else Vector2(482.,404.)
  assert(shoulder.distance_to(socket)<42.)
  if rig.weapon.weight==1.:
   var wrist:Vector2=rig.lower[i]*(Rig.FIST if rig.fists[i] else Rig.OPEN)
   assert(wrist.distance_to(rig.weapon.hand(i))<.002)
 if g.duel.weapon==Weapon.BOW and absf(g.phase()-rig.weapon.hit)<.03:
  assert(absf(rig.pitch+rig.weapon.bow_angle-g.duel.aim)<.002)

func jump_attack(arm:int,direction:int,heavy:bool,delay:float)->void:
 setup(arm,direction)
 var start:int=g.serial
 var cost:int=g.attack_cost(heavy)
 var initial:float=g.energy
 for i:int in range(roundi(delay/step)): g._physics_process(step)
 g.request_attack(heavy)
 g._physics_process(step)
 assert(not g.grounded and g.duel.aerial and g.duel.weapon==arm)
 assert(g.strong==heavy and g.serial==start+1 and g.energy==initial-cost)
 var ranged:bool=arm in [5,6,10,11] or (arm==8 and not heavy)
 assert(g.duel.ranged==ranged and g.duel.drive==0.)
 var contact:bool=false
 var endpoint:Vector2
 for frame:int in range(ceili(2./step)):
  if g.remaining("attack")>0.:
   check_rig()
   if g.duel.connected:
    if not contact:
     assert(g.phase()>=Game.Duel.impact(heavy)-.0001)
     contact=true
     endpoint=g.duel.endpoint
    if not ranged and not g.grounded:
     assert(g.vy<=0.0,"El impacto no debe prolongar el salto")
    assert(endpoint==g.duel.endpoint)
    if not g.grounded:
     g.dodge_roll()
     g.start_parry()
     assert(not g.parrying() and g.remaining("dash")==0. and g.remaining("attack")>0.)
  elif g.grounded: break
  g._physics_process(step)
 assert(contact and g.hits==1 and foe.hp<foe.max)
 assert(g.grounded and g.remaining("attack")==0. and g.serial==start+1)
 assert(shots==int(ranged) and g.duel.released==ranged)

func special_cases()->void:
 # Clear the smaller rival's body, yet shoot down at the first valid target.
 setup(Weapon.BOW,1,0)
 g.add_minion(2,0,g.x+3.)
 g.foes[1].arrival=0.
 g.foes[1].stun=5.
 for i:int in range(roundi(.26/step)): g._physics_process(step)
 g.request_attack(false)
 for i:int in range(ceili(1./step)):
  if g.duel.released: break
  g._physics_process(step)
 assert(g.duel.released and not g.solid_foe(foe) and g.duel.aim>.6)
 assert(foe.hp<foe.max and g.foes[1].hp==g.foes[1].max)
 var hp:int=foe.hp
 g.release_shot()
 assert(foe.hp==hp and shots==1)
 # A jump doesn't give blood magic extra range or make a dagger as long as a greatsword.
 setup(Weapon.BLOOD,-1)
 g.x=-11.5
 # Dejar 3,5 unidades de aire hasta la piel, no hasta el eje de los pies.
 foe.x=g.x-3.5-Game.body_extent(foe,g.side,Game.creature_height(foe)*.52)
 g.request_attack(true)
 for i:int in range(ceili(1.2/step)): g._physics_process(step)
 assert(shots==1 and not g.duel.connected and foe.hp==foe.max)
 g.duel.begin(false,0,false,false,false,Weapon.DAGGER,true)
 assert(not g.duel.in_melee_arc(1.,2.1,1.72,false))
 g.duel.begin(false,0,false,false,false,Weapon.GREAT,true)
 assert(g.duel.in_melee_arc(1.,2.1,1.72,false))
 assert(not g.duel.in_melee_arc(-1.,1.,1.72,false))
 # A queued follow-up can begin before landing and finish afterwards.
 setup(Weapon.KATANA,-1)
 g._physics_process(step)
 g.request_attack(false)
 for i:int in range(ceili(1./step)):
  if g.duel.connected: break
  g._physics_process(step)
 assert(g.duel.connected)
 g.request_attack(true)
 for i:int in range(ceili(1.5/step)): g._physics_process(step)
 assert(g.duel.aerial and g.duel.cut==Game.Duel.Cut.LUNGE and g.hits==2)
 # Being interrupted before release must not leave a delayed projectile.
 setup(Weapon.BOOK,1)
 g._physics_process(step)
 g.request_attack(true)
 g.hurt(3)
 for i:int in range(ceili(1./step)): g._physics_process(step)
 assert(shots==0 and foe.hp==foe.max)
 setup(Weapon.DAGGER,1)
 g._physics_process(step)
 g.energy=0.
 g.request_attack(true)
 assert(g.remaining("attack")==0.)
 g.energy=g.effect(4)
 g.female=false
 g.request_attack(false)
 assert(g.remaining("attack")==0.)
 g.female=true
 g.hero=1
 g.request_attack(false)
 assert(g.remaining("attack")==0.)
 g.hero=0

func _init()->void:
 g.test_mode=true
 g.female=true
 g.profile={"look": Game.design_look(2,Game.ICON_LOOK)}
 g.combat_sound.connect(func(cue:StringName,_pitch:float)->void:
  if cue==&"shot": shots+=1)
 for hz:int in [30,60,120]:
  step=1./hz
  for arm:int in range(Game.ARMS.size()):
   for direction:int in [-1,1]:
    for heavy:bool in [false,true]:
     for delay:float in [0.,.27,.68]:
      jump_attack(arm,direction,heavy,delay)
  special_cases()
  print("PASS Ataques en salto a %d Hz"%hz)
 g.free()
 quit()

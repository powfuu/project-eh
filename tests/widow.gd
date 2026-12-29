extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const Procession=preload("res://scripts/procession_skin.gd")
const Motion=preload("res://scripts/rival_motion.gd")

func check_turn()->void:
 var skin:=Procession.new(T.WIDOW)
 var motion:=Motion.new()
 for tick:int in range(-20,21):
  motion.sample(T.WIDOW,Motion.State.IDLE,T.Move.SIGIL,0.)
  motion.turn_pose(tick/20.)
  skin.position_skin(null,motion)
  var a:int=skin.weapon_start
  for i:int in range(a+1,skin.far_start):
   var length:float=skin.src[a].distance_to(skin.src[i])*skin.unit
   assert(is_equal_approx(skin.vertices[a].distance_to(skin.vertices[i]),length))

func check_cast(game:Game,hz:int,side:float,move:int,early:bool)->void:
 game.foes.clear()
 game.add_creature(T.WIDOW,0,-13.,Vector2(-24.,-2.))
 var foe:Dictionary=game.foes[0]
 foe.arrival=0.
 foe.side=side
 game.x=foe.x+side*3.
 game.life=game.max_life
 game.timers.clear()
 T.begin(foe,T.WIDOW,move,game.x,1.3)
 foe.bait=0.
 var motion:=Motion.new()
 var mark:float=foe.mark
 var aim:float=-side if early and T.projectile(move) else side
 var released:bool=false
 var follow_ticks:int=0
 for tick:int in range(2*hz):
  if tick==int(hz*(.2 if early else .55)):
   game.x=foe.x-side*3.
   if not early: game.timers["dash"]=.12
  game.update_enemy(foe,1./hz)
  motion.present(foe,T.WIDOW,float(tick)/hz)
  if foe.clock<Game.CLAW_START: continue
  if not released:
   assert(motion.facing==aim and foe.side==aim)
   released=true
  if T.projectile(move): assert(T.shot_direction(foe)==aim)
  else: assert(foe.mark==mark)
  follow_ticks+=1
  if follow_ticks>hz*.24:
   assert(foe.side==-side and motion.facing==-side)
   return
 assert(false,"La Viuda no completó la emisión y el giro")

func _init()->void:
 check_turn()
 var game:=Game.new()
 game.test_mode=true
 game.tile=0
 for hz:int in [30,60,120]:
  for side:float in [-1.,1.]:
   for move:int in [T.Move.SIGIL,T.Move.BOLT,T.Move.WAVE]:
    check_cast(game,hz,side,move,true)
    check_cast(game,hz,side,move,false)
   game.foes.clear()
   game.add_creature(T.WIDOW,0,-13.,Vector2(-20.,-6.))
   var foe:Dictionary=game.foes[0]
   foe.arrival=0.
   foe.side=side
   game.x=foe.x+side*2.
   game.life=game.max_life
   game.timers.clear()
   T.begin(foe,T.WIDOW,T.Move.SIGIL,game.x,1.3)
   foe.bait=0.
   var initial:float=foe.x
   for tick:int in range(2*hz):
    game.update_enemy(foe,1./hz)
    if foe.clock==0.: break
    assert(is_equal_approx(initial,foe.x))
   assert(is_equal_approx(foe.x,game.x-side*6.75) and foe.cool>=.37)
   assert(game.widow_destination(foe)==foe.x)
   var warned:=false
   for tick:int in range(hz+5):
    game.update_enemy(foe,1./hz)
    if foe.has("veil_wind"): warned=true
    if warned and foe.veil_arrival>0.: break
   assert(warned and is_equal_approx(foe.x,game.x+side*2.15))
   foe.x=-13.
   foe.erase("veil_side")
   assert(game.widow_destination(foe)==foe.x)
   foe.veil_cd=0.
   var target:float=game.widow_destination(foe)
   assert(game.widow_can_land(foe,target))
   game.add_creature(0,0,target,Vector2(-20.,-6.))
   assert(not game.widow_can_land(foe,target))
   game.foes.pop_back()
   foe.arena=Vector2(-13.2,-12.8)
   assert(game.widow_destination(foe)==foe.x)
   for move:int in [T.Move.BOLT,T.Move.WAVE,T.Move.FEINT,T.Move.SWEEP,T.Move.REAP,T.Move.LOW]:
    game.foes.clear()
    game.add_creature(T.WIDOW,0,-13.,Vector2(-24.,-2.))
    foe=game.foes[0]
    foe.arrival=0.
    foe.side=side
    game.side=-side
    game.x=foe.x+side*(3. if move==T.Move.BOLT else (5. if move==T.Move.WAVE else 1.55))
    T.begin(foe,T.WIDOW,move,game.x,1.3)
    foe.bait=0.
    var marked:=false
    for tick:int in range(3*hz):
     game.update_enemy(foe,1./hz)
     if foe.has("veil_target"): marked=true
     if foe.clock==0.: break
    var expected:float=game.x+side*(3.65 if move in [T.Move.BOLT,T.Move.FEINT,T.Move.REAP] else (2.15 if move==T.Move.WAVE else -6.75))
    assert(marked and is_equal_approx(foe.x,expected))
    assert(foe.side==signf(game.x-expected) and foe.veil_arrival>0.)
    for tick:int in range(int(.24*hz)):
     game.update_enemy(foe,1./hz)
     assert(foe.clock==0. and is_equal_approx(foe.x,expected))
    assert(game.widow_destination(foe)==foe.x)
    if move==T.Move.FEINT:
     for tick:int in range(int(.34*hz)):
      game.update_enemy(foe,1./hz)
     assert(foe.veil_cd>0.)
     T.begin(foe,T.WIDOW,T.Move.SWEEP,game.x,1.3)
     foe.bait=0.
     for tick:int in range(2*hz):
      game.update_enemy(foe,1./hz)
      if foe.clock==0.: break
     assert(foe.veil_arrival>0. and is_equal_approx(foe.x,game.x+side*6.75))
 game.free()
 print("PASS Viuda, retirada, flanqueo y reposicionamiento en ambos perfiles a 30/60/120 Hz")
 quit()

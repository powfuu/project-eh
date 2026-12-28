extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Game.Tactics

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var game:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode=true
 game.spawn()
 game.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=game.get_node("Stage")
 var motion:=Motion.new()
 for id:int in [T.LANCER]:
  game.foes.clear()
  game.add_creature(id,0,-13.)
  var idle:Dictionary=game.foes[0]
  idle.arrival=0.
  for book:bool in [false,true]:
   var head_range:=Rect2()
   var tip_range:=Rect2()
   for tick:int in range(210):
    if book: motion.solve(idle,id,tick/30.)
    else: motion.present(idle,id,tick/30.)
    var rest:=stage.posed_rival(id,motion).guard_skin
    assert(rest.tip.y<0.)
    head_range=Rect2(rest.crown,Vector2.ZERO) if tick==0 else head_range.expand(rest.crown)
    tip_range=Rect2(rest.tip,Vector2.ZERO) if tick==0 else tip_range.expand(rest.tip)
   print(id," book ",book," crown ",head_range.size," blade ",tip_range.size)
   assert(head_range.size.length()>.035 and tip_range.size.length()>.09)
  for hz:int in [30,60,120]:
   for direction:int in [-1,1]:
    var walker:Dictionary=idle.duplicate(true)
    walker.side=1.
    var dt:float=1./hz
    var grip_range:=Rect2()
    var speed:float=T.TEMPO[id].x
    var top:float=T.pursuit_speed(id)
    var distance:float=0.
    var cycles:float=0.
    for tick:int in range(3*hz):
     var space:float=direction*8. if tick<2*hz else 0.
     var dx:float=Game.Gait.travel(walker,id,space,speed,top,dt)
     walker.x+=dx
     var previous:float=walker.stride
     Game.Gait.advance(walker,id,dx,speed,Game.creature_height(walker),dt)
     motion.solve(walker,id,tick*dt)
     var walking:=stage.posed_rival(id,motion).guard_skin
     assert(walking.tip.is_finite() and walking.tip.y<0.)
     if tick>=hz and tick<2*hz:
      distance+=dx
      cycles+=absf(angle_difference(previous,walker.stride))/TAU
      grip_range=Rect2(walking.hand,Vector2.ZERO) if tick==hz else grip_range.expand(walking.hand)
    assert(is_equal_approx(distance,direction*.62*(top if direction>0 else minf(speed,top))))
    assert(cycles>0. and absf(distance)/cycles>=.79*Game.creature_height(walker))
    assert(grip_range.size.x>.025 and grip_range.size.y>.01)
    assert(walker.velocity==0. and walker.motion==0.)
   for side:int in [-1,1]:
    var steps:int=ceili(T.Read.turn_duration(id)*hz)
    for tick:int in range(2*steps+1):
     motion.solve(idle,id,float(tick)/hz)
     motion.turn_pose(side*(1.-float(tick)/steps))
     var pivot:=stage.posed_rival(id,motion).guard_skin
     assert(pivot.tip.y<0.)
     if tick==steps: assert(absf(pivot.tip.x)<.001)
  var kit:Array=[T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]
  var length:=0.
  for move:int in kit:
   assert(T.can_deflect(id,move))
   for hz:int in [30,60,120]:
    for side:int in [-1,1]:
     game.foes.clear()
     game.add_creature(id,0,-13.)
     var e:Dictionary=game.foes[0]
     e.arrival=0.
     e.side=side
     e.read.side=side
     game.x=e.x+side*(T.reach(move,id)-.21)
     T.begin(e,id,move,game.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
     game.timers.inv=5.
     var first:=true
     for i:int in range(4*hz):
      game.update_enemy(e,1./hz)
      motion.present(e,id,float(i)/hz)
      var skin:=stage.posed_rival(id,motion).guard_skin
      var l:=skin.tip.distance_to(skin.hand)
      if length==0.: length=l
      assert(absf(length-l)<.00001)
      assert(skin.tip.y<0. and skin.crown.is_finite())
      assert(e._flow.edge==skin.tip)
      if first and e.clock>=Game.CLAW_START:
       first=false
       var reach:float=skin.tip.x*Game.creature_height(e)
       assert(reach>=T.span(move,id)-.05 and reach<=T.span(move,id)+.48,"Filo %d golpe %d, %.3f"%[id,move,reach])
      if e.clock<=0.: break
     assert(not first)
  print(id," blade ",length)
 game.free()
 print("PASS Lanza, apoyos y contacto en ambos sentidos")
 quit()

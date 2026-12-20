extends SceneTree

const Game = preload("res://scripts/game.gd")

func _init() -> void:
 var g:Game=Game.new()
 var base:float=g.equipped_weight()
 g.owned["0/2/3"]=true
 assert(g.equipped_weight()==base)
 g.profile={"look":Game.BASE_LOOK.duplicate()}
 g.profile.look[32]=3
 g.moving=1
 g.grounded=true
 for frame:int in range(60): g.travel_step(1./60.)
 var walk:float=g.travel_step(1./60.)
 for hz:int in [30,60,120]:
  var distance:float=0.
  var dt:float=1./hz
  for tick:int in range(1,ceili(Game.ROLL_SECONDS*hz)):
   g.timers.dash=Game.ROLL_SECONDS-tick*dt
   distance+=g.travel_step(dt)
  assert(is_equal_approx(distance,Game.ROLL_DISTANCE*g.travel_factor()))
 g.timers.dash=Game.ROLL_SECONDS*.5
 var roll:float=g.travel_step(1./60.)
 var light:float=g.travel_factor()
 g.profile.look[32]=2
 assert(g.travel_factor()<light)
 assert(g.travel_step(1./60.)<roll)
 g.timers.dash=0.
 for frame:int in range(60): g.travel_step(1./60.)
 assert(g.travel_step(1./60.)<walk)
 var before:float=g.travel_factor()
 g.outfit["0/2"]=3
 assert(g.travel_factor()<before)
 var heavy:float=g.travel_factor()
 g.ranks[4]=10
 assert(g.travel_factor()>heavy)
 assert(Game.load_band(.3)==1 and Game.load_band(.7)==2 and Game.load_band(1.)==3)
 assert(Game.mobility(1.5)>0.)
 g.hero=1
 assert(is_equal_approx(g.equipped_weight(),25.))
 g.free()
 quit()

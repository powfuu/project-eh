extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Rig=preload("res://scripts/female_motion.gd")
const Weapon=preload("res://scripts/origin_weapon.gd")
const Duel=Game.Duel

var model:=Rig.new()
var g:=Game.new()
var look:Array=Game.design_look(2,Game.ICON_LOOK)
var worst_shoulder:float=0.

func solve()->void:
 model.solve(g,look,true,-1.,true,0.,Vector2.ZERO,0.,Stage.TRAVEL_SOLE)
 for i:int in range(2):
  assert(model.upper[i].is_finite() and model.lower[i].is_finite())
  assert((model.upper[i]*Rig.ELBOW).distance_to(model.lower[i]*Rig.ELBOW)<.002)
  var shoulder:Vector2=model.upper[i]*Rig.SHOULDER
  var socket:=Vector2(420.,411.) if i else Vector2(482.,404.)
  worst_shoulder=maxf(worst_shoulder,shoulder.distance_to(socket))
  if model.weapon.weight==1.:
   var wrist:Vector2=model.lower[i]*(Rig.FIST if model.fists[i] else Rig.OPEN)
   assert(wrist.distance_to(model.weapon.hand(i))<.002)

func locomotion()->void:
 g.gait=1.
 for cm:int in [Game.MIN_HEIGHT_CM,175,Game.MAX_HEIGHT_CM]:
  look[13]=cm
  for run:float in [0.,.5,1.]:
   g.run_blend=run
   var previous:Vector2
   var planted:float=0.
   for n:int in range(241):
    g.stride=n/240.
    solve()
    var foot:Vector2=model.ankles[1]
    var world:float=foot.x+g.stride*g.stride_length()*model.stride_scale
    if n==0:
     planted=world
     assert(foot.x>model.ankles[0].x)
     assert((model.lower[0]*Rig.FIST).x>(model.lower[1]*Rig.FIST).x)
    else:
     assert(foot.distance_to(previous)<40.)
    if n<29: assert(absf(world-planted)<.01)
    previous=foot
    for i:int in range(2):
     var sole:float=model.ankles[i].y+Rig.depth(model.foot_angles[i],Stage.TRAVEL_SOLE)
     assert(sole<.002)
 g.gait=0.
 g.stride=0.
 look[13]=175

func actions()->void:
 for arm:int in range(Game.ARMS.size()):
  look[32]=arm
  g.axe_out=true
  solve()
  assert(model.weapon.id==arm)
  for big:bool in [false,true]:
   for step:int in range(4):
    g.duel.begin(big,step%3,step==3,false,false,arm)
    g.strong=big
    g.combo=0 if big else step%3+1
    for frame:int in range(61):
     g.timers.attack=(1.-frame/60.)*g.duel.duration
     solve()
     if frame<60:
      assert(model.weapon.shoot==g.duel.ranged)
      assert(is_equal_approx(model.weapon.hit,Duel.impact(big)))
     if Weapon.GAP[arm]>0.:
      var diff:Vector2=model.weapon.hand(0)-model.weapon.hand(1)
      assert(diff.distance_to(Vector2.UP.rotated(model.weapon.grip.z)*2.*Weapon.GAP[arm])<.002)
  g.timers.guard_raise=Game.PARRY_MOTION*.64
  solve()
  assert(model.weapon.guard>.99)
  g.timers.clear()
  g.axe_out=false
 for i:int in range(121):
  g.timers.dash=Game.ROLL_SECONDS*(1.-i/120.)
  solve()
  assert(model.roll.is_finite())
  if i in [0,120]: assert(model.roll.is_equal_approx(Transform2D.IDENTITY))
  if i==60: assert(model.tuck==1. and model.roll.x.x<-.99)
 g.grounded=false
 g.air_time=.43
 g.vy=0.
 solve()
 assert(model.ankles[1].y< -380. and model.ankles[0].x<0.)
 g.grounded=true
 g.timers.land=.09
 solve()
 assert(model.land>.99 and model.hip.y> -900.)

func _init()->void:
 g.female=true
 g.grounded=true
 var threshold:int=floori(g.max_life*0.25)
 g.life=threshold
 solve()
 assert(model.wound>0. and model.pitch>.1)
 model.solve(g,look,true,-1.,true,0.,Vector2.ZERO,.35,Stage.TRAVEL_SOLE)
 assert(model.inhale>20.)
 g.life=1
 solve()
 assert(is_equal_approx(model.wound,1.0-0.88/g.max_life))
 for hp:int in [0,threshold+1,g.max_life]:
  g.life=hp
  solve()
  assert(model.wound==0.)
 locomotion()
 actions()
 assert(worst_shoulder<42.)
 print("PASS Apoyo, salto, rodada y agarres de las 12 armas")
 g.free()
 quit()

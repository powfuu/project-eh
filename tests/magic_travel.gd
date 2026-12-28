extends SceneTree

const Game=preload("res://scripts/game.gd")
var g:=Game.new()

func check_shot(arm:int,direction:int,heavy:bool,step:float)->bool:
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
 g.spawn()
 g.x=-13.
 g.side=direction
 g.foes.clear()
 g.add_minion(7,0,g.x+direction*3.)
 var foe:Dictionary=g.foes[0]
 foe.arrival=0.
 foe.stun=5.
 g.request_attack(heavy)
 var previous:float=0.
 for tick:int in range(ceili(g.duel.duration/step)):
  g._physics_process(step)
  var age:float=g.phase()-Game.Duel.impact(heavy)
  var progress:float=g.duel.magic_flight(age)
  if g.duel.released:
   return previous>0. and progress==1. and age>=0. and foe.hp<foe.max
  if foe.hp!=foe.max or age>=0.: return false
  if progress>0.:
   var distance:float=(g.duel.endpoint.x-g.x)*direction
   if distance<=0. or distance>absf(foe.x-g.x) or progress<=previous: return false
   previous=progress
 return false

func _init()->void:
 g.test_mode=true
 g.female=true
 g.profile={"look": Game.design_look(2,Game.ICON_LOOK)}
 for hz:int in [30,60,120]:
  for arm:int in [6,10,11]:
   for direction:int in [-1,1]:
    for heavy:bool in [false,true]:
     if not check_shot(arm,direction,heavy,1./hz):
      push_error("Recorrido mágico incorrecto %s"%str([hz,arm,direction,heavy]))
      g.free()
      quit(1)
      return
 g.free()
 quit()

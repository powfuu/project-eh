extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics

func _init()->void:
 for hz:int in [30,60,120]:
  for side:int in [-1,1]:
   for distance:float in [2.25,4.5,6.5]:
    var game:=Game.new()
    var ok:bool=check(game,side,distance,1./hz)
    game.free()
    if not ok:
     push_error("Voltereta del Fosero a %d Hz, lado %d, distancia %s" % [hz,side,distance])
     quit(1)
     return
 quit()

func check(g:Game,side:int,distance:float,dt:float)->bool:
 var retreat:bool=distance<2.8
 g.test_mode=true
 g.tile=0
 g.add_creature(T.GRAVEDIGGER,0,-13.,Vector2(-24.,-2.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 e.volley=0 if retreat else 2
 g.life=g.max_life
 g.x=e.x+side*distance
 g.side=-side
 if retreat:
  g.strong=true
  g.charge_ratio=.75
  g.timers.attack=1.
  e.cool=.6
 else:
  e.cool=.1
 var origin:float=e.x
 var started:bool=false
 for i:int in ceili(1.6/dt):
  var before:float=e.x
  g.update_enemy(e,dt)
  if e.get("tumble",0.)!=0.:
   if not started: origin=before
   started=true
   if e.clock>0. or (e.x-before)*side*(-1 if retreat else 1)<-.001: return false
   if e.x<e.arena.x or e.x>e.arena.y: return false
  elif started:
   var travel:float=(e.x-origin)*side
   var expected:float=-3.2 if retreat else minf(4.5,(g.x-origin)*side-1.85)
   return e.cool>0. and e.tumble_cd>3. and absf(travel-expected)<.001
 return false

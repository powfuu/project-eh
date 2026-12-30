extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const Oracle=preload("res://scripts/rival_oracle.gd")

func _init()->void:
 for hz:int in [30,60,120]:
  for side:int in [-1,1]:
   for evade:bool in [false,true]:
    var g:=Game.new()
    var ok:bool=check(g,hz,side,evade)
    g.free()
    if not ok:
     push_error("Oráculo, %d Hz, lado %d, esquiva %s"%[hz,side,evade])
     quit(1)
     return
 quit()

func check(g:Game,hz:int,side:int,evade:bool)->bool:
 g.test_mode=true
 g.tile=0
 g.add_creature(T.ORACLE,0,-13.,Vector2(-24.,-2.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.x=e.x+side*4.
 g.life=g.max_life
 g.timers.clear()
 var target:float=g.x
 T.begin(e,T.ORACLE,T.Move.SIGIL,target,1.3)
 for i:int in 2*hz:
  if evade and i==hz: g.x=target+side*1.1
  g.update_enemy(e,1./hz)
  if e.mark!=target or (i<hz*1.30 and g.life<g.max_life): return false
 if (g.life==g.max_life)!=evade: return false
 var seen:Dictionary={}
 for distance:float in [1.8,1.8,4.,4.,4.,4.,6.]:
  var move:int=T.choose(T.ORACLE,e,distance,false)
  if not Oracle.SPELLS.has(move) or T.can_deflect(T.ORACLE,move): return false
  T.begin(e,T.ORACLE,move,g.x,1.3)
  seen[move]=true
 return seen.size()==5

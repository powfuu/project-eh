extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Art=preload("res://scripts/rival_art.gd")

func _init()->void:
 var game:Game=Game.new()
 var count:int=Game.CREATURES.size()
 assert(Art.INK.size()==count and Art.MARK.size()==count)
 assert(Tactics.TEMPO.size()==count and Tactics.OPENING.size()==count)
 var timings:Dictionary={}
 for id:int in range(count):
  assert(Tactics.PRIMARY[id]!=Tactics.SECONDARY[id])
  assert(not timings.has(Tactics.TEMPO[id]))
  timings[Tactics.TEMPO[id]]=true
  for hz:int in [30,60,120]:
   for facing:int in [-1,1]:
    game.foes.clear()
    game.add_minion(int(id/3),0,-13.)
    var e:Dictionary=game.foes[0]
    e.form=id%3
    e.arrival=0.
    e.cool=0.
    game.x=e.x+facing*1.52
    game.life=100
    game.timers.clear()
    var dt:float=1./hz
    for tick:int in range(2*hz):
     game.update_enemy(e,dt)
     if e.spent: break
     assert(game.life==100)
    assert(e.spent and game.life==100-Game.ENEMY_POWER[e.kind])
    assert(e.clock>=Game.CLAW_START and e.clock<=Game.CLAW_END)
    assert(e.side==facing)
    e.stun=.3
    game.update_enemy(e,dt)
    assert(e.clock==0. and e.lift==0.)
  var foe:Dictionary=game.foes[0]
  for move:int in [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]:
   Tactics.begin(foe,id,move,game.x,Game.body_gap(foe.kind))
   var range_x:float=Tactics.SHAPE[move].x
   var origin:float=foe.mark if Tactics.marked(move) else foe.x
   assert(Tactics.in_arc(foe,origin+foe.side*(range_x-.01),0.))
   assert(not Tactics.in_arc(foe,origin+foe.side*(range_x+.01),0.))
   assert(not Tactics.in_arc(foe,origin,3.))
 game.foes.clear()
 game.add_minion(7,0,-15.)
 var draco:Dictionary=game.foes[0]
 draco.form=1
 draco.arrival=0.
 draco.cool=0.
 game.life=100
 game.timers.clear()
 game.x=-12.
 game.update_enemy(draco,1./60.)
 assert(draco.move==Tactics.Move.ERUPTION and draco.mark==-12.)
 game.x=-10.
 for tick:int in range(90): game.update_enemy(draco,1./60.)
 assert(draco.mark==-12. and game.life==100)
 game.update_enemy(draco,1.)
 assert(draco.missed)
 assert(Tactics.choose(22,draco,1.5,false)==Tactics.Move.SWEEP)
 assert(Tactics.choose(22,draco,3.,false)==Tactics.Move.ERUPTION)
 game.foes.clear()
 game.add_minion(5,0,-13.)
 var knight:Dictionary=game.foes[0]
 knight.arrival=0.
 game.x=-11.4
 game.side=-1
 game.timers.parry=.2
 Tactics.begin(knight,15,Tactics.Move.THRUST,game.x,1.4)
 knight.side=1
 knight.clock=Game.CLAW_START
 game.update_enemy(knight,1./60.)
 assert(knight.clock==0. and knight.stun==Game.STUN_TIME and game.life==100)
 knight.stun=0.
 game.timers.clear()
 game.timers.inv=Game.ROLL_INVULNERABILITY
 game.timers.dash=Game.ROLL_SECONDS
 Tactics.begin(knight,15,Tactics.Move.THRUST,game.x,1.4)
 knight.clock=Game.CLAW_START
 game.update_enemy(knight,1./60.)
 assert(knight.evaded and game.life==100)
 for i:int in range(60): game.update_enemy(knight,1./60.)
 assert(knight.missed)
 game.free()
 quit()

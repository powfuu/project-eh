extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Art=preload("res://scripts/rival_art.gd")

func check_wolf_reach(move:int)->void:
 for hz:int in [30,60,120]:
  for side:int in [-1,1]:
   for offset:float in [-.01,.01]:
    var game:Game=Game.new()
    game.add_minion(1,game.tile,-13.1)
    var wolf:Dictionary=game.foes[0]
    wolf.form=1
    wolf.arrival=0.
    wolf.side=side
    game.x=wolf.x+side*(Tactics.reach(move,Tactics.WOLF)+offset)
    game.life=game.max_life
    Tactics.begin(wolf,Tactics.WOLF,move,game.x,Game.body_gap(wolf.kind)+.22)
    for tick:int in range(3*hz):
     game.update_enemy(wolf,1./hz)
     if wolf.clock>=Game.CLAW_END or wolf.spent: break
    assert(wolf.spent==(offset<0.) and (game.life<game.max_life)==(offset<0.))
    game.free()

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
    game.life=game.max_life
    game.timers.clear()
    var dt:float=1./hz
    for tick:int in range(2*hz):
     game.update_enemy(e,dt)
     if e.spent: break
     assert(game.life==game.max_life)
    assert(e.spent and game.life==game.max_life-Game.ENEMY_POWER[e.kind])
    assert(e.clock>=Game.CLAW_START and e.clock<=Game.CLAW_END)
    assert(e.side==facing)
    e.stun=.3
    game.update_enemy(e,dt)
    assert(e.clock==0. and e.lift==0.)
  var foe:Dictionary=game.foes[0]
  var attacks:Array=[Tactics.PRIMARY[id],Tactics.SECONDARY[id]]
  if id in [Tactics.WOLF,Tactics.RODENT]: attacks.append_array(Tactics.EXTRA[id])
  for move:int in attacks:
   Tactics.begin(foe,id,move,game.x,Game.body_gap(foe.kind))
   var range_x:float=Tactics.SHAPE[move].x+(.5 if id==Tactics.WOLF else 0.)
   if id==Tactics.RODENT: range_x=Tactics.BITE_SHAPE[move].x
   if id==Tactics.THIEF: range_x=Tactics.KNIFE_RANGE[move]
   if id==Tactics.HOMUNCULUS: range_x=Tactics.HUNT_SHAPE[move].x
   if id==Tactics.WOLF:
    check_wolf_reach(move)
    assert(is_equal_approx(Tactics.reach(move,id),range_x+Tactics.SHAPE[move].w))
    assert(not Tactics.in_arc(foe,foe.x-foe.side*.25,0.))
    assert(not Tactics.in_arc(foe,foe.x+foe.side*range_x*.9,Tactics.SHAPE[move].y+.01))
   if Tactics.projectile(move):
    assert(not Tactics.in_arc(foe,foe.x+foe.side*range_x,0.))
    assert(is_equal_approx(Tactics.shot_x(foe,1.),foe.origin+foe.side*range_x))
    continue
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
 game.life=game.max_life
 game.timers.clear()
 game.x=-12.
 game.update_enemy(draco,1./60.)
 assert(draco.move==Tactics.Move.ERUPTION and draco.mark==-12.)
 game.x=-10.
 for tick:int in range(90): game.update_enemy(draco,1./60.)
 assert(draco.mark==-12. and game.life==game.max_life)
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
 assert(knight.clock==0. and knight.stun==Game.STUN_TIME and game.life==game.max_life)
 knight.stun=0.
 game.timers.clear()
 game.timers.inv=Game.ROLL_INVULNERABILITY
 game.timers.dash=Game.ROLL_SECONDS
 Tactics.begin(knight,15,Tactics.Move.THRUST,game.x,1.4)
 knight.clock=Game.CLAW_START
 game.update_enemy(knight,1./60.)
 assert(knight.evaded and game.life==game.max_life)
 for i:int in range(60): game.update_enemy(knight,1./60.)
 assert(knight.missed)
 game.free()
 quit()

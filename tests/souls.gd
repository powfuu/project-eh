extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Flight=Game.SoulFlight
var cues:Array[StringName]=[]

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.equipped_blessings.fill(-1)
 g.set_physics_process(false)
 g.combat_sound.connect(func(cue:StringName,_pitch:float)->void: cues.append(cue))
 var stage:Stage=g.get_node("Stage")
 g.souls=99990
 stage.advance_souls(0.)
 assert(stage.soul_display==g.souls and stage.soul_gain==0)
 var previous:int=0
 for rank:int in range(Game.ENEMY.size()):
  var reward:int=Game.SOUL_REWARDS[rank]
  if rank==Game.RANKS.size(): previous=0
  assert(reward>previous)
  previous=reward
  for trial:int in range(9):
   var form:int=trial%3
   g.spawn()
   g.x=-13.
   g.foes.clear()
   g.add_minion(rank,0,g.x+(-2. if form==0 else 2.))
   var foe:Dictionary=g.foes[0]
   foe.form=form
   foe.arrival=0.
   foe.lift=.35
   var balance:int=g.souls
   cues.clear()
   g.strike(foe,1)
   assert(g.soul_flights.is_empty() and g.earned_souls()==balance)
   g.strike(foe,foe.hp,true,form==2)
   g.strike(foe,1)
   assert(g.soul_flights.size()==1 and g.earned_souls()==balance)
   var flight:Game.SoulFlight=g.soul_flights[0]
   assert(flight.grade==Game.GRADE[rank])
   assert(stage.soul_fx.palette[flight.grade+1]==Stage.RANK_COLORS[Game.RANKS[flight.grade]])
   assert(flight.origin.is_equal_approx(Vector2(foe.x,.35+Game.ENEMY_HEIGHT[rank]*.56)))
   assert(flight.direction==signf(g.x-foe.x))
   g.panel="pause"
   g._physics_process(2.)
   g.panel=""
   g._physics_process(.05)
   assert(flight.age==0. and g.souls==balance)
   g.next_rival(true)
   g.x=flight.origin.x+flight.direction*(Flight.RANGE+.01)
   g.advance_soul_flights(5.)
   assert(flight.resting and g.earned_souls()==balance and cues.count(&"soul")==0)
   if trial%3==2:
    g.equipped_blessings[2]=Game.Blessing.SOUL_CALL
    g.x=flight.origin.x+flight.direction*(Flight.RANGE+5.)
   else:
    g.x=flight.origin.x+flight.direction*Flight.RANGE
   var dt:float=1./[30,60,120][trial/3]
   for tick:int in range(ceili(2./dt)):
    if flight.age>=Flight.ARRIVAL: break
    assert(g.souls==balance)
    g._physics_process(dt)
    assert(g.soul_reach()==0.)
   assert(g.souls==balance+reward and g.earned_souls()==g.souls)
   stage.advance_souls(.25)
   assert(stage.soul_gain==reward and stage.soul_display>balance and stage.soul_display<g.souls)
   stage.advance_souls(1.5)
   g.advance_soul_flights(1.)
   assert(g.soul_flights.is_empty() and cues.count(&"soul")==1)
   assert(stage.soul_display==g.souls and stage.soul_gain==0)
   g.equipped_blessings[2]=-1
 print("PASS Almas de los 54 rivales, pausa, cambio de rival y cobro único a 30, 60 y 120 Hz")

 g.spawn()
 var start:int=g.souls
 g.x=g.foes[0].x
 g.focus_enemy=g.foes[0]
 g.defeat_rival()
 g.advance_soul_flights(.24)
 g.next_rival()
 g.focus_enemy=g.foes[0]
 g.defeat_rival()
 var sum:int=Game.SOUL_REWARDS[1]+Game.SOUL_REWARDS[2]
 g.advance_soul_flights(Flight.WAIT)
 assert(g.earned_souls()==start+sum)
 g.advance_soul_flights(Flight.ARRIVAL-.12)
 stage.advance_souls(.1)
 assert(g.souls==start+Game.SOUL_REWARDS[1] and g.earned_souls()==start+sum)
 g.advance_soul_flights(.25)
 stage.advance_souls(.1)
 assert(stage.soul_gain==sum and g.souls==start+sum)
 assert(g.pay(45))
 stage.advance_souls(1.)
 assert(stage.soul_gain==0 and stage.soul_display==start+sum-45)
 g.spawn()
 g.x=g.foes[0].x
 g.focus_enemy=g.foes[0]
 g.defeat_rival()
 g.advance_soul_flights(Flight.WAIT+.1)
 var expected:int=g.earned_souls()
 g.spawn()
 g.advance_soul_flights(3.)
 assert(g.souls==expected and g.soul_flights.is_empty())
 print("PASS Recompensas solapadas, gasto y reinicio durante el vuelo")
 g.queue_free()
 await process_frame
 quit()

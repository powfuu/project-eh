extends SceneTree

const Game=preload("res://scripts/game.gd")

func _init()->void:
 var game:Game=Game.new()
 game.test_mode=true
 var failures:Array[String]=[]
 for id:int in Game.CREATURES.size():
  for facing:int in [-1,1]:
   for cooldown:float in [0.,.3]:
    game.spawn()
    game.foes.clear()
    game.add_minion(id/3,game.tile,-13.)
    var foe:Dictionary=game.foes[0]
    foe.form=id%3
    foe.side=facing
    foe.cool=cooldown
    foe.arrival=0.
    game.x=foe.x+facing*1.52
    game.side=-facing
    var mind:Game.HomunculusMind=game.rival_mind(foe,id)
    mind.patience=.7
    var origin:float=foe.x
    game.update_enemy(foe,1./60.)
    # El impulso propio del golpe puede empezar en este mismo fotograma.
    if (cooldown==0. and (foe.clock<=0. or foe.origin!=origin)) or (cooldown>0. and foe.clock>0.):
     failures.append("%d/%d/%.1f"%[id,facing,cooldown])
 game.free()
 if not failures.is_empty(): push_error(str(failures))
 quit(int(not failures.is_empty()))

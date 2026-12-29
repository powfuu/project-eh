extends SceneTree

const Game = preload("res://scripts/game.gd")

func _initialize() -> void:
 var game:Game=Game.new()
 game.test_mode=true
 game.spawn()
 game.realm.prepare(game)
 for direction:int in [-1,1]:
  for slot:int in [Game.CAYN_SLOT,Game.EVA_SLOT]:
   game.x=Game.PEOPLE[slot]+direction*.08
   game.interact()
   assert(game.panel=="chat")
   game.choose(0)
   game.choose(0)
   game.choose(1)
   game.x=Game.PEOPLE[slot]-direction*.6
   game.realm.locate(game)
   assert(game.panel.is_empty() and game.resident_facing[slot]==direction)
  assert(game.resident_facing.size()==2)
  game.sit_at_camp("0/0",Game.CAMP_X)
  game.finish_camp_walk()
  if direction==-1:
   game._apply_camp_rest()
   assert(game.resident_facing.is_empty())
  game.choose(3)
  if direction==1:
   assert(game.resident_facing[Game.CAYN_SLOT]==1 and game.resident_facing[Game.EVA_SLOT]==1)
 game.x=game.realm.world[1].origin+8.
 game.realm.locate(game)
 assert(game.tile!=0 and game.resident_facing.is_empty())
 game.realm.travel(game,0)
 game.x=Game.PEOPLE[Game.CAYN_SLOT]
 game.side=1
 game.interact()
 game.choose(2)
 assert(game.resident_facing[Game.CAYN_SLOT]==-1)
 game.realm.warp(game,"0/0")
 assert(game.resident_facing.is_empty())
 game.free()
 quit()

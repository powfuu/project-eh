extends SceneTree

const Game = preload("res://scripts/game.gd")

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 var game: Game = Game.new()
 game.test_mode = true
 game.spawn()
 game.realm.prepare(game)
 assert(game.realm.nearest(game.x).kind == "road")
 assert(game.realm.nearest(Game.CAMP_X).is_empty())
 assert(game.realm.nearest(Game.MERCHANT).is_empty())
 for at: float in Game.PEOPLE:
  assert(game.realm.nearest(at).is_empty())
 game.realm.stone_rng.seed=735
 var scattered: int = 0
 var balance: int = game.souls
 for cycle: int in range(3):
  for index: int in range(4):
   game.x = Game.Realm.REFUGE_SOULS[index]
   var site: Dictionary = game.realm.nearest(game.x)
   assert(site.kind == "lost_soul" and site.value == 10+index)
   assert(game.realm.nearest(site.x-1.3)==site and game.realm.nearest(site.x+1.3)==site)
   assert(game.realm.nearest(site.x+1.4).is_empty())
   game.x-=1.3
   game.interact()
   if site.scatter_now: scattered+=1
   balance += 30
   assert(game.earned_souls() == balance)
   assert(not game.realm.active(site))
   assert(site.released_at==game.realm.soul_clock)
   assert(is_equal_approx(game.soul_flights.back().origin.x,site.x))
   assert(game.realm.nearest(game.x).is_empty())
  game.advance_soul_flights(19.75)
  game.realm.advance(game, 19.75)
  assert(game.souls == balance and game.realm.spoils.is_empty())
  assert(game.realm.nearest(game.x).is_empty())
  game.realm.advance(game, 0.25)
 assert(game.realm.nearest(game.x).kind == "lost_soul")
 game.interact()
 game.realm.advance(game, 7.0)
 assert(scattered>0 and scattered<12)
 var cfg: ConfigFile = ConfigFile.new()
 cfg.set_value("vigilia","realm",game.realm.state())
 var restored: Game.Realm = Game.Realm.new()
 restored.read(cfg)
 assert(restored.stone_scatter==game.realm.stone_scatter)
 restored.build(0)
 restored.advance(game,12.75)
 assert(restored.nearest(game.x).is_empty())
 assert(restored.nearest(Game.Realm.REFUGE_SOULS[0]).kind=="lost_soul")
 restored.advance(game,0.25)
 var returning: Dictionary = restored.nearest(game.x)
 assert(returning.kind=="lost_soul" and is_zero_approx(restored.assembly_age(returning)))
 restored.advance(game,0.35)
 assert(is_equal_approx(restored.assembly_age(returning),0.35))
 restored.interact(game)
 assert(not restored.active(returning) and is_equal_approx(returning.assembly_at_pickup,0.35))
 cfg.set_value("vigilia","realm",{"spoils":{"1/0":true},"refuge_ruins":{"0/10":true}})
 restored.read(cfg)
 restored.build(0)
 assert(restored.nearest(Game.Realm.REFUGE_SOULS[0]).kind=="lost_soul")
 assert(restored.spoils.has("1/0"))
 game.free()
 quit()

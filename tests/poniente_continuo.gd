extends SceneTree

const Game = preload("res://scripts/game.gd")
const Map = Game.Atlas

func _initialize() -> void:
 _walk.call_deferred()

func _walk() -> void:
 set_meta(&"new_game",true)
 var game: Game = preload("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode = true
 game.set_physics_process(false)
 game.panel = ""
 game.timers.clear()
 game.x = Map.FOREST_GATE+4.
 game.cam = Vector2(game.x,game.camera_height()+game.realm.elevation(game.x))
 game.realm.locate(game)
 var passed: bool = _cross(game,-1,2) and _cross(game,1,0)
 game.queue_free()
 await process_frame
 quit(0 if passed else 1)

func _cross(game: Game, direction: int, target: int) -> bool:
 game.auto_move = direction
 var crossed: bool = false
 for tick: int in 360:
  var old_area: int = game.tile
  var old_frame: float = game.cam.x-game.x
  var height: float = game.realm.elevation(game.x)
  game._physics_process(1./60.)
  if game.tile!=old_area:
   assert(game.tile==target and not crossed)
   assert(absf(game.cam.x-game.x-old_frame)<.35)
   assert(absf(height-game.realm.elevation(game.x))<.1)
   assert(game.panel.is_empty())
   crossed = true
  if crossed and absf(game.x-(game.realm.linde_gate if target==2 else Map.FOREST_GATE))>3.:
   return true
 push_error("No se pudo atravesar el pórtico a pie")
 return false

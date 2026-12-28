extends SceneTree

const Game=preload("res://scripts/game.gd")

func _initialize()->void:
 var game:Game=Game.new()
 var path:String="user://practice_test_%d.cfg"%OS.get_process_id()
 assert(game.save_practice_choice(path)==OK and not FileAccess.file_exists(path))
 var section:String=Game.SaveSlot.SECTION
 var cfg:=ConfigFile.new()
 cfg.set_value(section,"practice_id",3)
 cfg.set_value(section,"souls",42)
 cfg.set_value(section,"saved_at",123)
 assert(cfg.save(path)==OK)
 for id:int in [0,3,0]:
  game.practice_id=id
  assert(game.save_practice_choice(path)==OK)
  var loaded:=ConfigFile.new()
  assert(loaded.load(path)==OK)
  assert(loaded.get_value(section,"practice_id")==id)
  assert(loaded.get_value(section,"souls")==42)
  assert(loaded.get_value(section,"saved_at")==123)
 DirAccess.remove_absolute(path)
 game.free()
 quit()

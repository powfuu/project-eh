extends SceneTree

const Game = preload("res://scripts/game.gd")

func _initialize() -> void:
 var game: Game = Game.new()
 game.test_mode = true
 game.grounded = true
 game.stamina = 0.0
 game.exhausted = true
 game.dodge_roll()
 var ok: bool = game.remaining("dash") == 0.0
 game._apply_dev_environment({"infinite_roll": true})
 game.dodge_roll()
 ok = ok and game.remaining("dash") > 0.0 and game.stamina == 0.0 and game.exhausted
 game.timers.clear()
 game.refill_stamina()
 game.dodge_roll()
 ok = ok and game.remaining("dash") > 0.0 and game.stamina == Game.STAMINA_MAX
 game.timers.clear()
 game._apply_dev_environment({})
 game.dodge_roll()
 ok = ok and game.stamina == Game.STAMINA_MAX - Game.ROLL_COST
 game.free()
 quit(0 if ok else 1)

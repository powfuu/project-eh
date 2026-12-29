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
 game.update_stamina(60.0, true)
 ok = ok and game.stamina == Game.STAMINA_MAX and not game.exhausted
 game.equipped_blessings[0] = Game.Blessing.DASH
 game.dodge_roll(true)
 ok = ok and game.remaining("eva_dash") > 0.0 and game.stamina == Game.STAMINA_MAX
 game.timers.clear()
 game.dodge_roll()
 ok = ok and game.remaining("dash") > 0.0 and game.stamina == Game.STAMINA_MAX
 game.timers.clear()
 game._apply_dev_environment({})
 game.update_stamina(0.1, true)
 ok = ok and game.stamina < Game.STAMINA_MAX
 game.refill_stamina()
 game.dodge_roll()
 ok = ok and game.stamina == Game.STAMINA_MAX - Game.ROLL_COST
 game.timers.clear()
 game.hero = 0
 game.female = true
 var look: Array = Game.BASE_LOOK.duplicate()
 look[0] = 1
 game.profile = {"look": look, "mfu_base": look.duplicate()}
 game.grounded = false
 game._apply_dev_environment({"infinite_roll": true})
 game.dodge_roll(true)
 ok = ok and game.remaining("eva_dash") == Game.MFU_DASH_SECONDS and game.stamina == Game.STAMINA_MAX
 game.free()
 quit(0 if ok else 1)

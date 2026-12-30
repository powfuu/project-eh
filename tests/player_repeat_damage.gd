extends SceneTree

const Game = preload("res://scripts/game.gd")
const T = Game.Tactics

func _init() -> void:
 var failures: int = 0
 for id: int in [T.WOLF, T.GHOUL, T.SPINNER]:
  for side: int in [-1, 1]:
   for hz: int in [30, 60, 120]:
    if not check_sequence(id, side, 1. / hz):
     failures += 1
 print("Secuencias de daño consecutivo, fallos: ", failures)
 quit(1 if failures else 0)

func check_sequence(id: int, side: int, dt: float) -> bool:
 var g: Game = Game.new()
 g.test_mode = true
 g.life = g.max_life
 g.add_creature(id, g.tile, -13., Vector2(-24., -2.))
 var e: Dictionary = g.foes[0]
 e.arrival = 0.
 e.side = side
 var ok: bool = true
 for strike: int in range(2):
  g.x = e.x + side * 1.5
  T.begin(e, id, T.PRIMARY[id], g.x, Game.creature_gap(e) + Game.FOE_APPROACH_MARGIN)
  e.clock = Game.CLAW_START
  var before: int = g.life
  g.update_enemy(e, dt, -1., g.x)
  var after: int = g.life
  g.update_enemy(e, dt, -1., g.x)
  ok = ok and after < before and g.life == after
 g.free()
 return ok

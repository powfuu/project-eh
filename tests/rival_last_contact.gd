extends SceneTree

const Game = preload("res://scripts/game.gd")
const T = Game.Tactics
const Mind = Game.HomunculusMind

func _init() -> void:
 var failures: int = 0
 for id: int in [T.WOLF, T.GHOUL]:
  for hz: int in [30, 60, 120]:
   for side: int in [-1, 1]:
    for enters: bool in [true, false]:
     if not check_last_contact(id, hz, side, enters):
      failures += 1
 print("Decisión y recuperación al cierre del golpe · 24 casos, %d fallos" % failures)
 quit(1 if failures else 0)

func check_last_contact(id: int, hz: int, side: int, enters: bool) -> bool:
 var g: Game = Game.new()
 g.test_mode = true
 g.life = g.max_life
 g.add_creature(id, g.tile, -13., Vector2(-24., -2.))
 var e: Dictionary = g.foes[0]
 e.arrival = 0.
 e.side = side
 var move: int = T.PRIMARY[id]
 var dt: float = 1. / hz
 # El filo se retira a mitad de paso. En ambos casos MFU termina dentro,
 # pero solo en el primero cruza el borde antes de cerrarse el contacto.
 var edge: float = e.x + side * T.melee_limit(id, move, 1.)
 var previous_x: float = edge + side * (.01 if enters else .04)
 g.x = edge - side * .02
 T.begin(e, id, move, g.x, Game.creature_gap(e) + Game.FOE_APPROACH_MARGIN)
 e.clock = Game.CLAW_END - (Game.CLAW_END - Game.CLAW_START) * .5 * dt / e.active
 var mind: Mind = g.rival_mind(e, id)
 # Cerrar la serie para aislar la recuperación de los enlaces aleatorios.
 mind.chain = 2
 var normal: float = e.recovery
 var expected: Mind.Outcome = Mind.Outcome.HIT if enters else Mind.Outcome.MISS
 g.update_enemy(e, dt, -1., previous_x)
 var carry: float = (e.clock - Game.CLAW_END) * e.recovery / .26
 var contact_ok: bool = e.spent == enters and (g.life < g.max_life) == enters
 var recovery_ok: bool = is_equal_approx(e.recovery, normal) if enters else e.recovery > normal
 var ok: bool = contact_ok and mind.judged and mind.outcome == expected and recovery_ok and is_equal_approx(carry, dt * .5)
 if not ok:
  push_error("Rival %d, %d Hz, lado %d, esperado %s, decisión %s, contacto %s, recuperación %.4f (base %.4f), sobrante %.6f" % [
   id, hz, side, Mind.Outcome.keys()[expected], Mind.Outcome.keys()[mind.outcome], e.spent, e.recovery, normal, carry])
 g.free()
 return ok

extends SceneTree

const Stage = preload("res://scripts/stage.gd")
const Transition = preload("res://scripts/atlas_transition.gd")

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 var game: Stage.Game = load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode = true
 var stage: Stage = game.get_node("Stage")
 var motion: Transition = stage.get_node("AtlasTransition")
 var layer: Node2D = stage.menu_layer
 for hz: int in [30, 60, 120]:
  var dt: float = 1.0 / hz
  game.panel = "map"
  stage.advance_menu(dt)
  motion._process(dt)
  assert(layer.visible and layer.material is ShaderMaterial)
  assert(not layer.use_parent_material and layer.position == Vector2.ZERO)
  stage.advance_menu(Stage.OPEN_SECONDS)
  motion._process(Stage.OPEN_SECONDS)
  assert(layer.visible and layer.material == null)
  game.panel = ""
  stage.advance_menu(dt)
  motion._process(dt)
  var closing: float = layer.material.get_shader_parameter(&"reveal")
  assert(closing > 0.0 and closing < 1.0 and layer.position == Vector2.ZERO)
  game.panel = "map"
  stage.advance_menu(dt)
  motion._process(dt)
  var reopened: float = layer.material.get_shader_parameter(&"reveal")
  assert(is_equal_approx(reopened, closing + dt / Stage.OPEN_SECONDS))
  game.panel = ""
  stage.advance_menu(Stage.CLOSE_SECONDS)
  motion._process(Stage.CLOSE_SECONDS)
  assert(not layer.visible and layer.material == null)
  assert(layer.use_parent_material and layer.z_index == 0)
 game.queue_free()
 await process_frame
 print("PASS Apertura, cierre y reapertura del atlas a 30, 60 y 120 Hz")
 quit()

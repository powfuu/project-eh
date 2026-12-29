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
  assert(stage.opening_progress<1.0 and layer.material!=null)
  stage.advance_menu(Stage.ATLAS_OPEN_SECONDS)
  motion._process(Stage.ATLAS_OPEN_SECONDS)
  assert(layer.visible and layer.material == null)
  game.panel = ""
  stage.advance_menu(dt)
  motion._process(dt)
  # Con el cierre más lento, un solo paso se revierte por completo al reabrir.
  stage.advance_menu(dt)
  motion._process(dt)
  assert(layer.material.get_shader_parameter(&"closing_blend") > 0.0)
  var closing: float = layer.material.get_shader_parameter(&"reveal")
  assert(closing > 0.0 and closing < 1.0 and layer.position == Vector2.ZERO)
  game.panel = "map"
  stage.advance_menu(dt)
  motion._process(dt)
  var reopened: float = layer.material.get_shader_parameter(&"reveal")
  assert(is_equal_approx(reopened, closing + dt / Stage.ATLAS_OPEN_SECONDS))
  game.panel = ""
  for tick:int in range(ceili(Stage.ATLAS_CLOSE_SECONDS*hz)):
   stage.advance_menu(dt)
   motion._process(dt)
   if tick<floori(Stage.ATLAS_CLOSE_SECONDS*hz)-1:
    assert(layer.visible and layer.material!=null and layer.modulate.a==1.)
    assert(layer.material.get_shader_parameter(&"reveal")<reopened)
    reopened=layer.material.get_shader_parameter(&"reveal")
  assert(not layer.visible and layer.material == null)
  assert(layer.use_parent_material and layer.z_index == 0)
 game.panel="map"
 stage.advance_menu(Stage.ATLAS_OPEN_SECONDS)
 motion._process(Stage.ATLAS_OPEN_SECONDS)
 game.open_wheel(7)
 stage.advance_menu(.2)
 motion._process(.2)
 assert(stage.atlas_retained and layer.visible and layer.material!=null)
 stage.advance_menu(.3)
 motion._process(.3)
 stage.advance_menu(Stage.OPEN_SECONDS)
 assert(not stage.atlas_retained and stage.opening_panel=="wheel" and layer.visible)
 game.queue_free()
 await process_frame
 print("PASS Apertura, cierre y reapertura del atlas a 30, 60 y 120 Hz")
 quit()

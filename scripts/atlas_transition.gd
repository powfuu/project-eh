extends Node

const Stage = preload("res://scripts/stage.gd")

var _mask: ShaderMaterial = ShaderMaterial.new()
var _progress: float = 0.0
var _active: bool = false

@onready var stage: Stage = get_parent() as Stage

func _ready() -> void:
 _mask.shader = preload("res://scripts/atlas_transition.gdshader")

func _process(delta: float) -> void:
 var panel: String = stage.game.panel
 var opening: bool = panel == "map"
 if not opening and not _active:
  return
 if opening and _progress == 1.0 and stage.opening_progress == 1.0:
  return
 var layer: Node2D = stage.menu_layer
 if not _active:
  _active = true
  # El atlas conserva su propio material al reaparecer el escenario y el HUD.
  layer.use_parent_material = false
  layer.z_index = 1
 var duration: float = Stage.OPEN_SECONDS if opening else Stage.CLOSE_SECONDS
 _progress = move_toward(_progress, float(opening), delta / duration)
 if not opening and (_progress <= 0.0 or not panel.is_empty()):
  if panel.is_empty():
   layer.hide()
  layer.material = null
  layer.use_parent_material = true
  layer.z_index = 0
  _progress = 0.0
  _active = false
  return
 # La máscara sustituye al fundido común mientras se conserva el último dibujo.
 if not opening:
  layer.position.y = 0.0
 layer.modulate.a = 1.0
 if _progress < 1.0:
  _mask.set_shader_parameter(&"reveal", _progress)
  if layer.material != _mask:
   layer.material = _mask
 else:
  layer.material = null

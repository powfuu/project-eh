extends Node

const Stage = preload("res://scripts/stage.gd")

var _mask: ShaderMaterial = ShaderMaterial.new()
var _progress: float = 0.0
var _closing_blend: float = 0.0

@onready var stage: Stage = get_parent() as Stage

func _ready() -> void:
 _mask.shader = preload("res://scripts/atlas_transition.gdshader")

func _process(delta: float) -> void:
 var panel: String = stage.game.panel
 var opening: bool = panel == "map"
 if not opening and not stage.atlas_retained:
  return
 if opening and _progress == 1.0 and stage.opening_progress == 1.0:
  return
 var layer: Node2D = stage.menu_layer
 if not stage.atlas_retained:
  stage.atlas_retained = true
  # El atlas conserva su propio material al reaparecer el escenario y el HUD.
  layer.z_index = 1
 if opening:
  layer.use_parent_material = false
 var duration: float = Stage.ATLAS_OPEN_SECONDS if opening else Stage.ATLAS_CLOSE_SECONDS
 if panel == "wheel":
  duration = Stage.ATLAS_WHEEL_SECONDS
 # Suavizar el cambio de curva si se vuelve a pulsar M a mitad del recorrido.
 _closing_blend = move_toward(_closing_blend, float(panel.is_empty()), delta / 0.12)
 _progress = move_toward(_progress, float(opening), delta / duration)
 if not opening and (_progress <= 0.0 or panel not in ["", "wheel"]):
  if panel in ["", "wheel"]:
   layer.hide()
  layer.material = null
  layer.use_parent_material = true
  layer.z_index = 0
  _progress = 0.0
  _closing_blend = 0.0
  stage.atlas_retained = false
  # Sincronizar el panel antes de que pueda entrar otra apertura.
  if stage.opening_panel == "map":
   stage.advance_menu(0.0)
  return
 # La máscara sustituye al fundido común mientras se conserva el último dibujo.
 if not opening:
  layer.position.y = 0.0
 layer.modulate.a = 1.0
 if _progress < 1.0:
  _mask.set_shader_parameter(&"reveal", _progress)
  _mask.set_shader_parameter(&"closing_blend", _closing_blend)
  if layer.material != _mask:
   layer.material = _mask
 else:
  _closing_blend = 0.0
  layer.material = null

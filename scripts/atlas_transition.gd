extends Node

const Stage = preload("res://scripts/stage.gd")

var _mask: ShaderMaterial = ShaderMaterial.new()
var _progress: float = 0.0
var _closing_blend: float = 0.0
var clouds:=ColorRect.new()
var sky:=ShaderMaterial.new()
var opening_time:float=0.
var last_mask:int=-1
var last_pending:int=-1
var last_transform:=Vector3.ZERO

@onready var stage: Stage = get_parent() as Stage

func _ready() -> void:
 _mask.shader = preload("res://scripts/atlas_transition.gdshader")
 sky.shader=preload("res://scripts/atlas_clouds.gdshader")
 var noise:=FastNoiseLite.new()
 noise.frequency=.012
 noise.fractal_octaves=6
 var field:=NoiseTexture2D.new()
 field.seamless=true
 field.noise=noise
 sky.set_shader_parameter(&"field",field)
 clouds.name="AtlasClouds"
 clouds.mouse_filter=Control.MOUSE_FILTER_IGNORE
 clouds.material=sky
 clouds.hide()
 stage.menu_layer.add_child(clouds)

func update_clouds(delta:float,opening:bool)->void:
 var r:RefCounted=stage.game.realm
 clouds.visible=opening and r.global_view and stage.atlas_blend>=.5
 if not clouds.visible: return
 r.focus_time+=delta
 var mask:int=1<<r.Atlas.parent(r.id)
 var pending:int=0
 for i:int in r.Atlas.FIRST_INN:
  if r.visited.has(i): mask|=1<<i
  if r.pending_clouds.has(i): pending|=1<<i
 if pending!=last_pending or mask!=last_mask:
  var sites:=PackedVector4Array()
  for i:int in r.Atlas.FIRST_INN:
   var pos:Vector2=r.map_pos(i)
   sites.append(Vector4(pos.x,pos.y,float((mask>>i)&1),float((pending>>i)&1)))
  sky.set_shader_parameter(&"sites",sites)
  last_mask=mask
  last_pending=pending
  opening_time=0.
 if pending:
  if _progress>=1.: opening_time+=delta
  sky.set_shader_parameter(&"uncover",clampf(opening_time/2.2,0.,1.))
  if opening_time>=2.2: r.pending_clouds.clear()
 elif mask==(1<<r.Atlas.FIRST_INN)-1:
  clouds.hide()
  return
 clouds.position=stage.game.atlas_offset()+r.WORLD_RECT.position
 clouds.size=r.WORLD_RECT.size
 var view:=Vector3(r.map_shift.x,r.map_shift.y,r.zoom_level)
 if last_transform!=view:
  sky.set_shader_parameter(&"view_map",view)
  last_transform=view
 clouds.modulate.a=_progress*stage.menu_layer.self_modulate.r

func _process(delta: float) -> void:
 var panel: String = stage.game.panel
 var opening: bool = panel == "map"
 if not opening and not stage.atlas_retained:
  return
 update_clouds(delta,opening)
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
  stage.atlas_closed.emit()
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

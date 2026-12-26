extends TextureRect

const GAME_SCENE: String = "res://scenes/Vigilia.tscn"
const INTRO: String = "res://art/LemonStudioIntro.res"
const TITLE: String = "res://Videos/Echoes_of_Dawn_inicio.res"
const NAME_REVEALED_FRAME: int = 342

var frames: Array[PackedByteArray] = []
var fps: int
var elapsed: float = 0.0
var current: int = -1
var image: Image = Image.new()
var screen: ImageTexture
var title_active: bool = false
var leaving: bool = false
var curtain:=ColorRect.new()

func _ready() -> void:
 ResourceLoader.load_threaded_request(GAME_SCENE,"PackedScene")
 ResourceLoader.load_threaded_request(TITLE)
 curtain.color=Color.BLACK
 curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
 curtain.modulate.a=0.0
 curtain.z_index=1
 add_child(curtain)
 curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 if ResourceLoader.exists(INTRO):
  var clip: Resource = load(INTRO)
  if clip:
   frames.assign(clip.get_meta("frames",[]))
   fps=clip.get_meta("fps")
 if frames.is_empty() or fps<=0:
  set_process(false)
  _show_title.call_deferred()
  return
 frames.resize(mini(frames.size(),NAME_REVEALED_FRAME+1))
 _show_frame(0)

func _process(delta: float) -> void:
 elapsed+=delta
 var index: int = mini(floori(elapsed*fps),frames.size()-1)
 if title_active:
  index=floori(elapsed*fps)%frames.size()
  queue_redraw()
 elif current==frames.size()-1:
  set_process(false)
  var fade:=create_tween().set_trans(Tween.TRANS_SINE)
  fade.tween_property(curtain,"modulate:a",1.0,0.42)
  await fade.finished
  _show_title()
  return
 if index!=current:
  _show_frame(index)

func _show_frame(index: int) -> void:
 if image.load_jpg_from_buffer(frames[index])!=OK:
  set_process(false)
  if title_active: _finish.call_deferred()
  else: _show_title.call_deferred()
  return
 if screen==null:
  screen=ImageTexture.create_from_image(image)
  texture=screen
 else:
  screen.update(image)
 current=index

func _show_title() -> void:
 if "--verify" in OS.get_cmdline_user_args():
  _finish()
  return
 var clip:Resource=ResourceLoader.load_threaded_get(TITLE)
 if not clip:
  _finish()
  return
 frames.assign(clip.get_meta("frames",[]))
 fps=clip.get_meta("fps",0)
 if frames.is_empty() or fps<=0:
  _finish()
  return
 screen=null
 elapsed=0.0
 title_active=true
 var title_material:=ShaderMaterial.new()
 title_material.shader=preload("res://scripts/title.gdshader")
 material=title_material
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 curtain.modulate.a=1.0
 create_tween().set_trans(Tween.TRANS_SINE).tween_property(curtain,"modulate:a",0.0,0.65)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_process(true)
 _show_frame(0)
 var serif:=FontVariation.new()
 serif.base_font=preload("res://fonts/CrimsonPro.ttf")
 serif.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):480}
 var prompt:=Label.new()
 prompt.name="StartPrompt"
 prompt.text=tr("Pulsa cualquier botón para iniciar")
 prompt.mouse_filter=Control.MOUSE_FILTER_IGNORE
 prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 prompt.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 prompt.add_theme_font_override("font",serif)
 prompt.add_theme_font_size_override("font_size",32)
 prompt.add_theme_color_override("font_color",Color("f6f6f6"))
 prompt.add_theme_color_override("font_outline_color",Color("000000a8"))
 prompt.add_theme_constant_override("outline_size",3)
 add_child(prompt)
 prompt.anchor_right=1.0
 prompt.anchor_top=0.83
 prompt.anchor_bottom=0.93

 var embers:=Control.new()
 embers.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(embers)
 embers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 embers.draw.connect(_draw_embers.bind(embers))
 draw.connect(embers.queue_redraw)

func _draw_embers(layer:Control) -> void:
 for i:int in range(24):
  var phase:float=fposmod(elapsed/(4.7+float(i%7)*0.46)+i*0.618,1.0)
  var x:float=0.22+0.56*fposmod(i*0.414,1.0)+0.026*sin(phase*8.0+i)
  var at:=Vector2(x,1.0-phase)*size
  var glow:float=sin(PI*phase)*(0.68+0.27*sin(elapsed*4.0+i))
  var radius:float=(1.0+0.38*(i%4))*size.y/900.0
  layer.draw_circle(at,radius*2.6,Color(1.0,0.25,0.04,glow*0.16),true,-1.0,true)
  layer.draw_line(at,at+Vector2(sin(i+phase*8.0),2.1)*radius,Color(1.0,0.56,0.2,glow),radius,true)

func _unhandled_input(event:InputEvent) -> void:
 if not title_active or leaving or not event.is_pressed() or event.is_echo(): return
 if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_LEFT,MOUSE_BUTTON_WHEEL_RIGHT]: return
 if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch:
  get_viewport().set_input_as_handled()
  leaving=true
  var fade:=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
  fade.tween_method(_set_vanish,0.0,1.0,0.65)
  fade.tween_property(curtain,"modulate:a",1.0,0.52).set_delay(0.13)
  await fade.finished
  _finish()

func _set_vanish(amount:float) -> void:
 (material as ShaderMaterial).set_shader_parameter(&"vanish",amount)

func _finish() -> void:
 set_process(false)
 if leaving:
  var overlay:=CanvasLayer.new()
  overlay.layer=100
  get_tree().root.add_child(overlay)
  curtain.reparent(overlay,false)
  var reveal:=overlay.create_tween().set_trans(Tween.TRANS_SINE)
  reveal.tween_interval(0.08)
  reveal.tween_property(curtain,"modulate:a",0.0,0.65)
  reveal.tween_callback(overlay.queue_free)
 var scene: PackedScene = ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
 if scene:
  get_tree().change_scene_to_packed(scene)
 else:
  get_tree().change_scene_to_file(GAME_SCENE)

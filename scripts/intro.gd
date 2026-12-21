extends TextureRect

const GAME_SCENE: String = "res://scenes/Vigilia.tscn"
const INTRO: String = "res://art/LemonStudioIntro.res"
const NAME_REVEALED_FRAME: int = 342

var frames: Array[PackedByteArray] = []
var fps: int
var elapsed: float = 0.0
var current: int = -1
var image: Image = Image.new()
var screen: ImageTexture

func _ready() -> void:
 ResourceLoader.load_threaded_request(GAME_SCENE,"PackedScene")
 if ResourceLoader.exists(INTRO):
  var clip: Resource = load(INTRO)
  if clip:
   frames.assign(clip.get_meta("frames",[]))
   fps=clip.get_meta("fps")
 if frames.is_empty() or fps<=0:
  set_process(false)
  _finish.call_deferred()
  return
 frames.resize(mini(frames.size(),NAME_REVEALED_FRAME+1))
 _show_frame(0)

func _process(delta: float) -> void:
 elapsed+=delta
 var index: int = mini(floori(elapsed*fps),frames.size()-1)
 if current==frames.size()-1:
  _finish()
 elif index!=current:
  _show_frame(index)

func _show_frame(index: int) -> void:
 if image.load_jpg_from_buffer(frames[index])!=OK:
  set_process(false)
  _finish.call_deferred()
  return
 if screen==null:
  screen=ImageTexture.create_from_image(image)
  texture=screen
 else:
  screen.update(image)
 current=index

func _finish() -> void:
 set_process(false)
 var scene: PackedScene = ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
 if scene:
  get_tree().change_scene_to_packed(scene)
 else:
  get_tree().change_scene_to_file(GAME_SCENE)

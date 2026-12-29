extends Parallax2D

var woodland: Parallax2D = Parallax2D.new()
var canopy := ShaderMaterial.new()
const CLOUD_SCROLL := Vector2(.035, .035)

const WorldWeather := preload("res://scripts/world_weather.gd")
const Gallery := preload("res://scripts/refuge_gallery.gd")
var gallery: Gallery
var pending: PackedStringArray = []
var masonry: ShaderMaterial
var floor_source: Texture2D
var forest: Sprite2D
var distant_grove: Sprite2D
var mist: ShaderMaterial
const WALL := preload("res://art/mundo/refugio_ceniza/Capilla.png")
const OPENINGS := preload("res://art/chapel_wall.png")
const WOODLAND := preload("res://art/mundo/ValleAcueducto.png")
const Cherries = preload("res://scripts/chapel_cherries.gd")
var cherries: Cherries
const EAST_PILLAR: float = 1670.0 + 269.0
const GROVE := preload("res://art/mundo/tinta/Bosque.png")
const BRONZE := preload("res://art/mundo/tinta/Campana.png")
const WICKS: Array[Vector2] = [Vector2(1497,518),Vector2(1520,500),Vector2(1543,511)]
var far_trees := Node2D.new()
var near_trees := Parallax2D.new()
var wind := ShaderMaterial.new()
var bell: Sprite2D
var ribbon: Sprite2D
var flames: Array[Sprite2D] = []

const LIGHTS := [Vector2(-279,275),Vector2(280,300),Vector2(960,275),Vector2(1520,510),Vector2(2144,275)]

func sprite(parent: Node2D, label: String, tex: Texture2D, at: Vector2) -> Sprite2D:
 var part := Sprite2D.new()
 part.name = label
 part.texture = tex
 part.centered = false
 part.position = at
 parent.add_child(part)
 return part

func section(label: String, tex: Texture2D, area: Rect2, at: Vector2) -> Sprite2D:
 var part := sprite(self,label,tex,at)
 part.region_enabled = true
 part.region_rect = area
 part.region_filter_clip_enabled = true
 return part

func build(source: Texture2D, ink: Material) -> void:
 floor_source = source
 # Stage proyecta la cámara en coordenadas de lienzo.
 ignore_camera_scroll = true
 scroll_scale = Vector2(.86, 1.)
 woodland.name = "MistyWoodland"
 woodland.hide()
 woodland.ignore_camera_scroll = true
 woodland.scroll_scale = Vector2(.12, .12)
 canopy.shader = preload("res://scripts/chapel_woodland.gdshader")
 canopy.set_shader_parameter(&"clouds", preload("res://art/chapel_clouds.png"))
 sprite(woodland, "Forest", WOODLAND, Vector2.ZERO).material = canopy
 near_trees.ignore_camera_scroll = true
 near_trees.scroll_scale = Vector2(.36, .36)
 (ink as ShaderMaterial).set_shader_parameter("masonry",WALL)
 (ink as ShaderMaterial).set_shader_parameter("sources",PackedVector2Array(LIGHTS))
 wind.shader = preload("res://scripts/forest_wind.gdshader")
 far_trees.name = "DistantTrees"
 near_trees.name = "NearTrees"
 add_child(far_trees)
 var cell := Vector2(GROVE.get_width() / 3.0, GROVE.get_height())
 for i: int in range(10):
  var distant: bool = i<6
  var kind: int = [1,2,0,1,0,2,0,2,1,0][i]
  var x: float = [-250,175,510,960,1260,1780,-375,450,1160,1710][i]
  var height: float = [460,520,395,505,430,480,640,585,620,660][i]
  var tree := sprite(far_trees if distant else near_trees,"Tree%d"%i,GROVE,Vector2(x,750))
  tree.region_enabled = true
  tree.region_rect = Rect2(Vector2(kind * cell.x, 0), cell)
  tree.offset = Vector2(-[133,335,552][kind],-712)
  tree.scale = Vector2.ONE*(height/700.0)
  tree.modulate = Color(0.91,0.92,0.98,0.23 if distant else 0.53)
  tree.material = wind
 section("WestAisle",WALL,Rect2(612,0,626,728),Vector2(-624,0)).material = ink
 var courtyard := section("Courtyard", WALL, Rect2(612,0,660,728), Vector2(-1284,0))
 courtyard.flip_h = true
 courtyard.material = ink
 courtyard.hide()
 section("EastAisle",WALL,Rect2(486,0,716,728),Vector2(1670,0)).material = ink
 section("Facade",WALL,Rect2(0,0,1672,728),Vector2.ZERO).material = ink
 for i: int in range(2):
  var support := Line2D.new()
  support.name = "Suspension%d"%i
  support.width = 9.0
  support.default_color = Color("292628")
  var x: float = 270.0+i*50.0
  support.points = PackedVector2Array([Vector2(x,106),Vector2(x,176)])
  add_child(support)
 bell = section("Bell",BRONZE,Rect2(80,20,1010,956),Vector2(295,168))
 bell.offset = Vector2(-504,-76)
 bell.scale = Vector2(0.41,0.43)
 bell.self_modulate = Color(0.81,0.84,0.86)
 ribbon = sprite(bell,"Ribbon",BRONZE,Vector2(3,785))
 ribbon.region_enabled = true
 ribbon.region_rect = Rect2(1210,90,245,880)
 ribbon.offset = Vector2(-102,-38)
 ribbon.scale = Vector2(0.68,0.55)
 ribbon.self_modulate = Color(0.82,0.84,0.86)
 dress_weather(ink)
 var original: Image = source.get_image()
 if original.is_compressed(): original.decompress()
 original.convert(Image.FORMAT_RGBA8)
 var candles := original.get_region(Rect2i(1470,475,99,66))
 for wick: Vector2 in WICKS:
  var pos := Vector2i(wick)
  candles.blit_rect(original,Rect2i(pos+Vector2i(6,-10),Vector2i(6,15)),pos-Vector2i(1473,485))
 for y: int in range(66):
  for x: int in range(99):
   var c := candles.get_pixel(x,y)
   c.a = smoothstep(0.0,15.0,float(mini(mini(y,65-y),mini(x,98-x))))
   candles.set_pixel(x,y,c)
 sprite(self,"Candles",ImageTexture.create_from_image(candles),Vector2(1470,475))
 var fire := original.get_region(Rect2i(1516,490,9,16))
 for y: int in range(16):
  for x: int in range(9):
   var c := fire.get_pixel(x,y)
   c.a = smoothstep(0.56,0.94,c.r)
   fire.set_pixel(x,y,c)
 var flame_texture := ImageTexture.create_from_image(fire)
 for wick: Vector2 in WICKS:
  var flame := sprite(self,"Flame%d"%flames.size(),flame_texture,wick+Vector2(0,5))
  flame.offset = Vector2(-4,-15)
  flames.append(flame)
 masonry = ink as ShaderMaterial
 request_gallery()

func request_gallery() -> void:
 if gallery or not pending.is_empty(): return
 if ResourceLoader.exists(WorldWeather.ASH_DIR + "Capilla.png", "Texture2D"):
  install_ash(WALL)
 elif ResourceLoader.exists(WorldWeather.MIST_DIR + "Bosque.png", "Texture2D"):
  request_set(WorldWeather.MIST_DIR, WorldWeather.MIST_SURFACES)
 elif ResourceLoader.exists(WorldWeather.INK_DIR + "Muro.png", "Texture2D"):
  # Las versiones anteriores del Refugio solo incluyen muro y losas.
  var layers: Dictionary[String, String] = WorldWeather.INK_SURFACES.duplicate()
  if not ResourceLoader.exists(WorldWeather.INK_DIR + WorldWeather.INK_GROVE, "Texture2D"):
   layers.erase(WorldWeather.INK_GROVE)
  request_set(WorldWeather.INK_DIR, layers)
 else:
  request_set(WorldWeather.REFUGE_DIR, WorldWeather.REFUGE_SURFACES)

func request_set(folder: String, surfaces: Dictionary[String, String]) -> void:
 for file: String in surfaces:
  if not ResourceLoader.exists(folder + file, "Texture2D"): return
 for file: String in surfaces:
  var path: String = folder + file
  if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
   pending.append(path)
 set_process(not pending.is_empty())

func _process(_delta: float) -> void:
 for path: String in pending:
  if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
 set_process(false)
 var art: Dictionary[String, Texture2D] = {}
 for path: String in pending:
  art[path.get_file()] = ResourceLoader.load_threaded_get(path) as Texture2D
 var painted: bool = not pending.is_empty() and pending[0].begins_with(WorldWeather.MIST_DIR)
 pending.clear()
 if art.has("Capilla.png"):
  install_ash(art["Capilla.png"])
 elif painted:
  install_mist(art)
 elif art.has("Muro.png"):
  install_ink(art)
 elif not art.is_empty(): install_gallery(art)

func frame_openings() -> void:
 near_trees.scroll_scale = Vector2(.46, .36)
 var old_trees := get_node_or_null("WindowTrees") as Node2D
 if old_trees: old_trees.hide()
 for tree: Node2D in near_trees.get_children():
  if tree is Sprite2D: tree.hide()
 if not is_instance_valid(cherries):
  cherries = Cherries.new()
  near_trees.add_child(cherries)
 cherries.paint.set_shader_parameter(&"air_noise",masonry.get_shader_parameter(&"air_noise"))

func install_ash(wall: Texture2D) -> void:
 if not wall or wall.get_size() != WALL.get_size(): return
 for label: String in ["Courtyard", "WestAisle", "EastAisle", "Facade"]:
  (get_node(label) as Sprite2D).texture = wall
 for label: String in ["Suspension0", "Suspension1", "DistantTrees"]:
  (get_node(label) as CanvasItem).hide()
 woodland.scale = Vector2.ONE * 1.26
 (woodland.get_node("Forest") as Sprite2D).texture = WOODLAND
 woodland.show()
 get_node("Courtyard").show()
 if forest: forest.hide()
 near_trees.scale = Vector2.ONE
 frame_openings()
 masonry.set_shader_parameter(&"masonry",OPENINGS)
 masonry.set_shader_parameter(&"woodland",WOODLAND)
 floor_source = wall
 masonry.set_shader_parameter(&"paving_art",wall)
 masonry.set_shader_parameter(&"chapel_cels",false)
 masonry.set_shader_parameter(&"painted_chapel",false)
 masonry.set_shader_parameter(&"ash_chapel",true)
 (bell.material as ShaderMaterial).set_shader_parameter(&"aged",true)

func install_mist(art: Dictionary[String, Texture2D]) -> void:
 for file: String in WorldWeather.MIST_SURFACES:
  if not art.get(file) is Texture2D: return
 if art["Muro.png"].get_size() != WALL.get_size(): return
 install_ink(art)
 masonry.set_shader_parameter(&"chapel_cels", false)
 masonry.set_shader_parameter(&"painted_chapel", true)
 if not forest:
  forest = sprite(self,"ForestMist",art["Bosque.png"],Vector2.ZERO)
  move_child(forest,0)
  mist = ShaderMaterial.new()
  mist.shader = preload("res://scripts/refuge_mist.gdshader")
  forest.material = mist
  far_trees.hide()
  near_trees.hide()
 forest.texture = art["Bosque.png"]
 mist.set_shader_parameter(&"air_noise",masonry.get_shader_parameter(&"air_noise"))

func install_ink(art: Dictionary[String, Texture2D]) -> void:
 var wall: Texture2D = art.get("Muro.png")
 var paving: Texture2D = art.get("Losas.png")
 if not wall or not paving or wall.get_size() != WALL.get_size(): return
 for label: String in ["WestAisle", "EastAisle", "Facade"]:
  (get_node(label) as Sprite2D).texture = wall
 masonry.set_shader_parameter(&"masonry", wall)
 masonry.set_shader_parameter(&"paving_art", paving)
 masonry.set_shader_parameter(&"chapel_cels", true)
 var grove: Texture2D = art.get(WorldWeather.INK_GROVE)
 if grove:
  if not distant_grove:
   distant_grove = sprite(far_trees,"DistantGrove",grove,Vector2(-358,12))
   far_trees.move_child(distant_grove,0)
   distant_grove.modulate.a = 0.70
   distant_grove.material = wind
  distant_grove.texture = grove
 if distant_grove: distant_grove.visible = grove != null

func install_gallery(art: Dictionary[String, Texture2D]) -> void:
 if gallery: return
 for file: String in WorldWeather.REFUGE_SURFACES:
  if not art.get(file) is Texture2D: return
 gallery = Gallery.new()
 gallery.name = "RefugeGallery"
 gallery.build(art, masonry)
 far_trees.hide()
 near_trees.hide()
 for label: String in ["WestAisle", "EastAisle", "Facade", "Candles"]:
  get_node(label).hide()
 for flame: Sprite2D in flames: flame.hide()
 flames.clear()
 add_child(gallery)
 move_child(gallery, 0)
 bell.position.x = 130.0
 bell.scale = Vector2(0.35, 0.37)
 for i: int in 2:
  var support: Line2D = get_node("Suspension%d" % i)
  support.position.x = bell.position.x - 295.0

# El bronce, la cinta y los árboles comparten el ruido del clima con los muros y las estatuas.
func dress_weather(ink: ShaderMaterial) -> void:
 var bronze := ShaderMaterial.new()
 bronze.shader = preload("res://scripts/frost_bronze.gdshader")
 bronze.set_shader_parameter("air_noise",ink.get_shader_parameter("air_noise"))
 bell.material = bronze
 ribbon.material = bronze
 wind.set_shader_parameter("air_noise",ink.get_shader_parameter("air_noise"))
 canopy.set_shader_parameter(&"air_noise",ink.get_shader_parameter(&"air_noise"))
 canopy.set_shader_parameter(&"valley_cherry",preload("res://art/mundo/ValleFlor2K.png"))

func _lemon_hot_reload() -> void:
 masonry = get_node("Facade").material
 dress_weather(masonry)
 request_gallery()

func animate(t: float, travel: float, mode: int, pressure: float, strength: float) -> void:
 var give: Vector4 = WorldWeather.all_bodies(mode,strength)
 if gallery:
  gallery.animate(self,t,travel,mode,pressure,strength,give)
 elif forest:
  forest.position = (Vector2(-260.0-travel*.11,-8.0)-position)/scale
  forest.scale = Vector2(2200.0,maxf(675.0,position.y+850.0))/scale/forest.texture.get_size()
  mist.set_shader_parameter(&"wind",Vector4(t,pressure,give.x,strength))
 else:
  if cherries:
   var sky: Vector4 = canopy.get_shader_parameter(&"sky")
   cherries.paint.set_shader_parameter(&"west_pillar",to_global(Vector2(54.,0.)).x)
   cherries.advance(t,pressure,sky.z,give,mode,strength,travel)
  canopy.set_shader_parameter(&"weather",mode)
  canopy.set_shader_parameter(&"blossom_wind",Vector3(t,pressure,give.y))
  canopy.set_shader_parameter(&"strength",strength)
  wind.set_shader_parameter("pressure",pressure)
  wind.set_shader_parameter("force",give.y)
  wind.set_shader_parameter("weather",mode)
  wind.set_shader_parameter("weather_strength",strength)
  far_trees.position.x = travel*0.54
  if distant_grove: distant_grove.position.x = -358.0 + travel*0.16
  wind.set_shader_parameter("wind_time",t)
 var bronze := bell.material as ShaderMaterial
 if bronze:
  bronze.set_shader_parameter("weather",mode)
  bronze.set_shader_parameter("weather_strength",strength)
  bronze.set_shader_parameter("weather_time",t)
 bell.rotation = 0.085+0.033*give.w*(sin(t*1.52)+0.22*sin(t*2.31+0.7))-0.055*pressure
 ribbon.rotation = -bell.rotation+give.z*(0.078*sin(t*1.52-0.8)+0.04*sin(t*2.7))-0.32*pressure*minf(1.0,give.z)
 for i: int in range(flames.size()):
  var phase: float = t*5.2+WICKS[i].x
  flames[i].rotation = 0.14*sin(phase*0.73)+0.055*sin(phase*2.1)+0.23*pressure
  flames[i].scale = Vector2(1.12+0.08*cos(phase),1.04+0.13*sin(phase)+0.07*sin(phase*2.7))

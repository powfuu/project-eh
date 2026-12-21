extends Node2D

const WALL := preload("res://art/mundo/tinta/Muro.png")
const CLOUDS := preload("res://art/mundo/tinta/Cielo.png")
const GROVE := preload("res://art/mundo/tinta/Bosque.png")
const BRONZE := preload("res://art/mundo/tinta/Campana.png")
const WICKS: Array[Vector2] = [Vector2(1497,518),Vector2(1520,500),Vector2(1543,511)]
var sky: Sprite2D
var far_trees := Node2D.new()
var near_trees := Node2D.new()
var wind := ShaderMaterial.new()
var galaxy := ShaderMaterial.new()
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
 (ink as ShaderMaterial).set_shader_parameter("masonry",WALL)
 (ink as ShaderMaterial).set_shader_parameter("sky_art",CLOUDS)
 (ink as ShaderMaterial).set_shader_parameter("sources",PackedVector2Array(LIGHTS))
 show_behind_parent = true
 sky = sprite(self,"Clouds",CLOUDS,Vector2.ZERO)
 galaxy.shader = preload("res://scripts/galaxy_sky.gdshader")
 sky.material = galaxy
 sky.offset = Vector2(-CLOUDS.get_width() * .5, 0)
 sky.scale = Vector2.ONE*1.02
 sky.modulate = Color(0.82,0.84,0.86)
 wind.shader = preload("res://scripts/forest_wind.gdshader")
 far_trees.name = "DistantTrees"
 near_trees.name = "NearTrees"
 add_child(far_trees)
 add_child(near_trees)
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
 section("WestAisle",WALL,Rect2(522,0,716,728),Vector2(-714,0)).material = ink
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
 section("NearPier",WALL,Rect2(0,295,108,257),Vector2(0,295)).material = ink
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
   c.a = smoothstep(0.0,15.0,float(mini(y,mini(x,98-x))))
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

const EXPOSURE := [Color.WHITE,Color("96a7bf"),Color("fff1d2"),Color("89909f"),Color("edf7ff"),Color("ff986a"),Color("a3d8ff"),Color("493771")]
const FORCE := [1.0,1.55,1.35,3.8,0.72,1.18,0.52,0.38]

func animate(t: float, travel: float, mode: int, pressure: float, strength: float, flow: float, flash: float, dusk: float) -> void:
 sky.self_modulate=EXPOSURE[0].lerp(EXPOSURE[mode],strength)
 galaxy.set_shader_parameter("sky_time",t)
 galaxy.set_shader_parameter("weather",mode)
 galaxy.set_shader_parameter("weather_strength",strength)
 galaxy.set_shader_parameter("airflow",flow)
 galaxy.set_shader_parameter("sheet_light",flash)
 galaxy.set_shader_parameter("twilight",dusk)
 wind.set_shader_parameter("pressure",pressure)
 wind.set_shader_parameter("force",lerpf(FORCE[0],FORCE[mode],strength))
 sky.position.x = 905.0+travel*0.69+12.0*sin(t*0.045)
 far_trees.position.x = travel*0.54
 near_trees.position.x = travel*0.33
 wind.set_shader_parameter("wind_time",t)
 bell.rotation = 0.085+0.033*sin(t*1.52)-0.055*pressure
 ribbon.rotation = -bell.rotation+0.078*sin(t*1.52-0.8)+0.04*sin(t*2.7)-0.32*pressure
 for i: int in range(flames.size()):
  var phase: float = t*5.2+WICKS[i].x
  flames[i].rotation = 0.14*sin(phase*0.73)+0.055*sin(phase*2.1)+0.23*pressure
  flames[i].scale = Vector2(1.12+0.08*cos(phase),1.04+0.13*sin(phase)+0.07*sin(phase*2.7))

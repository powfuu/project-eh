extends Node2D

const Branches = preload("res://scripts/valley_branches.gd")
const Weather = preload("res://scripts/world_weather.gd")
const Motion = preload("res://scripts/world_motion.gd")
const SHEET: Texture2D = preload(Weather.GROVE_PATH)
const BROAD := Rect2(488,0,766,630)
const SLIM := Rect2(620,632,634,617)
# El material de la capilla usa las coordenadas del atlas sin la etiqueta del terreno.
const LOCAL_TAG := Vector2(0,-8)
var broad := Branches.new(BROAD,SHEET.get_size(),LOCAL_TAG)
var slim := Branches.new(SLIM,SHEET.get_size(),LOCAL_TAG)
var clock: float
var pressure: float
var flow: float
var flex: float
var flutter: float
var density: float
var canvas := Node2D.new()
var paint := ShaderMaterial.new()

func _init() -> void:
 name = "FloweringCherries"
 canvas.name = "FallingBlossoms"
 add_child(canvas)
 canvas.draw.connect(_petals)
 paint.shader = preload("res://scripts/chapel_woodland.gdshader")
 paint.set_shader_parameter(&"branches",true)
 material = paint

func breeze() -> float:
 return pressure

func advance(t: float, gust: float, drift: float, give: Vector4, mode: int, strength: float) -> void:
 clock = t
 pressure = gust
 flow = drift
 flex = give.y
 flutter = give.x
 density = Weather.level(Weather.LITTER,mode,strength)
 paint.set_shader_parameter(&"weather",mode)
 paint.set_shader_parameter(&"strength",strength)
 queue_redraw()
 canvas.queue_redraw()

func _draw() -> void:
 slim.draw(self,SHEET,SLIM,Vector2(70,810),738.,Color("cac2b5"),2.,flex)
 broad.draw(self,SHEET,BROAD,Vector2(1430,794),706.,Color("ddd3c4"),5.6,flex)

func _petals() -> void:
 for i: int in 34:
  var seed: float = i*2.39996
  var age: float = fposmod(clock*(.138+.017*sin(seed))+i*.618,1.)
  var phase: float = clock*2.4+seed
  var x: float = (1430. if i%2 else 70.)+sin(seed)*301.
  var drift: float = age*(68.+68.*pressure+32.*sin(flow*.16+seed)) + 15.*sin(phase)*flutter
  var at := Vector2(x+drift,202.+76.*cos(seed)+age*520.)
  Motion.falling_leaf(self,at,4.3+1.4*cos(seed),phase,Color(Color("ffe4da"),sin(PI*age)*density))

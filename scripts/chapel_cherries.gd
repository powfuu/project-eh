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
var camera_travel: float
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
 _set_grove_bounds()

func _set_grove_bounds() -> void:
 # draw_mesh usa la caja del atlas sin los desplazamientos de cada árbol.
 # Incluir las copas extremas, el viento y el recorrido del paralaje.
 RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-600, -200, 3600, 1200))

func _lemon_hot_reload() -> void:
 _set_grove_bounds()

func breeze() -> float:
 return pressure

func advance(t: float, gust: float, drift: float, give: Vector4, mode: int, strength: float, travel: float) -> void:
 camera_travel = travel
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
 # Sotobosque al otro lado del muro, entre el acueducto y los cerezos.
 # El padre ya recorre 0.46. Velocidades finales entre el bosque (0.12) y el muro (0.86).
 var back: float = camera_travel * .28
 var grove_offset: float = camera_travel * .16
 var near_offset: float = -camera_travel * .09
 slim.draw(self,SHEET,SLIM,Vector2(777.+back,785),349.,Color("b1aca6"),4.7,flex)
 broad.draw(self,SHEET,BROAD,Vector2(1584.+back,805),378.,Color("b9b3ad"),8.2,flex)
 # Las raíces quedan tras el antepecho incluso en los extremos del recorrido.
 broad.draw(self,SHEET,BROAD,Vector2(494.+grove_offset,805),514.,Color("bfb4ab"),3.1,flex)
 slim.draw(self,SHEET,SLIM,Vector2(1096.+grove_offset,792),445.,Color("c9bfb1"),7.3,flex)
 broad.draw(self,SHEET,BROAD,Vector2(1920.+grove_offset,806),566.,Color("c7bcaf"),1.4,flex)
 slim.draw(self,SHEET,SLIM,Vector2(70.+near_offset,810),738.,Color("cac2b5"),2.,flex)
 broad.draw(self,SHEET,BROAD,Vector2(1430.+near_offset,794),706.,Color("ddd3c4"),5.6,flex)

func _petals() -> void:
 for i: int in 34:
  var seed: float = i*2.39996
  var age: float = fposmod(clock*(.138+.017*sin(seed))+i*.618,1.)
  var phase: float = clock*2.4+seed
  var crown:float=1430. if i%2 else 70.
  var x:float=crown-camera_travel*.09+sin(seed)*(301. if i%2 else 238.)
  var drift:float=age*(24.+92.*tanh(pressure)+32.*sin(flow*.16+seed))
  drift+=flutter*(15.*sin(phase)+9.*cos(phase*.47+seed))
  var at := Vector2(x+drift,202.+76.*cos(seed)+age*(425.+95.*age))
  Motion.falling_leaf(self,at,4.3+1.4*cos(seed),phase,Color(Color("ffe4da"),sin(PI*age)*density))

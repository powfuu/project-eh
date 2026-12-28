extends Node2D

const Weather := preload("res://scripts/world_weather.gd")
const PAINT := preload("res://scripts/refuge_gallery.gdshader")
const LIP_WIDTH: float = 1170.0
const LIP_HEIGHT: float = LIP_WIDTH / 3.0
const ARCHES := Rect2(-705, 127, 2650, 605)
const FORGE := Rect2(1115, 245, 730, 487)

var vista: Sprite2D
var paints: Array[ShaderMaterial] = []
var plate: Texture2D
var lip: Texture2D
var ladder: Texture2D
var gate: Texture2D

func _layer(label: String, tex: Texture2D, area: Rect2, kind: int) -> Sprite2D:
	var piece: Sprite2D = Sprite2D.new()
	piece.name = label
	piece.texture = tex
	piece.centered = false
	piece.position = area.position
	piece.scale = area.size / tex.get_size()
	var paint: ShaderMaterial = ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter(&"layer", kind)
	paints.append(paint)
	piece.material = paint
	add_child(piece)
	return piece

func build(art: Dictionary[String, Texture2D], ink: ShaderMaterial) -> void:
	vista = _layer("Citadel", art["Lejania.png"], Rect2(0, 0, 1700, 640), 0)
	_layer("Arcade", art["Claustro.png"], ARCHES, 1)
	_layer("Maple", art["Arce.png"], Rect2(-730, 138, 1060, 596), 2)
	_layer("Smithy", art["Forja.png"], FORGE, 3)
	for paint: ShaderMaterial in paints:
		paint.set_shader_parameter(&"air_noise", ink.get_shader_parameter(&"air_noise"))
	lip = art["Cornisa.png"]
	ladder = art["Atalaya.png"]
	gate = art["Umbral.png"]
	plate = art["Plano.png"]
	ink.set_shader_parameter(&"paving_art", art["Enlosado.png"])

func animate(wall: Node2D, t: float, travel: float, mode: int, pressure: float,
		strength: float, give: Vector4) -> void:
	# El horizonte se desplaza mucho menos que las columnas, también al subir la escalera.
	var sky_x: float = clampf(-282.0 - travel * 0.13, -337.0, -2.0)
	vista.position = (Vector2(sky_x, -4.0) - wall.position) / wall.scale
	vista.scale.y = maxf(640.0, 736.0 - vista.position.y) / vista.texture.get_height()
	for paint: ShaderMaterial in paints:
		paint.set_shader_parameter(&"weather_time", t)
		paint.set_shader_parameter(&"pressure", pressure)
		paint.set_shader_parameter(&"weather", mode)
		paint.set_shader_parameter(&"weather_strength", strength)
		paint.set_shader_parameter(&"give", give)

func draw_lip(stage: Node2D, scroll: float, floor_y: float, tint: Color) -> void:
	# El canto ocupa el primer plano por debajo de los pies. Dejar libre la calzada al salir.
	var end: float = clampf(800.0 + stage.game.realm.THRESHOLD * stage.u - scroll, 0.0, 1600.0)
	var x: float = -fposmod(scroll * 1.06 + 238.0, LIP_WIDTH)
	var top: float = floor_y + 111.0 - LIP_HEIGHT * 0.465
	while x < end:
		var width: float = minf(LIP_WIDTH, end - x)
		var src: Rect2 = Rect2(Vector2.ZERO, lip.get_size() * Vector2(width / LIP_WIDTH, 1.0))
		stage.landscape.outdoor(stage, lip, Rect2(x, top, width, LIP_HEIGHT), src, tint)
		x += LIP_WIDTH

func draw_ladder(stage: Node2D, base: Vector2, width: float, height: float, tint: Color) -> void:
	# El tablero ocupa las columnas 70 a 1184. La cara superior y las zapatas
	# coinciden con la geometría de apoyo independientemente del zoom.
	var ratio: Vector2 = Vector2(width / 1114.0, height / 1127.0)
	var origin: Vector2 = base - Vector2(627.0, 1209.0) * ratio
	for side: int in [-1, 1]:
		var foot: Vector2 = base + Vector2(side * 131.0 * ratio.x, 0)
		stage.draw_texture_rect(stage.glow, Rect2(foot - Vector2(32, 7), Vector2(64, 14)), false, Color("100e11ac"))
	stage.landscape.outdoor(stage, ladder, Rect2(origin, ladder.get_size() * ratio),
			Rect2(Vector2.ZERO, ladder.get_size()), tint)

func draw_gate(stage: Node2D, tint: Color) -> void:
	var wall: Node2D = stage.chapel
	var x: float = wall.position.x + wall.EAST_PILLAR * wall.scale.x
	if x < -150.0 or x > 1750.0: return
	var heel: Vector2 = Vector2(x, stage.pos(0.0, 0.0).y - 36.0)
	var area: Rect2 = Rect2(heel - Vector2(133, 792), Vector2(266, 798))
	stage.landscape.outdoor(stage, gate, area, Rect2(Vector2.ZERO, gate.get_size()), tint)

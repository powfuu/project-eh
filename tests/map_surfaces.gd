extends SceneTree

const Art = preload("res://scripts/landscape.gd")
const Atlas = preload("res://scripts/territories.gd")
const Chapel = preload("res://scripts/chapel_layers.gd")
const Charts = preload("res://scripts/realm_map.gd")
const Profiles = preload("res://scripts/horizon_profiles.gd")
const REFUGE_MAP: Texture2D = preload("res://art/AtlasRefugio.png")
const PAVING: Texture2D = preload("res://art/chapel_paving.png")

var checked: int = 0

func _initialize() -> void:
	var passed: bool = check_controls() and check_horizons() and check_ground() and check_scenery()
	if passed:
		print("PASS Arte del mapa · %d recortes importados, contraste, tinta, cobertura y brillos" % checked)
	quit(0 if passed else 1)

# REFERENCIA_ENEMIGOS.md, «Arte y montaje». Medir sólo el pigmento visible.
# La distribución de luces no certifica el estilo. Los cortes del sombreador
# se comprueban aparte, con renderizado, en world_art.gd.
func defect(image: Image, cell: Rect2i, cutout: bool) -> String:
	if not cell.has_area() or not Rect2i(Vector2i.ZERO, image.get_size()).encloses(cell):
		return "recorte fuera de la imagen"
	var values: PackedFloat32Array = PackedFloat32Array()
	var samples: int = 0
	var clear: int = 0
	var white: int = 0
	var edges: int = 0
	var flats: int = 0
	var dx: int = maxi(1, cell.size.x / 128)
	var dy: int = maxi(1, cell.size.y / 64)
	for y: int in range(cell.position.y, cell.end.y, dy):
		for x: int in range(cell.position.x, cell.end.x - 2, dx):
			var color: Color = image.get_pixel(x, y)
			samples += 1
			if color.a < 0.05:
				clear += 1
			if color.a < 0.9:
				continue
			var light: float = color.get_luminance()
			values.append(light)
			# La nieve puede tener muchos filos claros. Contar sólo manchas
			# que sigan blancas a una muestra de distancia en los dos ejes.
			if minf(color.r, minf(color.g, color.b)) > 0.95 and x + dx < cell.end.x and y + dy < cell.end.y:
				var right: Color = image.get_pixel(x + dx, y)
				var below: Color = image.get_pixel(x, y + dy)
				if right.a > 0.9 and below.a > 0.9 and right.get_luminance() > 0.95 and below.get_luminance() > 0.95:
					white += 1
			var neighbor: Color = image.get_pixel(x + 2, y)
			if neighbor.a < 0.9:
				continue
			var contrast: float = absf(light - neighbor.get_luminance())
			if contrast >= 0.08:
				edges += 1
			if contrast <= 0.02:
				flats += 1
	var visible: int = values.size()
	if visible < 1 or visible < samples * 0.03:
		return "celda vacía o sin silueta"
	if cutout and clear < samples * 0.02:
		return "falta el fondo transparente"
	if not cutout and visible != samples:
		return "hueco en una superficie opaca"
	if white > visible * 0.05:
		return "blanco extenso en vez de reflejos puntuales"
	values.sort()
	# Descartar el 2 % más claro y oscuro para no contar motas aisladas.
	if values[visible - 1 - visible / 50] - values[visible / 50] < 0.10:
		return "sin separación entre luz y sombra"
	if edges < visible * 0.002 or flats < visible * 0.05:
		return "faltan aristas o zonas de tono estable"
	return ""

func check_controls() -> bool:
	var image: Image = Image.create(256, 64, false, Image.FORMAT_RGBA8)
	var cell: Rect2i = Rect2i(Vector2i.ZERO, image.get_size())
	image.fill(Color.TRANSPARENT)
	assert(not defect(image, cell, true).is_empty())
	for x: int in cell.size.x:
		var v: float = 0.1 + 0.7 * x / cell.size.x
		image.fill_rect(Rect2i(x, 0, 1, 64), Color(v, v, v))
	assert(not defect(image, cell, false).is_empty())
	image.fill(Color("202133"))
	image.fill_rect(Rect2i(80, 0, 96, 64), Color("565565"))
	image.fill_rect(Rect2i(176, 0, 80, 64), Color("9491a4"))
	assert(defect(image, cell, false).is_empty() and not defect(image, cell, true).is_empty())
	image.fill_rect(Rect2i(176, 0, 80, 64), Color.WHITE)
	assert(not defect(image, cell, false).is_empty())
	return true

func inspect(texture: Texture2D, cells: Array[Rect2i] = [], cutout: bool = false) -> bool:
	var image: Image = texture.get_image()
	assert(image != null and not image.is_empty(), texture.resource_path)
	if image.is_compressed():
		var result: Error = image.decompress()
		assert(result == OK, texture.resource_path)
	if cells.is_empty():
		cells = [Rect2i(Vector2i.ZERO, image.get_size())]
	for cell: Rect2i in cells:
		var reason: String = defect(image, cell, cutout)
		if not reason.is_empty():
			push_error("%s %s · %s" % [texture.resource_path, cell, reason])
			return false
		checked += 1
	return true

func check_horizons() -> bool:
	var views: Dictionary[int, bool] = {}
	for area: int in Atlas.TERRAIN:
		if area == 0:
			continue
		for sector: int in 3:
			views[Atlas.view(area, sector)] = true
	assert(views.size() == Art.VIEWS.size() * 2)
	# El índice cero se sustituye en juego por las tres láminas del valle.
	for texture: Texture2D in Art.Valley.VISTAS:
		assert(825.0 * texture.get_size().aspect() >= 1600.0, texture.resource_path)
		if not inspect(texture):
			return false
	for index: int in Art.VIEWS.size():
		var texture: Texture2D = Art.VIEWS[index]
		assert(texture.get_height() % 2 == 0)
		var half: int = texture.get_height() / 2
		var cells: Array[Rect2i] = []
		for row: int in 2:
			if index * 2 + row != 0:
				cells.append(Rect2i(0, half * row + 6, texture.get_width(), half - 12))
		if not inspect(texture, cells):
			return false
	assert(Profiles.PROFILES.size() == Profiles.VALLEY + Art.Valley.VISTAS.size())
	for index: int in range(1, Profiles.PROFILES.size()):
		var points: Array = Profiles.PROFILES[index]
		assert(points.size() >= 4 and points.size() % 2 == 0)
		assert(points[0] == 0 and points[-2] == 460)
		for i: int in range(0, points.size(), 2):
			assert(i == 0 or points[i] > points[i - 2])
			assert(points[i + 1] >= 0 and points[i + 1] < 170)
	return inspect(Charts.plate) and inspect(REFUGE_MAP) and inspect(Chapel.WALL, [Rect2i(0, 0, 1672, 728)])

func check_ground() -> bool:
	var cells: Array[Rect2i] = []
	var height: int = Art.GROUND.get_height() / 4
	for row: int in 4:
		cells.append(Rect2i(0, row * height, Art.GROUND.get_width(), height))
	# tinta.gdshader distingue el pavimento del valle por el ancho.
	assert(Art.GROUND.get_width() <= 3000 and Art.Valley.ROAD.get_width() > 3000)
	for levels: Array in [Art.LEVELS, Art.VALLEY_LEVELS]:
		assert(levels[0] < levels[1] and levels[1] < 0 and levels[2] > 0 and levels[3] > levels[2])
	for i: int in 4:
		assert(Art.BANDS[i] > 0.0 and Art.BANDS[i] < 0.25)
		assert(Art.VALLEY_BANDS[i] > 0.0 and Art.VALLEY_BANDS[i] < 1.0)
	return inspect(Art.GROUND, cells) and inspect(Art.Valley.ROAD) and inspect(PAVING)

func check_scenery() -> bool:
	var trees: Array[Rect2i] = []
	var ruins: Array[Rect2i] = []
	var props: Array[Rect2i] = []
	var sites: Array[Rect2i] = []
	var size: Vector2i = Vector2i(Art.TREES.get_size()) / Vector2i(3, 2)
	for i: int in 6:
		var slot: Vector2i = Vector2i(i % 3, i / 3)
		trees.append(Rect2i(slot * size, size))
		ruins.append(Rect2i(slot * 512 + Vector2i(2, 0), Vector2i(508, 508)))
		props.append(Rect2i(Art.PROPS[i]))
		sites.append(Rect2i(Art.CUT[i]))
	return inspect(Art.TREES, trees, true) and inspect(Art.RUINS, ruins, true) \
		and inspect(Art.RELICS, props, true) and inspect(Art.SITES, sites, true)

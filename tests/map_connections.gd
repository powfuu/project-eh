extends SceneTree

const Stage = preload("res://scripts/stage.gd")
const Game = Stage.Game
const Realm = Game.Realm
const Atlas = Realm.Atlas
const Charts = preload("res://scripts/realm_map.gd")
const Air = Stage.Air

# Usar la calzada del juego. En headless interceptar únicamente el envío
# de polígonos, después de elegir material, proyección, mezcla y UV.
class TrailProbe extends "res://scripts/landscape.gd":
	var pieces: Array[Dictionary] = []

	func pavement(_stage: Node2D, a: Vector2, b: Vector2, u0: float, u1: float,
			ground: int, ca: Color, cb: Color, _join: Vector2 = Vector2.ZERO) -> void:
		pieces.append({ "a": a, "b": b, "uv": Vector2(u0, u1),
			"ground": ground, "alpha": Vector2(ca.a, cb.a) })

var max_error: float = 0.0
var transitions: int = 0
var reference: float = 0.0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	set_meta(&"new_game", true)
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.size_2d_override = Vector2i(1600, 900)
	view.size_2d_override_stretch = true
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var game: Game = preload("res://scenes/EchoesOfDawn.tscn").instantiate()
	view.add_child(game)
	game.test_mode = true
	game.set_physics_process(false)
	var stage: Stage = game.get_node("Stage")
	stage.set_process(false)
	var original: Dictionary = game.realm.state().duplicate(true)
	var passed: bool = check_atlas(stage) and check_trail(stage)
	if game.realm.state() != original:
		push_error("La consulta del mapa modificó el progreso")
		passed = false
	if passed:
		passed = await check_frames(stage, view)
	view.queue_free()
	await process_frame
	if passed:
		print("PASS Mapa · %d zonas, %d cambios de suelo, desviación máxima de apoyo %.3f px a 1600×900" % [
			Atlas.TERRAIN.size(), transitions, max_error])
	quit(0 if passed else 1)

# REFERENCIA_ENEMIGOS_DETALLE.md §13. Comparar aristas a escala de juego.
# El percentil 95 evita que un único destello decida el contraste del plano.
func edge_contrast(image: Image, region: Rect2i, stride: int) -> float:
	var edges: PackedFloat32Array = PackedFloat32Array()
	for y: int in range(region.position.y, region.end.y, stride):
		for x: int in range(region.position.x, region.end.x - 1, stride):
			var a: Color = image.get_pixel(x, y)
			var b: Color = image.get_pixel(x + 1, y)
			if a.a > 0.92 and b.a > 0.92:
				edges.append(absf(a.get_luminance() - b.get_luminance()))
	if edges.is_empty():
		return 0.0
	edges.sort()
	return edges[edges.size() * 95 / 100]

func reference_contrast(height: int) -> float:
	var pose: int = Stage.MfuPose.IDLE
	var mfu: Texture2D = Stage.MFU_SHEETS[pose]
	var cell: Vector2i = Vector2i(mfu.get_size()) / Stage.Air.RainContact.GRID[pose]
	var figures: Array[Image] = [
		Stage.EVA_ICON.get_image().get_region(Rect2i(Stage.PORTRAITS[Game.EVA_SLOT])),
		Stage.CAYN_ICON.get_image().get_region(Rect2i(Stage.CAYN_BOUNDS)),
		mfu.get_image().get_region(Rect2i(Vector2i.ZERO, cell))
	]
	var scores: Array[float] = []
	for i: int in figures.size():
		var image: Image = figures[i]
		var units: float = Stage.SIZE[Game.EVA_SLOT if i == 0 else Game.CAYN_SLOT]
		var pixels: int = roundi(height * Game.REFUGE_UNIT * units / 900.0)
		image.resize(roundi(image.get_width() * float(pixels) / image.get_height()), pixels, Image.INTERPOLATE_LANCZOS)
		scores.append(edge_contrast(image, Rect2i(Vector2i.ZERO, image.get_size()), 1))
	scores.sort()
	# Usar la mediana para que ni el metal más brillante ni la tela más mate
	# fijen por sí solos el límite de detalle detrás del torso.
	return scores[1] if scores[0] > 0.08 else 0.0

func check_frames(stage: Stage, view: SubViewport) -> bool:
	var game: Game = stage.game
	var realm: Realm = game.realm
	# Stage dibuja sólo el entorno antes de la tienda. Mantener el menú oculto
	# para que ni el HUD ni las figuras puedan tapar agujeros del decorado.
	game.panel = "shop"
	game.dev_minute = 720
	stage.update_sun(0.0)
	reference = reference_contrast(view.size.y)
	assert(reference > 0.0, "Falta contraste en las referencias de EVA, Cayn o MFU")
	var locations: Array[float] = [realm.limits.x, 0.0, realm.limits.y]
	for area: int in Atlas.TERRAIN:
		if area == 0:
			continue
		var district: Realm.District = realm.world[area]
		locations.append(district.origin - 0.5)
		locations.append(district.origin + 0.5)
		var count: int = 3 if area == 1 or Atlas.vault(area) else 1
		for i: int in count:
			locations.append(district.origin + district.data[2] * (i + 0.5) / count)
			if i > 0:
				locations.append(district.origin + district.data[2] * float(i) / count)
	var passed: bool = true
	for x: float in locations:
		passed = await check_frame(stage, view, x) and passed
	# El cielo se ve desde ambos lados del umbral, la precipitación sólo desde fuera.
	var mine: float = realm.world[36].origin
	var frames: int = locations.size()
	for minute: int in [0, 720]:
		game.dev_minute = minute
		stage.clock += 10.0
		stage.update_sun(10.0)
		for mode: int in [Air.CLEAR, Air.RAIN, Air.GALE, Air.SNOW, Air.ICE]:
			for x: float in [0.0, mine - 0.5, mine + 0.5]:
				passed = await check_frame(stage, view, x, mode) and passed
				frames += 1
			if mode != Air.CLEAR:
				passed = await check_frame(stage, view, mine - 0.5, mode, 0.5) and passed
				frames += 1
	if DisplayServer.get_name() == "headless":
		if passed:
			print("PASS Cielo, clima e interiores · %d encuadres" % frames)
		return passed
	paused = true
	view.size = Vector2i(3840, 2160)
	reference = reference_contrast(view.size.y)
	for x: float in [0.0, realm.THRESHOLD, mine + 0.5]:
		passed = await check_frame(stage, view, x) and passed
	paused = false
	if passed:
		print("PASS Cobertura y contraste · %d encuadres a 720p y 3 en pausa a 4K" % frames)
	return passed

func check_frame(stage: Stage, view: SubViewport, x: float, mode: int = Air.CLEAR, strength: float = 1.0) -> bool:
	var game: Game = stage.game
	game.realm.bind_district(game, game.realm.area_at(x))
	game.x = x
	game.cam = Vector2(x, game.camera_height() + game.realm.elevation(x))
	game.dev_weather = mode
	stage.active_weather = Air.CLEAR
	stage.weather_progress = 0.0
	stage.advance_weather(0.0)
	stage.advance_weather(Stage.WEATHER_SECONDS[mode] * strength)
	var expected: int = Air.CLEAR if game.tile >= Atlas.FIRST_VAULT else mode
	assert(stage.climate() == expected)
	assert(is_equal_approx(stage.weather_strength, 0.0 if expected == Air.CLEAR else strength))
	stage.queue_redraw()
	if DisplayServer.get_name() == "headless":
		await process_frame
		await process_frame
		assert(absf(stage.center.x - (800.0 - x * game.unit)) < 0.1)
		var exterior: bool = mini(game.realm.area_at(x - 8.0), game.realm.area_at(x + 8.0)) < Atlas.FIRST_VAULT
		assert(stage.world_sky.visible == exterior, "Cielo incorrecto en %.1f m" % x)
		return true
	await RenderingServer.frame_post_draw
	var image: Image = view.get_texture().get_image()
	assert(image != null and image.get_size() == view.size)
	var holes: int = 0
	for y: int in range(4, view.size.y, view.size.y / 90):
		for px: int in range(4, view.size.x, view.size.x / 160):
			if image.get_pixel(px, y).a < 0.98:
				holes += 1
	if holes > 0:
		push_error("%s, cámara %.2f m, %s · %d muestras sin cubrir" % [game.realm.data[0], x, view.size, holes])
	var torso: Rect2i = Rect2i(view.size.x / 5, view.size.y * 48 / 100, view.size.x * 3 / 5, view.size.y / 5)
	var background: float = edge_contrast(image, torso, view.size.x / 160)
	if background >= reference or background <= 0.0:
		push_error("%s, cámara %.2f m · contraste %.3f, referencia %.3f" % [game.realm.data[0], x, background, reference])
		return false
	return holes == 0

func check_atlas(stage: Stage) -> bool:
	var game: Game = stage.game
	var realm: Realm = game.realm
	var atlas: Game.Atlas = game.atlas
	var charts: Charts = stage.charts
	assert(Atlas.ECLIPSE_PINS.size() == Atlas.FIRST_INN)
	for id: int in Atlas.FIRST_INN:
		var point: Vector2 = Atlas.ECLIPSE_PINS[id]
		assert(Charts.MAP_RECT.grow(-24).has_point(Charts.MAP_RECT.position + point))
		if Atlas.eclipse:
			assert(Realm.map_pos(id) == Charts.MAP_RECT.position + point)
		for other: int in id:
			assert(point.distance_to(Atlas.ECLIPSE_PINS[other]) >= 48., "Dos destinos comparten clic")
	for id: int in range(Atlas.FIRST_INN, Atlas.LAST + 1):
		assert(Realm.map_pos(id) == Realm.map_pos(Atlas.parent(id)))
	var widths: PackedFloat32Array = charts.highway_widths
	assert(widths.size() == Atlas.TERRAIN.size())
	var cursor: float = 0.0
	for index: int in Atlas.TERRAIN.size():
		var id: int = Atlas.TERRAIN[index]
		realm.bind_district(game, id)
		var bounds: Vector2 = realm.limits_for_district()
		var span: float = bounds.y - bounds.x
		assert(is_equal_approx(span, realm.data[2]))
		assert(is_equal_approx(bounds.x, realm.limits.x + cursor))
		cursor += span
		# La franja reserva 26 px al Refugio y reparte 1040 px entre los demás.
		var expected: float = 26.0 if id == 0 else 1040.0 * span / (realm.limits.y - Realm.THRESHOLD)
		assert(is_equal_approx(widths[index], expected) and widths[index] * 0.8 >= 1.0)
		game.x = (bounds.x + bounds.y) * 0.5
		realm.open_map(game, true)
		assert(realm.selected == Atlas.parent(id))
		var pin: Vector2 = Realm.map_pos(realm.selected)
		assert(Charts.MAP_RECT.has_point(pin))
		if id < Atlas.FIRST_INN:
			for neighbor: int in Atlas.neighbors(id):
				if neighbor >= Atlas.FIRST_INN:
					continue
				var path: PackedVector2Array = charts.roads[Vector2i(id, neighbor)]
				var back: PackedVector2Array = charts.roads[Vector2i(neighbor, id)]
				assert(path[0] == pin and path[-1] == Realm.map_pos(neighbor))
				assert(path.size() == back.size() and path.size() >= 33)
				for k: int in path.size():
					assert(path[k] == back[-1 - k] and Charts.MAP_RECT.has_point(path[k]))
				if Atlas.eclipse and id < neighbor:
					for other: int in Atlas.FIRST_INN:
						if other == id or other == neighbor:
							continue
						var marker: Vector2 = Realm.map_pos(other)
						for k: int in range(1, path.size()):
							var closest: Vector2 = Geometry2D.get_closest_point_to_segment(marker, path[k-1], path[k])
							assert(marker.distance_to(closest) >= 24., "La ruta pasa por un tercer destino")
		if id == 0:
			assert(Game.Atlas.FOREST.limits.x == bounds.x and Game.Atlas.REFUGE.limits.y == bounds.y)
			assert(Game.Atlas.FOREST.limits.y == Game.Atlas.REFUGE.limits.x)
			realm.refuge_map(game)
			bounds = atlas.bounds()
		else:
			assert(bounds == atlas.bounds())
		realm.open_map(game, false)
		for zoom: float in [1.0, 8.0]:
			atlas.magnify(zoom / atlas.zoom, 800.0)
			for x: float in [bounds.x, game.x, bounds.y]:
				atlas.pan(x)
				var px: float = atlas.screen_x(x)
				assert(px >= atlas.PLAN.position.x - 0.01 and px <= atlas.PLAN.end.x + 0.01)
				assert(absf(atlas.world_x(px) - x) < 0.001)
				if id == 0:
					assert(atlas.PLAN.grow(0.01).has_point(stage.atlas_point(x)))
			for point: Dictionary in realm.points:
				atlas.pan(point.x)
				assert(absf(atlas.world_x(atlas.screen_x(point.x)) - point.x) < 0.001)
	assert(is_equal_approx(cursor, realm.limits.y - realm.limits.x))
	game.panel = ""
	return true

func surface(realm: Realm, x: float) -> int:
	var area: int = realm.area_at(x)
	return -1 if area <= 1 else realm.world[area].data[4]

func check_trail(stage: Stage) -> bool:
	var realm: Realm = stage.game.realm
	var probe: TrailProbe = TrailProbe.new()
	stage.u = stage.game.unit
	# Ventanas solapadas para cubrir también las pendientes entre dos hitos.
	var distance: int = roundi(realm.limits.y - realm.THRESHOLD)
	for meter: int in range(0, distance, 18):
		if not check_strip(stage, probe, realm.THRESHOLD + meter):
			return false
	for id: int in Atlas.TERRAIN:
		if id == 0:
			continue
		var border: float = realm.world[id].origin
		if surface(realm, border - 0.01) != surface(realm, border):
			transitions += 1
		for offset: float in [-4.01, -0.01, 0.0, 0.01, 4.01]:
			if not check_strip(stage, probe, border + offset):
				return false
	assert(transitions > 0)
	return check_strip(stage, probe, realm.limits.y)

func check_strip(stage: Stage, probe: TrailProbe, camera: float) -> bool:
	var game: Game = stage.game
	var realm: Realm = game.realm
	realm.bind_district(game, realm.area_at(camera))
	game.cam = Vector2(camera, game.camera_height() + realm.elevation(camera))
	stage.center = Vector2(800 - game.cam.x * stage.u, 450 + game.cam.y * stage.u)
	probe.pieces.clear()
	probe.trail(stage, Color.WHITE)
	assert(not probe.pieces.is_empty())
	assert(probe.pieces[0].a.x <= maxf(0.0, stage.pos(realm.THRESHOLD - 1.0, 0.0).x))
	assert(probe.pieces[-1].b.x >= 1600.0)
	var last: Dictionary = {}
	for index: int in probe.pieces.size():
		var piece: Dictionary = probe.pieces[index]
		var a: Vector2 = piece.a
		var b: Vector2 = piece.b
		var x: float = realm.THRESHOLD + roundf((a.x - 800.0) / stage.u + camera - realm.THRESHOLD)
		assert(a.is_finite() and b.is_finite() and b.x > a.x)
		assert(absf(a.y - stage.pos(x, 0.0).y) < 0.01)
		var error: float = absf((a.y + b.y) * 0.5 - stage.pos(x + 0.5, 0.0).y)
		max_error = maxf(max_error, error)
		assert(error < 1.0, "Calzada separada del apoyo en %.1f m" % x)
		if not last.is_empty() and a == last.a:
			assert(b == last.b and piece.uv == last.uv and piece.ground != last.ground)
			assert(piece.ground == surface(realm, x + 4.0))
			assert(piece.alpha.x >= 0.0 and piece.alpha.x < piece.alpha.y and piece.alpha.y <= 1.0)
		else:
			if not last.is_empty():
				assert(last.b.x >= a.x and last.b.x - a.x < 1.0)
				assert(last.b.y == a.y and last.uv.y == piece.uv.x)
			assert(piece.ground == surface(realm, x - 4.0))
			var start: float = realm.THRESHOLD - (4.0 if stage.chapel.gallery else 1.0)
			assert(x >= start)
			assert(piece.alpha == (Vector2.DOWN if x == start else Vector2.ONE))
			if piece.ground != surface(realm, x + 4.0):
				assert(index + 1 < probe.pieces.size() and probe.pieces[index + 1].a == a,
					"Falta la segunda capa del fundido en %.1f m" % x)
		last = piece
	return true

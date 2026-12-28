extends "res://tests/map_connections.gd"

const Weather = Stage.WorldWeather
const Chapel = preload("res://scripts/chapel_layers.gd")

func wait_for_textures(chapel: Chapel) -> bool:
	var deadline: int = Time.get_ticks_msec() + 15000
	while not chapel.pending.is_empty() and Time.get_ticks_msec() < deadline:
		await process_frame
	return chapel.pending.is_empty()

# Antes de importar se puede probar el paquete del turno con -- --preview.
func check_frames(stage: Stage, view: SubViewport) -> bool:
	var chapel: Chapel = stage.chapel
	var saved: Dictionary = stage.game.realm.state().duplicate(true)
	var bell_anchor: Vector2 = chapel.bell.position
	var art: Dictionary[String, Texture2D] = {}
	var preview: bool = OS.get_cmdline_user_args().has("--preview")
	var folder: String = OS.get_environment("LEMON_PREVIEW").path_join("files/art/mundo/refugio_tinta")
	if not await wait_for_textures(chapel):
		push_error("No terminó la carga del Refugio")
		return false
	for file: String in Weather.INK_SURFACES:
		if preview:
			var path: String = folder.path_join(file)
			assert(FileAccess.file_exists(path), "Falta " + file)
			var source: Image = Image.load_from_file(path)
			assert(source and not source.is_empty(), file)
			art[file] = ImageTexture.create_from_image(source)
		elif ResourceLoader.exists(Weather.INK_DIR + file):
			art[file] = load(Weather.INK_DIR + file) as Texture2D
	if art.is_empty():
		assert(not chapel.distant_grove)
		print("PASS Refugio sin paquete de tinta")
		return true
	assert(art.has("Muro.png") and art.has("Losas.png"))
	assert(art["Muro.png"].get_size() == Chapel.WALL.get_size())
	assert(art["Losas.png"].get_size() == Vector2(2172, 724))
	if preview:
		# Simular la importación solo en la caché de este proceso.
		for file: String in art:
			art[file].take_over_path(Weather.INK_DIR + file)
		chapel._lemon_hot_reload()
		if not await wait_for_textures(chapel):
			push_error("No terminó la recarga de las texturas")
			return false
	var first: Sprite2D = chapel.distant_grove
	if art.has(Weather.INK_GROVE):
		assert(first and first.texture == art[Weather.INK_GROVE] and first.material == chapel.wind)
		assert(first.get_index() == 0 and first.get_parent() == chapel.far_trees)
	var count: int = chapel.far_trees.get_child_count()
	chapel._lemon_hot_reload()
	if not await wait_for_textures(chapel):
		push_error("No terminó la segunda carga del Refugio")
		return false
	assert(first == chapel.distant_grove and count == chapel.far_trees.get_child_count())
	assert(chapel.bell.position == bell_anchor and chapel.flames.size() == 3)
	assert(stage.stage_ink.get_shader_parameter(&"paving_art") == art["Losas.png"])
	assert(stage.stage_ink.get_shader_parameter(&"chapel_cels"))
	for label: String in ["WestAisle", "Facade", "EastAisle"]:
		assert((chapel.get_node(label) as Sprite2D).texture == art["Muro.png"])
	assert(saved == stage.game.realm.state(), "La instalación cambió el progreso")
	stage.game.panel = "shop"
	reference = reference_contrast(view.size.y)
	for minute: int in [720, 0]:
		stage.game.dev_minute = minute
		stage.clock += 10.0
		stage.update_sun(10.0)
		for mode: int in Air.COUNT.size():
			for x: float in [-5.0, 0.0, 6.2]:
				if not await check_frame(stage, view, x, mode):
					return false
				assert(chapel.wind.get_shader_parameter(&"weather") == mode)
	print("PASS Refugio · carga, recarga, anclajes y 48 vistas de día y noche")
	return await super.check_frames(stage, view)

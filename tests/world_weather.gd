extends SceneTree

const WorldWeather = preload("res://scripts/world_weather.gd")
const Atlas = preload("res://scripts/territories.gd")
const Air = preload("res://scripts/atmosphere.gd")
# El mapa y su catálogo de miniaturas son interfaz, no escenario.
const INTERFACE: Array[String] = ["panorama.gd", "realm_map.gd", "world_weather.gd"]

func _init() -> void:
 # Un assert fallido corta su función y devuelve false.
 var complete: bool = check_table()
 complete = check_surfaces() and complete
 if complete: print("Mundo vivo OK")
 quit(0 if complete else 1)

func check_table() -> bool:
 for table: Array in [WorldWeather.GIVE, WorldWeather.FAUNA, WorldWeather.LITTER, WorldWeather.RIME]:
  assert(table.size() == Air.COUNT.size(), "Cada clima necesita su reacción")
 for body: int in WorldWeather.Body.values():
  var amounts: Array[float] = []
  for mode: int in Air.COUNT.size():
   var amount: float = WorldWeather.give(body, mode, 1.0)
   assert(amount >= 0.2, "Ningún clima deja el mundo inmóvil")
   assert(is_equal_approx(WorldWeather.give(body, mode, 0.0), WorldWeather.give(body, Air.CLEAR, 1.0)))
   amounts.append(amount)
  assert(amounts[Air.GALE] == amounts.max() and amounts[Air.GALE] > amounts[Air.BREEZE])
  assert(amounts[Air.BREEZE] > amounts[Air.RAIN] and amounts[Air.BREEZE] > amounts[Air.CLEAR])
  assert(amounts[Air.ICE] < amounts[Air.SNOW] and amounts[Air.SNOW] < amounts[Air.CLEAR])
 for mode: int in Air.COUNT.size():
  assert(WorldWeather.reaching(1, mode) == mode)
  assert(WorldWeather.reaching(WorldWeather.SUBMERGED, mode) == (Air.BREEZE if mode in [Air.RAIN, Air.SNOW, Air.ICE] else mode))
 assert(Atlas.LAND[WorldWeather.SUBMERGED][0] == "Reino de la marea")
 var red: Color = Color("932f42")
 assert(WorldWeather.rime(red, Air.ICE, 0.0).is_equal_approx(red))
 assert(WorldWeather.rime(red, Air.ICE, 1.0).b > red.b)
 return true

func check_surfaces() -> bool:
 for path: String in WorldWeather.SURFACES:
  assert(ResourceLoader.exists(path), "Recurso declarado que no existe: " + path)
 var pattern: RegEx = RegEx.create_from_string("res://art/mundo/[^\"]+\\.png")
 for file: String in DirAccess.get_files_at("res://scripts"):
  if not file.ends_with(".gd") or file in INTERFACE: continue
  for found: RegExMatch in pattern.search_all(FileAccess.get_file_as_string("res://scripts/" + file)):
   var path: String = found.get_string()
   assert(WorldWeather.SURFACES.has(path) or path.begins_with(WorldWeather.HORIZONS), "%s usa %s sin declarar su reacción al clima" % [file, path])
 return true

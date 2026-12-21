extends RefCounted

const Atlas = preload("res://scripts/territories.gd")
const PREVIEWS: Texture2D = preload("res://art/mundo/tinta/Vistas.png")
const CELL := Vector2(588, 240)
const COLUMNS := 6
# Una imagen por región salvo en las mazmorras, con tres salas por recorrido.
const FILES: Array[String] = [
 "res://art/mundo/tinta/Valle.png",
 "res://art/mundo/tinta/Linde.png",
 "res://art/mundo/tinta/Vespera.png",
 "res://art/mundo/tinta/Abadia.png",
 "res://art/mundo/tinta/Molino.png",
 "res://art/mundo/tinta/Nacar.png",
 "res://art/mundo/tinta/Ecos.png",
 "res://art/mundo/tinta/Marismas.png",
 "res://art/mundo/tinta/Vendaval.png",
 "res://art/mundo/tinta/Escarcha.png",
 "res://art/mundo/tinta/Cristal.png",
 "res://art/mundo/tinta/Alud.png",
 "res://art/mundo/tinta/Azafran.png",
 "res://art/mundo/tinta/Hornos.png",
 "res://art/mundo/tinta/Bazar.png",
 "res://art/mundo/tinta/Mediodia.png",
 "res://art/mundo/tinta/Faro.png",
 "res://art/mundo/tinta/Puerto.png",
 "res://art/mundo/tinta/Pecios.png",
 "res://art/mundo/tinta/Marea.png",
 "res://art/mundo/tinta/Arces.png",
 "res://art/mundo/tinta/Ibis.png",
 "res://art/mundo/tinta/Caldera.png",
 "res://art/mundo/tinta/Eclipse.png",
 # Mazmorras
 "res://art/mundo/tinta/Cripta.png",
 "res://art/mundo/tinta/Cal.png",
 "res://art/mundo/tinta/Verdugo.png",
 "res://art/mundo/tinta/Raices.png",
 "res://art/mundo/tinta/Savia.png",
 "res://art/mundo/tinta/Horca.png",
 "res://art/mundo/tinta/Archivo.png",
 "res://art/mundo/tinta/Nichos.png",
 "res://art/mundo/tinta/Pulpito.png",
 "res://art/mundo/tinta/Caverna.png",
 "res://art/mundo/tinta/Grieta.png",
 "res://art/mundo/tinta/Corona.png",
 "res://art/mundo/tinta/Carcel.png",
 "res://art/mundo/tinta/Fuegos.png",
 "res://art/mundo/tinta/Jaula.png",
 "res://art/mundo/tinta/Vestibulo.png",
 "res://art/mundo/tinta/Oraculo.png",
 "res://art/mundo/tinta/Cenit.png",
 "res://art/mundo/tinta/Yunque.png",
 "res://art/mundo/tinta/Cadenas.png",
 "res://art/mundo/tinta/Fragua.png",
 "res://art/mundo/tinta/Celdas.png",
 "res://art/mundo/tinta/Lastre.png",
 "res://art/mundo/tinta/Linterna.png",
 "res://art/mundo/tinta/Juncos.png",
 "res://art/mundo/tinta/Lago.png",
 "res://art/mundo/tinta/Capilla.png",
 "res://art/mundo/tinta/Espejos.png",
 "res://art/mundo/tinta/Jardin.png",
 "res://art/mundo/tinta/Pendulo.png",
 "res://art/mundo/tinta/Basilica.png",
 "res://art/mundo/tinta/Sacristia.png",
 "res://art/mundo/tinta/Abside.png",
 "res://art/mundo/tinta/Socavon.png",
 "res://art/mundo/tinta/Veta.png",
 "res://art/mundo/tinta/Laberinto.png",
 # Posadas
 "res://art/mundo/tinta/Trigal.png",
 "res://art/mundo/tinta/Perla.png",
 "res://art/mundo/tinta/Lumbre.png",
 "res://art/mundo/tinta/Luna.png",
 "res://art/mundo/tinta/Ancla.png",
 "res://art/mundo/tinta/Grulla.png",
 # Galerías
 "res://art/mundo/tinta/Recaudador.png",
 "res://art/mundo/tinta/Vivero.png",
 "res://art/mundo/tinta/Deposito.png",
 "res://art/mundo/tinta/Subterraneo.png",
 "res://art/mundo/tinta/Grilletes.png",
 "res://art/mundo/tinta/Perfumes.png",
 "res://art/mundo/tinta/Canal.png",
 "res://art/mundo/tinta/Pilotos.png",
 "res://art/mundo/tinta/Cauce.png",
 "res://art/mundo/tinta/Horas.png",
 "res://art/mundo/tinta/Martires.png",
 "res://art/mundo/tinta/Fundicion.png"
]

var _area: int = -1
var _card: int = -1
var _wanted: Array[int] = []
var _queue: Array[int] = []
var _pending: int = -1
var _registered: bool = false
var _loaded: Dictionary[int, Texture2D] = {}

static func view(area: int, sector: int) -> int:
 if area < Atlas.FIRST_VAULT:
  return maxi(0, area - 1)
 if Atlas.vault(area):
  return Atlas.FIRST_VAULT - 1 + (area - Atlas.FIRST_VAULT) * 3 + sector
 return area - 1 + 2 * Atlas.VAULTS.size()

static func preview(index: int) -> Rect2:
 return Rect2(Vector2(index % COLUMNS, index / COLUMNS) * CELL, CELL).grow(-1.)

# El mapa y los viajes rápidos pueden mostrar la misma ilustración mientras se carga.
# Solo se conservan las salas actuales y la vista de entrada de cada zona contigua.
func prepare(area: int, west: int, east: int, room: int = 0) -> void:
 if _card >= 0: _clear_card()
 if area != _area:
  _area = area
  _wanted.clear()
  _wanted.append(view(area, room))
  if Atlas.vault(area):
   for sector: int in 3:
    if sector != room: _wanted.append(view(area, sector))
  if west > 0: _wanted.append(view(west, 2))
  if east > 0: _wanted.append(view(east, 0))
  for index: int in _loaded.keys():
   if not _wanted.has(index): _loaded.erase(index)
  _queue.clear()
  for index: int in _wanted:
   if index != _pending and not _loaded.has(index):
    _queue.append(index)
 _request_next()

# La ficha del atlas puede conservar un cuadro adicional, sin desalojar la zona actual.
func card(index: int) -> Texture2D:
 if index != _card:
  _clear_card()
  _card = index
  if index >= 0 and index != _pending and not _loaded.has(index):
   _queue.erase(index)
   _queue.push_front(index)
 _request_next()
 return _loaded.get(index, PREVIEWS)

func _clear_card() -> void:
 if not _wanted.has(_card):
  _queue.erase(_card)
  _loaded.erase(_card)
 _card = -1

func _request_next() -> void:
 # Una única solicitud activa evita cargar un mundo entero en un viaje rápido.
 while _pending < 0 and not _queue.is_empty():
  var index: int = _queue.pop_front()
  if ResourceLoader.load_threaded_request(FILES[index], "Texture2D") == OK:
   _pending = index
   var tree := Engine.get_main_loop() as SceneTree
   # Mantener la solicitud hasta que se registre su textura, incluso al cerrar la escena.
   tree.process_frame.connect(_poll.bind(self))
   tree.root.tree_exiting.connect(_finish.bind(true), CONNECT_ONE_SHOT)

func _poll(_owner: RefCounted) -> void:
 if ResourceLoader.load_threaded_get_status(FILES[_pending]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
 # Godot registra la textura en el servidor al final del fotograma.
 if not _registered:
  _registered = true
  return
 _finish(false)

func _finish(closing: bool) -> void:
 var tree := Engine.get_main_loop() as SceneTree
 var index: int = _pending
 _pending = -1
 var painting := ResourceLoader.load_threaded_get(FILES[index]) as Texture2D
 _registered = false
 if closing:
  RenderingServer.force_sync()
 else:
  tree.root.tree_exiting.disconnect(_finish.bind(true))
  if painting and (index == _card or _wanted.has(index)): _loaded[index] = painting
 tree.process_frame.disconnect(_poll.bind(self))

# Recorre el lienzo una sola vez. Los extremos del paisaje nunca se reflejan.
func draw(s: Node2D, index: int, progress: float, y: float, tone: Color, joining: bool = false) -> void:
 var picture: Texture2D = _loaded.get(index, PREVIEWS)
 var src: Rect2 = preview(index) if picture == PREVIEWS else Rect2(Vector2.ZERO, picture.get_size())
 var height: float = 740. if y > 0. else 754.
 var width: float = height * CELL.x / CELL.y
 var x: float = (1600. - width) * clampf(progress, 0., 1.)
 var rect := Rect2(x, y, width, height)
 if y > 0.:
  s.canvas.draw_texture_rect_region(picture, rect, src, tone)
  return
 var offset := Vector2(0., 4. if joining else 2.)
 var start: Vector2 = src.position / picture.get_size() - offset
 var end: Vector2 = src.end / picture.get_size() - offset
 # Bajo la senda, prolongar la bruma hasta el borde incluso al saltar en una cuesta.
 var horizon: float = y + height * .92
 var band: float = lerpf(start.y, end.y, .92)
 var corners := PackedVector2Array([rect.position, Vector2(rect.end.x, y), Vector2(rect.end.x, horizon), Vector2(x, horizon)])
 var uv := PackedVector2Array([start, Vector2(end.x, start.y), Vector2(end.x, band), Vector2(start.x, band)])
 s.draw_colored_polygon(corners, tone, uv, picture)
 corners[0] = corners[3]
 corners[1] = corners[2]
 corners[2] = Vector2(rect.end.x, 900.)
 corners[3] = Vector2(x, 900.)
 uv[0] = uv[3]
 uv[1] = uv[2]
 uv[2] = end
 uv[3] = Vector2(start.x, end.y)
 s.draw_colored_polygon(corners, tone, uv, picture)

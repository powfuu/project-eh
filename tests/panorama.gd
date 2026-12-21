extends SceneTree

const Atlas = preload("res://scripts/territories.gd")
const Panorama = preload("res://scripts/panorama.gd")

func _initialize() -> void:
 check.call_deferred()

func check() -> void:
 var art := Panorama.new()
 var visited: Dictionary[String, bool] = {}
 var sheet := Rect2(Vector2.ZERO, Panorama.PREVIEWS.get_size())
 for i: int in range(1, Atlas.TERRAIN.size()):
  var area: int = Atlas.TERRAIN[i]
  var west: int = Atlas.TERRAIN[i - 1]
  var east: int = Atlas.TERRAIN[i + 1] if i + 1 < Atlas.TERRAIN.size() else -1
  var room: int = i % 3
  var start: int = Time.get_ticks_msec()
  art.prepare(area, west, east, room)
  while art._pending >= 0:
   await process_frame
   art.prepare(area, west, east, room)
   assert(Time.get_ticks_msec() - start < 10000)
  assert(art._loaded.size() <= 5)
  if west > 0: assert(art._loaded.has(Panorama.view(west, 2)))
  if east > 0: assert(art._loaded.has(Panorama.view(east, 0)))
  var rooms: int = 3 if Atlas.vault(area) else 1
  for sector: int in rooms:
   var index: int = Panorama.view(area, sector)
   var picture: Texture2D = art._loaded[index]
   assert(sheet.encloses(Panorama.preview(index)))
   assert(picture.get_width() >= 1600 and picture.get_height() >= 754)
   assert(absf(picture.get_size().aspect() - Panorama.CELL.aspect()) < .05)
   assert(picture.resource_path == Panorama.FILES[index])
   assert(not visited.has(picture.resource_path))
   visited[picture.resource_path] = true
 assert(visited.size() == Panorama.FILES.size())
 # Al recorrer las fichas del atlas se conserva como máximo un destino adicional.
 for area: int in range(1, Atlas.FIRST_INN):
  var index: int = Panorama.view(area, 1)
  var start: int = Time.get_ticks_msec()
  var card: Texture2D = art.card(index)
  while card == Panorama.PREVIEWS:
   await process_frame
   card = art.card(index)
   assert(Time.get_ticks_msec() - start < 10000)
  assert(card.resource_path == Panorama.FILES[index])
  assert(art._loaded.size() <= art._wanted.size() + 1)
  for current: int in art._wanted:
   assert(art._loaded.has(current))
 # Los saltos rápidos descartan los encargos obsoletos sin perder la última sala.
 for area: int in range(1, Atlas.LAST + 1):
  art.prepare(area, -1, -1)
  assert(art._queue.size() <= 1 + 2 * int(Atlas.vault(area)))
 var start: int = Time.get_ticks_msec()
 while art._pending >= 0:
  await process_frame
  art.prepare(Atlas.LAST, -1, -1)
  assert(Time.get_ticks_msec() - start < 10000)
 assert(art._loaded.size() == 1 and art._loaded.has(Panorama.view(Atlas.LAST, 0)))
 print("PASS Paisajes · ", visited.size(), " vistas")
 quit()


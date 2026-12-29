extends RefCounted

# Puntos de la silueta donde golpea la lluvia y bordes desde los que gotea.
# MFU usa una tabla medida sobre sus láminas. Los rivales miden la máscara de
# su reposo una sola vez y siguen después cada triángulo de la malla animada.
const Table:=preload("res://scripts/rain_table.gd")
const SURFACE:=14
const OUTLETS:=4
const RAYS:=112
# Por debajo de esta fracción de la figura la lluvia solo roza las piernas.
const EXPOSED:=.6
const SLANT:=.12
# Columnas y filas de cada lámina, en el orden de Stage.MfuPose.
const GRID:Array[Vector2i]=[Vector2i(8,3),Vector2i(8,8),Vector2i(8,3),Vector2i(8,2),
 Vector2i(8,5),Vector2i(8,6),Vector2i(6,4),Vector2i(8,8),Vector2i(8,2),Vector2i(8,3),Vector2i(8,2),Vector2i(8,8),Vector2i(8,4),Vector2i(8,4),Vector2i(8,5)]
const WAIST_Y:=225.
const HAIR_REACH:=46.
const HAIR_VOLUME:=6.

var surface:=PackedVector2Array()
var outlets:=PackedVector2Array()
var skins:Dictionary[RefCounted,Binding]={}
var table:PackedByteArray
var starts:=PackedInt32Array()

# Triángulo y coordenadas baricéntricas de cada contacto en la malla.
class Binding:
 var corners:=PackedInt32Array()
 var weights:=PackedVector2Array()
 var exposed:int

 func bind(points:PackedVector2Array,indices:PackedInt32Array,targets:PackedVector2Array)->void:
  for n:int in targets.size():
   var p:Vector2=targets[n]
   if not p.is_finite(): continue
   # La última pieza dibujada es la que queda a la vista.
   for i:int in range(indices.size()-3,-1,-3):
    var a:Vector2=points[indices[i]]
    var b:Vector2=points[indices[i+1]]-a
    var c:Vector2=points[indices[i+2]]-a
    var area:float=b.cross(c)
    if absf(area)<.0000001: continue
    var v:float=(p-a).cross(c)/area
    var w:float=b.cross(p-a)/area
    if v<-.001 or w<-.001 or v+w>1.001: continue
    corners.append_array(PackedInt32Array([indices[i],indices[i+1],indices[i+2]]))
    weights.append(Vector2(v,w))
    if n<SURFACE: exposed+=1
    break

 func at(posed:PackedVector2Array,n:int)->Vector2:
  var a:Vector2=posed[corners[n*3]]
  return a+(posed[corners[n*3+1]]-a)*weights[n].x+(posed[corners[n*3+2]]-a)*weights[n].y

func _init()->void:
 table=Marshalls.base64_to_raw(Table.DATA)
 var total:int=0
 for grid:Vector2i in GRID:
  starts.append(total)
  total+=grid.x*grid.y

func clear()->void:
 surface.clear()
 outlets.clear()

# Devuelve SURFACE impactos y OUTLETS salidas en fracciones de la celda.
# Una salida sin caída libre se marca con el origen.
static func trace(mask:BitMap,cell:Rect2i)->PackedVector2Array:
 var hits:=PackedVector2Array()
 var edges:=PackedVector3Array()
 var size:=cell.size
 for i:int in RAYS:
  var x:int=int((i+.5)*size.x/RAYS)
  var found:bool=false
  var inside:bool=false
  var edge:int=-1
  var widest:=Vector3.ZERO
  for y:int in range(0,size.y,2):
   if not found:
    var ray:int=x+roundi((y-size.y*.5)*SLANT)
    if ray>=0 and ray<size.x and mask.get_bitv(cell.position+Vector2i(ray,y)):
     hits.append(Vector2(ray+.5,y+.5)/Vector2(size))
     found=true
   var solid:bool=mask.get_bitv(cell.position+Vector2i(x,y))
   if solid and not inside and edge>=0 and y-edge>widest.z: widest=Vector3(x,edge,y-edge)
   if inside and not solid: edge=y
   inside=solid
  if not inside and edge>=0 and size.y-edge>widest.z: widest=Vector3(x,edge,size.y-edge)
  if widest.z>size.y*.09: edges.append(widest)
 var crest:float=1.
 var sole:float=0.
 for p:Vector2 in hits: crest=minf(crest,p.y)
 for y:int in range(size.y-1,-1,-2):
  for x:int in range(0,size.x,4):
   if mask.get_bitv(cell.position+Vector2i(x,y)): sole=maxf(sole,(y+.5)/size.y)
  if sole>0.: break
 for i:int in range(hits.size()-1,-1,-1):
  if hits[i].y>lerpf(crest,sole,EXPOSED): hits.remove_at(i)
 var result:=PackedVector2Array()
 for i:int in SURFACE:
  result.append(hits[int((i+.5)*hits.size()/SURFACE)] if not hits.is_empty() else Vector2.ZERO)
 for i:int in OUTLETS:
  # Conservar la gota más baja de cada tramo: manos, codos y bordes de tela.
  var best:=Vector3.ZERO
  for j:int in range(i*edges.size()/OUTLETS,(i+1)*edges.size()/OUTLETS):
   if edges[j].y>best.y: best=edges[j]
  result.append(Vector2(best.x,best.y)/Vector2(size))
 return result

static func measure(sheets:Array[Texture2D])->PackedByteArray:
 var data:=PackedByteArray()
 for pose:int in sheets.size():
  var mask:=BitMap.new()
  mask.create_from_image_alpha(sheets[pose].get_image(),.5)
  var cell:=Vector2i(sheets[pose].get_size())/GRID[pose]
  for frame:int in GRID[pose].x*GRID[pose].y:
   var start:=Vector2i(frame%GRID[pose].x,frame/GRID[pose].x)*cell
   for p:Vector2 in trace(mask,Rect2i(start,cell)):
    data.append(roundi(p.x*255.))
    data.append(roundi(p.y*255.))
 return data

const RestMotion=preload("res://scripts/mfu_rest_motion.gd")

func figure(pose:int,frame:int,cell:Vector2,mount:Transform2D,bend:Transform2D,lean:Vector2,skull:Vector2,hair:bool,rest:RestMotion=null)->void:
 clear()
 var k:int=(starts[pose]+frame)*(SURFACE+OUTLETS)*2
 for i:int in SURFACE+OUTLETS:
  var p:=Vector2(table[k+i*2],table[k+i*2+1])/255.*cell
  if p==Vector2.ZERO: continue
  if hair and i<SURFACE:
   var away:Vector2=p-skull
   var reach:float=away.length()
   if reach<HAIR_REACH and reach>1.: p+=away/reach*HAIR_VOLUME
  if rest!=null: p+=rest.offset(p)
  p+=lean
  if p.y<WAIST_Y: p=bend*p
  (surface if i<SURFACE else outlets).append(mount*p)

func creature(rig:RefCounted,mask:BitMap,mount:Transform2D,cell:Rect2i=Rect2i())->void:
 clear()
 var mesh:RefCounted=rig
 if rig.guard_skin!=null:
  var guard:RefCounted=rig.guard_skin
  var bound:Binding=skins.get(guard)
  if bound==null:
   bound=Binding.new()
   var samples:=PackedVector2Array()
   if not cell.has_area(): cell=Rect2i(Vector2i.ZERO,mask.get_size())
   for uv:Vector2 in trace(mask,cell):
    samples.append(Vector2(cell.position)+uv*Vector2(cell.size) if uv!=Vector2.ZERO else Vector2.INF)
   bound.bind(guard.src,guard.faces,samples)
   skins[guard]=bound
  for i:int in bound.weights.size():
   (surface if i<bound.exposed else outlets).append(mount*bound.at(guard.vertices,i))
  return
 if rig.turn_view!=null: mesh=rig.turn_view
 elif rig.wolf_skin!=null: mesh=rig.wolf_skin.visible_mesh()
 elif rig.roedor_skin!=null: mesh=rig.roedor_skin.visible_mesh()
 elif rig.stride!=null and rig.stride.active: mesh=rig.stride
 elif rig.wing!=null and rig.wing.active: mesh=rig.wing
 var skin:Binding=skins.get(mesh)
 if skin==null:
  skin=Binding.new()
  var sheet:Vector2=rig.source.get_size()
  var start:Vector2=(rig.uv[0]-Vector2(6,0))*sheet
  var extent:Vector2=(rig.uv[-1]-Vector2(6,0))*sheet-start
  var offset:Vector2=rig.offset
  var height:float=rig.height
  if rig.turn_view!=null or rig.roedor_skin!=null or rig.wolf_skin!=null:
   start=mesh.cell.position
   extent=mesh.cell.size
   offset=mesh.origin
   height=mesh.cell.size.y/mesh.size.y
  var targets:=PackedVector2Array()
  for p:Vector2 in trace(mask,Rect2i(start.round(),extent.round())):
   # Infinito marca las salidas vacías.
   targets.append(offset+p*extent/height if p!=Vector2.ZERO else Vector2.INF)
  skin.bind(mesh.points,mesh.indices,targets)
  skins[mesh]=skin
 for i:int in skin.weights.size():
  (surface if i<skin.exposed else outlets).append(mount*skin.at(mesh.posed,i))

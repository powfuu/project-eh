extends RefCounted

# Contornos trazados sobre ValleArboleda desde la columna 488.
# Cada pieza incluye su bifurcación y conserva sus UV durante todo el giro.
var parts: Array[ArrayMesh] = []
var joints: PackedVector2Array = PackedVector2Array()
var outline: PackedVector2Array
var tag: Vector2
var atlas_size: Vector2

func _init(cell: Rect2, texture_size: Vector2, tree_tag: Vector2) -> void:
 tag = tree_tag + Vector2(0,8)
 atlas_size = texture_size
 var x: float = cell.position.x - 488.
 var y: float = cell.position.y
 outline = PackedVector2Array([Vector2(x,y), Vector2(766,y), Vector2(766,cell.end.y), Vector2(x,cell.end.y)])
 if y == 0.:
  _cut(Vector2(454,174), [482,-1, 504,80, 442,151, 454,174, 472,174, 522,151, 565,154, 621,143, 679,177, 769,171, 769,-1])
  _cut(Vector2(208,174), [236,-1, 201,113, 212,140, 197,151, 208,174, 226,210, 215,227, -1,298, -1,-1])
  _cut(Vector2(267,258), [-1,302, 234,229, 253,238, 267,258, 276,276, 272,344, 272,366, 201,453, -1,465])
  _cut(Vector2(512,282), [769,181, 679,181, 621,149, 565,160, 522,156, 459,187, 420,218, 430,255, 477,271, 490,278, 512,282, 532,300, 565,380, 769,444])
 else:
  _cut(Vector2(396,751), [131,795, 293,769, 364,734, 375,730, 396,751, 416,771, 437,736, 465,731, 498,702, 560,678, 617,665, 688,676, 769,683, 769,631, 131,631])
  _cut(Vector2(305,829), [131,804, 281,795, 295,804, 305,829, 317,852, 131,947])
  _cut(Vector2(412,833), [769,719, 670,726, 582,761, 555,793, 512,794, 483,820, 443,814, 404,813, 412,833, 423,850, 454,842, 494,844, 542,851, 650,857, 769,866])
  _cut(Vector2(411,896), [769,928, 652,868, 542,856, 494,849, 454,846, 427,856, 399,875, 411,896, 420,920, 580,994, 769,995])
 _store(outline, Vector2.ZERO)

func _cut(joint: Vector2, path: Array[int]) -> void:
 var shape := PackedVector2Array()
 for i: int in range(0,path.size(),2):
  shape.append(Vector2(path[i],path[i+1]))
 var limb: Array[PackedVector2Array] = Geometry2D.intersect_polygons(outline,shape)
 # Solape en la horquilla para que el giro no abra una rendija en la madera.
 for i: int in shape.size():
  if shape[i].distance_to(joint)<31.:
   shape[i].x+=2. if shape[0].x>joint.x else -2.
 var rest: Array[PackedVector2Array] = Geometry2D.clip_polygons(outline,shape)
 if limb.size()!=1 or rest.size()!=1: return
 _store(limb[0],joint)
 outline = rest[0]

func _store(points: PackedVector2Array, joint: Vector2) -> void:
 var uv := PackedVector2Array()
 for point: Vector2 in points:
  uv.append(tag+(point+Vector2(488,0))/atlas_size)
 var data: Array = []
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX] = points
 data[Mesh.ARRAY_TEX_UV] = uv
 data[Mesh.ARRAY_INDEX] = Geometry2D.triangulate_polygon(points)
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
 parts.append(mesh)
 joints.append(joint)

func draw(stage: Node2D, sheet: Texture2D, cell: Rect2, foot: Vector2, height: float,
  tint: Color, phase: float, strength: float) -> void:
 var ratio: float = height/cell.size.y
 # El cuello de la raíz está desplazado en ambos recortes del atlas.
 var base:=Vector2(347. if cell.position.y>0. else 321.,cell.end.y-18.)
 var direction:float=-1. if sin(phase*2.37)<0. else 1.
 var lean:float=.145*sin(phase*1.73)
 var planted:=Transform2D(lean,Vector2(direction,1.)*ratio,0.,foot)
 planted.origin-=planted.basis_xform(base)
 var gust: float = stage.breeze()
 for i: int in parts.size():
  var joint: Vector2 = joints[i]
  var angle: float = 0.
  if joint != Vector2.ZERO:
   var pulse: float = stage.clock*1.72 + phase - joint.x*.009
   angle = .075*tanh(strength*(gust*.75 + .39*sin(pulse) + .13*sin(pulse*1.87+i)))
  var pose:Transform2D=planted*Transform2D(angle,joint-joint.rotated(angle))
  stage.draw_mesh(parts[i],sheet,pose,tint)

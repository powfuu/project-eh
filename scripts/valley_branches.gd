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
  _cut(Vector2(454,174), [482,-1, 504,80, 442,151, 454,174, 472,189, 605,143, 684,185, 769,175, 769,-1])
  _cut(Vector2(208,174), [236,-1, 201,113, 212,140, 197,151, 208,174, 226,210, 215,227, -1,298, -1,-1])
  _cut(Vector2(267,258), [-1,302, 234,229, 253,238, 267,258, 276,276, 272,344, 272,366, 201,453, -1,465])
  _cut(Vector2(512,282), [769,179, 685,188, 605,147, 459,195, 450,215, 455,241, 496,263, 512,282, 532,300, 624,386, 769,429])
 else:
  _cut(Vector2(396,751), [131,795, 293,769, 364,734, 375,730, 396,751, 416,771, 437,736, 465,732, 510,705, 575,689, 688,720, 769,702, 769,631, 131,631])
  _cut(Vector2(305,829), [131,804, 281,795, 295,804, 305,829, 317,852, 131,947])
  _cut(Vector2(412,833), [769,740, 670,753, 527,802, 477,809, 402,813, 412,833, 423,855, 550,855, 656,884, 769,866])
  _cut(Vector2(411,896), [769,928, 652,889, 529,859, 449,862, 399,875, 411,896, 420,920, 580,994, 769,995])
 _store(outline, Vector2.ZERO)

func _cut(joint: Vector2, path: Array[int]) -> void:
 var shape := PackedVector2Array()
 for i: int in range(0,path.size(),2):
  shape.append(Vector2(path[i],path[i+1]))
 var limb: Array[PackedVector2Array] = Geometry2D.intersect_polygons(outline,shape)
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
 var origin: Vector2 = foot - Vector2(cell.get_center().x-488.,cell.end.y)*ratio
 var gust: float = stage.breeze()
 for i: int in parts.size():
  var joint: Vector2 = joints[i]
  var angle: float = 0.
  if joint != Vector2.ZERO:
   var pulse: float = stage.clock*1.72 + phase - joint.x*.009
   angle = .075*tanh(strength*(gust*.75 + .39*sin(pulse) + .13*sin(pulse*1.87+i)))
  var pose := Transform2D(angle,Vector2.ONE*ratio,0.,origin)
  pose.origin += (joint-joint.rotated(angle))*ratio
  stage.draw_mesh(parts[i],sheet,pose,tint)

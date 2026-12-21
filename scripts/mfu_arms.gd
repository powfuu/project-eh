extends RefCounted

# Codo y centro del puño de cada antebrazo en celdas de 384 × 512.
# La segunda fila invierte qué brazo pasa por delante del torso.
const TROT: Array[Vector4] = [
 Vector4(145,161,157,236), Vector4(220,183,292,159),
 Vector4(147,173,161,246), Vector4(222,194,292,173),
 Vector4(153,185,175,255), Vector4(225,202,286,198),
 Vector4(165,194,205,256), Vector4(225,204,283,211),
 Vector4(180,195,240,240), Vector4(180,195,240,240),
 Vector4(169,184,184,207), Vector4(196,187,269,210),
 Vector4(153,164,168,230), Vector4(208,181,285,179),
 Vector4(146,157,157,231), Vector4(217,180,293,158)
]
const SPRINT: Array[Vector4] = [
 Vector4(161,157,194,224), Vector4(256,169,303,110),
 Vector4(173,180,228,235), Vector4(240,191,306,151),
 Vector4(197,193,263,226), Vector4(214,198,294,194),
 Vector4(199,195,258,231), Vector4(222,193,297,200),
 Vector4(170,163,211,228), Vector4(245,174,315,146),
 Vector4(159,140,182,214), Vector4(257,157,311,103),
 Vector4(156,128,168,202), Vector4(262,149,302,83),
 Vector4(157,134,173,207), Vector4(263,152,299,86)
]
const TROT_SHORTEN: float = 7.0
const SPRINT_SHORTEN: float = 9.0

# Hombro, salida de la axila y límite bajo la mano en las poses 4 a 13.
var jump_cuts: Array[PackedVector2Array] = [
 PackedVector2Array([Vector2(154,160),Vector2(153,177),Vector2(155,192),Vector2(126,283)]),
 PackedVector2Array([Vector2(164,112),Vector2(164,142),Vector2(125,224)]),
 PackedVector2Array([Vector2(179,95),Vector2(178,124),Vector2(126,196)]),
 PackedVector2Array([Vector2(195,108),Vector2(195,137),Vector2(143,207)]),
 PackedVector2Array([Vector2(213,152),Vector2(213,182),Vector2(168,261)]),
 PackedVector2Array([Vector2(234,228),Vector2(232,244),Vector2(235,261),Vector2(195,345)]),
 PackedVector2Array([Vector2(236,307),Vector2(236,340),Vector2(194,421)]),
 PackedVector2Array([Vector2(221,356),Vector2(219,389),Vector2(187,425),Vector2(171,464)]),
 PackedVector2Array([Vector2(219,342),Vector2(218,375),Vector2(190,410),Vector2(175,456)]),
 PackedVector2Array([Vector2(221,301),Vector2(221,314),Vector2(224,337),Vector2(193,398),Vector2(193,428)])
]
const JUMP_ANGLES: Array[float] = [-14.0,-23.0,-31.0,-32.0,-28.0,-21.0,-15.0,-15.0,-13.0,-7.0]
var points: Dictionary[int, PackedVector2Array] = {}
var grid: PackedVector2Array
var triangles: PackedInt32Array

func _init()->void:
 # Subdividir solo la zona de los brazos. El resto conserva sus coordenadas.
 var xs: Array = [0]+range(108,361,6)+[384]
 var ys: Array = [0]+range(36,307,6)+[512]
 var width: int = xs.size()
 for y: int in ys:
  for x: int in xs:
   var n: int = grid.size()
   grid.append(Vector2(x,y))
   if x>0 and y>0:
    triangles.append_array(PackedInt32Array([n-width-1,n-width,n-1,n-1,n-width,n]))

func vertices(sprint: bool, frame: int)->PackedVector2Array:
 var key: int = frame + (16 if sprint else 0)
 if points.has(key): return points[key]
 var joints: Array[Vector4] = SPRINT if sprint else TROT
 var shorten: float = SPRINT_SHORTEN if sprint else TROT_SHORTEN
 var result: PackedVector2Array = grid.duplicate()
 for arm: int in range(2):
  var front: bool = (frame<8)==(arm==0)
  # En la pose central del trote los antebrazos se superponen por completo.
  if not sprint and frame%8==4 and not front: continue
  var joint: Vector4 = joints[2*(frame%8)+arm]
  var elbow: Vector2 = Vector2(joint.x,joint.y)
  var hand: Vector2 = Vector2(joint.z,joint.w)
  var length: float = elbow.distance_to(hand)
  if length<40.0: continue
  var axis: Vector2 = elbow.direction_to(hand)
  for i: int in range(grid.size()):
   var local: Vector2 = grid[i]-elbow
   var along: float = local.dot(axis)
   if along<=0.0 or along>length+32.0: continue
   var distance: float = local.distance_to(axis*minf(along,length))
   if distance>=32.0: continue
   var weight: float = smoothstep(0.0,length-17.0,along)*(1.0-smoothstep(16.0,32.0,distance))
   if not front and arm==0 and (not sprint or frame%8 not in [2,3]):
    weight*=1.0-smoothstep(0.55,1.0,along/length)
   var shift: Vector2 = result[i]-grid[i]-axis*shorten*weight
   result[i]=grid[i]+shift.limit_length(shorten)
 points[key]=result
 return result

func draw_jump(canvas: Node2D, sheet: Texture2D, frame: int, src: Rect2, pivot: Vector2, tint: Color, world: bool)->void:
 var cut: PackedVector2Array = jump_cuts[frame-4]
 var shoulder: Vector2 = cut[0]
 var angle: float = deg_to_rad(JUMP_ANGLES[frame-4])
 var scale_uv: Vector2 = Vector2.ONE/sheet.get_size()
 var offset: Vector2 = src.position*scale_uv
 if world: offset.x+=4.0
 var uv: Transform2D = Transform2D(0.0,scale_uv,0.0,offset)
 var arm: PackedVector2Array = PackedVector2Array([Vector2(0,shoulder.y)])+cut
 arm.append(Vector2(0,cut[-1].y))
 var rotation: Transform2D = Transform2D(angle,shoulder-pivot-shoulder.rotated(angle))
 canvas.draw_colored_polygon(rotation*arm,tint,uv*arm,sheet)
 # El torso oculta la parte del brazo que queda detrás de él.
 var body: PackedVector2Array = PackedVector2Array([Vector2.ZERO])+arm
 body.append_array(PackedVector2Array([Vector2(0,src.size.y),src.size,Vector2(src.size.x,0)]))
 canvas.draw_colored_polygon(Transform2D(0.0,-pivot)*body,tint,uv*body,sheet)

func draw(canvas: Node2D, sheet: Texture2D, sprint: bool, frame: int, src: Rect2, pivot: Vector2, tint: Color, world: bool)->void:
 var positions: PackedVector2Array = Transform2D(0.0,-pivot)*vertices(sprint,frame)
 var scale_uv: Vector2 = Vector2.ONE/sheet.get_size()
 var offset: Vector2 = src.position*scale_uv
 if world: offset.x+=4.0
 var uv: PackedVector2Array = Transform2D(0.0,scale_uv,0.0,offset)*grid
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,positions,PackedColorArray([tint]),uv,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())

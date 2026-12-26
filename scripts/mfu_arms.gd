extends RefCounted

# Codo y centro del puño de cada antebrazo en celdas de 384 × 512.
# La segunda fila invierte qué brazo pasa por delante del torso.
const TROT: Array[Vector4] = [
 Vector4(159,169,181,240), Vector4(229,190,309,158),
 Vector4(170,177,192,246), Vector4(236,198,311,172),
 Vector4(178,182,203,250), Vector4(238,202,305,195),
 Vector4(189,190,235,250), Vector4(234,201,294,216),
 Vector4(204,198,269,246), Vector4(204,198,269,246),
 Vector4(214,201,285,236), Vector4(199,192,240,231),
 Vector4(219,208,292,210), Vector4(177,175,182,208),
 Vector4(213,197,288,191), Vector4(162,165,164,215),
 Vector4(210,190,292,167), Vector4(157,161,162,222),
 Vector4(207,180,286,148), Vector4(151,154,166,224),
 Vector4(204,171,282,149), Vector4(150,157,169,230),
 Vector4(195,166,283,150), Vector4(150,160,169,232)
]
const SPRINT: Array[Vector4] = [
 Vector4(165,174,187,239), Vector4(281,192,332,148),
 Vector4(184,201,226,254), Vector4(261,215,326,193),
 Vector4(216,218,276,243), Vector4(238,216,302,229),
 Vector4(218,215,261,247), Vector4(250,213,319,211),
 Vector4(182,179,191,205), Vector4(275,188,337,163),
 Vector4(168,151,179,205), Vector4(288,165,339,124),
 Vector4(161,142,171,211), Vector4(291,153,333,102),
 Vector4(161,148,171,218), Vector4(287,160,327,107)
]
const TROT_SHORTEN: float = 7.0
const SPRINT_SHORTEN: float = 9.0
const JUMP_SHORTEN: float = 10.0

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
# Contorno del brazo delantero hasta la muñeca, sin incluir el puño.
var jump_front: Array[PackedVector2Array] = [
 PackedVector2Array([Vector2(156,169),Vector2(188,180),Vector2(203,207),Vector2(252,195),Vector2(256,211),Vector2(208,229),Vector2(188,223)]),
 PackedVector2Array([Vector2(165,127),Vector2(199,131),Vector2(220,158),Vector2(264,131),Vector2(271,144),Vector2(228,179),Vector2(207,175)]),
 PackedVector2Array([Vector2(180,111),Vector2(214,113),Vector2(237,141),Vector2(276,108),Vector2(285,120),Vector2(250,156),Vector2(241,159),Vector2(231,157),Vector2(224,153)]),
 PackedVector2Array([Vector2(196,123),Vector2(229,126),Vector2(251,154),Vector2(295,125),Vector2(302,139),Vector2(260,174),Vector2(237,169)]),
 PackedVector2Array([Vector2(214,161),Vector2(246,164),Vector2(266,198),Vector2(315,182),Vector2(319,197),Vector2(272,220),Vector2(249,211)]),
 PackedVector2Array([Vector2(235,233),Vector2(267,251),Vector2(276,278),Vector2(330,283),Vector2(329,299),Vector2(275,301),Vector2(257,291)]),
 PackedVector2Array([Vector2(241,308),Vector2(270,325),Vector2(273,360),Vector2(320,385),Vector2(313,398),Vector2(260,380),Vector2(251,366)]),
 PackedVector2Array([Vector2(232,395),Vector2(254,395),Vector2(255,410),Vector2(298,448),Vector2(289,459),Vector2(243,427),Vector2(234,411)]),
 PackedVector2Array([Vector2(229,380),Vector2(252,380),Vector2(252,395),Vector2(292,436),Vector2(282,446),Vector2(238,415),Vector2(230,396)]),
 PackedVector2Array([Vector2(227,302),Vector2(251,314),Vector2(248,355),Vector2(275,404),Vector2(263,412),Vector2(231,371),Vector2(226,355)])
]
# Muñeca y centro del puño traseros en la hoja original.
const JUMP_HAND: Array[Vector4] = [
 Vector4(112,251,107,264), Vector4(105,193,98,204),
 Vector4(112,166,101,178), Vector4(127,179,117,190),
 Vector4(153,232,144,244), Vector4(180,314,171,326),
 Vector4(183,390,175,402), Vector4(162,434,153,446),
 Vector4(166,421,158,433), Vector4(185,395,179,407)
]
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
 var half:int=8 if sprint else 12
 var key: int = frame + (24 if sprint else 0)
 if points.has(key): return points[key]
 var joints: Array[Vector4] = SPRINT if sprint else TROT
 var shorten: float = SPRINT_SHORTEN if sprint else TROT_SHORTEN
 var result: PackedVector2Array = grid.duplicate()
 for arm: int in range(2):
  var front: bool = (frame<half)==(arm==0)
  # En la pose central del trote los antebrazos se superponen por completo.
  if not sprint and frame%half==4 and not front: continue
  var joint: Vector4 = joints[2*(frame%half)+arm]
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

func draw_jump(canvas: Node2D, sheet: Texture2D, frame: int, src: Rect2, pivot: Vector2, tint: Color, tag: Vector2)->void:
 var cut: PackedVector2Array = jump_cuts[frame-4]
 var shoulder: Vector2 = cut[0]
 var scale_uv: Vector2 = Vector2.ONE/sheet.get_size()
 var offset: Vector2 = src.position*scale_uv+tag
 var uv: Transform2D = Transform2D(0.0,scale_uv,0.0,offset)
 var arm: PackedVector2Array = PackedVector2Array([Vector2(0,shoulder.y)])+cut
 arm.append(Vector2(0,cut[-1].y))
 var front: PackedVector2Array = jump_front[frame-4]
 var shift: Vector2 = Vector2(6,-10)-pivot
 var wrist: Vector2 = (front[3]+front[4])*0.5
 var direction: Vector2 = front[2].direction_to(wrist)
 var rear: PackedVector2Array = front.duplicate()
 var wrist_offset: Vector2 = direction*JUMP_SHORTEN+Vector2(11,11)
 rear[3]-=wrist_offset
 rear[4]-=wrist_offset
 wrist-=wrist_offset
 var hand: Vector4 = JUMP_HAND[frame-4]
 var base: Vector2 = Vector2(hand.x,hand.y)
 var axis: Vector2 = base.direction_to(Vector2(hand.z,hand.w))
 var side: Vector2 = axis.orthogonal()*12.0
 var end: Vector2 = base+axis*34.0
 var fist: PackedVector2Array = PackedVector2Array([base-side,end-side,end+side,base+side])
 var angle: float = axis.angle_to(direction)
 var rotation: Transform2D = Transform2D(angle,shift+wrist-direction*2.0-base.rotated(angle))
 canvas.draw_colored_polygon(rotation*fist,tint,uv*fist,sheet)
 canvas.draw_colored_polygon(Transform2D(0.0,shift)*rear,tint,uv*front,sheet)
 # El torso oculta la parte del brazo que queda detrás de él.
 var body: PackedVector2Array = PackedVector2Array([Vector2.ZERO])+arm
 body.append_array(PackedVector2Array([Vector2(0,src.size.y),src.size,Vector2(src.size.x,0)]))
 canvas.draw_colored_polygon(Transform2D(0.0,-pivot)*body,tint,uv*body,sheet)

func draw(canvas: Node2D, sheet: Texture2D, sprint: bool, frame: int, src: Rect2, pivot: Vector2, tint: Color, tag: Vector2, lean:Vector2,bend:Transform2D=Transform2D.IDENTITY,idle:bool=false)->void:
 var positions: PackedVector2Array = Transform2D(0.0,-pivot)*(grid if idle else vertices(sprint,frame))
 if not lean.is_zero_approx():
  # Desplazar la cabeza entera y amortiguar la inclinación hasta la cadera.
  for i:int in range(positions.size()):
   positions[i]+=lean*(1.0-smoothstep(114.0,240.0,grid[i].y))
 if bend!=Transform2D.IDENTITY:
  for i:int in range(positions.size()):
   if grid[i].y>=270.: break
   var point:Vector2=positions[i]+pivot
   positions[i]+=(bend*point-point)*(1.-smoothstep(145.,270.,grid[i].y))
 var scale_uv: Vector2 = Vector2.ONE/sheet.get_size()
 var offset: Vector2 = src.position*scale_uv+tag
 var uv: PackedVector2Array = Transform2D(0.0,scale_uv,0.0,offset)*grid
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,positions,PackedColorArray([tint]),uv,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())

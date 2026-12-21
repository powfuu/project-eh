extends RefCounted

# Centro del cráneo y giro en grados, en el orden de MfuPose.
const HEAD: Array = [
 # Frente
 [Vector3(160,77,0),Vector3(160,77,0),Vector3(161,76,0),Vector3(161,76,0),
  Vector3(162,75,0),Vector3(162,73,0),Vector3(162,72,0),Vector3(162,70,0),
  Vector3(162,69,0),Vector3(162,68,0),Vector3(161,68,0),Vector3(161,68,0),
  Vector3(161,68,0),Vector3(160,68,0),Vector3(159,69,0),Vector3(159,70,0),
  Vector3(159,71,0),Vector3(158,72,0),Vector3(158,73,0),Vector3(158,74,0),
  Vector3(158,74,0),Vector3(158,75,0),Vector3(159,76,0),Vector3(159,76,0)],
 # Reposo
 [Vector3(197,55,0),Vector3(197,55,0),Vector3(196,55,0),Vector3(196,55,0),
  Vector3(195,55,0),Vector3(195,54,0),Vector3(194,54,0),Vector3(194,54,0),
  Vector3(194,53,0),Vector3(195,53,0),Vector3(195,53,0),Vector3(196,54,0),
  Vector3(196,54,0),Vector3(197,54,0),Vector3(197,55,0),Vector3(197,55,0)],
 # Trote
 [Vector3(208,64,3),Vector3(208,72,3),Vector3(208,77,3),Vector3(208,76,3),
  Vector3(208,70,3),Vector3(208,62,3),Vector3(208,57,3),Vector3(208,57,3)],
 # Sprint
 [Vector3(233,65,7),Vector3(233,72,7),Vector3(233,70,7),Vector3(233,68,7),
  Vector3(233,59,7),Vector3(233,52,7),Vector3(233,50,7),Vector3(233,55,7)],
 # Salto
 [Vector3(149,183,0),Vector3(162,204,4),Vector3(178,224,7),Vector3(178,173,2),
  Vector3(183,102,-2),Vector3(192,58,0),Vector3(208,41,4),Vector3(227,53,7),
  Vector3(248,95,9),Vector3(272,169,10),Vector3(281,244,10),Vector3(274,295,10),
  Vector3(269,278,9),Vector3(265,234,4),Vector3(254,195,2),Vector3(245,183,0)],
 # Voltereta
 [Vector3(466,68,0),Vector3(481,67,2),Vector3(517,78,9),Vector3(557,115,15),
  Vector3(589,166,20),Vector3(601,193,22),Vector3(606,195,22),Vector3(618,203,23),
  Vector3(635,204,24),Vector3(654,211,24),Vector3(673,234,24),Vector3(693,257,24),
  Vector3(714,281,24),Vector3(734,313,24),Vector3(751,349,24),Vector3(767,383,26),
  Vector3(781,421,33),Vector3(795,460,43),Vector3(807,518,61),Vector3(812,599,85),
  Vector3(800,662,103),Vector3(770,680,119),Vector3(725,684,137),Vector3(654,704,158),
  Vector3(563,741,188),Vector3(486,742,218),Vector3(443,730,244),Vector3(405,701,270),
  Vector3(384,679,294),Vector3(371,674,317),Vector3(366,680,336),Vector3(370,617,355),
  Vector3(370,544,9),Vector3(380,471,18),Vector3(407,414,21),Vector3(450,384,18),
  Vector3(503,339,23),Vector3(550,309,23),Vector3(581,294,22),Vector3(598,276,20),
  Vector3(608,255,18),Vector3(613,234,16),Vector3(610,213,14),Vector3(599,186,12),
  Vector3(571,137,8),Vector3(527,87,5),Vector3(485,69,2),Vector3(466,68,0)],
 # Dash
 [Vector3(371,160,16),Vector3(382,201,18),Vector3(385,216,18),Vector3(387,218,18),
  Vector3(387,217,18),Vector3(387,220,18),Vector3(386,224,18),Vector3(385,230,18),
  Vector3(382,219,18),Vector3(375,195,16),Vector3(363,163,12),Vector3(346,129,11),
  Vector3(327,101,8),Vector3(313,84,7),Vector3(303,74,7),Vector3(298,68,4),
  Vector3(297,59,7),Vector3(297,52,7),Vector3(297,50,7),Vector3(297,55,7),
  Vector3(297,65,7),Vector3(297,72,7),Vector3(297,70,7),Vector3(297,68,7),
  Vector3(297,59,7),Vector3(297,52,7),Vector3(297,50,7),Vector3(297,55,7),
  Vector3(297,65,7),Vector3(297,72,7),Vector3(297,70,7),Vector3(297,68,7),
  Vector3(384,233,18),Vector3(379,228,17),Vector3(370,208,15),Vector3(351,173,13),
  Vector3(326,129,9),Vector3(298,92,6),Vector3(274,64,2),Vector3(261,55,0)],
 # Descanso
 [Vector3(311,55,0),Vector3(316,58,3),Vector3(325,68,8),Vector3(334,87,13),
  Vector3(336,113,16),Vector3(332,142,19),Vector3(319,171,19),Vector3(299,198,19),
  Vector3(274,220,20),Vector3(245,238,18),Vector3(215,254,16),Vector3(189,268,13),
  Vector3(171,280,10),Vector3(160,287,9),Vector3(156,289,8),Vector3(157,289,7),
  Vector3(157,289,7),Vector3(157,289,7),Vector3(157,289,7),Vector3(157,289,7),
  Vector3(156,289,7),Vector3(156,289,7),Vector3(156,289,7),Vector3(156,289,7),
  Vector3(155,289,7),Vector3(155,289,7),Vector3(155,289,7),Vector3(154,289,7),
  Vector3(154,289,7),Vector3(153,288,7),Vector3(153,288,7),Vector3(152,288,7),
  Vector3(152,288,7),Vector3(152,288,7),Vector3(151,288,7),Vector3(151,288,7),
  Vector3(151,288,7),Vector3(151,288,7),Vector3(151,288,7),Vector3(151,288,7),
  Vector3(151,287,7),Vector3(151,287,7),Vector3(151,287,7),Vector3(151,287,7),
  Vector3(151,287,7),Vector3(152,288,7),Vector3(152,288,7),Vector3(153,288,7),
  Vector3(153,288,7),Vector3(153,288,7),Vector3(153,288,7),Vector3(154,288,7),
  Vector3(154,288,7),Vector3(154,288,7),Vector3(155,288,7),Vector3(155,288,7),
  Vector3(155,288,7),Vector3(156,288,7),Vector3(156,288,7),Vector3(156,289,7),
  Vector3(157,289,7),Vector3(157,289,7),Vector3(157,289,7),Vector3(157,289,7)],
 # Levantarse
 [Vector3(157,289,7),Vector3(161,289,7),Vector3(172,287,10),Vector3(196,281,13),
  Vector3(234,272,18),Vector3(275,261,22),Vector3(311,244,21),Vector3(339,218,17),
  Vector3(353,183,11),Vector3(354,143,8),Vector3(346,108,3),Vector3(332,82,-2),
  Vector3(319,65,-2),Vector3(310,57,0),Vector3(310,56,-2),Vector3(311,55,0)],
 # Giro
 [Vector3(209,64,0),Vector3(207,69,0),Vector3(202,75,0),Vector3(197,80,0),
  Vector3(192,86,0),Vector3(183,91,0),Vector3(177,95,0),Vector3(170,97,0),
  Vector3(166,97,0),Vector3(162,94,0),Vector3(162,89,0),Vector3(164,82,0),
  Vector3(167,75,0),Vector3(170,68,0),Vector3(173,62,0),Vector3(174,57,0)]
]

var style: int = -1
var sheet: Texture2D
var icons: Dictionary[int,Texture2D] = {}

static func path(index:int)->String:
 return "res://art/MFU_IDLE_CABELLOS_%02d.png" % (index+1)

func icon(index:int)->Texture2D:
 if not icons.has(index):
  var source: Texture2D = load(path(index))
  var crop: Image = source.get_image().get_region(Rect2i(99,0,180,180))
  icons[index]=ImageTexture.create_from_image(crop)
 return icons[index]

func draw(canvas:Node2D, index:int, color:Color, pose:int, frame:int, world:bool, behind:bool=false)->void:
 if index<=0 or index>=15: return
 if style!=index:
  sheet=load(path(index))
  style=index
 var anchors: Array = HEAD[pose]
 var head: Vector3 = anchors[frame%anchors.size()]
 var origin: Vector3 = HEAD[1][0]
 var center: Vector2 = Vector2(origin.x,origin.y)
 var tag: Vector2 = Vector2(8,2 if world else 0)
 var uv: Transform2D = Transform2D(0.0,Vector2.ONE/sheet.get_size(),0.0,tag+center/sheet.get_size())
 var at: Vector2 = Vector2(head.x,head.y)
 if pose==0 or (pose==9 and frame in [3,4,5,6]):
  # En frontal, reflejar las sienes y despejar la cara.
  for side:int in [-1,1]:
   var half:=PackedVector2Array([Vector2(0,-52),Vector2(0,-5),Vector2(-9,-7),Vector2(-18,-5),Vector2(-23,-2),Vector2(-27,5),Vector2(-30,19)])
   var tied:bool=side<0 and index in [5,7,9]
   if behind:
    if tied: continue
    half=PackedVector2Array([Vector2(-30,19),Vector2(-10,19),Vector2(-10,136),Vector2(-31,136),Vector2(-31,34)])
   elif tied:
    # Una sola coleta o trenza, con la sien contraria recogida.
    half.append_array(PackedVector2Array([Vector2(-33,13),Vector2(-35,3),Vector2(-34,-9),Vector2(-30,-20),Vector2(-23,-31),Vector2(-15,-40),Vector2(-12,-52)]))
   else:
    half.append_array(PackedVector2Array([Vector2(-31,34),Vector2(-31,136),Vector2(-94,136),Vector2(-94,-52)]))
   var mirror:=Transform2D(0.0,Vector2(side*1.38,1.42),0.0,at)
   if pose==9:
    mirror=Transform2D(0.0,Vector2(side*0.94,1.0),0.0,at)
   var vertices:PackedVector2Array=mirror*half
   if pose==0 and index==7 and not behind and not tied:
    # Mantener la coleta dentro de la vista ampliada sin estrechar el cráneo.
    vertices[-1].x=at.x-100.0
    vertices[-2].x=at.x-100.0
   canvas.draw_colored_polygon(vertices,color,uv*half,sheet)
  return
 var scale_factor: float = 1.67 if pose==5 else 1.0
 var transform:=Transform2D(deg_to_rad(head.z),Vector2.ONE*scale_factor,0.0,at)
 if pose==9 and frame>=7: transform.x=-transform.x
 var top: float = 25.0 if behind else -52.0
 var bottom: float = 25.0 if pose==5 and not behind else 140.0
 var bounds:=PackedVector2Array([Vector2(-100,top),Vector2(75,top),Vector2(75,bottom),Vector2(-100,bottom)])
 canvas.draw_colored_polygon(transform*bounds,color,uv*bounds,sheet)

# Polígonos del brazo y la pierna que pasan por delante del pelo durante el giro.
var roll_masks: Array[PackedVector2Array] = [
 PackedVector2Array([Vector2(-71,21),Vector2(86,101),Vector2(64,144),Vector2(-114,50),Vector2(-110,29)]),
 PackedVector2Array([Vector2(-79,23),Vector2(67,104),Vector2(56,146),Vector2(-107,56)]),
 PackedVector2Array([Vector2(-83,24),Vector2(79,103),Vector2(47,144),Vector2(-117,59)]),
 PackedVector2Array([Vector2(-71,16),Vector2(80,106),Vector2(53,140),Vector2(-113,43)]),
 PackedVector2Array([Vector2(-74,13),Vector2(79,121),Vector2(46,146),Vector2(-117,37)]),
 PackedVector2Array([Vector2(-80,4),Vector2(70,124),Vector2(36,150),Vector2(-123,31)]),
 PackedVector2Array([Vector2(-80,-1),Vector2(57,127),Vector2(33,153),Vector2(-119,27)]),
 PackedVector2Array([Vector2(-77,-29),Vector2(36,120),Vector2(6,139),Vector2(-131,4)]),
 PackedVector2Array([Vector2(-81,-46),Vector2(31,120),Vector2(3,139),Vector2(-136,-17)]),
 PackedVector2Array([Vector2(-73,-51),Vector2(6,129),Vector2(-30,134),Vector2(-126,-40)]),
 PackedVector2Array([Vector2(-41,-135),Vector2(-37,31),Vector2(-19,146),Vector2(-49,146),Vector2(-90,-135)]),
 PackedVector2Array([Vector2(4,-83),Vector2(-37,10),Vector2(-46,124),Vector2(-70,124),Vector2(-71,1),Vector2(-44,-84)]),
 PackedVector2Array([Vector2(63,-90),Vector2(-21,-6),Vector2(-56,131),Vector2(-91,121),Vector2(-54,-19),Vector2(-4,-86)]),
 PackedVector2Array([Vector2(120,-54),Vector2(6,-6),Vector2(-50,119),Vector2(-79,103),Vector2(-27,-21),Vector2(96,-96)]),
 PackedVector2Array([Vector2(127,-46),Vector2(127,3),Vector2(31,-4),Vector2(-50,104),Vector2(-84,84),Vector2(7,-30)]),
 PackedVector2Array([Vector2(127,13),Vector2(127,63),Vector2(40,17),Vector2(-53,100),Vector2(-73,67),Vector2(27,-17)]),
 PackedVector2Array([Vector2(144,69),Vector2(123,104),Vector2(33,27),Vector2(-71,83),Vector2(-86,47),Vector2(37,-7)]),
 PackedVector2Array([Vector2(139,116),Vector2(90,133),Vector2(33,36),Vector2(-94,59),Vector2(-97,24),Vector2(44,1)]),
 PackedVector2Array([Vector2(83,134),Vector2(29,136),Vector2(10,44),Vector2(-111,34),Vector2(-111,-1),Vector2(39,14)]),
 PackedVector2Array([Vector2(36,144),Vector2(-13,147),Vector2(-3,43),Vector2(-111,0),Vector2(-84,-36),Vector2(30,16)]),
 PackedVector2Array([Vector2(7,139),Vector2(-61,133),Vector2(-7,39),Vector2(-104,-41),Vector2(-80,-69),Vector2(27,27)]),
 PackedVector2Array([Vector2(-51,131),Vector2(-89,103),Vector2(-6,30),Vector2(-71,-76),Vector2(-40,-89),Vector2(33,29)]),
 PackedVector2Array([Vector2(-69,143),Vector2(-96,94),Vector2(17,41),Vector2(-1,-87),Vector2(34,-87),Vector2(53,61)]),
 PackedVector2Array([Vector2(-46,133),Vector2(-79,76),Vector2(41,70),Vector2(76,-66),Vector2(100,-54),Vector2(66,96)]),
 PackedVector2Array([Vector2(-129,-76),Vector2(21,-76),Vector2(-1,-44),Vector2(-129,-3)]),
 PackedVector2Array([Vector2(-121,-97),Vector2(57,-97),Vector2(-106,-17)]),
 PackedVector2Array([Vector2(-101,-91),Vector2(121,-91),Vector2(121,-71),Vector2(-90,-21)]),
 PackedVector2Array([Vector2(-71,-91),Vector2(134,-91),Vector2(134,-36),Vector2(-64,-47)]),
 PackedVector2Array([Vector2(-57,-93),Vector2(131,-93),Vector2(131,1),Vector2(-57,-74)]),
 PackedVector2Array([Vector2(-6,-90),Vector2(150,-90),Vector2(150,51)])
]

func draw_roll_front(canvas: Node2D, body: Texture2D, src: Rect2, frame: int, tint: Color, tag: Vector2)->void:
 if frame<10 or frame>33: return
 var head: Vector3 = HEAD[5][frame]
 var translation:=Transform2D(0.0,Vector2(head.x,head.y))
 var uv:=Transform2D(0.0,Vector2.ONE/body.get_size(),0.0,tag+src.position/body.get_size())
 var arm: PackedVector2Array = translation*roll_masks[frame-10]
 canvas.draw_colored_polygon(arm,tint,uv*arm,body)
 if frame>=24 and frame<=29:
  var leg: PackedVector2Array = translation*roll_masks[frame]
  canvas.draw_colored_polygon(leg,tint,uv*leg,body)

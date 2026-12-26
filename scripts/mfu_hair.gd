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
 [Vector3(233,82,6),Vector3(233,86,6),Vector3(234,90,6),Vector3(234,91,6),
  Vector3(235,91,6),Vector3(235,89,6),Vector3(235,85,6),Vector3(234,80,6),
  Vector3(233,76,6),Vector3(232,73,6),Vector3(232,73,6),Vector3(232,76,6)],
 # Sprint
 [Vector3(252,80,10),Vector3(255,88,10),Vector3(260,89,10),Vector3(262,84,10),
  Vector3(261,71,10),Vector3(256,61,10),Vector3(251,57,10),Vector3(249,63,10)],
 # Salto
 [Vector3(252,530,7),Vector3(266,543,10),Vector3(281,579,14),Vector3(269,566,12),
  Vector3(248,520,6),Vector3(235,461,3),Vector3(223,406,1),Vector3(217,358,0),
  Vector3(212,313,0),Vector3(208,272,-1),Vector3(205,234,-1),Vector3(202,199,-2),
  Vector3(199,169,-2),Vector3(198,142,-2),Vector3(199,119,-1),Vector3(201,100,-1),
  Vector3(204,85,0),Vector3(207,72,0),Vector3(212,63,1),Vector3(218,59,2),
  Vector3(223,58,3),Vector3(227,61,4),Vector3(231,66,5),Vector3(235,76,6),
  Vector3(238,90,7),Vector3(240,107,8),Vector3(242,126,9),Vector3(244,150,10),
  Vector3(246,177,10),Vector3(247,207,11),Vector3(246,241,11),Vector3(245,279,11),
  Vector3(244,319,11),Vector3(243,363,11),Vector3(245,412,11),Vector3(248,465,11),
  Vector3(263,528,14),Vector3(278,558,12),Vector3(269,565,10),Vector3(252,549,7)],
 # Voltereta
 [Vector3(292,60,0),Vector3(295,60,0),Vector3(311,64,3),Vector3(345,80,8),
  Vector3(369,103,16),Vector3(380,119,20),Vector3(385,130,20),Vector3(380,121,16),
  Vector3(386,114,16),Vector3(396,116,20),Vector3(403,115,22),Vector3(411,117,24),
  Vector3(420,124,26),Vector3(429,137,26),Vector3(437,153,30),Vector3(443,172,30),
  Vector3(450,197,35),Vector3(455,225,38),Vector3(459,257,46),Vector3(462,296,59),
  Vector3(460,338,79),Vector3(447,382,107),Vector3(425,408,139),Vector3(375,439,164),
  Vector3(315,461,179),Vector3(257,460,195),Vector3(208,462,219),Vector3(177,462,239),
  Vector3(156,461,259),Vector3(142,451,281),Vector3(135,439,310),Vector3(138,414,324),
  Vector3(150,387,338),Vector3(182,330,6),Vector3(236,274,20),Vector3(279,232,32),
  Vector3(316,202,40),Vector3(346,181,44),Vector3(368,179,44),Vector3(384,169,44),
  Vector3(397,164,44),Vector3(404,157,42),Vector3(396,138,34),Vector3(375,112,25),
  Vector3(345,86,12),Vector3(313,68,3),Vector3(297,61,2),Vector3(292,60,0)],
 # Dash
 [Vector3(307,77,6),Vector3(319,73,7),Vector3(340,83,9),Vector3(361,106,12),
  Vector3(375,127,14),Vector3(383,147,15),Vector3(386,157,16),Vector3(388,166,16),
  Vector3(390,172,16),Vector3(391,175,16),Vector3(391,176,16),Vector3(390,176,16),
  Vector3(389,176,16),Vector3(388,176,16),Vector3(387,175,16),Vector3(385,171,15),
  Vector3(381,164,14),Vector3(376,154,13),Vector3(367,133,12),Vector3(356,111,10),
  Vector3(342,96,9),Vector3(328,87,7),Vector3(319,83,6),Vector3(316,82,6)],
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
  Vector3(167,75,0),Vector3(170,68,0),Vector3(173,62,0),Vector3(174,57,0)],
 # Frenada
 [Vector3(219,72,7),Vector3(207,75,4),Vector3(194,81,2),Vector3(183,87,0),
  Vector3(177,90,-2),Vector3(176,88,-2),Vector3(179,85,0),Vector3(185,78,2),
  Vector3(192,72,3),Vector3(198,67,3),Vector3(201,61,2),Vector3(198,58,1),
  Vector3(196,58,0),Vector3(196,58,0),Vector3(196,58,0),Vector3(196,58,0)]
]

var style: int = -1
var sheet: Texture2D
var icons: Dictionary[int,Texture2D] = {}

static func path(index:int)->String:
 return "res://art/MFU_IDLE_CABELLOS_%02d.webp" % (index+1)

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
 var tag: Vector2 = Vector2(8,4 if world and pose==6 else (2 if world else 0))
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
   var mirror:=Transform2D(0.0,Vector2(side*1.62,1.64),0.0,at-Vector2(0,5))
   if pose==9:
    mirror=Transform2D(0.0,Vector2(side*0.94,1.0),0.0,at)
   var vertices:PackedVector2Array=mirror*half
   if pose==0 and index==7 and not behind and not tied:
    # Mantener la coleta dentro de la vista ampliada sin estrechar el cráneo.
    vertices[-1].x=at.x-100.0
    vertices[-2].x=at.x-100.0
   canvas.draw_colored_polygon(vertices,color,uv*half,sheet)
  return
 var angle:float=deg_to_rad(head.z)
 if pose in [2,6]:
  # La última pose del dash coincide con la primera del trote.
  angle-=deg_to_rad(6.0)
  at-=Vector2(0,6).rotated(angle)
 elif pose==4:
  at-=Vector2(0,2).rotated(angle)
 var transform:=Transform2D(angle,at)
 if pose==9 and frame>=7: transform.x=-transform.x
 var top: float = 25.0 if behind else -52.0
 var bottom: float = 25.0 if pose==5 and not behind else 140.0
 var bounds:=PackedVector2Array([Vector2(-100,top),Vector2(75,top),Vector2(75,bottom),Vector2(-100,bottom)])
 canvas.draw_colored_polygon(transform*bounds,color,uv*bounds,sheet)

# Mano que pasa por delante del cabello en la nueva hoja de voltereta.
var roll_hand: Array[PackedVector2Array] = [
 PackedVector2Array([Vector2(102,418),Vector2(201,394),Vector2(201,418),Vector2(152,431),Vector2(105,448)]),
 PackedVector2Array([Vector2(98,404),Vector2(193,398),Vector2(193,424),Vector2(136,431),Vector2(101,433)]),
 PackedVector2Array([Vector2(118,374),Vector2(181,410),Vector2(173,423),Vector2(125,408)])
]

func draw_roll_front(canvas: Node2D, body: Texture2D, src: Rect2, frame: int, tint: Color, tag: Vector2)->void:
 if frame<28 or frame>30: return
 var uv:=Transform2D(0.0,Vector2.ONE/body.get_size(),0.0,tag+src.position/body.get_size())
 var hand:PackedVector2Array=roll_hand[frame-28]
 canvas.draw_colored_polygon(hand,tint,uv*hand,body)

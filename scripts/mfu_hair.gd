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
 [Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),
  Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),
  Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),
  Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),
  Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),Vector3(195,56,0),
  Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),
  Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),Vector3(194,56,0),
  Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),
  Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),
  Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),Vector3(194,56,0),
  Vector3(194,56,0),Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),
  Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),Vector3(195,56,0),
  Vector3(195,56,0),Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),
  Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),Vector3(196,56,0),
  Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),
  Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0)],
 # Trote
 [Vector3(225,70,6),Vector3(226,77,6),Vector3(227,81,6),Vector3(229,83,6),
  Vector3(229,83,6),Vector3(228,81,6),Vector3(227,77,6),Vector3(226,73,6),
  Vector3(226,66,6),Vector3(225,64,6),Vector3(224,64,6),Vector3(224,66,6)],
 # Sprint
 [Vector3(236,69,10),Vector3(238,77,10),Vector3(240,80,10),Vector3(242,79,10),
  Vector3(241,72,10),Vector3(239,64,10),Vector3(237,60,10),Vector3(235,62,10)],
 # Salto
 [Vector3(236,517,7),Vector3(250,532,10),Vector3(267,570,14),Vector3(256,558,12),
  Vector3(241,514,6),Vector3(231,454,3),Vector3(221,400,1),Vector3(216,351,0),
  Vector3(211,305,0),Vector3(206,264,-1),Vector3(204,226,-1),Vector3(201,192,-2),
  Vector3(199,162,-2),Vector3(197,134,-2),Vector3(198,112,-1),Vector3(198,93,-1),
  Vector3(199,77,0),Vector3(202,64,0),Vector3(206,56,1),Vector3(209,51,2),
  Vector3(213,50,3),Vector3(216,54,4),Vector3(220,60,5),Vector3(223,70,6),
  Vector3(226,83,7),Vector3(229,100,8),Vector3(232,119,9),Vector3(234,143,10),
  Vector3(237,169,10),Vector3(237,201,11),Vector3(236,234,11),Vector3(236,272,11),
  Vector3(235,312,11),Vector3(235,356,11),Vector3(240,405,11),Vector3(246,457,11),
  Vector3(251,520,14),Vector3(258,550,12),Vector3(264,557,10),Vector3(248,541,7)],
 # Voltereta
 [Vector3(293,60,0),Vector3(296,60,0),Vector3(311,65,3),Vector3(339,78,8),
  Vector3(359,100,16),Vector3(370,117,20),Vector3(379,132,20),Vector3(380,125,16),
  Vector3(383,115,16),Vector3(388,118,20),Vector3(393,115,22),Vector3(400,121,24),
  Vector3(407,125,26),Vector3(415,135,26),Vector3(424,145,30),Vector3(433,160,30),
  Vector3(442,176,35),Vector3(452,216,38),Vector3(460,262,46),Vector3(465,308,59),
  Vector3(465,350,79),Vector3(457,387,107),Vector3(439,403,139),Vector3(397,424,164),
  Vector3(330,465,179),Vector3(265,466,195),Vector3(201,465,219),Vector3(147,465,239),
  Vector3(116,469,259),Vector3(104,466,281),Vector3(104,460,310),Vector3(111,417,324),
  Vector3(145,350,338),Vector3(204,280,6),Vector3(265,225,20),Vector3(297,186,32),
  Vector3(327,164,40),Vector3(352,143,44),Vector3(372,171,44),Vector3(378,175,44),
  Vector3(383,177,44),Vector3(385,165,42),Vector3(388,149,34),Vector3(372,124,25),
  Vector3(342,97,12),Vector3(313,68,3),Vector3(297,61,2),Vector3(293,60,0)],
 # Dash
 [Vector3(302,67,6),Vector3(313,68,7),Vector3(331,79,9),Vector3(351,96,12),
  Vector3(365,113,14),Vector3(372,128,15),Vector3(376,139,16),Vector3(380,150,16),
  Vector3(381,154,16),Vector3(382,158,16),Vector3(383,161,16),Vector3(383,162,16),
  Vector3(382,162,16),Vector3(381,162,16),Vector3(380,162,16),Vector3(378,158,15),
  Vector3(376,154,14),Vector3(369,142,13),Vector3(360,123,12),Vector3(348,104,10),
  Vector3(331,88,9),Vector3(317,78,7),Vector3(307,74,6),Vector3(300,69,6)],
 # Descanso
 [Vector3(310,56,0),Vector3(318,59,3),Vector3(325,67,8),Vector3(330,89,13),
  Vector3(334,111,16),Vector3(326,140,19),Vector3(317,170,19),Vector3(294,193,19),
  Vector3(270,219,20),Vector3(239,233,18),Vector3(209,246,16),Vector3(182,257,13),
  Vector3(161,269,10),Vector3(154,275,9),Vector3(146,280,8),Vector3(146,280,7),
  Vector3(145,280,7),Vector3(145,280,7),Vector3(145,281,7),Vector3(144,281,7),
  Vector3(144,281,7),Vector3(144,281,7),Vector3(143,281,7),Vector3(143,281,7),
  Vector3(143,281,7),Vector3(143,281,7),Vector3(143,281,7),Vector3(143,281,7),
  Vector3(143,281,7),Vector3(143,281,7),Vector3(143,281,7),Vector3(143,281,7),
  Vector3(143,281,7),Vector3(143,281,7),Vector3(144,281,7),Vector3(144,281,7),
  Vector3(145,281,7),Vector3(145,280,7),Vector3(145,280,7),Vector3(146,280,7),
  Vector3(146,280,7),Vector3(147,280,7),Vector3(147,280,7),Vector3(147,280,7),
  Vector3(148,280,7),Vector3(148,280,7),Vector3(148,280,7),Vector3(149,280,7),
  Vector3(149,280,7),Vector3(149,280,7),Vector3(149,280,7),Vector3(149,280,7),
  Vector3(149,280,7),Vector3(149,280,7),Vector3(149,280,7),Vector3(149,280,7),
  Vector3(148,280,7),Vector3(148,280,7),Vector3(148,280,7),Vector3(147,280,7),
  Vector3(147,280,7),Vector3(147,280,7),Vector3(146,280,7),Vector3(146,280,7)],
 # Levantarse
 [Vector3(146,280,7),Vector3(154,278,7),Vector3(170,273,10),Vector3(193,267,13),
  Vector3(232,259,18),Vector3(276,237,22),Vector3(313,226,21),Vector3(343,210,17),
  Vector3(357,184,11),Vector3(352,145,8),Vector3(336,110,3),Vector3(327,82,-2),
  Vector3(319,65,-2),Vector3(315,61,0),Vector3(310,56,-2),Vector3(310,56,0)],
 # Giro
 [Vector3(225,70,0),Vector3(224,74,0),Vector3(222,78,0),Vector3(220,81,0),
  Vector3(217,84,0),Vector3(212,87,0),Vector3(207,90,0),Vector3(199,93,0),
  Vector3(194,95,0),Vector3(190,97,0),Vector3(184,99,0),Vector3(183,99,0),
  Vector3(182,100,0),Vector3(179,99,0),Vector3(177,97,0),Vector3(174,95,0),
  Vector3(173,94,0),Vector3(169,90,0),Vector3(166,87,0),Vector3(164,84,0),
  Vector3(160,81,0),Vector3(159,79,0),Vector3(158,76,0),Vector3(158,73,0)],
 # Frenada
 [Vector3(219,67,7),Vector3(206,72,4),Vector3(193,78,2),Vector3(186,83,0),
  Vector3(179,88,-2),Vector3(180,85,-2),Vector3(182,82,0),Vector3(187,76,2),
  Vector3(192,69,3),Vector3(196,65,3),Vector3(200,60,2),Vector3(199,58,1),
  Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0),Vector3(197,56,0)],
 # Herida
 [Vector3(197,59,0),Vector3(197,59,0),Vector3(198,60,1),Vector3(201,61,2),
  Vector3(204,63,4),Vector3(209,66,6),Vector3(215,69,10),Vector3(221,72,13),
  Vector3(228,76,17),Vector3(234,81,20),Vector3(240,85,23),Vector3(245,89,26),
  Vector3(249,93,28),Vector3(252,96,29),Vector3(254,98,30),Vector3(255,99,30),
  Vector3(255,100,30),Vector3(254,99,30),Vector3(253,98,30),Vector3(252,98,29),
  Vector3(251,97,29),Vector3(250,96,28),Vector3(249,95,28),Vector3(248,95,27),
  Vector3(247,94,27),Vector3(247,94,27),Vector3(247,95,27),Vector3(248,95,27),
  Vector3(250,97,28),Vector3(252,98,29),Vector3(254,100,30),Vector3(256,102,30),
  Vector3(257,103,30),Vector3(258,104,30),Vector3(259,104,30),Vector3(259,104,30),
  Vector3(258,103,30),Vector3(257,103,30),Vector3(256,102,30),Vector3(255,101,30),
  Vector3(254,99,30),Vector3(253,98,30),Vector3(251,97,29),Vector3(250,96,28),
  Vector3(249,96,28),Vector3(248,95,27),Vector3(248,95,27),Vector3(249,95,28),
  Vector3(250,96,28),Vector3(251,97,29),Vector3(253,98,30),Vector3(255,100,30),
  Vector3(258,102,30),Vector3(259,103,30),Vector3(260,104,30),Vector3(261,104,30),
  Vector3(261,104,30),Vector3(261,104,30),Vector3(260,103,30),Vector3(259,103,30),
  Vector3(259,102,30),Vector3(258,101,30),Vector3(257,101,30),Vector3(256,100,30)],
 # Retroceso
 [Vector3(204,75,0),Vector3(206,77,0),Vector3(209,77,0),Vector3(211,77,0),
  Vector3(212,77,0),Vector3(213,76,0),Vector3(213,74,0),Vector3(213,73,0),
  Vector3(211,71,0),Vector3(210,70,0),Vector3(208,70,0),Vector3(207,70,0),
  Vector3(206,71,0),Vector3(205,72,0),Vector3(204,73,0),Vector3(205,75,0),
  Vector3(205,76,0),Vector3(206,77,0),Vector3(207,77,0),Vector3(208,76,0),
  Vector3(208,76,0),Vector3(208,74,0),Vector3(207,72,0),Vector3(206,71,0),
  Vector3(205,69,0),Vector3(203,68,0),Vector3(202,68,0),Vector3(200,68,0),
  Vector3(200,69,0),Vector3(200,70,0),Vector3(201,72,0),Vector3(202,74,0)],
 # Retroceso herido
 [Vector3(252,90,22),Vector3(252,91,22),Vector3(252,91,22),Vector3(253,90,22),
  Vector3(252,89,22),Vector3(251,87,22),Vector3(250,85,22),Vector3(248,83,22),
  Vector3(246,81,22),Vector3(245,80,22),Vector3(243,80,22),Vector3(243,80,22),
  Vector3(243,81,22),Vector3(244,83,22),Vector3(246,85,22),Vector3(248,87,22),
  Vector3(251,90,22),Vector3(254,92,22),Vector3(257,93,22),Vector3(260,93,22),
  Vector3(262,93,22),Vector3(263,93,22),Vector3(264,91,22),Vector3(263,90,22),
  Vector3(262,88,22),Vector3(260,86,22),Vector3(258,85,22),Vector3(256,85,22),
  Vector3(254,85,22),Vector3(253,86,22),Vector3(252,87,22),Vector3(252,89,22)],
 # Bajada de plataforma
 [Vector3(197,56,0),Vector3(201,60,2),Vector3(212,70,5),Vector3(222,82,8),
  Vector3(225,89,9),Vector3(228,97,10),Vector3(230,106,11),Vector3(229,117,11),
  Vector3(225,129,10),Vector3(221,143,9),Vector3(219,159,8),Vector3(217,176,7),
  Vector3(215,196,6),Vector3(215,218,6),Vector3(216,241,6),Vector3(218,267,7),
  Vector3(220,294,8),Vector3(224,324,9),Vector3(229,356,10),Vector3(235,390,12),
  Vector3(242,413,14),Vector3(248,431,16),Vector3(253,440,18),Vector3(256,445,19),
  Vector3(254,442,18),Vector3(249,434,17),Vector3(244,426,15),Vector3(238,418,13),
  Vector3(231,407,11),Vector3(224,398,9),Vector3(218,390,7),Vector3(212,383,5),
  Vector3(206,377,3),Vector3(202,372,1),Vector3(199,371,0),Vector3(199,371,0),
  Vector3(199,371,0),Vector3(198,371,0),Vector3(198,371,0),Vector3(197,370,0)]
]

var style: int = -1
var sheet: Texture2D
var profiles:Dictionary[int,Texture2D]={}
var icons: Dictionary[int,Texture2D] = {}

const Fringe=preload("res://scripts/mfu_fringe.gd")
const MIX:=[Vector2i(11,12),Vector2i(14,4),Vector2i(6,12),Vector2i(9,12),Vector2i(5,11),Vector2i(12,2),Vector2i(7,12),Vector2i(8,14),Vector2i(6,3)]
const COUNT:=24
static var mixed:Dictionary[int,Texture2D]={}
var fringe_index:int=-1
var fringe:Texture2D

static func texture(index:int)->Texture2D:
 if index<15: return load(path(index))
 if mixed.has(index): return mixed[index]
 var pair:Vector2i=MIX[index-15]
 var back:Texture2D=load(path(pair.x))
 var front:Texture2D=load(path(pair.y))
 var base:Image=back.get_image().get_region(Rect2i(0,0,384,256))
 var bangs:Image=front.get_image().get_region(Rect2i(0,0,384,256))
 base.convert(Image.FORMAT_RGBA8)
 bangs.convert(Image.FORMAT_RGBA8)
 for x:int in range(169,280):
  for y:int in 200:
   var rear:Color=base.get_pixel(x,y)
   var fore:Color=bangs.get_pixel(x,y)
   var edge:float=183.+11.*smoothstep(42.,80.,y)
   var span:float=14. if minf(rear.a,fore.a)>.95 else .5
   var weight:float=smoothstep(edge-span,edge+span,x)
   base.set_pixel(x,y,rear.lerp(fore,weight))
 mixed[index]=ImageTexture.create_from_image(base)
 return mixed[index]

static func path(index:int)->String:
 return "res://art/MFU_IDLE_CABELLOS_%02d.webp" % (index+1)

# Transportar los dos límites verticales junto con la banda UV de cada peinado.
static func hair_band(image:Image)->Vector2:
 var rect:=image.get_used_rect()
 var unit:float=100./image.get_height()
 return Vector2(-520.-2.*roundf(rect.position.y*unit),-8.*roundf(rect.end.y*unit))

var icon_bands:Dictionary[int,Vector2]={}
var fringe_band:Vector2

func draw_icon(canvas:Node2D,index:int,rect:Rect2,dye:Color)->void:
 if not icons.has(index):
  var image:Image=Fringe.image(index,1.)
  image.generate_mipmaps()
  icon_bands[index]=hair_band(image)
  icons[index]=ImageTexture.create_from_image(image)
 var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 var dst:=Transform2D(0.,rect.size/180.,0.,rect.position+rect.size*Vector2(.5,.4))
 var area:=Transform2D(0.,Fringe.AREA.size,0.,Fringe.AREA.position)
 canvas.draw_colored_polygon(dst*area*quad,dye,Transform2D(0.,Vector2(8,0)+icon_bands[index])*quad,icons[index])

const Profile=preload("res://scripts/anime_profile.gd")

# Compartir el corte del frontal. Separar las facciones del atlas antes de teñirlo.
static func profile_texture(atlas:Image,cut:int)->Texture2D:
 var row:int=cut/3
 var start:=Vector2i(cut%3*362,Profile.ROWS[row])
 var eye:Vector2i=Profile.EYES[cut]-start
 var pic:Image=atlas.get_region(Rect2i(start,Vector2i(362,Profile.ROWS[row+1]-start.y)))
 for x:int in pic.get_width():
  var dx:int=x-eye.x
  for y:int in pic.get_height():
   var c:Color=pic.get_pixel(x,y)
   if c.a==0.: continue
   var dy:int=y-eye.y
   var skin:float=maxf(smoothstep(.044,.109,c.r-c.b),smoothstep(.64,.81,c.g))
   c.a*=1.-skin
   # Dejar libres la ceja y el párpado de MFU bajo el flequillo.
   if dx>=-27 and dx<=12 and dy>=-36 and dy<=16:
    var border:float=-22.+absf(dx+8.)*.48
    c.a*=1.-smoothstep(border-2.,border,dy)
   if dx> -145 and dy>144: c.a=0.
   if dx> -60 and dy>54.-dx*.85: c.a=0.
   if dx> -21 and dy>18: c.a=0.
   if dx<19 and dy> -12 and dy<24:
    var temple:float=-42.+maxi(0,dy-2)*.94
    c.a*=1.-smoothstep(temple-1.,temple+1.,dx)
   if cut in [1,9]:
    c.a*=1.-smoothstep(45.,74.,dy)
   if cut==0 and dx> -28 and dy>24: c.a=0.
   if cut==5 and x<107:
    var tip:float=329.+21.*absf(sin((x-25)*.103))+8.*sin((x-25)*.247)
    c.a*=1.-smoothstep(tip-3.,tip,y)
   var ink:float=clampf(c.g*1.35-.015,0.,1.)
   pic.set_pixel(x,y,Color(ink,ink,ink,c.a))
 if cut==4:
  # Conservar la trenza de MFU bajo el recogido, como en la vista frontal.
  var braid:Image=texture(9).get_image().get_region(Rect2i(134,40,52,141))
  braid.convert(Image.FORMAT_RGBA8)
  braid.fix_alpha_edges()
  braid.resize(94,235,Image.INTERPOLATE_CUBIC)
  var rear:=Image.create_empty(pic.get_width(),pic.get_height(),false,Image.FORMAT_RGBA8)
  for y:int in 235:
   var edge:float=69.-.49*maxf(0.,y-50.)
   for x:int in 94:
    var strand:Color=braid.get_pixel(x,y)
    if y<90: strand.a*=1.-smoothstep(edge,edge+2.,x)
    rear.set_pixel(34+x,113+y,strand)
  rear.blend_rect(pic,Rect2i(Vector2i.ZERO,pic.get_size()),Vector2i.ZERO)
  pic=rear
 pic.fix_alpha_edges()
 pic.generate_mipmaps()
 var texture_out:=ImageTexture.create_from_image(pic)
 texture_out.set_meta(&"hair_band",hair_band(pic))
 return texture_out

var atlas:Image

func draw_profile(canvas:Node2D,index:int,dye:Color,mount:Transform2D,tag:Vector2,behind:bool,roll:bool)->void:
 var cut:int=4 if index in [9,18] else Fringe.CUTS[index]
 if not profiles.has(cut): profiles[cut]=profile_texture(atlas,cut)
 var tex:Texture2D=profiles[cut]
 tag+=Vector2(tex.get_meta(&"hair_band"))
 var eye:Vector2i=Profile.EYES[cut]-Vector2i(cut%3*362,Profile.ROWS[cut/3])
 var unit:=Vector2(.247,.266)
 var anchor:=Vector2(19.,11.)
 var origin:Vector2=anchor-Vector2(eye)*unit
 var split:float=eye.y+25.
 var length:float=1.14 if index==8 else (1.42 if index in [12,15,20,21] else 1.)
 var size:Vector2=tex.get_size()
 var lower:float=(size.y-split)*unit.y*length
 var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 var top:float=split*unit.y
 var fraction:float=split/size.y
 var dst:=Transform2D(0.,Vector2(size.x*unit.x,top),0.,origin)
 var uv:=Transform2D(0.,Vector2(1,fraction),0.,tag)
 if not behind:
  canvas.draw_colored_polygon(mount*dst*quad,dye,uv*quad,tex)
 dst.origin.y+=top
 dst.y.y=lower
 uv.origin.y+=fraction
 uv.y.y=1.-fraction
 if roll:
  var portion:float=clampf((25.-dst.origin.y)/lower,0.,1.)
  if behind:
   dst.origin.y+=lower*portion
   uv.origin.y+=uv.y.y*portion
   portion=1.-portion
  dst.y.y*=portion
  uv.y.y*=portion
 canvas.draw_colored_polygon(mount*dst*quad,dye,uv*quad,tex)

func draw(canvas:Node2D, index:int, color:Color, pose:int, frame:int, world:bool, behind:bool=false)->void:
 if index<=0 or index>=COUNT: return
 if style!=index:
  sheet=texture(index)
  style=index
 var anchors: Array = HEAD[pose]
 var head: Vector3 = anchors[frame%anchors.size()]
 var origin:=Vector3(197,55,0)
 var center: Vector2 = Vector2(origin.x,origin.y)
 var tag: Vector2 = Vector2(8,4 if world and pose==6 else (2 if world else 0))
 var uv: Transform2D = Transform2D(0.0,Vector2.ONE/sheet.get_size(),0.0,tag+center/sheet.get_size())
 var at: Vector2 = Vector2(head.x,head.y)
 if pose==0 or (pose==9 and frame>=7 and frame<=15):
  if pose==0:
   if not behind: draw_fringe(canvas,index,color,at,tag)
   return
  for side:int in [-1,1]:
   var half:=PackedVector2Array([Vector2(0,-52),Vector2(0,-5),Vector2(-9,-7),Vector2(-18,-5),Vector2(-23,-2),Vector2(-27,5),Vector2(-30,19)])
   var tied:bool=side<0 and index in [5,7,9,18,19,21]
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
  if pose==0 and not behind: draw_fringe(canvas,index,color,at,tag)
  return
 var angle:float=deg_to_rad(head.z)
 if pose in [2,6]:
  # La última pose del dash coincide con la primera del trote.
  angle-=deg_to_rad(6.0)

 var transform:=Transform2D(angle,at)
 if pose==9 and frame>=16: transform.x=-transform.x
 if atlas:
  draw_profile(canvas,index,color,transform,tag,behind,pose==5)
  return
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

func draw_fringe(canvas:Node2D,index:int,color:Color,at:Vector2,tag:Vector2)->void:
 if fringe_index!=index:
  var image:Image=Fringe.image(index,3.)
  image.generate_mipmaps()
  fringe_band=hair_band(image)
  fringe=ImageTexture.create_from_image(image)
  fringe_index=index
 var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 var dst:=Transform2D(0.,fringe.get_size()*.46,0.,at+Fringe.AREA.position)
 canvas.draw_colored_polygon(dst*quad,color,Transform2D(0.,tag+fringe_band)*quad,fringe)

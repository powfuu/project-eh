extends RefCounted

const HEAD_SCALE: float = 1.0
const FOOT_SCALE: float = 0.82
# Hombro, muslo y cintura en píxeles de cada celda. Cero indica cintura tapada.
const BRAKE_MARKS:Array[Vector4]=[
 Vector4(204,113,177,281), Vector4(199,125,179,291),
 Vector4(198,144,184,307), Vector4(167,165,194,327),
 Vector4(164,178,210,337), Vector4(168,179,220,336),
 Vector4(184,171,226,326), Vector4(196,161,226,316),
 Vector4(201,150,221,309), Vector4(201,141,214,302),
 Vector4(197,134,208,298), Vector4(191,130,202,295),
 Vector4(186,128,196,293), Vector4(183,128,195,293),
 Vector4(185,128,195,293), Vector4(186,128,194,293)
]
const BRAKE_WAIST:Array[Vector2]=[
 Vector2(225,182), Vector2(222,192), Vector2(216,210), Vector2(213,226),
 Vector2(211,240), Vector2(215,244), Vector2(219,237), Vector2(221,227),
 Vector2(221,211), Vector2(222,199), Vector2(221,194), Vector2(216,190),
 Vector2(211,187), Vector2(209,185), Vector2(209,185), Vector2(208,185)
]
const TROT_MARKS:Array[Vector4]=[
 Vector4(205,139,218,301),
 Vector4(209,142,218,301),
 Vector4(207,146,214,301),
 Vector4(207,148,205,301),
 Vector4(210,148,198,301),
 Vector4(212,146,192,301),
 Vector4(215,142,182,301),
 Vector4(218,137,173,298),
 Vector4(219,134,166,294),
 Vector4(217,131,163,294),
 Vector4(216,130,163,294),
 Vector4(216,132,170,294),
 Vector4(216,137,176,301),
 Vector4(218,141,192,301),
 Vector4(215,144,208,301),
 Vector4(211,146,218,301),
 Vector4(210,147,230,301),
 Vector4(207,146,237,301),
 Vector4(204,142,240,294),
 Vector4(202,137,240,288),
 Vector4(200,134,237,285),
 Vector4(199,131,234,285),
 Vector4(199,131,227,288),
 Vector4(201,133,224,294)
]
const TROT_WAIST:Array[Vector2]=[
 Vector2(216,196),
 Vector2(218,200),
 Vector2(218,204),
 Vector2(220,205),
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2(211,195),
 Vector2(211,193),
 Vector2(211,190),
 Vector2(211,190),
 Vector2(211,192),
 Vector2(212,196),
 Vector2(212,200),
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2(217,204),
 Vector2(217,200),
 Vector2(216,195),
 Vector2(216,193),
 Vector2(216,191),
 Vector2(216,191),
 Vector2(216,193)
]
const SPRINT_MARKS:Array[Vector4]=[
 Vector4(201,132,221,291),
 Vector4(204,139,218,294),
 Vector4(207,140,195,294),
 Vector4(213,137,170,294),
 Vector4(220,129,160,291),
 Vector4(223,122,160,282),
 Vector4(223,120,170,278),
 Vector4(221,124,179,285),
 Vector4(221,132,195,291),
 Vector4(219,139,214,294),
 Vector4(212,140,237,291),
 Vector4(205,137,246,282),
 Vector4(201,129,250,253),
 Vector4(198,122,246,243),
 Vector4(197,120,243,246),
 Vector4(198,124,237,259)
]
const SPRINT_WAIST:Array[Vector2]=[
 Vector2(214,194),
 Vector2(215,199),
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2(213,187),
 Vector2(213,180),
 Vector2(213,178),
 Vector2(213,182),
 Vector2(214,194),
 Vector2(215,199),
 Vector2.ZERO,
 Vector2.ZERO,
 Vector2(213,187),
 Vector2(213,180),
 Vector2(213,178),
 Vector2(213,182)
]
# Pares de apoyos en una cuadrícula de 112 por celda, en orden de MfuPose.
const FEET: Array = [
 [36,110,76,110],
 [60,108,60,108],
 [11,82,78,107, 15,81,70,107, 21,81,61,107, 28,83,46,107,
  36,85,45,107, 49,89,35,107, 53,93,26,105, 61,96,22,101,
  73,100,14,98, 83,101,8,91, 87,103,7,88, 85,105,9,83],
 [22,65,73,108, 31,73,58,108, 40,76,43,108, 53,79,24,101,
  67,85,14,92, 83,88,7,82, 91,90,9,73, 87,97,16,67],
 [16,101,80,109,28,102,71,109,42,104,61,109,48,104,53,109,
  40,106,58,98,37,98,53,93,40,92,55,87,41,86,52,81,
  43,85,52,77,46,81,53,74,47,77,52,71,48,72,52,67,
  49,69,53,64,49,66,54,62,51,64,54,60,52,62,54,59,
  54,59,57,55,51,56,56,52,50,53,58,45,50,50,59,42,
  48,47,63,41,47,45,60,46,48,44,61,48,48,43,61,49,
  50,44,60,52,51,46,62,55,52,48,62,59,52,52,62,62,
  52,56,63,67,52,60,64,71,52,65,65,76,52,70,65,82,
  52,77,65,87,52,83,65,93,52,89,65,100,52,96,65,106,
  47,104,64,109,43,104,58,109,38,103,52,109,35,99,45,109],
 [53,109,61,109, 52,108,61,108, 48,106,61,107, 44,105,60,106,
  41,103,59,104, 41,103,59,104, 38,102,57,104, 33,99,53,104,
  26,96,46,103, 21,94,39,103, 17,91,33,103, 14,89,28,101,
  12,85,22,97, 9,83,18,94, 9,80,16,91, 8,76,13,89,
  7,74,12,93, 7,73,11,91, 8,71,11,90, 10,68,11,89,
  16,65,13,86, 23,57,17,78, 29,46,23,65, 38,43,30,57,
  48,48,41,57, 57,56,51,60, 64,63,59,60, 70,68,63,60,
  73,70,69,63, 74,77,73,69, 75,85,77,80, 74,91,80,83,
  73,96,81,88, 70,97,81,90, 65,99,82,95, 62,101,82,101,
  59,102,81,104, 55,102,81,105, 49,102,78,106, 46,102,76,107,
  44,102,72,109, 42,102,69,109, 41,102,67,109, 42,102,65,109,
  42,103,64,109, 46,106,63,109, 52,109,62,109, 53,109,61,109],
 [36,102,54,93, 32,102,55,92, 26,101,58,92, 18,99,60,92,
  14,97,59,94, 10,95,59,95, 10,94,57,96, 9,93,56,96,
  9,92,55,96, 9,91,55,96, 9,91,54,96, 9,91,54,96,
  9,91,54,96, 9,91,54,96, 9,92,54,97, 10,93,54,98,
  11,93,56,99, 12,94,58,100, 14,96,61,103, 16,94,64,104,
  21,92,68,106, 23,90,72,106, 25,87,73,106, 27,82,73,107],
 [69,107,69,107, 69,107,69,107, 69,107,69,107, 69,107,69,107,
  69,107,69,107, 69,107,69,107, 65,107,80,103, 64,107,80,103,
  65,107,84,103, 66,107,87,103, 67,107,88,103, 68,107,89,103,
  69,107,89,103, 69,107,89,103, 69,107,89,103, 69,107,89,103],
 [69,107,89,103, 69,107,89,103, 69,107,89,103, 69,107,89,103,
  69,107,83,102, 66,107,80,103, 65,107,76,105, 67,107,74,106,
  69,107,69,107, 69,107,69,107, 69,107,69,107, 69,107,69,107,
  69,107,69,107, 69,107,69,107, 69,107,69,107, 69,107,69,107],
 [12,86,75,108, 12,86,70,108, 11,88,68,108, 11,90,66,108,
  17,94,65,108, 24,99,64,108, 26,105,64,108, 30,107,65,108,
  32,107,65,107, 36,104,65,107, 37,103,66,107, 40,99,69,107,
  44,98,75,107, 48,98,79,107, 46,98,75,106, 43,98,87,98],
 [8,73,93,91, 9,74,91,97, 13,77,87,107, 16,82,77,107,
  25,88,68,107, 34,94,62,107, 41,98,63,107, 44,101,64,107,
  49,104,65,107, 51,106,65,107, 55,107,66,107, 56,108,66,108,
  60,108,60,108, 60,108,60,108, 60,108,60,108, 60,108,60,108]
]

static func pivot(pose:int, frame:int)->Vector2:
 var anchors:Array=preload("res://scripts/mfu_hair.gd").HEAD[pose]
 var head:Vector3=anchors[frame%anchors.size()]
 if pose==5: return Vector2(head.x,head.y)
 var unit:float=1.7 if pose==0 else 1.0
 return Vector2(head.x,head.y)+Vector2(0,23*unit).rotated(deg_to_rad(head.z))

# Centro del top respecto al cráneo en unidades de la hoja de perfil.
const CHEST: Array = [
 [0,91], [21,90],
 [7,90,7,91,6,91,5,92,6,92,7,91,7,90,7,89,7,89,8,88,8,88,8,89],
 [2,89,1,91,-1,93,-4,93,-6,92,-7,91,-7,89,-6,89],
 [3,90,-9,90,-16,89,-9,90,5,90,13,90,17,90,20,90,
  21,90,22,90,22,90,23,90,23,90,22,90,21,90,20,90,
  19,90,17,90,14,90,11,90,7,90,4,90,1,90,-2,90,
  -4,90,-5,90,-6,90,-7,90,-8,90,-8,90,-9,90,-9,90,
  -9,90,-9,90,-9,90,-9,90,-16,89,-12,90,-6,90,2,90],
 [20,88,15,89,4,90,-8,90,-22,87,-25,84,-28,82,-42,77,-44,73,-47,69,-49,64,-54,60,-55,58,-56,55,-63,51,-70,46,
  -73,41,-78,33,-81,21,-81,2,-70,-19,-52,-40,-36,-59,-12,-73,22,-74,53,-61,70,-40,81,-13,80,8,74,31,61,52,46,65,
  26,73,14,73,5,84,-7,89,-25,86,-35,82,-39,80,-41,81,-39,82,-37,82,-32,84,-25,86,-14,88,0,90,13,88,20,88],
 [6,91,-8,92,-23,91,-39,86,-48,81,-54,77,-57,75,-58,74,
  -59,74,-59,74,-59,74,-58,74,-57,75,-56,76,-55,77,-52,79,
  -49,81,-45,84,-39,87,-31,90,-22,91,-12,92,-2,91,7,90],
 [21,90,18,90,11,90,-1,89,-15,92,-22,97,-20,97,-19,95,-14,96,-9,92,-2,93,8,90,12,90,14,90,18,91,19,91],
 [19,91,15,90,10,90,0,86,-11,81,-21,80,-27,82,-30,92,-22,95,-17,99,0,93,15,90,22,89,24,89,22,89,21,90],
 [13,86,14,89,18,85,12,86,15,91,3,91,9,88,4,87,3,93,-1,94,-6,92,-5,88,-8,85,-13,88,-11,90,-14,87],
 [6,89,10,91,19,88,26,85,28,86,22,90,14,92,9,91,8,90,9,89,13,90,16,91,19,90,20,90,20,89,21,89]
]

static func shape(look:Array)->Vector3:
 var build:float=[0.08,0.0,0.16,0.30][clampi(look[1],0,3)]
 # Los valores originales del modelo BETA conservan el dibujo sin ajustes.
 var chest:float=clampf(look[14],0,100)-42.0
 var waist:float=(clampf(look[15],0,100)-37.0)*0.004
 return Vector3(build,chest/(42.0 if chest<0.0 else 58.0),waist)

# Centro de la cintura, pendiente de la banda y giro del muslo desde la vertical.
const REST_HIPS:Array[Vector4]=[
 Vector4(310,202,.29,0),Vector4(305,205,.27,5),Vector4(303,214,.26,15),Vector4(296,229,.3,32),
 Vector4(285,250,.37,46),Vector4(269,273,.43,59),Vector4(247,300,.4,74),Vector4(228,325,.23,87),
 Vector4(212,351,-.1,101),Vector4(199,370,-.32,116),Vector4(189,388,-.45,127),Vector4(181,403,-.54,131),
 Vector4(176,416,-.59,131),Vector4(174,422,-.59,130),Vector4(173,425,-.59,129),Vector4(173,426,-.59,129)
]
const STAND_HIPS:Array[Vector4]=[
 Vector4(173,426,-.59,129),Vector4(173,426,-.58,129),Vector4(174,424,-.56,130),Vector4(178,417,-.52,131),
 Vector4(186,404,-.47,129),Vector4(200,383,-.4,122),Vector4(220,359,-.24,109),Vector4(245,333,.03,91),
 Vector4(270,305,.27,75),Vector4(290,276,.4,60),Vector4(300,249,.4,44),Vector4(307,226,.36,30),
 Vector4(307,212,.31,18),Vector4(307,204,.3,7),Vector4(307,203,.3,2),Vector4(310,202,.29,0)
]

static func anchors_texture(sheets:Array[Texture2D])->ImageTexture:
 var data:Image=Image.create(80,sheets.size()*4,false,Image.FORMAT_RGBAF)
 for pose:int in range(sheets.size()):
  if not sheets[pose]: continue
  var cols:int=6 if pose==6 else 8
  var rows:int=[3,8,3,2,5,6,4,8,2,3,2,8,4,4,5][pose]
  var cell:Vector2=sheets[pose].get_size()/Vector2(cols,rows)
  var feet:Array=FEET[1 if pose in [11,12,13,14] else pose]
  var unit:float=1.7 if pose==0 else 1.0
  for frame:int in range(rows*cols):
   var i:int=(mini(frame,15) if pose==7 else frame)*4%feet.size()
   var a:Vector2=Vector2(feet[i],feet[i+1])*cell/112.0
   var b:Vector2=Vector2(feet[i+2],feet[i+3])*cell/112.0
   var head:Vector2=pivot(pose,frame)
   var start:Vector2=Vector2(frame%cols,floori(float(frame)/cols))*cell
   data.set_pixel(frame,pose*3,Color(head.x,head.y,unit,HEAD_SCALE))
   data.set_pixel(frame,pose*3+1,Color(a.x,a.y,b.x,b.y))
   data.set_pixel(frame,pose*3+2,Color(start.x,start.y,cell.x,cell.y))
   var chest:Array=CHEST[1 if pose in [11,12,13,14] else pose]
   var j:int=(mini(frame,15) if pose==7 else frame)*2%chest.size()
   var offset:=Vector2(chest[j],chest[j+1])
   var anchors:Array=preload("res://scripts/mfu_hair.gd").HEAD[pose]
   var skull:Vector3=anchors[frame%anchors.size()]
   if pose in [11,13,14]: offset=offset.rotated(deg_to_rad(skull.z))
   if pose==7 or pose==8:
    data.set_pixel(frame,pose*3,Color(head.x,head.y,unit,deg_to_rad(skull.z)))
    if frame<16:
     var hip:Vector4=REST_HIPS[frame] if pose==7 else STAND_HIPS[frame]
     data.set_pixel(64+frame,pose*3,Color(hip.x,hip.y,hip.z,deg_to_rad(hip.w)))
   var center:=Vector2(skull.x,skull.y)+offset*unit
   var facing:float=0.0 if pose==0 else 1.0
   if pose==9: facing=1.0-2.0*smoothstep(2.0,8.0,frame)
   var axis:Vector2=offset.normalized().rotated(0.23*facing)
   data.set_pixel(frame,sheets.size()*3+pose,Color(center.x,center.y,axis.x,axis.y))
   if pose==2 or pose==3 or pose==10:
    var marks:Vector4=BRAKE_MARKS[frame] if pose==10 else (TROT_MARKS[frame] if pose==2 else SPRINT_MARKS[frame])
    var waist:Vector2=BRAKE_WAIST[frame] if pose==10 else (TROT_WAIST[frame] if pose==2 else SPRINT_WAIST[frame])
    data.set_pixel(frame+32,pose*3,Color(marks.x,marks.y,marks.z,marks.w))
    data.set_pixel(frame+32,pose*3+1,Color(waist.x,waist.y,0.,0.))
 return ImageTexture.create_from_image(data)

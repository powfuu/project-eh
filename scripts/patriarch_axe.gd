extends RefCounted

# Medidas en píxeles de la ilustración. El origen está entre los caninos.
const CREST:=preload("res://art/conceptos/Lobo_del_Hacha.svg")
const EXTRA:=preload("res://scripts/rival_tactics.gd").AXE_EXTENSION
const ART:=preload("res://art/conceptos/Hacha_Patriarca.png")
# Perfil en píxeles de la referencia. Se conservan las texturas originales
# de las dos hojas, incluida la plata clara que comparte color con el fondo.
const HANDLE:=Vector2(526,610)
const TIP:=Vector2(18,225)
const OUTLINE:=[
 18,225, 133,231, 162,234, 180,255, 202,275, 206,269, 237,261,
 266,249, 266,235, 271,224, 283,216, 310,206, 332,190, 362,143,
 365,171, 373,186, 378,170, 403,147, 414,132, 424,90, 430,97,
 443,151, 430,156, 414,177, 414,198, 454,172, 464,159, 469,139,
 461,90, 464,73, 478,42, 503,3, 505,44, 511,85, 522,116, 540,153,
 553,200, 562,306, 529,259, 506,235, 489,227, 474,231, 450,245,
 469,247, 489,239, 470,274, 487,272, 461,290, 488,284, 460,316,
 469,328, 446,342, 432,361, 425,387, 433,400, 424,435, 415,480,
 411,497, 406,495, 390,468, 355,405, 339,331, 318,319, 316,349,
 286,367, 279,381, 281,399, 293,415, 319,425, 322,450, 334,472,
 363,499, 410,535, 344,521, 281,499, 245,478, 222,456, 215,430,
 200,427, 181,406, 157,364, 116,292, 98,274]
const SHAFT:=[424,435, 460,501, 503,566, 560,631, 563,623, 597,621, 611,631, 623,654,
 620,666, 613,669, 618,689, 614,706, 610,699, 601,727, 598,725, 590,737,
 582,737, 567,682, 550,670, 546,662, 499,613, 459,555, 415,480]
var vertices:=PackedVector2Array()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()
var posed:=PackedVector2Array()
const INK:=Color("160f1b")
const LIP:=Vector2(552.+EXTRA,0)
var mouth:Transform2D
var clench:float
var grip:Vector2
var axis:Vector2
var normal:Vector2
var time:float
var swing:float
var magic:=0.
var breeze:float
var turn:float
var color:Color
var shadow:bool
var canvas:Node2D

static func local_pixel(pixel:Vector2)->Vector2:
 var axis_px:=TIP-HANDLE
 var offset:=pixel-HANDLE
 return Vector2(axis_px.dot(offset),axis_px.orthogonal().dot(offset))*552./axis_px.length_squared()

func _init()->void:
 # La hoja y el pomo son rígidos. Sólo se prolonga la sección entre ellos.
 for section:Array in [OUTLINE,SHAFT]:
  var boundary:=PackedVector2Array()
  var start:=vertices.size()
  for i:int in range(0,section.size(),2):
   var pixel:=Vector2(section[i],section[i+1])
   var local:=local_pixel(pixel)
   local.x+=EXTRA if start==0 else lerpf(-192.,EXTRA,smoothstep(-28.,134.,local.x))
   boundary.append(local)
   # Evitar que el filtrado mezcle el fondo blanco con el borde del asta.
   var sample:=pixel
   if start>0:
    if i<=6: sample+=Vector2(-3,2)
    elif i>=SHAFT.size()-8: sample+=Vector2(4,-3)
   uv.append(sample/ART.get_size())
   vertices.append(local)
  var triangles:=Geometry2D.triangulate_polygon(boundary)
  assert(not triangles.is_empty())
  for index:int in triangles: indices.append(start+index)
 posed.resize(vertices.size())

func pose(at:Vector2,angle:float,scale_px:float,t:float,wind:float,flash:float,yaw:float)->Vector2:
 grip=at
 time=t
 swing=flash
 turn=yaw
 breeze=wind
 axis=Vector2.from_angle(angle)/scale_px
 normal=-axis.orthogonal()
 axis.x*=1.-.86*yaw
 normal.x*=1.-.64*yaw
 return point(LIP.x,0.)

func point(x:float,y:float)->Vector2:
 return grip+axis*x+normal*y

func shape(coords:Array,ink:Color)->void:
 var pts:=PackedVector2Array()
 for i:int in range(0,coords.size(),2):
  pts.append(point(coords[i],coords[i+1]))
 canvas.draw_colored_polygon(pts,ink*color)

func ribbon(length:float,drop:float,phase:float,base:Color,rim:Color)->void:
 var root:=point(173,12)
 var unit:=normal.length()
 # Al levantar el mango, la tela cae por fuera de las fauces.
 var raised:=smoothstep(.42,.91,-axis.normalized().y)
 var prev:=PackedVector2Array()
 var hem:=Color("260b18")*color
 for i:int in range(21):
  var u:=i/20.
  var wave:=sin(time*4.8-u*6.8+phase)
  # El desgarro acorta cada hebra siguiendo la curva, incluso al frenar.
  var row:=PackedVector2Array()
  for lane:int in range(3):
   var trim:float=[0.,.26,.085][lane]
   var v:=u*(1.-trim)
   var ripple:=sin(time*4.8-v*6.8+phase)
   var drag:=lerpf(.46+.49*breeze+.16*ripple,-.19+.1*ripple,raised)
   var x:float=-length*v*drag*(1.-turn)
   var y:float=drop*v*(1.-.44*breeze+.065*sin(phase+time*3.-v*2.))
   var mid:=root+Vector2(x,y)*unit
   var w:=unit*(26.+5.*ripple)*(1.-.27*v)
   var across:=Vector2(1.,.52*drag)*w
   var tear:=.55 if i==12 or i==17 else 1.
   var fold:float=[-tear,.06+.33*ripple,1.][lane]
   row.append(mid+across*fold)
  if i>0:
   for band:int in range(2):
    var ink:=base.lerp(rim,lerpf(.53,.96,smoothstep(-.2,.16,wave)) if band==0 else .24-.14*wave)*color
    canvas.draw_colored_polygon(PackedVector2Array([prev[band],prev[band+1],row[band+1]]),ink)
    canvas.draw_colored_polygon(PackedVector2Array([prev[band],row[band+1],row[band]]),ink)
   canvas.draw_line(prev[2],row[2],hem,unit*4.,true)
   canvas.draw_line(prev[0],row[0],rim*color,unit*2.,true)
   if i>2 and i<16:
    canvas.draw_line(prev[1],row[1],Color("510919")*color,unit*2.,true)
  prev=row

func draw(c:Node2D,tint:Color,is_shadow:bool)->void:
 canvas=c
 shadow=is_shadow
 color=Color(.06,.038,.09,tint.a*.42) if shadow else tint
 # La ilustración y la sombra comparten el pivote del mango y el alcance del filo.
 var mount:=Transform2D(axis,normal,grip)
 for i:int in range(vertices.size()): posed[i]=mount*vertices[i]
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,posed,PackedColorArray([color]),uv,PackedInt32Array(),PackedFloat32Array(),ART.get_rid())
 var relief:=PackedVector2Array()
 for pixel:Vector2 in [Vector2(190,230),Vector2(395,230),Vector2(395,395),Vector2(190,395)]:
  relief.append(mount*(local_pixel(pixel)+Vector2.RIGHT*EXTRA))
 canvas.draw_polygon(relief,PackedColorArray([color]),PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]),CREST)
 if shadow: return
 var eye:=mount*(local_pixel(Vector2(314,244))+Vector2.RIGHT*EXTRA)
 if magic>.01:
  var beat:=.5+.5*sin(time*10.)
  var unit:=normal.length()
  var fx:=preload("res://scripts/patriarch_flames.gd")
  var size:=unit*magic*(106.+32.*beat)
  var rise:=Vector2(-axis.x*.44,-unit).normalized()
  fx.fire(canvas,eye,Vector2(.78,1.12)*size,time,magic*.93,1.,rise.angle()+PI*.5)
  for i:int in range(10,0,-1):
   canvas.draw_circle(eye,unit*(10.+i*(5.+beat)),Color(1.,.008,.01,magic*.081))
  var ruby:=PackedVector2Array()
  for px:Vector2 in [Vector2(293,256),Vector2(303,239),Vector2(334,232),Vector2(320,249)]:
   ruby.append(mount*(local_pixel(px)+Vector2.RIGHT*EXTRA))
  canvas.draw_colored_polygon(ruby,Color("ffdb91",magic*(.63+.37*beat)))
 if swing>.01:
  for i:int in range(4):
   canvas.draw_circle(eye,normal.length()*(18.+14.*i),Color(1.,.04,.01,swing*.15))
 var anchor:=local_pixel(Vector2(429,470))+Vector2.RIGHT*EXTRA
 grip=mount*anchor-axis*173.
 ribbon(329.,218.,2.3,Color("270b18"),Color("75142b"))
 ribbon(280.,277.,.1,Color("4a0b1c"),Color("c62834"))
 shape([125,-26,145,-43,177,-35,196,-45,213,-16,202,26,169,46,130,29,139,8],Color("280b18"))
 shape([132,-25,146,-37,177,-29,194,-36,182,5,157,31,151,7],Color("861122"))
 shape([136,-26,148,-35,173,-26,192,-34,170,-12],Color("cd3d40"))
 shape([154,27,166,-9,180,-23,174,-3],Color("520c1f"))
 shape([173,30,198,-22,201,13,188,28,165,40],Color("a41e29"))

 grip=mount.origin
 # El labio y los caninos pertenecen al cráneo, no rotan con el mango.
 if turn<.05:
  var handle:=Transform2D(axis,normal,grip)
  axis=mouth.x
  normal=mouth.y
  shape([-63,-25,-42,-47,-11,-44,27,-29,48,-17,15,-18,-16,-24,-39,-18,-55,-6],INK)
  shape([-57,-28,-39,-43,-15,-40,15,-28,-20,-33,-42,-25],Color("632331"))
  shape([-45,-28,-33,-25,-34,-10],Color("cebfaa"))
  shape([-31,-29,1,-29,-3,-5,-11,11,-24,20,-21,1],INK)
  shape([-27,-25,-4,-24,-8,-5,-19,12,-17,0],Color("b69e89"))
  shape([-18,-23,-5,-24,-8,-7,-18,10,-13,-6],Color("fff1d2"))
  shape([8,-25,29,-20,17,0,13,-8],INK)
  shape([12,-21,24,-19,17,-8],Color("e7d6bc"))
  # El colmillo inferior encaja en el hueco entre los superiores.
  grip-=normal*clench
  shape([-39,20,-16,15,-5,18,4,-3,15,17,28,23,11,34,-23,31],INK)
  shape([-3,23,4,4,12,22],Color("ebdbbe"))
  shape([-28,25,-5,23,20,26,8,33],Color("92848a"))
  axis=handle.x
  normal=handle.y
  grip=handle.origin

extends RefCounted

# Anatomía de las manos del Homúnculo. El dibujo ya separa cada dedo con una
# línea de tinta. La malla se corta por ella: la carne se dobla en el nudillo
# y la uña, rígida, gira en su raíz. La mano del fondo también dobla la muñeca.
# Coordenadas en % de la celda de reposo. El atlas no cambia.
const Layer=preload("res://scripts/rival_mesh.gd")
const Grip=preload("res://scripts/homunculus_grip.gd")
const FINGERS:=3
# Alto de cada franja de la carne. La uña es una sola pieza.
const BAND:=1.3
const FLESH_END:=74.5
# Media anchura de la raíz de la uña, donde la piel acompaña su giro.
const CUTICLE:=1.2
# Altura en la que la piel de la muñeca empieza y termina de ceder.
const WRIST:=Vector2(75.5,58.)
const WRIST_SPAN:=Vector2(53.5,62.5)

const KNUCKLES:=[
 [Vector2(29.8,66.6),Vector2(34.9,66.2),Vector2(40.,65.4)],
 [Vector2(69.2,63.8),Vector2(75.8,65.),Vector2(81.,65.4)]]
const ROOTS:=[
 [Vector2(30.4,72.),Vector2(36.6,72.),Vector2(41.4,71.)],
 [Vector2(67.8,67.6),Vector2(77.,71.),Vector2(82.1,71.4)]]
const TIPS:=[
 [Vector2(26.,86.),Vector2(31.2,86.),Vector2(38.2,82.8)],
 [Vector2(66.4,79.2),Vector2(64.2,84.5),Vector2(67.8,87.8)]]
const LINES:=[
 [[31.6,-20,31.6,63,32.4,66.8,32,68.5,33,72,33.8,75.9,33.4,79.4,32.8,81,31.2,84.2,29.5,86.5,28.5,120],
  [36.4,-20,36.4,64.1,37.4,66.7,37.1,68.2,38.6,71.5,39.7,74.2,39.3,78.6,38.6,80.4,37.2,82.8,35.6,86,35,120]],
 [[72,-20,72,62.5,71,66.5,70.6,70,70,75,69.3,78,67.5,80.3,63,83.2,56,85,50,120],
  [78.8,-20,78.8,62,79.6,66,79.5,70,80,72.5,79.3,76,77,79.5,74.5,82,72.5,83.4,67,86.2,60,88.5,54,120]]]

var hand:int
var first:PackedInt32Array=PackedInt32Array()
# Parte del giro de nudillo, uña y muñeca que recibe cada vértice.
var share:=PackedVector3Array()
var bent:=PackedVector2Array()
var knuckles:=PackedVector2Array()
var roots:=PackedVector2Array()
var tips:=PackedVector2Array()
var wrist:Vector2
var start:int
var knuckle_turn:=Vector3.ZERO
var talon_turn:=Vector3.ZERO
var wrist_turn:float=0.

func _init(side:int,mesh:Layer)->void:
 hand=side
 wrist=mesh.local(WRIST)
 for i:int in range(FINGERS):
  knuckles.append(mesh.local(KNUCKLES[hand][i]))
  roots.append(mesh.local(ROOTS[hand][i]))
  tips.append(mesh.local(TIPS[hand][i]))

static func strip(side:int,finger:int)->PackedVector2Array:
 var path:=PackedVector2Array()
 var before:Array=LINES[side][finger-1] if finger>0 else [-20,-20,-20,120]
 var after:Array=LINES[side][finger] if finger<FINGERS-1 else [120,-20,120,120]
 for i:int in range(0,before.size(),2): path.append(Vector2(before[i],before[i+1]))
 for i:int in range(after.size()-2,-1,-2): path.append(Vector2(after[i],after[i+1]))
 return path

# Sustituye el recorte rígido de la mano. La silueta exterior es la misma.
func cut(mesh:Layer,outlines:Array[PackedVector2Array])->void:
 start=mesh.points.size()
 var levels:=PackedFloat32Array([-20.])
 var y:float=WRIST_SPAN.x if hand==Grip.Hand.FAR else KNUCKLES[hand][FINGERS-1].y-BAND
 while y<FLESH_END:
  levels.append(y)
  y+=BAND
 levels.append(120.)
 for finger:int in range(FINGERS):
  first.append(mesh.points.size())
  var column:PackedVector2Array=strip(hand,finger)
  for outline:PackedVector2Array in outlines:
   for digit:PackedVector2Array in Geometry2D.intersect_polygons(outline,column):
    for i:int in range(levels.size()-1):
     var band:=PackedVector2Array([Vector2(-20,levels[i]),Vector2(120,levels[i]),Vector2(120,levels[i+1]),Vector2(-20,levels[i+1])])
     for piece:PackedVector2Array in Geometry2D.intersect_polygons(digit,band): mesh.polygon(piece)
  var bone:Vector2=roots[finger]-knuckles[finger]
  var nail:Vector2=roots[finger].direction_to(tips[finger])
  var margin:float=CUTICLE*mesh.size.y*.01
  for j:int in range(first[finger],mesh.points.size()):
   var p:Vector2=mesh.points[j]
   var height:float=(p.y-mesh.origin.y)*100./mesh.size.y
   share.append(Vector3(
    smoothstep(-.12,.8,(p-knuckles[finger]).dot(bone)/bone.length_squared()),
    smoothstep(-margin,margin,(p-roots[finger]).dot(nail)),
    smoothstep(WRIST_SPAN.x,WRIST_SPAN.y,height) if hand==Grip.Hand.FAR else 0.))
 first.append(mesh.points.size())
 bent=mesh.points.slice(start)

func flex(mesh:Layer,grip:Grip)->void:
 knuckle_turn=grip.knuckles*deg_to_rad(1.) if grip!=null else Vector3.ZERO
 talon_turn=grip.talons*deg_to_rad(1.) if grip!=null else Vector3.ZERO
 wrist_turn=deg_to_rad(grip.wrist) if grip!=null else 0.
 for finger:int in range(FINGERS):
  for j:int in range(first[finger],first[finger+1]):
   bent[j-start]=fold(mesh.points[j],finger,share[j-start])

func fold(p:Vector2,finger:int,amount:Vector3)->Vector2:
 if amount.y>0.: p=roots[finger]+(p-roots[finger]).rotated(amount.y*talon_turn[finger])
 if amount.x>0.: p=knuckles[finger]+(p-knuckles[finger]).rotated(amount.x*knuckle_turn[finger])
 if amount.z>0.: p=wrist+(p-wrist).rotated(amount.z*wrist_turn)
 return p

func tip(finger:int)->Vector2:
 return fold(tips[finger],finger,Vector3.ONE)

# Punto del dorso, que sólo sigue a la muñeca.
func back(point:Vector2)->Vector2:
 return wrist+(point-wrist).rotated(wrist_turn)

func place(mesh:Layer,pose:Transform2D)->void:
 for i:int in range(bent.size()): mesh.posed[start+i]=pose*bent[i]

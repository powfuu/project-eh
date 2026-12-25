extends RefCounted

const MeshLayer=preload("res://scripts/rival_mesh.gd")

# Contorno del torso sin la hoja ni los antebrazos. Las coordenadas de las
# articulaciones se expresan como porcentajes de la celda de reposo.
const HEMS:={
 0:[0,33,25,33,36,31,26,39,23,56,30,63,38,61,44,65,56,67,61,60,71,62,55,52,54,48,57,48,62,46,65,43,69,34,100,33],
 1:[0,47,25,51,25,64,18,80,22,81,26,81,30,74,33,66,38,61,37,51,45,37,49,38,46,47,49,60,55,65,62,70,65,62,56,54,61,56,66,54,69,50,73,43,100,41],
 2:[0,38,25,38,45,29,51,31,33,42,30,59,38,64,54,67,59,61,69,62,57,54,55,47,61,48,65,48.5,68,46,71,40,100,38],
 10:[0,55,17,53,21,48,29,48,33,57,38,62,49,62,54,55,62,53,65,48,100,48],
 11:[0,100,18,100,18,68,24,49,29,50,28,39,34,32,44,33,40,43,42,52,48,58,56,63,62,69,70,71,70,65,68,57,66,51,62,48,67,44,100,40],
 15:[0,25,31,27,36,26,34,31,32,55,43,56,47,45,52,48,56,45,60,45,62,30,100,26],
 16:[0,30,24,20,37,22,39,22,29,29,24,40,27,47,20,57,19,59,28,59,29,50,34,50,37,60,54,60,57,52,65,54,70,46,100,46],
 17:[0,37,32,37,44,38,38,45,38,53,33,60,30,72,29,78,35,77,46,66,57,61,53,85,62,81,66,67,65,60,76,56,82,61,78,53,76,49,84,47,89,44,94,38,100,40],
 21:[0,25,31,27,36,26,34,31,32,55,43,56,47,45,52,48,56,45,60,45,62,30,100,26]}

# Brazo del fondo sin arma. El solape en la manga queda bajo el torso.
const OPEN_HAND:={
 0:[60.5,46,79,56,[56,47,58,43,63,42,70,45,74,51,80,51,84,56,78,60,70,57,69,54,63,52,57,50],[75,57,80,54,84,55,95,62,95,74,76,74,75,63]],
 1:[66,53,78,58,[62,53,65,48,70,50,74,54,81,56,78,62,71,60,64,58],[76,57,80,55,86,55,92,68,89,76,79,74,75,68]],
 2:[65.2,47.5,80,56,[61,47,64,44,68,44,72,47,75,47,83,53,81,59,73,56,68,53,62,50],[78,55,81,53,89,57,95,63,93,72,78,70]],
 11:[66.5,46,70,54,[62,44,68,41,71,48,73,50,71,56,68,55,64,48],[68,53,71,51,74,54,81,57,81,62,75,61,72,64,69,63]],
 17:[83,46,88,56,[77,49,79,43,84,42,89,43,93,52,94,56,85,58,82,52],[83,57,88,54,93,55,96,63,85,66,82.4,62]]}

# Pivote en el codo y recorte del brazo que cubre la muñeca.
const ARMS:={
 0:[19,43, 9,47,16,42,20,39,26,43,22,49,21,56,18,60,11,59,8,56],
 1:[41,50, 36,49,40,46,45,47,48,57,52,69,48,74,44,70,40,61],
 2:[26,44, 18,58,20,44,23,42,29,43,30,49,28,58,26,62,20,62],
 10:[24,45, 17,45,25,40,30,44,32,55,31,61,24,63,21,58],
 11:[35,40, 28,40,35,36,40,40,41,52,39,56,31,56,30,49],
 15:[42,42, 37,41,42,37,46,39,51,47,51,52,47,53,41,48],
 17:[32,45, 17,54,23,49,26,42,35,41,38,45,32,51,33,56,31,61,18,61],
 16:[31,45, 26,44,30,41,35,44,35,52,36,58,32,61,29,58]}
const FAR_ARMS:={
 10:[55,48, 49,49,56,46,60,49,62,58,59,62,53,61,51,56],
 15:[55,41, 52,40,57,40,60,47,58,50,54,49],
 16:[56,48, 52,47,58,44,61,49,63,58,59,61,56,57]}

# El filo, la empuñadura y los dedos comparten una transformación rígida.
const GRIPS:={
 0:[16,61, 0,58,9,55,20,55,24,59,29,60,42,72,56,80,40,79,23,72,17,71,10,69,0,65],
 1:[49,75, 39,71,44,70,50,68,55,72,57,75,83,84,80,99,53,89,52,83,48,84,39,78],
 2:[23,62, 11,57,19,57,26,57,30,61,36,61,42,68,56,75,64,84,46,79,29,73,25,70,15,66,11,64],
 10:[28,64, 0,62,7,58,13,61,20,61,23,58,30,57,34,60,49,61,55,57,60,57,64,62,68,62,68,49,100,48,100,83,67,83,68,70,62,69,55,71,50,68,36,68,32,71,21,70,18,68,8,71,0,68],
 11:[36,58, 21,53,24,50,30,52,38,50,46,58,53,63,78,76,98,82,80,100,39,80,40,72,43,68,36,65,30,62,21,56],
 15:[51,52, 43,54,48,48,54,48,57,46,60,46,61,39,64,39,66,45,100,29,100,35,66,51,65,56,62,55,60,52,54,55,44,57],
 16:[33,62, 8,62,21,59,28,60,32,57,36,59,54,60,59,57,63,57,66,60,72,60,78,52,100,52,100,82,96,82,85,65,75,68,64,67,57,67,53,65,38,65,32,67,25,65,21,67]}

# Giro del codo y de la muñeca en carga, golpe, estocada y barrido.
const SWING:={
 0:[Vector4(-2.39,-1.89,-.11,.17),Vector4(-2.07,-.76,-.16,.36)],
 1:[Vector4(-2.27,-1.57,-.18,.14),Vector4(-2.09,-.71,-.05,.29)],
 2:[Vector4(-2.34,-1.86,-.11,.15),Vector4(-2.02,-.74,-.08,.32)],
 10:[Vector4(-1.16,-1.03,-.17,.18),Vector4(-1.07,-.13,-.19,.15)],
 11:[Vector4(-2.13,-1.67,-.25,.17),Vector4(-1.79,-.81,-.09,.22)],
 15:[Vector4(-.99,-.75,-.10,.09),Vector4(-.95,.36,-.17,.29)],
 16:[Vector4(-.97,-1.,-.22,.19),Vector4(-.88,-.06,-.16,.21)]}

# Paños visibles detrás del arma. El forro se toma de la misma prenda
# y continúa bajo el cinturón cuando el brazo se aparta de la cadera.
const LINING:={
 0:[Vector2(45,68), [45,63, 39,55,49,55,55,65,49,73,43,72,41,70]],
 1:[Vector2(48,64), [56,63, 52,57,58,58,66,61,60,67,57,72,53,70]],
 2:[Vector2(43,65), [44,58, 36,51,49,51,59,61,55,67,44,65,36,60]],
 10:[Vector2(39,63), [42,56, 34,47,51,47,50,59,48,62,44,61,41,62,39,60,37,61,32,59,32,55]],
 11:[Vector2(36,55), [51,33, 42,31,49,26,59,28,61,34,55,36,49,39,43,36]],
 15:[Vector2(48,54), [49,61, 40,59,46,57,56,56,57,62,55,66,50,68,47,65,41,69]],
 16:[Vector2(43,60), [47,55, 39,51,43,49,53,52,53,58,47,58,40,60]]}
const EDGE:={0:Vector2(54,80),1:Vector2(79,98),2:Vector2(62,83),
 10:Vector2(90,81),11:Vector2(80,99),15:Vector2(99,32),16:Vector2(96,76)}

var cloth:MeshLayer.Part
var seam:Vector2
var edge:Vector2
var arm:MeshLayer.Part
var second:MeshLayer.Part
var weapon:MeshLayer.Part
var other_grip:Vector2
var far_shoulder:Vector2
var shoulder_room:float
var upper_length:float
var lower_length:float
var turn_axis:Vector2
var turn_depth:float
var elbow_turn:Vector4
var wrist_turn:Vector4
var chain:MeshLayer.Part
var link:MeshLayer.Part
var ball:MeshLayer.Part

func build(mesh:MeshLayer,id:int,flail:MeshLayer.Part=null)->void:
 chain=flail
 if chain!=null:
  arm=mesh.part(ARMS[id])
  link=mesh.part([21.5,69, 17,68,24,68,24,73,23,81,16,81,16,76])
  ball=mesh.part([20,79, 0,79,13,78,17,78,22,78,27,81,30,86,34,91,32,100,0,100])
  mesh.posed.resize(mesh.points.size())
  # La bola cruza delante de las grebas al iniciar el barrido.
  var back:=PackedInt32Array()
  var front:=PackedInt32Array()
  for i:int in mesh.indices:
   if i>=chain.start and i<chain.end: front.append(i)
   else: back.append(i)
  back.append_array(front)
  mesh.indices=back
  return
 var kind:int=15 if id==21 else id
 if not ARMS.has(kind): return
 var before:int=mesh.indices.size()
 cloth=mesh.part(LINING[kind][1])
 seam=mesh.local(LINING[kind][0])
 if kind==11 or kind==15 or kind==10:
  var stretch:float=1.65 if kind==11 else 1.50
  for i:int in range(cloth.start,cloth.end):
   mesh.points[i]=cloth.pivot+(mesh.points[i]-cloth.pivot)*stretch
 var first:int=0
 while first<before and mesh.indices[first]<mesh.body_start: first+=1
 var order:PackedInt32Array=mesh.indices.slice(0,first)
 order.append_array(mesh.indices.slice(before))
 order.append_array(mesh.indices.slice(first,before))
 mesh.indices=order
 if FAR_ARMS.has(kind):
  second=mesh.part(FAR_ARMS[kind])
  var socket:Vector2=Vector2(57,64) if kind==10 else (Vector2(57,50) if kind==15 else Vector2(61,62))
  other_grip=mesh.local(socket)
  var shoulder:Vector2=Vector2(49.5,32.5) if kind==10 else (Vector2(56.5,25.5) if kind==15 else Vector2(56,33.5))
  far_shoulder=mesh.local(shoulder)
  if kind==16: shoulder_room=.091
  upper_length=far_shoulder.distance_to(second.pivot)
  lower_length=second.pivot.distance_to(other_grip)
 arm=mesh.part(ARMS[kind])
 weapon=mesh.part(GRIPS[kind])
 edge=mesh.local(EDGE[kind])-weapon.pivot
 if kind==10 or kind==16:
  turn_axis=other_grip-weapon.pivot
  turn_depth=.38
 elif kind==11:
  turn_axis=edge
  turn_depth=.21
 elbow_turn=SWING[kind][0]
 wrist_turn=SWING[kind][1]
 mesh.posed.resize(mesh.points.size())

func pose(mesh:MeshLayer,skin:PackedVector2Array,stroke:Vector4,upper:MeshLayer.Part,angles:Vector4,tuck:float,extended:float)->void:
 if chain!=null:
  var hinge:Vector2=mesh.anchor(skin,arm.pivot)
  var base_line:Vector2=chain.pivot-arm.pivot
  var tilt:float=base_line.angle_to(chain.pose*chain.pivot-hinge)
  mesh.pin(arm,upper.pose*arm.pivot,tilt+stroke.dot(Vector4(-2.58,-2.,-.15,.18))-deg_to_rad(angles.y))
  var arc:float=stroke.dot(Vector4(-3.41,-1.92,-.32,.28))-deg_to_rad(angles.z)
  # El primer eslabón sale con la muñeca. El peso queda atrás al
  # levantarlo y adelanta al puño al final del barrido.
  var lead:float=chain.pose.get_rotation()+arc
  var trail:float=stroke.dot(Vector4(.43,-.11,-.08,-.24))
  var sag:float=-.22*sin(lead)
  mesh.pin(chain,arm.pose*chain.pivot,lead)
  mesh.pin(link,chain.pose*link.pivot,lead+.61*trail+.43*sag)
  mesh.pin(ball,link.pose*ball.pivot,lead+trail+sag)
  return
 if weapon==null: return
 var elbow:Vector2=mesh.anchor(skin,arm.pivot)
 var hand:Vector2=mesh.anchor(skin,weapon.pivot)
 var reach:Vector2=weapon.pivot-arm.pivot
 var base:float=reach.angle_to(hand-elbow)
 if upper!=null: elbow=upper.pose*arm.pivot
 var turn:float=base+stroke.dot(elbow_turn)-deg_to_rad(angles.y)
 var grip:Vector2=elbow+reach.rotated(turn)
 mesh.pin(cloth,mesh.anchor(skin,seam),base)
 mesh.pin(arm,elbow,turn)
 # Limitar el giro en la muñeca antes de que el filo toque el suelo.
 var limit:float=asin(clampf(-grip.y/edge.length(),0.,1.))-edge.angle()
 var angle:float=base+stroke.dot(wrist_turn)-deg_to_rad(angles.z)
 var brake:float=.32*extended
 if brake>0. and angle>limit-brake:
  angle=limit-brake+brake*tanh((angle-limit+brake)/brake)
 else:
  angle=minf(limit,angle)
 if turn_depth>0. and tuck>0.:
  var view:Transform2D=MeshLayer.shaft_view(turn_axis,turn_depth*tuck)
  mesh.pin_shaft(weapon,grip,angle,view)
 else:
  mesh.pin(weapon,grip,angle)
 if second!=null:
  # El mango fija las dos manos. Resolver el codo desde el hombro,
  # también cuando la mano cruza el lugar que ocupaba el codo.
  var root:Vector2=mesh.anchor(skin,far_shoulder)
  var socket:Vector2=weapon.pose*other_grip
  var axis:Vector2=socket-root
  if shoulder_room>0. and axis.x<shoulder_room:
   # Al recoger la lanza, el nudillo pasa por delante del hombro.
   # Retraer la escápula para no invertir el codo al cruzar el eje.
   axis.x=shoulder_room-.038*tanh((shoulder_room-axis.x)/.038)
  var span:float=maxf(.001,axis.length())
  var fold:float=(span*span+lower_length*lower_length-upper_length*upper_length)/(2.*span*lower_length)
  # Frenar la extensión antes de bloquear el codo bajo la hombrera.
  if absf(fold)>.88: fold=signf(fold)*(.88+.12*tanh((absf(fold)-.88)/.12))
  var line:Vector2=other_grip-second.pivot
  var back_turn:float=line.angle_to(axis)-acos(fold)
  mesh.pin(second,socket-line.rotated(back_turn),back_turn)

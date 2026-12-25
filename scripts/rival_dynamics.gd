extends RefCounted

const Motion=preload("res://scripts/rival_motion.gd")
const Layer=preload("res://scripts/rival_mesh.gd")

# Sólo las bocas descubiertas. Cóndilo y extremo de la mandíbula en la
# celda de reposo. En el Pontífice la parte móvil es la lengua bífida.
const JAWS:={
 0:Vector4(76,21,85,27),1:Vector4(75,30,81,37),2:Vector4(71,23,80,28),
 3:Vector4(83,24,88,31),4:Vector4(78,39,84,49),9:Vector4(60,24,66,30),
 10:Vector4(60,29,65,34),12:Vector4(83,24,88,31),14:Vector4(76,36,82,43),
 18:Vector4(83,24,88,31),20:Vector4(62,12,69,24),22:Vector4(68,18,74,25),
 24:Vector4(64,22,70,29),25:Vector4(73,21,79,29),26:Vector4(67,25,73,33),
 27:Vector4(72,20,77,30),31:Vector4(68,29,73,38),37:Vector4(62,25,69,34),
 40:Vector4(67,35,76,43),42:Vector4(68,30,76,37),53:Vector4(72,22,77,31)}
const EARS:={
 0:Vector4(61,14,24,5),1:Vector4(64,19,51,7),4:Vector4(75,28,69,16),
 27:Vector4(63,15,51,3),42:Vector4(66,22,59,12)}

class Hinge:
 var origin:Vector2
 var links:PackedVector2Array=PackedVector2Array()

 func _init(mesh:Layer,points:PackedVector2Array,span:Vector4)->void:
  origin=mesh.local(Vector2(span.x,span.y))
  var tip:Vector2=mesh.local(Vector2(span.z,span.w))
  var length:float=origin.distance_to(tip)
  var axis:Vector2=origin.direction_to(tip)
  var width:float=clampf(.61*length,.054,.096)
  for i:int in range(points.size()):
   var delta:Vector2=points[i]-origin
   var t:float=delta.dot(axis)/length
   var w:float=smoothstep(-.16,.71,t)*(1.-smoothstep(1.02,1.67,t))
   w*=1.-smoothstep(.29*width,1.22*width,absf(delta.cross(axis)))
   if w>0.: links.append(Vector2(i,w))

 func bend(mesh:Layer,skin:PackedVector2Array,angle:float)->void:
  var at:Vector2=mesh.anchor(skin,origin)
  var turn:=Transform2D(angle,at-at.rotated(angle))
  for link:Vector2 in links:
   var i:int=int(link.x)
   skin[i]=skin[i].lerp(turn*skin[i],link.y)

# Cuello en % de la celda, semiancho del rostro y movilidad. Un yelmo
# sigue al pecho más que un hocico. El murciélago tiene cráneo articulado.
const NECK:Array[Vector4]=[
 Vector4(67,24,32,1.1),Vector4(68,31,26,1.18),Vector4(70,23,19,.9),
 Vector4(69,26,30,.83),Vector4(72,34,25,1.22),Vector4(71,37,22,0.),
 Vector4(68,23,22,.86),Vector4(68,31,14,.91),Vector4(68,27,24,.82),
 Vector4(55,24,27,.73),Vector4(54,22,27,1.),Vector4(58,22,17,.66),
 Vector4(69,26,30,1.12),Vector4(66,36,23,.66),Vector4(70,34,24,1.07),
 Vector4(48,22,18,.74),Vector4(46,23,23,1.17),Vector4(60,26,28,.62),
 Vector4(69,26,30,.97),Vector4(66,25,17,.93),Vector4(57,25,22,1.18),
 Vector4(48,22,18,.6),Vector4(62,23,24,.95),Vector4(68,21,17,.77),
 Vector4(63,24,18,.97),Vector4(70,24,22,1.2),Vector4(64,27,17,.73),
 Vector4(65,23,23,1.24),Vector4(60,26,19,.63),Vector4(68,28,17,.83),
 Vector4(57,31,19,.99),Vector4(64,30,19,1.28),Vector4(59,25,17,.84),
 Vector4(56,24,19,.68),Vector4(62,33,17,1.11),Vector4(57,31,18,.76),
 Vector4(67,36,22,.62),Vector4(59,27,25,1.08),Vector4(57,34,22,.59),
 Vector4(62,28,14,.97),Vector4(65,31,23,1.26),Vector4(58,36,18,.95),
 Vector4(58,30,24,1.12),Vector4(62,29,17,1.04),Vector4(58,35,23,.66),
 Vector4(65,24,18,1.21),Vector4(57,27,19,1.17),Vector4(55,29,21,.57),
 Vector4(65,27,24,.84),Vector4(60,28,14,.91),Vector4(55,32,21,.66),
 Vector4(53,26,17,.77),Vector4(56,29,21,1.04),Vector4(65,24,24,1.07)]

# Inserción y extremo del paño, mechón, cola, pluma o llama. Las alas
# recortadas, el manto del Soberano y el arma se resuelven por separado.
const TRAIL:Array[Vector4]=[
 Vector4(57,25,8,42),Vector4(33,62,2,78),Vector4(55,19,7,33),
 Vector4(72,20,19,6),Vector4(33,50,5,81),Vector4.ZERO,
 Vector4(57,32,6,69),Vector4(64,24,23,37),Vector4(68,23,89,44),
 Vector4(34,54,10,75),Vector4(52,19,11,30),Vector4(36,29,8,75),
 Vector4(72,20,19,6),Vector4(57,29,27,10),Vector4(59,30,14,53),
 Vector4(43,15,32,29),Vector4(45,20,3,44),Vector4(63,25,45,5),
 Vector4(72,20,19,6),Vector4(64,26,42,63),Vector4(41,36,8,92),
 Vector4(43,15,32,29),Vector4(65,26,22,19),Vector4(65,20,31,24),
 Vector4(51,24,6,30),Vector4(57,22,8,43),Vector4(49,25,12,25),
 Vector4(43,50,4,59),Vector4(47,54,43,91),Vector4(46,27,7,65),
 Vector4(45,25,6,54),Vector4(56,19,8,30),Vector4(50,23,11,28),
 Vector4(47,23,6,41),Vector4(61,29,34,24),Vector4(44,34,8,75),
 Vector4.ZERO,Vector4(45,54,7,75),Vector4(47,65,41,95),
 Vector4(61,22,9,37),Vector4(57,24,12,21),Vector4(44,36,8,65),
 Vector4(30,53,4,79),Vector4(51,40,9,77),Vector4(44,25,9,31),
 Vector4(55,25,8,23),Vector4(56,16,30,7),Vector4(37,34,5,81),
 Vector4(48,18,9,59),Vector4(56,21,9,41),Vector4(57,17,43,4),
 Vector4(43,28,8,55),Vector4(48,32,9,42),Vector4(49,31,8,74)]

# Hombro y centro de la mano libre. Se omiten los brazos que ya tienen
# cadena propia, incluidos los agarres a dos manos.
const FREE_HAND:Array[Vector4]=[
 Vector4(55,32,83,63),Vector4(63,37,82,61),Vector4(64,34,87,63),
 Vector4.ZERO,Vector4.ZERO,Vector4.ZERO,
 Vector4(54,32,51,60),Vector4(73,35,78,59),Vector4(45,37,47,63),
 Vector4.ZERO,Vector4.ZERO,Vector4(62,34,72,61),
 Vector4.ZERO,Vector4.ZERO,Vector4.ZERO,
 Vector4.ZERO,Vector4.ZERO,Vector4(77,34,87,57),
 Vector4.ZERO,Vector4(63,32,56,55),Vector4(39,34,42,62),
 Vector4.ZERO,Vector4(32,35,18,66),Vector4(59,30,57,51),
 Vector4(46,28,19,57),Vector4(47,27,30,62),Vector4(42,31,14,60),
 Vector4(48,31,47,59),Vector4(37,25,19,61),Vector4(34,39,34,58),
 Vector4(38,35,42,62),Vector4(44,29,23,64),Vector4(38,34,50,63),
 Vector4(39,35,33,63),Vector4(52,39,47,64),Vector4(39,43,32,61),
 Vector4(42,35,19,61),Vector4(36,32,14,62),Vector4(37,36,22,68),
 Vector4(50,34,50,60),Vector4(49,35,44,66),Vector4.ZERO,
 Vector4(37,28,22,62),Vector4(53,34,33,55),Vector4(43,31,24,65),
 Vector4(50,31,36,62),Vector4(36,41,28,63),Vector4(30,41,20,65),
 Vector4(37,29,35,59),Vector4(49,31,34,56),Vector4(36,30,24,62),
 Vector4(31,35,29,60),Vector4(48,34,28,63),Vector4(38,35,40,60)]

var neck:Vector2
var shoulder:Vector2
var elbow_pivot:Vector2
var train:Vector2
var fold:Vector2
var sway:float
var gaze:float
var swing:float
var length:float
var skin:PackedVector2Array=PackedVector2Array()
var ribs:PackedFloat32Array=PackedFloat32Array()
var face_links:PackedVector2Array=PackedVector2Array()
var hand_links:PackedVector3Array=PackedVector3Array()
var trail_links:PackedVector3Array=PackedVector3Array()
var sleeve_links:PackedVector2Array=PackedVector2Array()
var head:Transform2D
var jaw:Hinge
var ear:Hinge
var tongue:bool
var flick:float
var reach:float=.195
var armed:bool
var turn_shoulder:float=.56
var hem_start:int
var hem_drop:float=.047

func _init(id:int,mesh:Layer,points:PackedVector2Array)->void:
 var skull:Vector4=NECK[id]
 var arm:Vector4=FREE_HAND[id]
 var cape:Vector4=TRAIL[id]
 if JAWS.has(id): jaw=Hinge.new(mesh,points,JAWS[id])
 if EARS.has(id): ear=Hinge.new(mesh,points,EARS[id])
 tongue=id==20
 # El Homúnculo dobla mucho más el tronco. Su cuello tiene que compensarlo.
 if id==Motion.Tactics.HOMUNCULUS or Motion.Repertoire.has(id): reach=.36
 flick=Motion.Gait.BREATH[id]*TAU
 neck=mesh.local(Vector2(skull.x,skull.y))
 shoulder=mesh.local(Vector2(arm.x,arm.y))
 train=mesh.local(Vector2(cape.x,cape.y))
 var hand:Vector2=mesh.local(Vector2(arm.z,arm.w))
 var end:Vector2=mesh.local(Vector2(cape.z,cape.w))
 elbow_pivot=shoulder.lerp(hand,.49)
 fold=train.lerp(end,.48)
 var direction:Vector2=train.direction_to(end)
 length=train.distance_to(end)
 var span:float=shoulder.distance_to(hand)
 var axis:Vector2=shoulder.direction_to(hand)
 var style:Vector4=Motion.Gait.SWAY[id]
 sway=Motion.BODY[id].z
 if id in [24,26,33,37]: sway*=.66
 if id==31: sway*=.4
 if id in [3,12,13,18,22,52]: sway*=.34
 if id in [1,4,17,27,39,42,50]: sway=1.16
 if id==49: sway=.73
 gaze=skull.w
 swing=clampf(style.z*1.35,.09,.22)
 if id in [25,28,36,38,44,48,53]: swing*=.68
 var width:float=skull.z*mesh.size.x*.01
 var radius:float=.13 if id in [25,28,36,38,44,48,53] else .092
 armed=id>=Motion.CryptMotion.Atlas.FIRST
 if id==25: turn_shoulder=.73
 elif id==41: turn_shoulder=.32
 elif id==52: turn_shoulder=-.06
 elif id==53: turn_shoulder=.18
 var ground:bool=armed or id in [6,7,8,20,22]
 if id==22: hem_drop=.092
 var joint:Vector2
 if armed:
  var cuts:Array=Motion.CryptMotion.Atlas.ARMS[id-Motion.CryptMotion.Atlas.FIRST]
  joint=mesh.local(Vector2(cuts[0],cuts[1]))
 # Una sola pasada de enlace. Los vértices del contorno interpolan
 # después en estos mismos triángulos, sin abrir costuras en el cuello.
 skin.resize(points.size())
 hem_start=points.size()
 for i:int in range(points.size()):
  var p:Vector2=points[i]
  var face:float=1.-smoothstep(width*.66,width*1.36,absf(p.x-neck.x-.038))
  face*=1.-smoothstep(-.044,.101,p.y-neck.y)
  var wrist:float=0.
  var fingers:float=0.
  if span>.01:
   var along:float=(p-shoulder).dot(axis)/span
   var across:float=absf((p-shoulder).cross(axis))
   wrist=(1.-smoothstep(radius*.63,radius*2.7,across))*smoothstep(-.22,.39,along)
   wrist*=(1.-smoothstep(1.09,1.84,along))*(1.-face)
   fingers=wrist*smoothstep(.35,.91,along)
  var drape:float=0.
  var tip:float=0.
  if length>.01:
   var along:float=(p-train).dot(direction)/length
   var across:float=absf((p-train).cross(direction))
   drape=smoothstep(-.05,.74,along)*(1.-smoothstep(.097,.36,across))*(1.-face)*(1.-wrist)
   drape*=1.-smoothstep(1.12,1.91,along)
   tip=drape*smoothstep(.41,1.,along)
  var rib:float=smoothstep(.31,.77,-p.y)
  if armed:
   var sleeve:float=(1.-smoothstep(.028,.249,p.distance_to(joint)))*(1.-face)
   if sleeve>0.: sleeve_links.append(Vector2(i,sleeve))
   wrist*=1.-sleeve
   fingers*=1.-sleeve
  # Cada hueso recorre sólo sus vértices. La cabeza recibe el aliento
  # de su propia transformación, sin sumar dos veces el del pecho.
  ribs.append(rib*(1.-face))
  if face>0.: face_links.append(Vector2(i,face))
  if wrist>0.: hand_links.append(Vector3(i,wrist-fingers,fingers))
  if drape>0.: trail_links.append(Vector3(i,drape-tip,tip))
  if ground and p.y>-.51: hem_start=mini(hem_start,i)

func pose(mesh:Layer,base:PackedVector2Array,m:Motion)->void:
 var breath:float=m.vital.x
 var lag:float=m.vital.y
 var attack:float=m.stroke.x+m.stroke.y
 var step:float=m.weight*(1.+.32*m.run)
 var walk:float=cos(m.gait-.61)*step
 var drag:float=sin(m.gait-1.11)*step
 var calm:float=1.-.72*attack-.61*m.effort.y
 var rise:float=-.011*breath*calm
 var torso:=Vector2(.004*lag*calm,rise)
 # Los ojos estabilizan el horizonte. El cuello cede en el impacto
 # y recupera la línea de visión antes de que se asiente el pelo.
 var pitch:float=.72*m.detail.x-.118*m.vital.z+.026*(lag-breath)*calm
 pitch+=.019*drag+.043*m.effort.y-.052*m.effort.x-.07*m.pivot
 pitch=reach*tanh(pitch/reach)
 var at:Vector2=mesh.anchor(base,neck)
 head=Transform2D(pitch*gaze,at+torso-at.rotated(pitch*gaze))
 var arm:float=-swing*walk+.053*lag*calm-.19*m.body.z
 arm+=.25*m.balance.x if armed else .15*m.effort.w
 arm+=-.18*m.effort.z+.11*m.effort.y+.14*m.pivot
 arm=.144*tanh(arm/.144)
 var elbow:float=.063*drag+.027*(breath-lag)-.13*m.effort.z
 elbow+=.12*m.balance.y if armed else .068*m.effort.w
 elbow=.083*tanh(elbow/.083)
 var root:Vector2=mesh.anchor(base,shoulder)
 var upper:=Transform2D(arm,root-root.rotated(arm))
 var joint:Vector2=mesh.anchor(base,elbow_pivot)
 var lower:=Transform2D(arm+elbow,upper*joint-joint.rotated(arm+elbow))
 # Dos tramos de oscilación. La punta conserva la dirección de salida
 # del impulso cuando el broche ya ha frenado.
 var spin:float=sway*(.068*lag*calm+.091*drag+.10*m.weight-.73*m.detail.y)
 spin+=sway*(.17*m.stroke.y-.073*m.stroke.x-.13*m.effort.y)
 var end:float=sway*(.069*(lag-breath)+.081*step*cos(m.gait-1.46)-.11*m.effort.w)
 var limit:float=.061/maxf(.32,length)
 spin=limit*tanh(spin/limit)
 end=.09*tanh(end/.09)
 at=mesh.anchor(base,train)
 var cloth:=Transform2D(spin,at-at.rotated(spin))
 var crease:Vector2=mesh.anchor(base,fold)
 var hem:=Transform2D(spin+end,cloth*crease-crease.rotated(spin+end))
 for i:int in range(base.size()):
  skin[i]=base[i]+torso*ribs[i]
 for link:Vector2 in face_links:
  var i:int=int(link.x)
  var v:Vector2=base[i]
  skin[i]+=(head*v-v)*link.y
 for link:Vector3 in hand_links:
  var i:int=int(link.x)
  var v:Vector2=base[i]
  skin[i]+=(upper*v-v)*link.y+(lower*v-v)*link.z
 for link:Vector3 in trail_links:
  var i:int=int(link.x)
  var v:Vector2=base[i]
  skin[i]+=(cloth*v-v)*link.y+(hem*v-v)*link.z
 if armed:
  # El codo describe un arco bajo la hombrera. La manga y el arranque
  # del antebrazo comparten la misma inserción en la malla.
  var angle:float=deg_to_rad(m.articulation.x)+.134*walk+.115*m.effort.z
  angle=lerpf(angle,turn_shoulder,m.tuck)
  var bone:=Vector2(.046,.108)
  var shift:Vector2=bone.rotated(angle)-bone
  for link:Vector2 in sleeve_links:
   skin[int(link.x)]+=shift*link.y
 if jaw!=null:
  # El hocico se abre al tomar aire y los dientes se cierran al
  # alcanzar la presa. El cuello sigue mirando al mismo punto.
  var gape:float=.073*breath+.046*drag+.18*m.effort.w+.11*m.effort.y-.12*m.stroke.y
  if tongue: gape+=.093*sin(m.seconds*flick*4.)
  var limit_jaw:float=.155 if gape<0. else .23
  jaw.bend(mesh,skin,limit_jaw*tanh(gape/limit_jaw))
 if ear!=null:
  var listen:float=sin(PI*smoothstep(.28,.47,fposmod(m.seconds*flick/TAU,1.)))
  var fold_back:float=.08*step+.094*m.effort.y+.078*m.stroke.y
  ear.bend(mesh,skin,.13*listen+.049*lag-fold_back)
 # El borde de la tela se recoge al rozar el suelo. La pendiente
 # conserva su signo y el pie, en otra capa, sigue clavado al apoyo.
 for i:int in range(hem_start,base.size()):
  var gap:float=skin[i].y+hem_drop
  if gap>0.: skin[i].y-=.79*(gap-hem_drop*tanh(gap/hem_drop))

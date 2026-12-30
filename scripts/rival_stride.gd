extends "res://scripts/rival_mesh.gd"

# La hoja o la mano a menudo corta la pierna en la ilustración de reposo.
# Muestrear la misma criatura en la celda con la pierna completa a la vista.
# Celda, altura de cadera, separación de caderas, apoyos en reposo (%).
const Weapons=preload("res://scripts/rival_weapons.gd")
var weapons:Weapons
const Axe=preload("res://scripts/rival_axe.gd")
var axe:Axe
const Scythe=preload("res://scripts/rival_scythe.gd")
var scythe:Scythe
const Oracle=preload("res://scripts/rival_oracle.gd")
var oracle:Oracle
const Crypt=preload("res://scripts/crypt_atlas.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Appendages=preload("res://scripts/rival_appendages.gd")
const Sleeve=preload("res://scripts/rival_sleeve.gd")
var appendages:Appendages
const Talons=preload("res://scripts/homunculus_talons.gd")
# Dedos articulados del Homúnculo, de la mano cercana y de la del fondo.
var core_socket:Vector2
var near_talons:Talons
var far_talons:Talons
var striking_arm:Part
var gauntlet:Part
var free_arm:Part
var free_hand:Part
var short_sleeve:Part
var fingers:Array[Part]=[]
var stock:Vector2
var focus:Vector2
# Punto de apoyo del extremo más bajo al cerrar el arco.
const EDGE:={31:Vector2(96,65),41:Vector2(3.2,92),48:Vector2(99,43),50:Vector2(100,47)}
var edge_lip:Vector2
const SHARED:={12:3,18:3,21:15}
const STANCE:={
 0:[2,.395,.035,14,63], 1:[1,.397,.05,25,67], 2:[1,.41,.031,21,65],
 3:[2,.468,.025,14,50], 4:[2,.493,.033,20,56], 6:[0,.31,.033,36,68],
 7:[0,.30,.029,46,74], 8:[2,.33,.041,38,70], 9:[4,.405,.045,12,50],
 10:[1,.397,.058,13,57], 11:[1,.415,.041,27,62], 13:[2,.41,.057,29,61],
 14:[2,.435,.047,17,55], 15:[0,.438,.04,35,55], 16:[1,.415,.041,31,54],
 17:[0,.445,.051,43,74], 20:[2,.342,.032,41,66], 22:[1,.4,.052,18,65]}
# Coordenadas en % de la celda indicada. Cadera, rodilla, tobillo, planta y
# silueta. Se conservan las grebas, vendas, escamas, uñas y sombras del atlas.
const LEGS:={
 0:[34,59,25,72,14,87,14,99, 0,100,0,87,9,80,14,79,20,68,31,58,42,59,37,71,29,75,25,81,20,87,31,97,30,100],
 1:[64,71,75,76,71,91,72,98, 62,100,64,87,68,80,61,79,61,65,66,65,77,70,82,74,78,83,74,88,84,94,91,100],
 2:[57,65,70,73,74,92,75,99, 68,100,69,90,64,76,53,70,54,60,67,65,73,68,77,79,80,89,99,95,99,100],
 3:[46,55,64,65,72,88,75,98, 65,100,65,89,59,81,55,77,57,67,41,62,41,53,45,49,60,55,69,62,70,74,75,84,84,90,100,92,100,100],
 4:[47,62,58,62,64,88,68,98, 56,100,56,86,52,80,51,70,43,70,43,58,48,51,59,53,64,58,66,73,71,84,81,88,83,100],
 6:[65,74,68,87,68,94,69,99, 60,100,60,91,62,71,69,69,74,84,75,92,91,97,91,100],
 7:[45,78,45,85,45,94,46,99, 39,100,40,87,42,79,45,76,47,78,48,83,48,86,49,89,50,95,55,98,55,100],
 8:[65,70,67,80,69,92,70,99, 62,100,62,90,59,80,61,67,66,67,69,74,71,84,74,91,81,96,81,100],
 9:[68,68,82,72,76,88,80,99, 62,74,63,65,68,61,83,63,95,71,81,84,82,88,100,96,100,100,65,100,67,89,65,84,67,79,71,76,62,76],
 10:[73,62,79,71,81,89,83,98, 71,100,72,90,69,82,69,73,69,58,77,57,87,67,88,78,87,86,100,94,100,100],
 11:[72,63,84,69,82,90,83,98, 71,100,76,91,73,78,75,74,69,72,70,57,81,60,91,66,90,78,88,87,100,96,100,100],
 13:[44,66,55,70,56,88,58,98, 49,100,49,89,47,83,47,77,41,75,40,70,42,58,49,58,61,64,62,76,67,86,74,91,74,100],
 14:[46,64,55,68,58,87,63,99, 52,100,50,91,50,84,50,74,41,73,44,59,52,60,58,62,61,68,59,78,61,82,69,86,75,100],
 15:[54,56,55,70,55,90,55,99, 48,100,48,90,49,85,49,70,50,59,52,54,59,53,61,67,62,74,60,82,60,89,69,98,69,100],
 16:[55,62,65,72,65,89,66,99, 58,100,58,92,60,88,57,81,57,74,53,72,53,57,62,61,72,65,69,80,71,88,86,96,86,100],
 17:[70,60,75,73,72,90,74,98, 62,100,66,90,68,80,66,75,65,58,75,56,80,61,83,70,79,81,78,87,94,94,94,100],
 20:[60,69,62,79,62,90,63,99, 57.8,100,59.15,89,55,79,56,68,63,66,65,73,66,87,71,95,71,100],
 22:[56,66,68,73,67,89,69,99, 57,100,60,91,58,81,60,77,62,75.1,58,74.6,54.7,73.7,53.1,71.5,52.7,65.6,53.7,62.2,56.9,60.9,62.6,61.7,74,69,73,83,75,89,89,93,93,100]}
# Borde inferior del torso, independiente de las piezas que se mueven.
# Se elimina la rodilla dibujada incluso cuando queda detrás de un arma.
const HEMS:={
 3:[0,31,24,30,29,28,37,26,46,27,46,32,42,36,36,39,36,43,41,47,46,43,51,40,60,38,69,36,100,36],
 4:[0,36,28,39,26,46,20,57,24,67,29,58,32,53,35,51,38,53,41,59,40,71,33,86,44,79,42,86,48,79,48,65,43,59,41,51,43,44,49,35,55,30,62,34,61,41,57,45,62,54,67,59,73,58,77,54,81,52,100,51],
 6:[0,100,21,96,29,91,36,89,43,86,51,95,60,92,66,95,73,91,86,91,82,60,80,54,84,50,89,48,100,50],
 8:[0,100,17,98,31,95,40,93,51,96,57,99,68,95,77,95,95,100,78,87,74,61,78,54,82,50,100,52,100,47,78,46,78,36,75,29,80,29,81,21,90,4],
 20:[0,98,18,98,27,98,36,93,43,97,51,92,55,87,58,91,62,87,66,94,69,98,72,100,70,78,73,52,73,44,74,26,74,13,100,12],
 7:[0,66,9,65,12,70,18,71,20,66,21,71,26,71,27,63,31,63,35,64,37,63,38,72,28,81,13,98,31,100,38,91,42,85,51,79,50,86,56,90,59,84,63,92,66,88,69,80,72,87,75,86,
  74,75,65,71.8,61,69.6,54,68,47,64.4,40,66,39,59,42,53,42,45,46,41,51,35,55,31,59,30,62,32,61,35,58,39,
  57,42,54,47,49,54,48,61.4,54,61.8,62,61.8,65,66.4,76,71.6,83,67,84,57,100,59],
 9:[0,26,13,29,23,27,29,32,30,39,25,42,37,46,46,43,55,40,63,34,100,34],
 13:[0,39,20,37,26,42,28,48,30,56,34,61,37,65,41,67,48,63,50,58,51,68,46,87,53,80,59,61,59,51,64,53,72,57,79,50,80,44,100,44],
 14:[0,83,8,77,16,69,23,62,26,51,37,48,42,43,48,40,50,46,56,46,60,52,65,55,70,53,79,51,100,51],
 22:[0,30,14,30,18,35,22,42,30,40,28,53,26,57,31,59,34,65,41,61,47,68,40,91,51,87,55,91,59,73,59,61,66,59,70,56,77,53,82,53,90,54,100,64]}

# El hombro mueve el codo antes de extender la muñeca. Con un codo
# fijo, el puño se quedaba bajo la barbilla incluso al final del golpe.
const SHOULDERS:={
 0:[38,31, 8,43,17,35,27,32,32,28,44,28,43,34,27,39,23,45,17,48,11,45],
 1:[50,36, 36,49,42,42,46,33,50,31,55,34,55,38,47,45,48,53,42,56,39,54],
 2:[50,27, 24,39,43,29,47,24,52,24,56,29,35,40,31,45,27,47,22,44],
 3:[43,27, 16,40,22,36,29,30,34,25,38,22,44,21,49,23,51,29,46,31,39,37,29,41,27,44,22,45,18,43],
 4:[57,34, 41,49,45,43,49,36,54,29,60,26,64,30,63,37,54,47,54,53,51,56,47,55,43,52],
 11:[39,28, 27,39,33,29,38,26,46,29,41,39,42,43,33,46,28,42],
 14:[46,40, 25,53,39,41,45,36,51,39,49,45,38,55,37,61,30,62,24,58],
 17:[41,34, 23,46,33,38,36,33,46,36,40,44,36,50,28,50]}
# Tela, pelo o armadura que queda a la vista al separar el brazo.
# Destino, escala y recorte de la misma prenda en la celda original.
const UNDERARM:={
 0:[33,39,1.23, 43,43, 35,41,46,34,51,43,49,50,37,49],
 1:[43,50,1.65, 53,50, 47,47,56,41,61,44,58,56,51,61,46,55],
 2:[39,36,1.34, 38,24, 28,25,40,18,44,17,49,22,40,30,30,35],
 3:[37,34,1.49, 45,39, 36,40,41,35,47,32,55,34,50,40,46,43,43,48,40,47,37,44],
 4:[45,45,1.0, 40,46, 31,44,34,34,39,31,47,34,54,39,54,45,48,47,44,51,44,61,42,71,40,65,38,83,36,75,31,87,33,64,35,60,34,53],
 11:[35,43,1.57, 48,39, 42,38,47,32,54,34,55,46,45,49,41,45],
 14:[38,51,1.11, 39,53, 29,46,34,39,39,34,50,36,54,39,53,46,46,52,44,58,41,67,40,64,35,76,34,70,30,74,32,67,23,71,29,60,31,56,33,52,30,54],
 17:[39,45,1.45, 54,40, 48,38,53,33,59,35,63,41,55,47,50,45]}
var upper_arm:Part
var shoulder_turn:Vector4

# Codo y muñeca en la ilustración de reposo. El antebrazo pasa por
# delante de las dos piernas. Los dedos siguen la muñeca con retraso.
const CLAWS:={
 3:[23,42,32,62, 10,39,16,42,17,39,20,38,25,37,28,38,29,41,31,45,31,52,36,58,41,64,41,69,43,72,42,78,38,85,35,85,37,79,33,85,30,86,31,81,27,85,25,86,27,79,27,75,25,71,24,60,24,55,14,52,9,49],
 4:[48,52,61,74, 43,48,47,50,46,47,50,50,52,49,55,54,58,62,61,69,64,74,68,77,73,78,75,81,77,86,78,92,77,98,76,100,61,100,62,95,61,91,59,86,56,82,55,75,54,70,48,60,45,57,47,57,43,53],
 14:[32,58,40,75, 22,55,27,51,33,54,39,65,47,70,50,79,49,96,27,96,30,84,33,74,30,69,27,67,27,63,24,61],
 22:[79,50,84,61, 69,47,74,41,84,43,95,56,98,67,95,82,77,82,70,76,71,66,69,60,74,54]}
# El antebrazo libre y el báculo se mueven por delante del manto.
const CAST:={
 6:[84,50, 79,54,83,47,90,49,100,54,100,72,84,72,81,62],
 8:[78,54, 74,56,75,52,80,49,100,53,100,77,83,76,80,65],
 20:[77,48, 72,51,73,42,74,37,74,14,100,14,100,100,72,100,71,88,74,59]}
# La garra del fondo acompaña el descenso del pecho sin hundirse en el suelo.
const FAR_CLAWS:={
 3:[60,37, 54,36,63,34,73,43,86,52,96,88,60,90,64,78,67,62,66,56,52,49,49,43],
 4:[68,53, 59,47,62,44,71,43,77,52,83,60,100,72,100,100,80,100,76,72,72,67,69,66,67,62,64,55],
 14:[66,53, 58,50,61,45,67,44,73,53,91,62,100,71,100,94,69,93,71,72,59,62]}
var far_claw:Part
var casting:Part
var lining:Part
# Faldón del Homúnculo. Comparte la cintura con el forro, pero cuelga libre.
var loincloth:Part
var elbow:Vector2
var wrist:Vector2
var arm_start:int
var claw_start:int
var claw_swing:=0.
# Puntas de las tres uñas visibles en la celda de reposo del lobo (%).
const WOLF_TIPS:=[Vector2(62.5,97.),Vector2(68.5,99.3),Vector2(74.2,98.5)]
# Dorso de la mano del fondo del Homúnculo y su ojo, en la misma celda.
const FAR_KNUCKLE:=Vector2(83.6,73.)
const HOMUNCULUS_EYE:=Vector2(87.,20.3)
const FLOOR_GAP:=.012
# Uña más baja de la zarpa del fondo del lobo, en la misma celda.
const WOLF_FAR_TIP:=Vector2(91.,97.)
var claw_pose:Transform2D

# Los mantos se dibujan detrás de ambas piernas. El hacha, las puntas de
# cristal y la cadena se interponen entre las rodillas y el torso.
const TRAINS:={
 15:[35,37, 0,35,20,27,32,22,37,24,36,39,39,46,34,56,35,67,30,87,27,100,0,100],
 16:[32,30, 0,36,22,15,37,14,42,19,35,28,30,36,26,47,19,57,9,65,6,77,0,77]}
const HELD:={
 13:[[28,51, 0,41,20,37,26,42,30,47,36,48,37,56,35,64,39,68,40,74,37,81,29,84,20,86,10,86,0,80],
     [73,54, 64,50,69,47,75,46,82,52,100,50,100,89,80,89,71,85,69,81,69,70,64,63]],
 17:[[25,61, 19,59,28,59,28,63,23,71,17,71,16,63]]}
# Longitud que queda en reserva al extender la rodilla. La armadura
# cubre una pierna más recta que la pata de una bestia agazapada.
const RESERVE:={9:.054,13:.044,15:.026,16:.035,17:.038,21:.022}
# Desfase del paso, anticipación de la rodilla y giro de la punta del pie.
const ROLL:={
 0:Vector3(.028,-.021,.87),1:Vector3(.047,-.021,.91),2:Vector3(-.043,.021,.78),
 3:Vector3(.04,-.042,.8),4:Vector3(.061,-.036,1.04),6:Vector3(-.023,.01,.58),
 7:Vector3(.023,-.01,.36),8:Vector3(-.016,.01,.41),
 9:Vector3(.048,-.046,.65),13:Vector3(.061,-.052,.44),
 10:Vector3(.051,-.032,.62),11:Vector3(.046,-.034,.63),12:Vector3(.058,-.03,.96),
 14:Vector3(-.055,.022,1.04),18:Vector3(-.056,.017,.89),
 15:Vector3(-.052,.016,.79),16:Vector3(-.072,.043,1.04),
 17:Vector3(.038,-.039,.62),20:Vector3(.018,-.015,.38),21:Vector3(-.032,.023,.55),
 22:Vector3(.058,-.03,.82)}
var rival:int
var train:Part
var tabard:Part
var held:Array[Part]=[]
var roll:Vector3

class Boot:
 var sole:Vector2
 var knee:Vector2
 var upper:Vector2
 var start:int
 var count:int
 var joint:Vector2
 var hip:Vector2
 var rest:Vector2
 var contact:Vector2
 var root:Vector2
 var ankle:Vector2
 var hinge:Vector2
 var thigh_start:int
 var shin_start:int
 var shin_end:int
 var toe:float
 var heel:float
 var thigh:float
 var calf:float

var boots:Array[Boot]=[]
var ink:=PackedColorArray()

static func pose_index(id:int)->int:
 var kind:int=SHARED.get(id,id)
 return STANCE[kind][0] if STANCE.has(kind) else -1

# El borde de la celda puede incluir margen transparente bajo la suela.
# Buscar una fila de tinta continua dentro del recorte, una vez por malla.
static func ground_line(mask:BitMap,rect:Rect2,cut:PackedVector2Array,guess:float)->float:
 var low:=Vector2.ONE*100.
 var high:=Vector2.ZERO
 for point:Vector2 in cut:
  low=low.min(point)
  high=high.max(point)
 var start:=Vector2i(rect.position+low*rect.size*.01)
 var end:=Vector2i(rect.position+high*rect.size*.01)
 var top:int=maxi(start.y,int(rect.position.y+rect.size.y*(guess-7.)*.01))
 for y:int in range(end.y-1,top-1,-1):
  var painted:=0
  for x:int in range(start.x,end.x):
   var p:Vector2=(Vector2(x+.5,y+.5)-rect.position)*100./rect.size
   if mask.get_bit(x,y) and Geometry2D.is_point_in_polygon(p,cut):
    painted+=1
    if painted>=3: return (y+1.-rect.position.y)*100./rect.size.y
   else: painted=0
 return guess

func _init(id:int,src:Rect2,pivot:Vector2,height:float,tex:Texture2D,cols:int,rows:int,limb:Rect2,mask:BitMap)->void:
 super(src,pivot,height,tex,cols,rows)
 var kind:int=SHARED.get(id,id)
 rival=id
 roll=ROLL.get(id,Vector3.ZERO)
 if TRAINS.has(kind): train=part(TRAINS[kind])
 var n:int=id-Crypt.FIRST
 if n>=0:
  var grip:Vector4=Motion.CryptMotion.GRIP[n]
  var lead:float=grip.w-.87
  roll=Vector3(.079*lead,-.047*lead,.91-.29*lead)
  if id in [36,38,44,48]: roll.z=.41
 if id in [1,4,7,8,25,27,34,40,41,43,45,46,47,52]: appendages=Appendages.new(id,self)
 if Weapons.OPEN_HAND.has(id): cut_hand(Weapons.OPEN_HAND[id])
 var stance:Array=Crypt.STANCE[n] if n>=0 else STANCE[kind]
 var row:Array=Crypt.LEGS[n] if n>=0 else LEGS[kind]
 var cut:=PackedVector2Array()
 for i:int in range(8,row.size(),2): cut.append(Vector2(row[i],row[i+1]))
 var hip:=Vector2(row[0],row[1])
 var knee:=Vector2(row[2],row[3])
 var ankle:=Vector2(row[4],row[5])
 var sole:=Vector2(row[6],row[7])
 sole.y=ground_line(mask,limb,cut,sole.y)
 var home:Vector2=origin
 var extent:Vector2=size
 var h:float=stance[1]
 # Escala fija de la pierna completa, incluida la holgura al doblar la
 # rodilla. La velocidad y la fase nunca intervienen en esta calibración.
 cell=limb
 var length:float=((hip-knee)*limb.size).length()+((knee-ankle)*limb.size).length()+(sole.y-ankle.y)*limb.size.y
 var slack:float=.071 if kind in [0,1,3,4,14] else .057
 slack=.098 if n>=0 else RESERVE.get(id,slack)
 size=limb.size*((h+slack)*100./length)
 origin=-sole*size*.01
 # Ajustar el solape al ancho de cada rodilla y tobillo.
 var knee_caps:=Vector2(.049,.032) if kind==3 or kind==14 else Vector2(.063,.058)
 if kind==7: knee_caps=Vector2(.042,.039)
 var ankle_caps:=Vector2(.029,.024) if kind==3 else Vector2(.041,.039)
 boots.resize(2)
 # Pintar del fondo al frente y proyectar la misma geometría en la sombra.
 for side:int in [1,0]:
  var boot:=Boot.new()
  boots[side]=boot
  boot.upper=local(hip)
  boot.knee=local(knee)
  boot.ankle=local(ankle)
  boot.sole=local(sole)
  boot.rest=Vector2(home.x+extent.x*stance[3+side]*.01,0.)
  # La V5 abre los pies desde el apoyo, también al frenar y girar.
  if rival==Motion.Repertoire.THIEF: boot.rest.x+=.128 if side==1 else -.142
  # El faldón del Porteador ya separa los tobillos 0,192 alturas por lado.
  # Compensarlo en reposo, antes de fijar la planta en el mundo.
  if rival==Motion.Tactics.PORTER: boot.rest.x=.0726 if side==1 else -.05865
  if rival==Motion.Tactics.ACOLYTE: boot.rest.x=.116 if side==1 else -.158
  # La Hiladora abre la guardia al frenar. En carrera los pies se relevan
  # a ambos lados de la cadera sin arrastrar esa separación fija.
  if rival==Motion.Tactics.SPINNER: boot.rest.x=.25 if side==1 else -.19
  boot.root=Vector2(stance[2]*(2*side-1),-h)
  if kind==4: boot.root.x-=.034
  if kind==13: boot.root.x+=.016
  boot.calf=boot.ankle.distance_to(boot.knee)
  boot.thigh=boot.upper.distance_to(boot.knee)
  var bisector:Vector2=(boot.upper.direction_to(boot.knee)+boot.knee.direction_to(boot.ankle)).normalized()
  boot.thigh_start=points.size()
  segment(cut,joint_cap(knee,1.,knee_caps.x,bisector))
  boot.shin_start=points.size()
  if id==46:
   # Al recoger la pata, el reverso del pantalón queda a la vista.
   # El bordado pertenece a la estola, por delante de las dos piernas.
   Sleeve.fabric(self,boot.thigh_start,boot.shin_start,local(Vector2(66,72)),Vector2(76.4,72.7),Vector2(.33,.37))
  var shin_cap:=joint_cap(ankle,1.,ankle_caps.x)
  if id==40:
   # La membrana nace del gemelo. Su punta no sigue la rotación del pie.
   shin_cap[1]=Vector2(56,94)
   shin_cap.insert(2,Vector2(70,93.6))
  if kind in [4,13,36,38,44,48,50]:
   # El empeine sube por delante del tobillo. La punta pertenece
   # sólo a la planta y no debe girar también con la espinilla.
   shin_cap[-2]=ankle+Vector2(6.,-2.)
   if kind in [36,38,44,48]:
    shin_cap[1]=ankle+Vector2(-7.,-1.)
  for piece:PackedVector2Array in Geometry2D.intersect_polygons(cut,joint_cap(knee,-1.,knee_caps.y,bisector)):
   segment(piece,shin_cap)
  boot.shin_end=points.size()
  boot.start=points.size()
  if Crypt.INSTEP.has(id):
   var rim:Array=Crypt.INSTEP[id]
   var shoe:=PackedVector2Array()
   for j:int in range(0,rim.size(),2): shoe.append(Vector2(rim[j],rim[j+1]))
   shoe.append(Vector2(100,100))
   shoe.append(Vector2(0,100))
   segment(cut,shoe)
  else: segment(cut,joint_cap(ankle,-1.,ankle_caps.y))
  boot.count=points.size()-boot.start
  for j:int in range(boot.start,boot.start+boot.count):
   boot.toe=maxf(boot.toe,points[j].x-boot.sole.x)
   boot.heel=maxf(boot.heel,boot.sole.x-points[j].x)
 cell=src
 origin=home
 size=extent
 if id==9:
  axe=Axe.new()
  axe.build(self,limb)
  tabard=axe.belt
  held.append(axe.shaft)
 if id==Motion.Tactics.HOMUNCULUS:
  far_talons=Talons.new(Talons.Grip.Hand.FAR,self)
  far_claw=Part.new()
  far_claw.pivot=local(Vector2(FAR_CLAWS[kind][0],FAR_CLAWS[kind][1]))
  far_claw.start=points.size()
  var outline:=PackedVector2Array()
  for i:int in range(2,FAR_CLAWS[kind].size(),2): outline.append(Vector2(FAR_CLAWS[kind][i],FAR_CLAWS[kind][i+1]))
  far_talons.cut(self,[outline])
  far_claw.end=points.size()
 elif FAR_CLAWS.has(kind): far_claw=part(FAR_CLAWS[kind])
 if UNDERARM.has(kind):
  var cover:Array=UNDERARM[kind]
  var target:Vector2=local(Vector2(cover[0],cover[1]))
  if kind==4 or kind==14:
   cell=limb
   size=limb.size/height
  lining=part(cover.slice(3))
  cell=src
  size=extent
  for i:int in range(lining.start,lining.end):
   points[i]=target+(points[i]-lining.pivot)*cover[2]
  lining.pivot=target
  if kind==3:
   # En reposo el brazo tapa la cintura. El mismo cinturón queda libre
   # en la zancada y se puede unir al forro que ya sigue el torso.
   var waist:Vector2=local(Vector2(35,45))
   cell=limb
   size=limb.size/height
   var belt:Part=part([39,45, 37,39,42,32,50,31,53,35,56,38,49,42,49,49,45,54,41,57,38,63,36,59,31,66,30,64,24,71,23,65,24,56,28,52,29,48,31,44,34,43,33,42])
   for i:int in range(belt.start,belt.end): points[i]=waist+points[i]-belt.pivot
   lining.end=belt.end
   if id==Motion.Tactics.HOMUNCULUS:
    belt.pivot=waist
    loincloth=belt
   cell=src
   size=extent
 if id==7: scythe=Scythe.new(self)
 var foreground:int=axe.foreground if axe!=null else -1
 if id==13:
  # El puño de primer plano pasa por delante del muslo al descargar.
  held.append(part(HELD[id][1]))
  foreground=indices.size()
  held.push_front(part(HELD[id][0]))
 elif id==17: held.append(part(HELD[id][0]))
 if id==28:
  # El costado del Carcelero queda oculto tras los dedos en reposo.
  # Prolongar el mismo pliegue a rayas hasta la cadera de atrás.
  lining=part([39,55,33,49,39,48,44,53,47,64,45,81,39,89,35,83,29,89,32,74,34,65])
  var seam:Vector2=local(Vector2(31,55))
  for j:int in range(lining.start,lining.end):
   points[j]=seam+(points[j]-lining.pivot).rotated(.23)
  lining.pivot=seam
 var torso_start:int=indices.size()
 var hem:=PackedVector2Array([Vector2.ZERO])
 var edge:Array=Crypt.HEMS[n] if n>=0 else Weapons.HEMS[id] if Weapons.HEMS.has(id) else HEMS[kind]
 for i:int in range(0,edge.size(),2): hem.append(Vector2(edge[i],edge[i+1]))
 hem.append(Vector2(100,0))
 cut_body(hem,Rect2(0,0,100,100) if n>=0 or id==8 else Rect2(0,12,100,88) if train!=null or axe!=null or id==20 or kind==3 else Rect2(0,31,100,69))
 if foreground>=0:
  indices=indices.slice(0,foreground)+indices.slice(torso_start)+indices.slice(foreground,torso_start)
 if Sleeve.CUTS.has(id):
  if Sleeve.FOLDS.has(id): lining=Sleeve.lining(self,id)
  if id==32:
   short_sleeve=part([38.2,36.3, 34.2,36,36.4,34.9,40.5,35.8,43.6,38.5,43.4,44.7,41.1,43.5,40.5,47.9,36.1,49.1,32.4,46.6,31.6,42.4])
   stock=local(Vector2(68.7,51.3))
  cut_hand(Sleeve.CUTS[id])
  if id==32:
   for finger:Array in Sleeve.FINGERS: fingers.append(part(finger))
 if scythe!=null: scythe.build(self)
 if CAST.has(id):
  casting=part(CAST[id])
  posed.resize(points.size())
  if id==Oracle.ID: oracle=Oracle.new(self)
 if SHOULDERS.has(kind):
  upper_arm=part(SHOULDERS[kind])
  # El hombro acompaña la carga antes de que el antebrazo se pliegue sobre sí mismo.
  shoulder_turn=Vector4(-.46,-1.75,-.38,.2)
  if kind==1: shoulder_turn.x=-.62
  elif kind==3: shoulder_turn.x=-.98
  elif kind==14: shoulder_turn.x=-.57
  elif kind==4: shoulder_turn=Vector4(-.85,-1.59,-.16,.19)
  elif kind==11: shoulder_turn=Vector4(-.13,-1.26,-.32,.19)
  elif kind==17: shoulder_turn=Vector4(-.57,-1.66,-.16,.14)
 if Weapons.HEMS.has(id):
  weapons=Weapons.new()
  weapons.build(self,id,held[0] if id==17 else null)
 if CLAWS.has(kind):
  var arm:Array=CLAWS[kind]
  elbow=local(Vector2(arm[0],arm[1]))
  var hinge:=Vector2(arm[2],arm[3])
  wrist=local(hinge)
  claw_swing=.31 if kind==3 else (.15 if kind==22 else .21)
  cut.clear()
  for i:int in range(4,arm.size(),2): cut.append(Vector2(arm[i],arm[i+1]))
  arm_start=points.size()
  segment(cut,joint_cap(hinge,1.,.049))
  claw_start=points.size()
  if id==Motion.Tactics.HOMUNCULUS:
   near_talons=Talons.new(Talons.Grip.Hand.NEAR,self)
   near_talons.cut(self,Geometry2D.intersect_polygons(cut,joint_cap(hinge,-1.,.041)))
  else: segment(cut,joint_cap(hinge,-1.,.041))
  posed.resize(points.size())
 if n>=0:
  focus=local((Crypt.FOCUS[n]-src.position)/src.size*100.)
  var arm:Array=Crypt.ARMS[n]
  if id==41: appendages.sleeve(self)
  if id==47: appendages.clock_face(self)
  if Crypt.FREE_ARMS.has(id): cut_hand(Crypt.FREE_ARMS[id])
  var first:int=indices.size()
  striking_arm=part(arm.slice(0,2)+arm[4])
  gauntlet=part(arm.slice(2,4)+arm[5])
  if EDGE.has(id): edge_lip=local(EDGE[id])-gauntlet.pivot
  # El brazo del fondo pasa por detrás de la cara al cargar el arma.
  # El asta del Prior pasa por delante de la cintura y de ambas mangas.
  if id!=41:
   indices=indices.slice(0,torso_start)+indices.slice(first)+indices.slice(torso_start,first)
  posed.resize(points.size())
 ink.resize(points.size())

func cut_hand(free:Array)->void:
 free_arm=part(free.slice(0,2)+free[4])
 free_hand=part(free.slice(2,4)+free[5])

func segment(cut:PackedVector2Array,clip:PackedVector2Array)->void:
 for piece:PackedVector2Array in Geometry2D.intersect_polygons(cut,clip):
  polygon(piece)

# El solape redondeado gira bajo la articulación y oculta la costura.
func joint_cap(center:Vector2,side:float,radius:float,axis:=Vector2.DOWN)->PackedVector2Array:
 # La bisectriz separa las dos piezas también en las zancadas casi
 # horizontales del lobo. Trabajar en espacio local antes de pasar a UV.
 var n:Vector2=axis.orthogonal()
 var along:Vector2=axis*side*100./size
 var across:Vector2=n*100./size
 var rim:=PackedVector2Array([center-3.*(across+along),center-3.*across])
 for i:int in range(-4,5):
  var a:float=i*PI/8.
  rim.append(center+(1.48*across*sin(a)+along*cos(a))*radius)
 rim.append(center+3.*across)
 rim.append(center+3.*(across-along))
 return rim

# Recoger primero el talón al salir y presentar el talón al entrar.
# Sólo cambia la trayectoria en el aire. El pie plantado sigue en el
# mismo punto del mundo, también cuando el enemigo va marcha atrás.
func foot_arc(phase:float,support:float,track:Vector3)->Vector3:
 if roll==Vector3.ZERO or phase<=support: return track
 var t:float=(phase-support)/(1.-support)
 var wave:float=sin(PI*t)
 var swing:float=t+roll.x*wave
 track.x+=roll.y*wave*wave
 track.y=sin(PI*swing)**2
 track.z=sin(TAU*swing)*sin(PI*swing)*roll.z
 return track

func floor_turn(height:float,lever:Vector2)->float:
 var sweep:float=lever.y-height+.081
 if sweep<=0.: return 0.
 # Al llegar a la losa la punta frena antes que el mango. Una contera
 # trasera gira en sentido opuesto a la cabeza de una maza.
 var travel:float=sweep-.081*tanh(sweep/.081)
 return -signf(lever.x)*travel/maxf(.16,absf(lever.x))

func crypt_arm(base:PackedVector2Array,skin:PackedVector2Array,m:Motion)->void:
 var elbow_at:Vector2=anchor(skin,striking_arm.pivot)
 var tilt:float=(anchor(base,striking_arm.pivot+Vector2(.061,0.))-anchor(base,striking_arm.pivot)).angle()
 var angles:Vector4=m.articulation
 var grip:Vector4=Motion.CryptMotion.GRIP[rival-Crypt.FIRST]
 var pace:float=m.weight*(1.+.19*m.run)*(.16-.04*grip.w)
 var carry:float=pace*cos(m.gait-.72)+.036*m.vital.x
 var lag:float=pace*cos(m.gait-.94-.24*grip.w)+.055*m.vital.y
 var guard:float=.23*m.effort.y-.42*m.effort.z+.18*m.body.z
 guard+=m.vital.w*(1.-smoothstep(.0,.56,m.stroke.x+m.stroke.y))*(.82-.54*m.weight)
 var arm:float=tilt+deg_to_rad(angles.y)+grip.y*(carry+guard)
 var turn:float=tilt*(1.-angles.w)+deg_to_rad(angles.z)+grip.z*(lag+guard)
 if rival==32: elbow_at.x-=.048*m.balance.z
 var view:Transform2D=Transform2D.IDENTITY
 if rival==41:
  # El otro puño hace palanca al nivel del cinturón. La punta y la
  # contera son extremos de una sola pieza, incluso al girar el tronco.
  turn=tilt+.29*(arm-tilt)+.43*(turn-tilt)
  if m.tuck>0.:
   var axis:Vector2=gauntlet.pivot-appendages.near_arm.pivot
   view=shaft_view(axis,.44*m.tuck*(1.56-.56*m.tuck))
 if m.tuck>0.:
  var tuck:Vector2=Motion.CryptMotion.TURN[rival-Crypt.FIRST]
  arm=lerpf(arm,deg_to_rad(tuck.x),m.tuck)
  turn=lerpf(turn,deg_to_rad(tuck.y),m.tuck)
 if edge_lip!=Vector2.ZERO:
  var reach:Vector2=(gauntlet.pivot-striking_arm.pivot).rotated(arm)
  var stop:float=floor_turn(-elbow_at.y,reach+(view*edge_lip).rotated(turn))
  arm+=stop
  turn+=stop
 pin(striking_arm,elbow_at,arm)
 var joint:Vector2=striking_arm.pose*gauntlet.pivot
 if rival==41 and m.tuck>0.: pin_shaft(gauntlet,joint,turn,view)
 else: pin(gauntlet,joint,turn)

func counterweight(base:PackedVector2Array,skin:PackedVector2Array,m:Motion)->void:
 if rival==28 or Sleeve.FOLDS.has(rival):
  for i:int in range(lining.start,lining.end): posed[i]=anchor(skin,points[i])
 var elbow_at:Vector2=anchor(skin,free_arm.pivot)
 var start:Vector2=anchor(base,free_arm.pivot)
 var tilt:float=(anchor(base,free_arm.pivot+Vector2(.065,0.))-start).angle()
 var mass:float=Motion.CryptMotion.GRIP[rival-Crypt.FIRST].w if striking_arm!=null else .78
 var pace:float=m.weight*(1.+.27*m.run)*(.34-.075*mass)
 if Weapons.OPEN_HAND.has(rival): pace*=-1.
 var lead:float=pace*cos(m.gait-.61)
 var trail:float=pace*cos(m.gait-.95-.23*mass)
 var guard:float=-.54*m.effort.z+.19*m.effort.y-.21*m.tuck
 var aim:float=tilt+guard-.052*m.vital.y+.063*m.vital.w
 # En la coreografía propia la mano libre viaja con los otros brazos.
 var open:=Vector2(m.balance.x,m.balance.y)
 if Motion.Repertoire.has(rival): open=Vector2(-1.,-1.35)*deg_to_rad(m.articulation.w)
 var forearm:float=aim-lead+open.x-.19*m.effort.x
 var palm:float=aim-trail+open.y-.32*m.effort.x+.071*(m.vital.x-m.vital.y)
 if short_sleeve!=null:
  # La culata manda sobre el nudillo, sin escalar las falanges.
  # El codo absorbe la diferencia de alcance bajo la hombrera.
  var shoulder:Vector2=anchor(skin,short_sleeve.pivot)
  var upper:Vector2=free_arm.pivot-short_sleeve.pivot
  if m.balance.z>0.:
   var at:Vector2=gauntlet.pose*stock
   var axis:Vector2=at-shoulder
   var bone:Vector2=free_hand.pivot-free_arm.pivot
   var finger:Vector2=fingers[1].pivot-free_hand.pivot
   var span:float=maxf(.001,axis.length())
   var bend:float=.15+.19*(1.-smoothstep(.26,.35,span))
   var length:float=(Vector2(bone.length(),0.)+Vector2(finger.length(),0.).rotated(-2.*bend)).length()
   var cosine:float=(span*span+length*length-upper.length_squared())/(2.*span*length)
   var fold:float=acos(clampf(cosine,-.999,.999))
   var arm_at:float=bone.angle_to(axis)+bend-fold
   var hand_at:float=finger.angle_to(axis)-bend-fold
   elbow_at=elbow_at.lerp(at-bone.rotated(arm_at)-finger.rotated(hand_at),m.balance.z)
   forearm=lerp_angle(forearm,arm_at,m.balance.z)
   palm=lerp_angle(palm,hand_at,m.balance.z)
  var turn:float=upper.angle_to(elbow_at-shoulder)
  pin(short_sleeve,elbow_at-upper.rotated(turn),turn)
 if Motion.Repertoire.has(rival):
  var room:float=m.clearance-FLOOR_GAP
  forearm=clear_floor(forearm,free_hand.pivot-free_arm.pivot,room-elbow_at.y-.07)
  var wrist_y:float=elbow_at.y+(free_hand.pivot-free_arm.pivot).rotated(forearm).y
  palm=clear_floor(palm,Vector2(.13,.05),room-wrist_y)
 pin(free_arm,elbow_at,forearm)
 pin(free_hand,free_arm.pose*free_hand.pivot,palm)
 for i:int in range(fingers.size()):
  var digit:Part=fingers[i]
  var curl:float=smoothstep(.15+.08*i,1.,m.balance.z)+.037*m.vital.x*(1.-m.balance.z)
  pin(digit,free_hand.pose*digit.pivot,palm+Sleeve.CURL[i]*curl)

func equipment(skin:PackedVector2Array,a:float,weight:float,run:float,cloth:float,gesture:float,stroke:Vector4,rake:Vector4,tuck:float)->void:
 if upper_arm!=null:
  var root:Vector2=anchor(skin,upper_arm.pivot)
  var tilt:float=(anchor(skin,upper_arm.pivot+Vector2(.065,0))-root).angle()
  pin(lining,anchor(skin,lining.pivot),tilt)
  if loincloth!=null:
   # El paño cuelga de la cintura. Llega tarde a cada giro de la cadera
   # y todavía se balancea cuando el cuerpo ya ha frenado.
   var swing:float=.17*tanh(-5.2*cloth-.29*tilt+.35*weight*cos(a-1.3))
   pin(loincloth,anchor(skin,loincloth.pivot),tilt+swing)
  # Respetar el punto del codo que ya sigue la zancada del torso.
  var joint:Vector2=weapons.arm.pivot if weapons!=null else elbow
  root=anchor(skin,joint)-(joint-upper_arm.pivot).rotated(tilt)
  pin(upper_arm,root,tilt+stroke.dot(shoulder_turn)-deg_to_rad(rake.x))
 if casting!=null:
  var at:Vector2=anchor(skin,casting.pivot)
  var base:float=(anchor(skin,casting.pivot+Vector2(.046,0.))-at).angle()
  var aim:float=base+stroke.dot(Vector4(-2.43,-1.36,-.21,.35))
  if oracle!=null:
   var lead:float=.15*weight*cos(a-.57)+.27*stroke.x-.21*stroke.y
   var lag:float=.21*weight*cos(a-1.11)+.34*stroke.x-.28*stroke.y
   oracle.pose(self,skin,rake,Vector3(lead,.56*lead+.44*lag,lag-.47*cloth-.25*gesture))
   aim+=1.17*tuck-deg_to_rad(rake.w)
  elif rival==20:
   at.x-=.032
   aim=base+stroke.dot(Vector4(-.42,.77,.25,.08))-deg_to_rad(rake.z)
   at.y=minf(at.y-.053*stroke.x,-(local(Vector2(78,99))-casting.pivot).rotated(aim).y)
  else:
   aim-=deg_to_rad(rake.z)
  pin(casting,at,aim)
 if train==null and held.is_empty(): return
 var force:float=weight*(1.+.27*run)
 if train!=null:
  var tail:float=.095+.062*sin(a-1.16)+.034*sin(2.*a-.62)
  if rival==16: tail=.132+.091*sin(a-.73)+.048*sin(2.*a-1.)
  if rival==21: tail=.066+.061*sin(a-1.61)
  var top:Vector2=anchor(skin,train.pivot)
  var angle:float=tail*force-.53*cloth
  if rival!=16:
   angle+=floor_turn(-top.y,(local(Vector2(11,95))-train.pivot).rotated(angle))
  pin(train,top,angle)
 if held.is_empty(): return
 var first:Part=held[0]
 var at:Vector2=anchor(skin,first.pivot)
 match rival:
  9:
   # El peso de la hoja retrasa la caída del extremo derecho.
   pin(tabard,anchor(skin,tabard.pivot),.12*force*cos(a-1.)-.21*cloth)
   var torque:float=.069*cos(a-.64)+.027*sin(2.*a-1.15)
   at.y+=.012*force*sin(2.*a-.92)
   pin(first,at,torque*force+gesture*.21)
  13:
   for j:int in range(2):
    var fist:Part=held[j]
    var side:float=1. if j==0 else -1.
    var drag:float=sin(a-.8)*side-.22*cos(2.*a-1.08)
    var punch:float=stroke.dot(Vector4(-2.72,-1.71,-.13,.42)) if j==1 else stroke.dot(Vector4(.51,-1.41,.32,.49))
    var reach:float=rake.w if j==0 else rake.y
    pin(fist,anchor(skin,fist.pivot),.29*force*drag+.28*gesture+punch-deg_to_rad(reach))
  17:
   # Una cadena bajo tensión describe un arco de radio constante.
   var lag:float=force*(.255+.286*cos(a-1.16)+.079*sin(2.*a-1.51))
   pin(first,at,.16*gesture+lag)

func update(skin:PackedVector2Array,step:Vector4,amount:float,run:float,lock:Vector2,stance:Vector2,paths:Array[Vector3],lift_foot:float,jump:float,footwork:Motion.Footwork)->void:
 active=true
 var dash:float=footwork.dash if footwork!=null else 0.
 for i:int in range(2):
  var boot:Boot=boots[i]
  var leg:float=1. if i==1 else -1.
  var path:Vector3=paths[i]
  var target:=Vector2(step.x*step.z*path.x+.018*leg+lock[i],-step.y*path.y*(1.+step.w*leg))
  # El pie barre más cerca del suelo durante una carga rápida.
  # Repartir el avance a ambos lados del cruce de las rodillas.
  target.x+=.021*path.z*path.y*dash
  target.y*=1.-.33*dash
  # Si la frenada sorprende al rival con los pies cruzados, recuperar
  # primero el trasero. El otro pie recibe el peso antes del relevo.
  var crossed:float=smoothstep(.03,.31,paths[0].x-paths[1].x)
  var amount_leg:float=amount+.42*leg*crossed*amount*(1.-amount)
  var plant:Vector2=boot.rest+Vector2(stance[i],-lift_foot if i==1 else 0.)
  boot.contact=plant.lerp(target,amount_leg)
  var transfer:float=smoothstep(.5,1.,amount) if i==0 else smoothstep(0.,.5,amount)
  var lift:float=sin(PI*transfer)
  var support:float=1.-smoothstep(0.,.12,paths[1-i].y)
  boot.contact.y-=.051*lift*lift*crossed*support*(1.-smoothstep(.34,.5,absf(paths[1-i].x)))
  # Al despegar se recoge primero el talón de atrás. La pierna que va
  # a recibir el peso se estira antes de que termine el descenso.
  var flight:Vector2=Vector2(-.063,-.103)*jump if i==0 else Vector2(.022,-.072)*jump*jump
  if rival==Motion.Tactics.HOMUNCULUS and jump>0.:
   # El arco de las rodillas ya está en pin_feet. Sólo prolongar el pie
   # que impulsa el salto, sin duplicar la flexión común del bestiario.
   flight=Vector2(-.024,.012)*jump if i==0 else Vector2.ZERO
  boot.contact+=flight
  if footwork!=null: boot.contact=footwork.place(i,boot.contact,plant,path,target,boot.rest.x,boots[1-i].rest.x,flight)
  var pitch:float=((.15+.18*run)*path.z+(.12+.18*run)*path.y)*amount_leg
  pitch*=1.-.59*dash
  if footwork!=null and footwork.striking:
   # Impulsarse sobre la punta de atrás. El pie delantero despeja
   # el suelo de punta y presenta el talón al recibir el peso.
   var roll_angle:float=minf(.19,-boot.contact.y*3.)*(1.-jump)
   pitch+=roll_angle*(1. if i==0 else 1.-1.67*footwork.lead_phase)
   pitch=maxf(pitch,-atan2(maxf(0.,-boot.contact.y),maxf(.001,boot.heel)))
  pitch+=.30*jump if i==0 else -.11*jump*jump
  if rival==Motion.Tactics.HOMUNCULUS and i==0: pitch+=.29*jump
  # Al interrumpir un ataque también se conserva el giro del tobillo.
  # La pausa de impacto puede volver a dibujar el mismo instante.
  if footwork!=null and footwork.release<1.:
   pitch=lerpf(footwork.start_pitch[i],pitch,smoothstep(0.,1.,footwork.release))
   pitch=maxf(pitch,-atan2(maxf(0.,-boot.contact.y),maxf(.001,boot.heel)))
  pitch=minf(pitch,atan2(maxf(0.,-boot.contact.y),boot.toe))
  if footwork!=null:
   if footwork.cached: pitch=footwork.pitch[i]
   else: footwork.pitch[i]=pitch
  var shoe:=Transform2D(pitch,boot.contact-boot.sole.rotated(pitch))
  boot.hinge=shoe*boot.ankle
  boot.hip=anchor(skin,boot.root)
  # El giro de la pelvis acompaña al pie que adelanta. El anclaje se
  # desplaza bajo el cinturón y conserva ambos largos al agotar el paso.
  var socket:Vector2=boot.hip
  boot.hip.x+=.057*tanh((boot.hinge.x-socket.x)*4.2)
  var distance:float=boot.hip.distance_to(boot.hinge)
  var limit:float=boot.calf+boot.thigh-.004
  var give:float=.065 if rival==Motion.Tactics.WOLF else GIVE
  if distance>limit+give:
   # Un empujón puede llevarse el cuerpo más deprisa que el paso. Con la
   # pierna estirada cede la planta: la cadera nunca sale del tronco.
   # La cadera gira con el tobillo: ajustar los dos a la vez.
   var ankle:Vector2=boot.hinge
   for pass_index:int in range(4):
    boot.hinge+=yielding(boot.hip,boot.hinge,limit+give)
    boot.hip.x=socket.x+.057*tanh((boot.hinge.x-socket.x)*4.2)
   var drag:Vector2=boot.hinge-ankle
   boot.contact+=drag
   shoe.origin+=drag
   if footwork!=null: footwork.yield_to(i,drag)
   distance=boot.hip.distance_to(boot.hinge)
  for j:int in range(boot.start,boot.start+boot.count): posed[j]=shoe*points[j]
  if distance>limit-.03:
   var ease:float=.03*tanh((distance-limit+.03)/.03)
   boot.hip=boot.hinge+boot.hinge.direction_to(boot.hip)*(limit-.03+ease)
  var axis:Vector2=boot.hip-boot.hinge
  var span:float=maxf(.01,axis.length())
  var reach:float=(boot.calf*boot.calf+span*span-boot.thigh*boot.thigh)/(2.*span)
  var bend:float=acos(clampf(reach/boot.calf,-1.,1.))
  var shin:Vector2=boot.knee-boot.ankle
  var angle:float=shin.angle_to(axis.rotated(bend))
  var calf:=Transform2D(angle,boot.hinge-boot.ankle.rotated(angle))
  boot.joint=calf*boot.knee
  var swing:float=(boot.upper-boot.knee).angle_to(boot.hip-boot.joint)
  var thigh_pose:=Transform2D(swing,boot.joint-boot.knee.rotated(swing))
  for j:int in range(boot.thigh_start,boot.shin_start): posed[j]=thigh_pose*points[j]
  for j:int in range(boot.shin_start,boot.shin_end): posed[j]=calf*points[j]

# Holgura de la cadera bajo la ropa, en alturas, antes de arrastrar el pie.
# El Lobo lleva los muslos a la vista y tolera menos.
const GIVE:=.16

# Desplazamiento que devuelve el tobillo al alcance de la cadera. Arrastra la
# suela por la losa y sólo la levanta si el cuerpo está demasiado alto.
static func yielding(hip:Vector2,ankle:Vector2,length:float)->Vector2:
 var drop:float=minf(ankle.y-hip.y,length)
 var across:float=sqrt(maxf(0.,length*length-drop*drop))
 return Vector2(hip.x+clampf(ankle.x-hip.x,-across,across),hip.y+drop)-ankle

# Límite suave del descenso de un brazo que apunta hacia delante. A media
# altura no interviene. Cerca de la losa frena antes de que la toque.
static func clear_floor(angle:float,axis:Vector2,height:float)->float:
 var lowest:float=asin(clampf(height/axis.length(),-1.,1.))-axis.angle()
 var gap:float=angle-lowest
 return .5*(angle+lowest-sqrt(gap*gap+.0036))

func swing_claw(skin:PackedVector2Array,phase:float,weight:float,speed:float,gesture:float,wind:float,stroke:Vector4,rake:Vector4,clearance:float=0.)->void:
 if claw_swing==0.: return
 var rest:Vector2=anchor(skin,elbow)
 var base:float=(anchor(skin,elbow+Vector2(.065,0))-rest).angle()
 var shoulder:Vector2=upper_arm.pose*elbow if upper_arm!=null else rest
 if far_claw!=null:
  var offset:float=stroke.dot(Vector4(-1.12,-.87,-.08,-.14))
  var arc:float=base-.12*weight*cos(phase-.39)+offset-.44*gesture-deg_to_rad(rake.w)
  var root:Vector2=anchor(skin,far_claw.pivot)
  if rival==Motion.Tactics.HOMUNCULUS:
   for i:int in range(Talons.FINGERS):
    arc=clear_floor(arc,far_talons.tip(i)-far_claw.pivot,-root.y-FLOOR_GAP)
   arc=clear_floor(arc,far_talons.back(local(FAR_KNUCKLE))-far_claw.pivot,-root.y-FLOOR_GAP)
   far_claw.pose=Transform2D(arc,root-far_claw.pivot.rotated(arc))
   far_talons.place(self,far_claw.pose)
  else:
   if rival==Motion.Tactics.WOLF: arc=clear_floor(arc,local(WOLF_FAR_TIP)-far_claw.pivot,clearance-root.y-FLOOR_GAP)
   pin(far_claw,root,arc)
 var drive:float=weight*(.58+.42*speed)*claw_swing
 var turn:float=base+drive*cos(phase-.22)+.39*gesture+.33*wind*(claw_swing/.31)
 turn+=stroke.dot(Vector4(-2.36,-1.41,-.22,.23))-deg_to_rad(rake.y)
 if rival==4: turn+=-.07+.25*stroke.x+.38*stroke.y-.12*stroke.w
 elif rival==14: turn+=.16*stroke.y+.14*stroke.z+.09*stroke.x
 var bend:float=turn
 var hinge:Vector2=shoulder+(wrist-elbow).rotated(turn)
 var curl:float=turn+.6*drive*sin(phase-.25)+.27*gesture+.14*wind+stroke.dot(Vector4(-.35,-.18,-.05,.27))
 curl+=deg_to_rad(rake.y-rake.z)
 if rival==Motion.Tactics.HOMUNCULUS:
  # Las uñas conservan su ángulo. Es el codo el que sube la muñeca lo
  # justo para arañar la losa sin atravesarla.
  var drop:float=0.
  for i:int in range(Talons.FINGERS): drop=maxf(drop,(near_talons.tip(i)-wrist).rotated(curl).y)
  # Al pasar bajo el codo la tangente de asin se hace vertical.
  # Redondear el último tramo de la extensión sin atravesar la losa.
  var span:float=wrist.distance_to(elbow)
  var room:float=-shoulder.y-drop-FLOOR_GAP
  var margin:float=span*.085
  if room>span-margin:
   room=span-margin*exp(-(room-span+margin)/margin)
  bend=clear_floor(turn,wrist-elbow,room)
  hinge=shoulder+(wrist-elbow).rotated(bend)
 elif rival==Motion.Tactics.WOLF:
  # Apoya las uñas sin hundirlas: primero cede el codo, después la muñeca.
  var room:float=clearance-shoulder.y-FLOOR_GAP
  var drop:float=0.
  for tip:Vector2 in WOLF_TIPS: drop=maxf(drop,(local(tip)-wrist).rotated(curl).y)
  bend=clear_floor(turn,wrist-elbow,room-drop)
  hinge=shoulder+(wrist-elbow).rotated(bend)
  for tip:Vector2 in WOLF_TIPS: curl=clear_floor(curl,local(tip)-wrist,clearance-hinge.y-FLOOR_GAP)
 if rival==4 or rival==Motion.Tactics.HOMUNCULUS: claw_pose=Transform2D(curl,hinge-wrist.rotated(curl))
 for j:int in range(arm_start,claw_start): posed[j]=shoulder+(points[j]-elbow).rotated(bend)
 if near_talons!=null:
  near_talons.place(self,claw_pose)
  return
 for j:int in range(claw_start,posed.size()): posed[j]=hinge+(points[j]-wrist).rotated(curl)

func palette(tint:Color)->PackedColorArray:
 ink.fill(tint)
 var far:Color=tint.darkened(.24)
 for i:int in range(boots[1].thigh_start,boots[0].thigh_start): ink[i]=far
 return ink

func draw(canvas:Node2D,tint:Color,texture:RID)->void:
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,posed,palette(tint),
  uv,PackedInt32Array(),PackedFloat32Array(),texture)

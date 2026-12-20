extends "res://scripts/rival_mesh.gd"

# La hoja o la mano a menudo corta la pierna en la ilustración de reposo.
# Muestrear la misma criatura en la celda con la pierna completa a la vista.
# Celda, altura de cadera, separación de caderas, apoyos en reposo (%).
const SHARED:={12:3,18:3,21:15}
const STANCE:={
 0:[2,.395,.035,14,63], 1:[1,.397,.05,25,67], 2:[1,.41,.031,21,65],
 3:[2,.468,.025,14,50], 4:[2,.493,.033,20,56], 6:[0,.31,.033,36,68],
 7:[0,.30,.029,46,74], 8:[2,.33,.041,38,70], 9:[2,.394,.043,12,46],
 10:[1,.397,.058,13,57], 11:[1,.415,.041,27,62], 13:[2,.406,.043,29,61],
 14:[2,.435,.047,17,55], 15:[0,.436,.027,35,55], 16:[1,.41,.04,31,54],
 17:[0,.445,.047,43,74], 20:[2,.342,.032,41,66], 22:[1,.4,.052,18,65]}
# Coordenadas en % de la celda indicada. Cadera, rodilla, tobillo, planta y
# silueta. Se conservan las grebas, vendas, escamas, uñas y sombras del atlas.
const LEGS:={
 0:[34,59,25,72,14,87,14,99, 0,100,0,87,9,80,14,79,20,68,31,58,42,59,37,71,29,75,25,81,20,87,31,97,30,100],
 1:[64,71,75,76,71,91,72,98, 62,100,64,87,68,80,61,79,61,65,66,65,77,70,82,74,78,83,74,88,84,94,91,100],
 2:[57,65,70,73,74,92,75,99, 68,100,69,90,64,76,53,70,54,60,67,65,73,68,77,79,80,89,99,95,99,100],
 3:[46,55,64,65,73,90,75,98, 65,100,65,89,59,81,55,77,57,67,41,62,41,53,45,49,60,55,69,62,70,74,75,84,84,90,100,92,100,100],
 4:[47,62,58,62,64,88,68,98, 56,100,56,86,52,80,51,70,43,70,43,58,48,51,59,53,64,58,66,73,71,84,81,88,83,100],
 6:[65,74,68,87,68,94,69,99, 60,100,60,91,62,71,69,69,74,84,75,92,91,97,91,100],
 7:[45,78,45,85,45,94,46,99, 39,100,40,87,42,79,49,74,52,81,49,89,50,95,55,98,55,100],
 8:[65,70,67,80,69,92,70,99, 62,100,62,90,59,80,61,67,66,67,69,74,71,84,74,91,81,96,81,100],
 9:[50,67,56,74,63,89,66,99, 55,100,55,89,48,84,44,78,45,70,47,63,53,63,61,68,62,78,67,85,76,88,85,100],
 10:[73,62,79,71,81,89,83,98, 71,100,72,90,69,82,69,73,69,58,77,57,87,67,88,78,87,86,100,94,100,100],
 11:[72,63,84,69,82,90,83,98, 71,100,76,91,73,78,75,74,69,72,70,57,81,60,91,66,90,78,88,87,100,96,100,100],
 13:[44,66,55,70,56,88,58,98, 49,100,49,89,47,83,47,77,41,75,40,70,42,58,49,58,61,64,62,76,67,86,74,91,74,100],
 14:[46,64,55,68,58,87,63,99, 52,100,50,91,50,84,50,74,41,73,44,59,52,60,58,62,61,68,59,78,61,82,69,86,75,100],
 15:[55,55,55,72,55,90,55,99, 48,100,48,90,49,86,49,62,52,53,59,53,60,63,61,75,59,88,69,98,69,100],
 16:[57,62,66,72,65,90,66,99, 58,100,60,91,57,83,58,74,53,72,53,57,62,61,72,65,69,80,71,88,86,96,86,100],
 17:[70,60,75,73,72,90,74,98, 62,100,66,90,68,80,66,75,65,58,75,56,80,61,83,70,79,81,78,87,94,94,94,100],
 20:[60,69,62,79,62,90,63,99, 55,100,57,89,55,79,56,68,63,66,65,73,66,87,71,95,71,100],
 22:[56,66,68,73,67,89,69,99, 57,100,60,91,58,81,62,76,53,75,53,61,63,62,74,69,73,83,75,89,89,93,93,100]}
# Borde inferior del torso, independiente de las piezas que se mueven.
# Se elimina la rodilla dibujada incluso cuando queda detrás de un arma.
const HEMS:={
 0:[0,80,9,71,19,64,43,82,56,84,54,75,60,62,69,60,79,63,100,92],
 1:[0,100,13,100,20,91,21,85,26,81,30,74,33,66,40,63,41,77,32,88,42,92,55,89,57,85,69,93,79,98,82,81,70,80,61,73,66,63,82,66,100,90],
 2:[0,100,11,91,17,79,22,70,32,69,48,83,57,84,53,74,54,59,69,63,82,76,100,90],
 3:[0,74,13,69,19,64,25,66,25,60,23,54,23,48,30,46,34,52,40,58,43,59,46,52,49,49,54,49,66,56,67,62,64,66,65,78,64,89,100,89],
 4:[0,82,14,77,21,68,26,64,29,58,32,53,35,51,38,53,41,59,40,71,33,86,44,79,42,86,48,79,49,65,51,62,54,59,58,56,66,61,71,66,76,70,76,81,78,100,100,100],
 6:[0,100,21,96,29,91,36,89,43,86,51,95,60,92,66,95,73,91,82,91,100,94],
 8:[0,100,17,98,31,95,40,93,51,96,57,99,68,95,77,95,100,97],
 16:[0,100,19,99,24,76,30,66,36,65,40,78,43,92,46,79,48,66,62,65,64,78,76,94,100,100],
 20:[0,98,18,98,27,98,36,93,43,97,51,92,55,87,58,91,62,87,66,94,69,98,74,100,100,100],
 7:[0,100,31,100,38,91,42,85,51,79,50,86,56,90,59,84,63,92,66,88,69,80,72,87,76,89,81,96,77,100,100,100],
 9:[0,69,9,65,19,67,31,65,26,82,37,78,42,65,54,65,70,82,100,83],
 10:[0,72,17,70,25,71,32,69,32,81,37,93,42,86,44,91,49,84,50,73,55,72,66,71,73,81,100,85],
 11:[0,100,18,100,18,81,22,70,32,64,40,68,39,78,52,94,59,89,81,100,100,100],
 13:[0,86,14,85,22,86,25,82,34,81,38,78,39,73,37,67,33,64,36,61,41,59,47,59,50,62,51,70,45,89,51,85,56,76,60,61,65,62,71,70,70,78,76,84,87,88,100,85],
 14:[0,83,8,77,16,69,23,62,30,61,31,64,38,64,41,61,45,59,50,55,60,52,71,61,72,90,100,95],
 15:[0,100,28,100,30,75,34,60,40,56,45,57,47,62,50,58,56,56,62,58,68,81,100,100],
 17:[0,100,32,100,36,83,39,73,50,63,57,61,53,85,62,81,66,67,65,60,76,56,82,61,84,74,100,94],
 22:[0,100,6,90,13,80,24,72,32,66,41,61,47,68,40,91,51,87,55,91,59,73,59,61,66,59,70,56,77,53,82,53,90,54,100,64]}

# Codo y muñeca en la ilustración de reposo. El antebrazo pasa por
# delante de las dos piernas. Los dedos siguen la muñeca con retraso.
const CLAWS:={
 3:[22,42,32,62, 9,39,15,42,17,37,23,35,30,40,31,52,40,62,41,69,46,72,44,87,21,88,26,77,24,70,25,61,21,54,10,50],
 4:[54,61,64,79, 45,56,50,53,55,55,56,60,60,67,65,74,71,78,77,84,78,100,61,100,57,87,59,79,54,71],
 14:[32,58,40,75, 21,55,26,51,34,54,39,65,47,70,50,79,49,96,27,96,30,84,33,74,33,68,29,64,27,61],
 22:[79,50,84,61, 69,47,74,41,84,43,95,56,98,67,95,82,77,82,70,76,71,66,69,60,74,54]}
var elbow:Vector2
var wrist:Vector2
var arm_start:int
var claw_start:int
var claw_swing:=0.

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
 var stance:Array=STANCE[kind]
 var row:Array=LEGS[kind]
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
 size=limb.size*((h+slack)*100./length)
 origin=-sole*size*.01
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
  boot.root=Vector2(stance[2]*(2*side-1),-h)
  if kind==4: boot.root.x-=.034
  if kind==13: boot.root.x+=.016
  boot.calf=boot.ankle.distance_to(boot.knee)
  boot.thigh=boot.upper.distance_to(boot.knee)
  var bisector:Vector2=(boot.upper.direction_to(boot.knee)+boot.knee.direction_to(boot.ankle)).normalized()
  boot.thigh_start=points.size()
  segment(cut,joint_cap(knee,1.,.063,bisector))
  boot.shin_start=points.size()
  for piece:PackedVector2Array in Geometry2D.intersect_polygons(cut,joint_cap(knee,-1.,.058,bisector)):
   segment(piece,joint_cap(ankle,1.,.041))
  boot.shin_end=points.size()
  boot.start=points.size()
  segment(cut,joint_cap(ankle,-1.,.039))
  boot.count=points.size()-boot.start
  for j:int in range(boot.start,boot.start+boot.count):
   boot.toe=maxf(boot.toe,points[j].x-boot.sole.x)
 cell=src
 origin=home
 size=extent
 var hem:=PackedVector2Array([Vector2.ZERO])
 var edge:Array=HEMS[kind]
 for i:int in range(0,edge.size(),2): hem.append(Vector2(edge[i],edge[i+1]))
 hem.append(Vector2(100,0))
 cut_body(hem,Rect2(0,40,100,60))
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
  segment(cut,joint_cap(hinge,-1.,.041))
  posed.resize(points.size())
 ink.resize(points.size())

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

func update(skin:PackedVector2Array,step:Vector4,amount:float,run:float,lock:Vector2,stance:Vector2,paths:Array[Vector3])->void:
 active=true
 follow(skin)
 for i:int in range(2):
  var boot:Boot=boots[i]
  var leg:float=1. if i==1 else -1.
  var path:Vector3=paths[i]
  var target:=Vector2(step.x*step.z*path.x+.018*leg+lock[i],-step.y*path.y*(1.+step.w*leg))
  # Si la frenada sorprende al rival con los pies cruzados, recuperar
  # primero el trasero. El otro pie recibe el peso antes del relevo.
  var crossed:float=smoothstep(.03,.31,paths[0].x-paths[1].x)
  var phase:float=smoothstep(.32,.99,amount) if i==0 else smoothstep(.01,.68,amount)
  var amount_leg:float=lerpf(amount,phase,crossed)
  var plant:Vector2=boot.rest+Vector2(stance[i],0.)
  boot.contact=plant.lerp(target,amount_leg)
  var transfer:float=smoothstep(.5,1.,amount) if i==0 else smoothstep(0.,.5,amount)
  var lift:float=sin(PI*transfer)
  if paths[1-i].y<=.00001: boot.contact.y-=.051*lift*lift*crossed
  var pitch:float=((.15+.18*run)*path.z+(.12+.18*run)*path.y)*amount_leg
  pitch=minf(pitch,atan2(maxf(0.,-boot.contact.y),boot.toe))
  var shoe:=Transform2D(pitch,boot.contact-boot.sole.rotated(pitch))
  boot.hinge=shoe*boot.ankle
  boot.hip=anchor(skin,boot.root)
  for j:int in range(boot.start,boot.start+boot.count): posed[j]=shoe*points[j]
  # El giro de la pelvis acompaña al pie que adelanta. El anclaje se
  # desplaza bajo el cinturón y conserva ambos largos al agotar el paso.
  boot.hip.x+=.057*tanh((boot.hinge.x-boot.hip.x)*4.2)
  var distance:float=boot.hip.distance_to(boot.hinge)
  var limit:float=boot.calf+boot.thigh-.004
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

func swing_claw(skin:PackedVector2Array,phase:float,weight:float,speed:float,gesture:float,wind:float)->void:
 if claw_swing==0.: return
 var shoulder:Vector2=anchor(skin,elbow)
 var base:float=(anchor(skin,elbow+Vector2(.065,0))-shoulder).angle()
 var drive:float=weight*(.58+.42*speed)*claw_swing
 var turn:float=base+drive*cos(phase-.22)+.39*gesture+.33*wind*(claw_swing/.31)
 var hinge:Vector2=shoulder+(wrist-elbow).rotated(turn)
 var curl:float=turn+.6*drive*sin(phase-.25)+.27*gesture+.14*wind
 for j:int in range(arm_start,claw_start): posed[j]=shoulder+(points[j]-elbow).rotated(turn)
 for j:int in range(claw_start,posed.size()): posed[j]=hinge+(points[j]-wrist).rotated(curl)

func draw(canvas:Node2D,tint:Color,texture:RID)->void:
 ink.fill(tint)
 var far:Color=tint.darkened(.24)
 for i:int in range(boots[0].thigh_start): ink[i]=far
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,posed,ink,
  uv,PackedInt32Array(),PackedFloat32Array(),texture)

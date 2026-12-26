extends RefCounted

# Despiece en píxeles del homúnculo. Se triangula una vez por rig.
# Los dos pases (sombra y color) comparten exactamente la pose.
const Stride=preload("res://scripts/rival_stride.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const ART=preload("res://art/conceptos/Homunculo_Enemigo_v1.png")
const UNIT:=1./1458.
const EYE:=Vector2(835,340)
const GEM:=Vector2(579,554)
const JAW:=Vector2(733,353)


class Cut:
 var start:int
 var end:int

var src:=PackedVector2Array()
var uv:=PackedVector2Array()
var shade:=PackedVector2Array()
var vertices:=PackedVector2Array()
var faces:=PackedInt32Array()
var colors:=PackedColorArray()
var dark:=PackedColorArray()
var masks:=PackedColorArray()
var pieces:Array[Cut]=[]
var eye:Vector2
var heart:Vector2
var fire:float
var beat:float
var cursor:int

func cut(coords:Array,depth:float=1.)->void:
 var part:=Cut.new()
 part.start=src.size()
 var poly:=PackedVector2Array()
 for i:int in range(0,coords.size(),2):
  var p:=Vector2(coords[i],coords[i+1])
  poly.append(p)
  src.append(p)
  uv.append(p/ART.get_size()+Vector2(6,0))
  shade.append(p/ART.get_size()-Vector2(2,0))
  masks.append(Color(depth,depth,depth))
 var triangles:=Geometry2D.triangulate_polygon(poly)
 assert(not triangles.is_empty())
 for index:int in triangles: faces.append(part.start+index)
 part.end=src.size()
 pieces.append(part)

func leg(depth:float)->void:
 cut([425,854,490,816,592,885,671,984,666,1066,605,1103,552,1068,475,1008],depth)
 cut([524,1054,583,1012,656,1020,658,1098,580,1211,528,1339,502,1373,423,1362,442,1288,483,1152],depth)
 cut([434,1343,461,1290,540,1302,531,1330,575,1390,622,1412,749,1432,754,1511,503,1504,432,1370],depth)

func hand(depth:float)->void:
 cut([245,889,347,902,360,943,422,1046,401,1096,274,1112],depth)
 for i:int in range(3):
  cut([285,1024,340,1018,354,1116,357,1174,310,1199,284,1120],depth)
 for i:int in range(3):
  cut([300,1168,340,1158,358,1207,354,1274,326,1339,262,1395,256,1380,299,1280],depth)

func _init()->void:
 # Brazo lejano, piernas, tronco, faldón, cabeza y brazo cercano.
 cut([535,580,638,529,641,632,783,894,811,960,729,1002,535,784,525,680],.73)
 hand(.76)
 leg(.75)
 leg(1.)
 # La nuca se prolonga bajo la cresta y bajo el hombro. Conservar todo
 # el ancho al rotar el cuello, incluso al cerrar la mandíbula.
 cut([472,284,567,246,641,292,687,361,634,439,541,480,469,430,436,352],.9)
 cut([262,431,269,339,439,261,545,212,693,291,727,404,636,543,471,685,436,802,304,737,307,674,353,555,370,461])
 # La axila queda oculta en el original. Completar la espalda con
 # la misma placa del hombro cuando se levanta el brazo.
 cut([329,458,353,372,403,287,493,348,508,407,461,461,358,510],.79)
 cut([306,721,438,790,445,718,568,884,481,830,460,1116,380,979,334,831,302,862])
 cut([15,951,244,794,268,1069,180,1183,158,1272,40,1117])
 cut([220,118,282,29,643,32,919,200,931,443,873,455,803,421,777,363,660,335,526,259,323,204,413,159,563,155,511,119])
 cut([596,287,771,344,814,415,823,469,868,408,863,510,812,532,762,426,670,369])
 cut([219,534,295,430,330,372,403,249,542,371,514,455,457,465,346,515,359,486,267,675,185,656])
 cut([112,744,174,510,253,593,317,560,319,834,356,911,353,973,271,1016,226,844,126,788])
 hand(1.)
 vertices.resize(src.size())
 colors.resize(src.size())
 dark.resize(src.size())

func put(matrix:Transform2D)->void:
 var part:Cut=pieces[cursor]
 cursor+=1
 for i:int in range(part.start,part.end): vertices[i]=matrix*src[i]

static func pin(p:Vector2,target:Vector2,angle:float,scale:float=UNIT)->Transform2D:
 var basis:=Transform2D(angle,Vector2.ONE*scale,0.,target)
 basis.origin-=basis.basis_xform(p)
 return basis

# La distancia entre articulaciones gobierna el largo, nunca el grosor.
static func bone(a:Vector2,b:Vector2,p:Vector2,q:Vector2,width:float=UNIT)->Transform2D:
 var axis:Vector2=(q-p)/(b-a).length()
 var basis:=Transform2D(axis,-axis.orthogonal().normalized()*width,p)*Transform2D(-(b-a).angle(),Vector2.ZERO)
 basis.origin-=basis.basis_xform(a)
 return basis

func fingers(grip:Stride.Talons,pose:Transform2D,wrist:Vector2)->void:
 var palm:=pose*grip.fold(grip.roots[1],1,Vector3.ONE)
 var hand_pose:=bone(Vector2(305,932),Vector2(374,1184),wrist,palm,UNIT*1.14)
 put(hand_pose)
 for i:int in range(3):
  var base:Vector2=hand_pose*Vector2(300+43*i,1031)
  var end:Vector2=pose*grip.fold(grip.roots[i],i,Vector3.ONE)
  put(bone(Vector2(312,1031),Vector2(327,1170),base,end,UNIT*1.22))
 for i:int in range(3):
  var root:Vector2=pose*grip.fold(grip.roots[i],i,Vector3.ONE)
  put(bone(Vector2(325,1179),Vector2(270,1387),root,pose*grip.tip(i),UNIT*.94))

func position_skin(s:Stride,head:Transform2D,m:Motion)->void:
 cursor=0
 var far:=s.far_claw.pose
 var back:Vector2=far*s.far_talons.wrist
 put(bone(Vector2(581,596),Vector2(746,954),far*s.far_claw.pivot,back))
 fingers(s.far_talons,far,back)
 for i:int in [1,0]:
  var boot:Stride.Boot=s.boots[i]
  put(bone(Vector2(481,901),Vector2(601,1040),boot.hip,boot.joint))

  var pitch:float=(boot.sole-boot.ankle).angle_to(boot.contact-boot.hinge)
  var foot:=pin(Vector2(489,1495),boot.contact,pitch)
  put(bone(Vector2(601,1040),Vector2(484,1343),boot.joint,foot*Vector2(488,1343),UNIT*1.14))
  put(foot)
 var shoulder:Vector2=s.upper_arm.pose*s.upper_arm.pivot
 var hip:Vector2=s.boots[0].hip.lerp(s.boots[1].hip,.5)
 var body:=bone(Vector2(396,406),Vector2(392,847),shoulder,hip,UNIT*1.1)
 eye=head*s.local(Stride.HOMUNCULUS_EYE)
 var skull:=pin(EYE,eye,head.get_rotation(),UNIT*1.05)
 # Los extremos de cada sección pertenecen al hueso correspondiente.
 # Se interpolan las dos bases sin depender del ángulo entre sus centros.
 var neck:Cut=pieces[cursor]
 cursor+=1
 for i:int in range(neck.start,neck.end):
  var v:Vector2=src[i]
  var w:float=smoothstep(-4.,306.,v.x-v.y)
  var base:Vector2=body*(v+Vector2(-16,18))
  var crown:Vector2=skull*(v+Vector2(7,-38))
  vertices[i]=base.lerp(crown,w)
 put(body)
 put(body*bone(Vector2(388,327),Vector2(404,479),Vector2(338,418),Vector2(347,606),.79))
 heart=body*GEM
 s.core_socket=heart
 var flutter:float=.055*sin(m.seconds*3.4)+m.weight*(.21+.11*sin(m.gait-.5))+.32*m.balance.x
 put(pin(Vector2(384,790),body*Vector2(384,790),body.get_rotation()+flutter*.35))
 put(pin(Vector2(212,871),hip+Vector2(-.044,-.035),flutter+.015))
 put(skull)
 var bite:float=clampf(-.16+.30*m.effort.w+.067*m.vital.y+.1*m.intensity,-.43,.26)
 if m.hunt_move==Motion.Tactics.Hunt.BITE and m.state==Motion.State.ATTACK:
  bite+=.21*smoothstep(3.,11.,m.frame)*(1.-smoothstep(17.,23.,m.frame))
 put(skull*Transform2D(bite,JAW-JAW.rotated(bite)))
 var elbow:Vector2=s.upper_arm.pose*s.elbow
 var wrist:Vector2=s.claw_pose*s.wrist
 put(bone(Vector2(416,394),Vector2(226,614),shoulder,elbow))
 put(bone(Vector2(226,614),Vector2(305,932),elbow,wrist))
 fingers(s.near_talons,s.claw_pose,wrist)
 assert(cursor==pieces.size())
 fire=smoothstep(5.,14.,m.frame)*(1.-smoothstep(22.,31.,m.frame)) if m.state==Motion.State.ATTACK else 0.
 beat=pow(.5+.5*sin(m.seconds*6.),6.)*.32+.68*fire
 if m.state==Motion.State.ATTACK and m.hunt_move==Motion.Tactics.Hunt.HEART:
  beat=fire*(1.+.54*cos(m.frame*1.2))+smoothstep(17.,23.,m.frame)*(1.-smoothstep(23.,32.,m.frame))
  fire*=.34

func palette(tint:Color,shadow:bool=false)->PackedColorArray:
 for i:int in range(vertices.size()):
  if shadow: dark[i]=Color(clampf(.25-.5*vertices[i].y,0.,1.),0,0,tint.a)
  else: colors[i]=tint*masks[i]
 return dark if shadow else colors

func draw(c:Node2D,tint:Color,shadow:bool=false)->void:
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),faces,vertices,palette(tint,shadow),
  shade if shadow else uv,PackedInt32Array(),PackedFloat32Array(),ART.get_rid())
 if shadow: return
 for i:int in range(2):
  var point:Vector2=eye if i==0 else heart
  var power:float=(fire if i==0 else beat)*tint.a
  if power<.01: continue
  for j:int in range(1,6):
   c.draw_circle(point,.012*j,Color(1.,.026,.105,power*.12*(1.2-.17*j)))
  c.draw_circle(point,.009*power,Color(1.,.93,.77,power))

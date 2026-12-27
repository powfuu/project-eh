extends RefCounted

# Despiece en píxeles del homúnculo. Se triangula una vez por rig.
# Los dos pases (sombra y color) comparten exactamente la pose.
const Stride=preload("res://scripts/rival_stride.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const ART=preload("res://art/conceptos/Homunculo_Enemigo_v1.png")
const UNIT:=1./1458.
const EYE:=Vector2(835,340)
const GEM:=Vector2(577,559)
const JAW:=Vector2(733,353)
const NAPE:=Vector2(606,279)
const SKULL_SCALE:=UNIT*1.05
const NECK_LENGTH:=.068
var chest:Vector2
var neck_base:Vector2
var nape:Vector2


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
var neck_piece:Cut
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
  uv.append(p/ART.get_size()+Vector2(36,0)) # Tinta propia del Homúnculo.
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
  cut([282,1020,334,1020,338,1080,345,1156,337,1186,300,1190,290,1148,294,1096],depth)
 for i:int in range(3):
  cut([299,1173,319,1155,348,1154,365,1195,360,1272,334,1323,298,1375,256,1399,293,1310,306,1241],depth)

func upper_arm(depth:float)->void:
 cut([219,534,295,430,330,372,403,249,542,371,514,455,457,465,346,515,359,486,267,675,185,656],depth)

func _init()->void:
 # Brazo lejano, piernas, tronco, faldón, cabeza y brazo cercano.
 cut([535,580,638,529,641,632,783,894,811,960,729,1002,535,784,525,680],.9)
 hand(.91)
 leg(.9)
 leg(1.)
 # La nuca se prolonga bajo la cresta y bajo el hombro. Conservar todo
 # el ancho al rotar el cuello, incluso al cerrar la mandíbula.
 cut([472,284,567,246,641,292,687,361,634,439,541,480,469,430,436,352],.9)
 neck_piece=pieces.back()
 cut([262,431,269,339,439,261,545,212,693,291,727,404,636,543,471,685,436,802,304,737,307,674,353,555,370,461])
 # La axila queda oculta en el original. Completar la espalda con
 # la misma placa del hombro cuando se levanta el brazo.
 cut([329,458,353,372,403,287,493,348,508,407,461,461,358,510],.79)
 cut([306,721,438,790,445,718,568,884,481,830,460,1116,380,979,334,831,302,862])
 cut([15,951,244,794,268,1069,180,1183,158,1272,40,1117])
 # Una sola silueta de perfil, incluso al cambiar de apoyo.
 cut([193,112,283,20,643,21,764,137,819,162,887,241,930,328,912,424,889,454,866,454,826,426,799,415,783,359,660,335,526,259,323,204,413,159,563,155,511,119])
 cut([592,282,766,344,808,408,820,433,845,431,843,457,865,446,857,501,815,525,757,427,666,367])
 upper_arm(1.)
 cut([112,744,174,510,253,593,317,560,319,834,356,911,353,973,271,1016,226,844,126,788])
 hand(1.)
 # El perfil original sólo muestra el antebrazo lejano. Al cambiar de
 # apoyo queda a la vista su hombro, siempre por detrás del torso.
 var order:=faces
 faces=PackedInt32Array()
 upper_arm(.85)
 faces.append_array(order)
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

# La articulación nace en el pecho. El gesto sólo controla los ángulos,
# nunca la distancia entre el hombro, la nuca y la base del cráneo.
func anchor_head(s:Stride,gesture:Transform2D,m:Motion)->Transform2D:
 var shoulder:Vector2=s.upper_arm.pose*s.upper_arm.pivot
 var hip:Vector2=s.boots[0].hip.lerp(s.boots[1].hip,.5)
 var lean:=Vector2.DOWN.angle_to(hip-shoulder)
 neck_base=shoulder+Vector2(.053,-.037).rotated(lean)
 var gait:float=m.live.gaze_weight if m.live!=null else (1. if m.state==Motion.State.IDLE else 0.)
 var steady:=smoothstep(0.,1.,gait)
 var cue:=gesture.get_rotation()
 var action:=.05+.43*tanh((cue-.05)/.49)
 var gaze:=.055+.017*tanh(cue/.11)
 var pitch:=lerpf(action,gaze,steady)
 # La nuca acompaña la inclinación del torso sin duplicar el vaivén
 # de las patas. La mandíbula conserva su propio eje bajo el ojo.
 var compensation:float=.15*tanh((shoulder.y+.737)/.06)
 var bend:=lerpf(.36*(action-.05),-.32*(lean-.15)-compensation,steady)
 # El giro se absorbe en el pecho. La mirada conserva el ángulo de acecho
 # mientras la nuca pasa sobre el hombro de apoyo.
 var spin:=m.swivel
 var turn:=spin.yaw
 var neck_angle:=lerpf(-.64+bend,-PI*.5,turn)
 chest=shoulder.lerp(Vector2(-.064,shoulder.y+.026),turn)
 neck_base=chest+(neck_base-shoulder).lerp(Vector2(.046,-.036),turn)
 nape=neck_base+Vector2.from_angle(neck_angle)*NECK_LENGTH
 pitch=lerp_angle(pitch,gaze,spin.lead)-.012*spin.transfer
 var target:=nape+((EYE-NAPE)*SKULL_SCALE).rotated(pitch)
 return Transform2D(pitch,target-s.local(Stride.HOMUNCULUS_EYE).rotated(pitch))

# Al cambiar el apoyo el dedo central cae bajo la muñeca. Se orientan
# las tres uñas juntas para que el relevo de brazo no cambie su curva.
func settle_claw(grip:Stride.Talons,pose:Transform2D,wrist:Vector2,blend:float)->Transform2D:
 if blend<=0.: return pose
 var axis:Vector2=pose*grip.tip(1)-wrist
 var angle:=axis.angle_to(Vector2.DOWN)*blend
 return Transform2D(angle,wrist-wrist.rotated(angle))*pose

func position_skin(s:Stride,head:Transform2D,m:Motion)->void:
 cursor=0
 var spin:=m.swivel
 var turn:=spin.yaw
 var far:=s.far_claw.pose
 var back:Vector2=far*s.far_talons.wrist
 var anchor:=far*s.far_claw.pivot
 var wrist_y:=clampf(chest.y+.344,-.425,-.359)
 far.origin+=spin.paired(back,.182)-back+Vector2(0,.026*spin.transfer)
 far.origin.y+=(wrist_y-(far*s.far_talons.wrist).y)*turn
 back=far*s.far_talons.wrist
 var far_elbow:=anchor.lerp(Vector2(.158,chest.y+.144),turn)
 put(bone(Vector2(581,596),Vector2(746,954),far_elbow,back))
 fingers(s.far_talons,settle_claw(s.far_talons,far,back,turn),back)
 for i:int in [1,0]:
  var boot:Stride.Boot=s.boots[i]
  var lateral:=1. if i==1 else -1.
  var joint:=spin.paired(boot.joint,lateral*.121)
  var other:Stride.Boot=s.boots[1-i]
  joint.y=lerpf(joint.y,(boot.joint.y+other.joint.y)*.5,turn)
  var thigh:=spin.paired(boot.hip,lateral*.044)
  thigh.y=lerpf(thigh.y,(boot.hip.y+other.hip.y)*.5,turn)
  put(bone(Vector2(481,901),Vector2(601,1040),thigh,joint))

  var pitch:float=(boot.sole-boot.ankle).angle_to(boot.contact-boot.hinge)
  var sole:=spin.plant(boot.contact,i==1,.15,true)
  # Al intercambiar los apoyos, centrar el pie por la planta.
  sole.x-=.056*turn
  var foot:=pin(Vector2(489,1495),sole,lerp_angle(pitch,0.,turn))
  put(bone(Vector2(601,1040),Vector2(484,1343),joint,foot*Vector2(488,1343),UNIT*1.14))
  put(foot)
 var shoulder:=chest
 var hip:Vector2=s.boots[0].hip.lerp(s.boots[1].hip,.5)
 hip=spin.socket(hip,.0)
 # El pecho se centra entre los hombros antes de invertir el perfil.
 var sternum:=shoulder+Vector2(.045,-.017)*turn
 var body:=bone(Vector2(396,406),Vector2(392,847),sternum,hip,UNIT*1.1)
 eye=head*s.local(Stride.HOMUNCULUS_EYE)
 var skull:=pin(NAPE,nape,head.get_rotation(),SKULL_SCALE)
 # Una placa rígida solapada con el pecho y el cráneo cubre la unión.
 put(pin(NAPE,nape,(nape-neck_base).angle()+.64,SKULL_SCALE))
 # La arista superior de la coraza queda bajo la placa de la nuca.
 var torso:=pieces[cursor]
 put(body)
 if turn>0.:
  for i:int in range(torso.start,torso.end):
   var top:=1.-smoothstep(278.,449.,src[i].y)
   vertices[i]=vertices[i].lerp(nape,top*turn*.78)
 put(body*bone(Vector2(388,327),Vector2(404,479),Vector2(338,418),Vector2(347,606),.79))
 heart=body*GEM
 s.core_socket=heart
 var flutter:float=.055*sin(m.seconds*3.4)+m.weight*(.21+.11*sin(m.gait-.5))+.32*m.balance.x
 put(pin(Vector2(384,790),body*Vector2(384,790),body.get_rotation()+flutter*.35))
 put(pin(Vector2(212,871),hip+Vector2(-.044*(1.-turn),-.035),lerp_angle(flutter+.015,-.18,turn)))
 var bite:float=clampf(-.16+.30*m.effort.w+.067*m.vital.y+.1*m.intensity,-.43,.26)
 if m.hunt_move==Motion.Tactics.Hunt.BITE and m.state==Motion.State.ATTACK:
  bite+=.21*smoothstep(3.,11.,m.frame)*(1.-smoothstep(17.,23.,m.frame))
 var jaw:=skull*Transform2D(bite,JAW-JAW.rotated(bite))
 put(skull)
 put(jaw)
 var elbow:=spin.paired(s.upper_arm.pose*s.elbow,-.171)
 elbow.y=lerpf(elbow.y,chest.y+.144,turn)
 var wrist:Vector2=s.claw_pose*s.wrist
 var near:=s.claw_pose
 near.origin+=spin.paired(wrist,-.182)-wrist-Vector2(0,.026*spin.transfer)
 near.origin.y+=(wrist_y-(near*s.wrist).y)*turn
 wrist=near*s.wrist
 put(bone(Vector2(416,394),Vector2(226,614),shoulder,elbow))
 put(bone(Vector2(226,614),Vector2(305,932),elbow,wrist))
 fingers(s.near_talons,settle_claw(s.near_talons,near,wrist,turn),wrist)
 # Conservar el codo unido al antebrazo mientras el hombro sale de la axila.
 var mirror:=Transform2D.FLIP_X
 var reveal:=smoothstep(.0,.72,turn)
 var far_shoulder:=far_elbow.lerp(sternum+Vector2(.073,.0),reveal)
 put(mirror*bone(Vector2(416,394),Vector2(226,614),mirror*far_shoulder,mirror*far_elbow,UNIT*reveal))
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

extends RefCounted

const Guard=preload("res://scripts/guard_skin.gd")
const Motion=Guard.Motion
const Base=Guard.Base
const NECK:=Vector2(520,176)
const FREE:=Vector2(407,204)
const SOCKET:=Vector2(555,222)
const CUFF:=Vector2(675,226)
# Muslo, tibia y pie de cada lado, brazo libre, brazo armado y cabeza.
const PARTS:=[
 [302,429,367,359,379,384,344,450,318,444],
 [318,444,344,450,346,460,271,524,244,505,302,429],
 [244,505,271,524,262,552,310,598,309,611,182,611,182,555],
 [512,367,573,391,581,411,545,429,509,391],
 [545,429,581,411,593,422,554,519,510,509],
 [510,509,554,519,554,551,640,585,640,611,477,611,477,558],
 [329,239,395,192,422,209,363,254,354,246,341,242],
 [329,239,341,242,354,246,363,254,317,341,293,340,280,323],
 [293,340,317,341,332,385,312,413,304,438,257,432,257,367],
 [553,233,568,221,601,234,597,248,586,261,570,258],
 [586,261,597,248,601,234,668,207,680,237,594,273],
 [668,207,737,204,737,257,684,257,680,237],
 [470,132,565,0,610,0,610,161,579,189,546,178,515,183,501,167]
]
var seams:Array[Vector2i]=[]
var ends:=PackedInt32Array()
var poses:Array[Transform2D]=[]

const Move=Motion.Tactics.Move
# Ángulo y longitud hombro-puño (hasta la venda), giro de la cadena y del puño.
# Las longitudes están en píxeles del dibujo V3.
const WINDUP:={
 Move.REAP:Vector4(-.59,88.,.67,-.42), Move.SWEEP:Vector4(.38,81.,.79,.21),
 Move.LOW:Vector4(-.42,103.,.48,-.31), Move.RISE:Vector4(.93,99.,.34,.42),
 Move.SIGIL:Vector4(-.97,115.,.28,-.48), Move.BOLT:Vector4(-.36,74.,.45,-.26),
 Move.WAVE:Vector4(-.83,108.,.35,-.37)}
const STRIKE:={
 Move.REAP:Vector4(.08,134.,-.69,.08), Move.SWEEP:Vector4(-.18,134.,-.81,-.12),
 Move.LOW:Vector4(.53,134.,-.94,.27), Move.RISE:Vector4(-.51,134.,-1.11,-.33),
 Move.SIGIL:Vector4(-.86,131.,-.31,-.51), Move.BOLT:Vector4(-.49,131.,-.18,-.21),
 Move.WAVE:Vector4(.54,122.,-.37,.32)}
const FINISH:={
 Move.REAP:Vector4(.53,119.,-.85,.32), Move.SWEEP:Vector4(.15,97.,-1.08,.14),
 Move.LOW:Vector4(.73,102.,-.65,.36), Move.RISE:Vector4(-.96,110.,-1.24,-.57),
 Move.SIGIL:Vector4(-.57,103.,-.39,-.27), Move.BOLT:Vector4(-.72,89.,-.51,-.39),
 Move.WAVE:Vector4(.76,100.,-.51,.38)}

var arm:Vector4
var coil:float
var drive:float
var trail:float
var release:float

func sample(m:Motion,frame:float)->void:
 var move:int=m.hunt_move
 var step:float=m.weight*cos(m.gait-.32)
 var lag:float=m.weight*cos(m.gait-1.43)
 var rest:=Vector4(.033+.20*step+.037*m.vital.y,120.-10.*step,.26*lag+.046*m.vital.y,.11*lag)
 rest=rest.lerp(Vector4(.13,83.,-.18,-.16),m.pivot)
 arm=rest
 coil=0.
 drive=0.
 trail=0.
 release=0.
 if frame<=0. or not WINDUP.has(move): return
 # La pelvis sale primero. La mano se recoge antes de invertir la cadena.
 coil=smoothstep(0.,12.,frame)*(1.-smoothstep(12.,21.,frame))
 drive=smoothstep(11.,22.,frame)*(1.-smoothstep(26.,43.,frame))
 trail=smoothstep(23.,31.,frame)*(1.-smoothstep(31.,46.,frame))
 release=smoothstep(15.,23.,frame)*(1.-smoothstep(24.,33.,frame))
 var wind:Vector4=WINDUP[move]
 var hit:Vector4=STRIKE[move]
 var finish:Vector4=FINISH[move]
 arm=rest.lerp(wind,smoothstep(0.,12.,frame))
 arm=arm.lerp(hit,smoothstep(12.,23.,frame))
 arm.z=lerpf(lerpf(rest.z,wind.z,smoothstep(3.,16.,frame)),hit.z,smoothstep(16.,23.,frame))
 arm=arm.lerp(finish,smoothstep(23.,32.,frame))
 arm=arm.lerp(rest,smoothstep(32.,47.,frame))
 arm.z+=.24*sin(PI*smoothstep(33.,47.,frame))

func censer(s:Guard,body:Transform2D,m:Motion)->Transform2D:
 var root:Vector2=body*SOCKET
 var offset:Vector2=(s.wrist-CUFF).rotated(arm.w)*s.unit
 var axis:Vector2=Vector2.from_angle(arm.x)*arm.y*s.unit
 var pitch:float=arm.z
 var move:int=m.hunt_move
 var chain:Vector2=(s.point-s.wrist)*s.unit
 if release>0.:
  var height:float=Motion.Game.ENEMY_HEIGHT[Motion.Tactics.ACOLYTE/3]
  if move in [Move.BOLT,Move.WAVE]:
   # Resolver desde la brasa antes de limitar el brazo, también al recogerlo.
   var source:=Vector2(Motion.Tactics.CENSER_START,-Motion.Tactics.SHOT_HEIGHT if move==Move.BOLT else -.41)/height
   axis=axis.lerp(source-chain.rotated(pitch)-root-offset,release)
  elif move!=Move.SIGIL:
   var reach:float=Motion.Tactics.span(move,Motion.Tactics.ACOLYTE)/height
   var dx:float=reach-(root+axis+offset).x
   pitch=lerpf(pitch,acos(clampf(dx/chain.length(),-.98,.98))-chain.angle(),release)
 var grip:Vector2=root+axis.limit_length(135.*s.unit)+offset
 if m.swivel.yaw>0.:
  # Colgar la brasa sobre el eje del giro, sin estirar la cadena.
  var tuck:float=m.swivel.yaw
  grip=grip.lerp(Vector2(.053,-.54),tuck)
  var angle:float=acos(clampf(-.053/chain.length(),-1.,1.))-chain.angle()
  pitch=lerp_angle(pitch,angle,tuck)
 return s.pin(s.wrist,grip,pitch)

func cut(s:Guard,cuts:Array[PackedVector2Array])->void:
 for coords:Array in PARTS:
  # Continuar el fémur detrás del faldón al cruzar la pierna.
  if ends.size()==0:
   s.piece(s.polygon([382,325,399,332,358,403,339,397]),Color.WHITE,Vector2(402,418))
   s.piece(s.polygon([385,328,396,334,355,401,342,398]),Color(.78,.76,.76),Vector2(352,397))
  elif ends.size()==3:
   s.piece(s.polygon([440,329,452,316,542,390,531,407]),Color.WHITE,Vector2(402,418))
   s.piece(s.polygon([444,328,452,320,539,392,531,403]),Color(.83,.81,.81),Vector2(528,389))
  var polygon:PackedVector2Array=s.polygon(coords)
  cuts.append(polygon)
  s.piece(polygon,Color.WHITE)
  # Un único borde para cada articulación, incluso al cerrar el codo.
  if ends.size()%3!=0:
   for i:int in range(ends[-1],s.src.size()):
    var previous:int=s.src.find(s.src[i])
    if previous<i: seams.append(Vector2i(previous,i))
  ends.append(s.src.size())
  poses.append(Transform2D.IDENTITY)

func articulate(s:Guard,m:Motion,body:Transform2D,head:Transform2D,grip:Vector2,thighs:Array[Transform2D],shins:Array[Transform2D],boots:Array[Transform2D])->void:
 for side:int in range(2):
  poses[3*side]=thighs[side]
  poses[3*side+1]=shins[side]
  poses[3*side+2]=boots[side]
 var lean:float=body.get_rotation()
 var stride:float=m.weight*cos(m.gait-.35)
 var drag:float=m.weight*cos(m.gait-1.42)
 var upper:float=lean-.065-.29*stride-.29*coil+.34*drive+.12*trail
 var radius:float=lean-.09-.21*drag-.48*coil+.19*drive+.21*trail-.14*m.pivot
 var elbow:=Vector2(346,245)
 var wrist:=Vector2(303,343)
 poses[6]=s.pin(FREE,body*FREE,upper)
 poses[7]=s.pin(elbow,poses[6]*elbow,radius)
 poses[8]=s.pin(wrist,poses[7]*wrist,radius+.12*stride-.13*coil+.14*trail+.04*m.vital.y)
 # Resolver el codo por debajo de la línea hombro-muñeca. La mano
 # mantiene el anclaje de la cadena aunque cambie la dirección del péndulo.
 var hinge:=Vector2(590,254)
 var ring:=Vector2(702,257)
 poses[11]=s.pin(ring,grip,arm.w)
 var root:Vector2=body*SOCKET
 var end:Vector2=poses[11]*CUFF
 var axis:Vector2=end-root
 var a:float=SOCKET.distance_to(hinge)*s.unit
 var b:float=hinge.distance_to(CUFF)*s.unit
 var t:float=clampf(.5+.5*(a*a-b*b)/maxf(axis.length_squared(),.0001),-.95,.55)
 var r:float=a*a-axis.length_squared()*t*t
 # En el perfil V3 el codo queda por debajo del eje hombro-venda (Y positiva).
 var joint:Vector2=root+axis*t-axis.orthogonal().normalized()*sqrt(.5*(r+sqrt(r*r+.000001)))
 poses[9]=Base.bone(SOCKET,hinge,root,joint,s.unit)
 poses[10]=Base.bone(hinge,CUFF,joint,end,s.unit)
 poses[12]=head
 var first:int=0
 for part:int in range(ends.size()):
  var pose:Transform2D=poses[part]
  for i:int in range(first,ends[part]):
   s.vertices[i]=pose*s.src[i]
  first=ends[part]
 for pair:Vector2i in seams:
  var seam:Vector2=s.vertices[pair.x].lerp(s.vertices[pair.y],.5)
  s.vertices[pair.x]=seam
  s.vertices[pair.y]=seam

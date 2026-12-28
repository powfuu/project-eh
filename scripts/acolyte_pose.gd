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
var ends:=PackedInt32Array()
var poses:Array[Transform2D]=[]

func limit_reach(s:Guard,body:Transform2D,weapon:Transform2D,m:Motion)->Transform2D:
 var ring:=Vector2(702,257)
 var root:Vector2=body*SOCKET
 var offset:Vector2=(ring-CUFF).rotated(fist_angle(m))*s.unit
 var axis:Vector2=weapon*ring-offset-root
 var reach:float=133.*s.unit
 if axis.length()<=reach: return weapon
 # Cuando el brazo llega a su extensión, el incensario completa el arco.
 var grip:Vector2=root+axis.limit_length(reach)+offset
 var edge:Vector2=weapon*Vector2(704,383)
 var angle:float=-asin(clampf((edge.x-grip.x)/(126.*s.unit),-.94,.94))+.016
 return s.pin(ring,grip,angle)

func fist_angle(m:Motion)->float:
 return .16*m.stroke.x-.09*m.stroke.y+.055*m.weight*cos(m.gait-1.42)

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
  ends.append(s.src.size())
  poses.append(Transform2D.IDENTITY)

func articulate(s:Guard,m:Motion,body:Transform2D,head:Transform2D,grip:Vector2,thighs:Array[Transform2D],shins:Array[Transform2D],boots:Array[Transform2D])->void:
 for side:int in range(2):
  poses[3*side]=thighs[side]
  poses[3*side+1]=shins[side]
  poses[3*side+2]=boots[side]
 var load:float=m.stroke.x
 var hit:float=m.stroke.y
 var settle:float=m.stroke.w
 var lean:float=body.get_rotation()
 var stride:float=m.weight*cos(m.gait-.35)
 var drag:float=m.weight*cos(m.gait-1.42)
 var upper:float=lean-.065-.126*stride-.09*load+.12*hit+.055*settle
 var radius:float=lean-.09-.084*drag-.27*load+.036*hit-.14*m.pivot
 var elbow:=Vector2(346,245)
 var wrist:=Vector2(303,343)
 poses[6]=s.pin(FREE,body*FREE,upper)
 poses[7]=s.pin(elbow,poses[6]*elbow,radius)
 poses[8]=s.pin(wrist,poses[7]*wrist,radius+.053*stride+.04*m.vital.y)
 # Resolver el codo por debajo de la línea hombro-muñeca. La mano
 # mantiene el anclaje de la cadena aunque cambie la dirección del péndulo.
 var hinge:=Vector2(590,254)
 var ring:=Vector2(702,257)
 poses[11]=s.pin(ring,grip,fist_angle(m))
 var root:Vector2=body*SOCKET
 var end:Vector2=poses[11]*CUFF
 var axis:Vector2=end-root
 var a:float=SOCKET.distance_to(hinge)*s.unit
 var b:float=hinge.distance_to(CUFF)*s.unit
 var t:float=clampf(.5+.5*(a*a-b*b)/maxf(axis.length_squared(),.0001),.06,.55)
 var r:float=a*a-axis.length_squared()*t*t
 var joint:Vector2=root+axis*t+axis.orthogonal().normalized()*sqrt(.5*(r+sqrt(r*r+.000001)))
 poses[9]=Base.bone(SOCKET,hinge,root,joint,s.unit)
 poses[10]=Base.bone(hinge,CUFF,joint,end,s.unit)
 poses[12]=head
 var first:int=0
 for part:int in range(ends.size()):
  var pose:Transform2D=poses[part]
  for i:int in range(first,ends[part]):
   s.vertices[i]=pose*s.src[i]
  first=ends[part]

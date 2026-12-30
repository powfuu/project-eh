extends "res://scripts/procession_skin.gd"

const FEET:=Vector2(450,1218)
const BELT:=Vector2(550,550)
const NECK:=Vector2(686,310)
const SHOULDER:=Vector2(791,400)
const ELBOW:=Vector2(884,416)
const WRIST:=Vector2(1045,241)
const HOOK:=Vector2(1158,263)
const ANKLES:=[Vector2(156,1135),Vector2(757,1135)]
const KNEES:=[Vector2(267,904),Vector2(796,781)]
const HIPS:=[Vector2(392,607),Vector2(548,585)]
const THIGH:=[306.,330.]
const SHIN:=[344.,360.]
const STEP_INSET:=.034
const Oracle=preload("res://scripts/rival_oracle.gd")
# El antebrazo ya asciende 46 grados en reposo. El codo sube para
# invocar y se abre hacia delante para separar la cadena del rostro.
const CASTS:={
 Oracle.Move.SIGIL:[Vector4(32,8,19,65),Vector4(66,14,30,105),Vector4(18,4,8,24)],
 Oracle.Move.QUAKE:[Vector4(61,14,25,95),Vector4(-28,-73,-39,-17),Vector4(-10,-29,-14,8)],
 Oracle.Move.FROST:[Vector4(16,6,12,72),Vector4(-17,-62,-28,-5),Vector4(-8,-27,-9,21)],
 Oracle.Move.BOLT:[Vector4(-35,22,18,96),Vector4(18,-45,-16,41),Vector4(6,-15,-7,31)],
 Oracle.Move.WAVE:[Vector4(-42,-16,-7,54),Vector4(-12,-79,-41,-21),Vector4(23,-8,12,33)]}

func _init()->void:
 super(Motion.Tactics.ORACLE)

func panel(coords:Array,fill:=Vector2.ZERO)->void:
 piece(polygon(coords),Color.WHITE,fill)
 ends.append(src.size())

# Los extremos redondeados se solapan en la articulación. Los tres
# valores se toman del interior de los pliegues de la propia túnica.
func trouser(a:Vector2,b:Vector2,top:float,bottom:float)->void:
 var axis:=a.direction_to(b)
 var n:=axis.orthogonal()
 var mid:=a.lerp(b,.55)
 piece(PackedVector2Array([a-axis*26.,a+n*top,mid+n*bottom*1.16,b+n*bottom,
  b+axis*24.,b-n*bottom,mid-n*bottom*1.25,a-n*top]),Color.WHITE,Vector2(578,823))
 piece(PackedVector2Array([a+n*top*.84,mid+n*bottom,b+n*bottom*.82,
  b-axis*29.,mid-n*bottom*.67,mid+axis*8.,a-n*top*.34]),Color.WHITE,Vector2(637,737))
 piece(PackedVector2Array([a+n*top*.79,mid+n*bottom*.88,b+n*bottom*.62,
  mid+n*bottom*.41]),Color.WHITE,Vector2(670,666))
 ends.append(src.size())

func sentry()->void:
 art=Atlas.texture(rival)
 wrist=HOOK
 point=Vector2(1158,531)
 unit=1./1208.
 origin=-FEET*unit
 size=art.get_size()*unit
 center_x=origin.x+size.x*.5
 # Las botas quedan detrás del faldón. Solapar los puños al flexionar.
 for side:int in 2:
  var start:int=src.size()
  trouser(HIPS[side],KNEES[side],83.,57.)
  # El atlas solo muestra completa la greba del primer plano.
  # Ambas usan ese recorte y se articulan desde sus propios tobillos.
  trouser(KNEES[1],ANKLES[1],55.,33.)
  piece(polygon([743,759,793,728,866,771,794,1009,728,1029,725,879,760,826]),Color.WHITE)
  piece(polygon([712,1027,797,1003,790,1145,709,1156]),Color.WHITE)
  ends[-1]=src.size()
  panel([699,1224,714,1126,787,1126,932,1224])
  if side==0:
   for i:int in range(start,src.size()): masks[i]*=Color(.81,.81,.84)
 # Manga y antebrazo del péndulo, detrás de la esclavina.
 panel([753,355,860,340,918,393,908,470,760,453])
 panel([860,428,891,378,1023,217,1061,259,916,459,896,451])
 panel([1100,263,1210,263,1210,616,1100,616])
 panel([1019,223,1124,163,1203,190,1203,285,1169,285,1165,263,1057,268])
 # Forro, paño trasero, pliegue delantero y faja. La costura queda
 # oculta tras la cinta granate incluso en el cambio de apoyo.
 skirt_start=ends.size()-1
 panel([313,765,441,542,576,530,648,715,552,840,406,912],Vector2(626,777))
 panel([218,931,353,843,366,734,353,675,365,597,523,513,533,551,410,782,425,798,414,920,328,983,359,921])
 panel([351,1036,427,1002,486,909,494,858,542,798,547,682,566,667,566,550,607,566,623,616,778,708,707,805,648,923,660,878,548,1040,575,960,461,1060])
 panel([412,782,534,550,565,545,563,666,542,680,539,798,492,855,481,906,440,962,417,1036,418,967,436,801])
 # Torso, capa posterior, brazo libre y cuello.
 panel([268,824,312,708,339,653,390,651,378,785,305,881,328,817],Vector2(626,777))
 panel([333,436,535,243,630,249,738,358,850,373,785,491,741,496,740,587,635,541,630,630,444,646,350,699,354,636,337,577,377,439])
 panel([35,1008,34,486,264,321,576,315,446,475,380,441,302,450,280,574,289,679,241,743,222,849])
 panel([285,578,312,435,383,423,330,579])
 panel([279,577,335,568,339,677,282,691])
 panel([232,798,244,760,273,735,290,679,335,668,350,722,360,756,344,798,340,755,331,747,314,785,319,807,338,843,306,821,301,789,287,830,307,858,278,844,270,818,261,853,245,814,248,790,240,832])
 panel([104,540,119,389,274,319,523,257,591,245,667,272,682,370,644,464,570,479,500,457,354,431,305,445,223,505])
 panel([302,261,311,1,908,1,907,333,817,282,820,375,724,345,674,359,621,266,567,267])

var steps:PackedVector2Array=PackedVector2Array([Vector2.ZERO,Vector2.ZERO])
var skirt_start:int

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var phase:float=m.gait
 var walk:float=m.weight
 var breath:float=sin(m.seconds*2.35)
 # La ilustración ya tiene una guardia abierta. Centrar cada recorrido
 # sobre su tobillo sin añadir la separación de la malla de referencia.
 for side:int in 2:
  var boot:Stride.Boot=s.boots[side]
  var travel:float=boot.contact.x-boot.rest.x
  var offset:float=(.018 if side==1 else -.018)-boot.rest.x
  var lift:float=clampf(-boot.contact.y/.045,0.,1.)
  var narrow:float=STEP_INSET*walk*(1. if side==0 else -1.)
  steps[side]=Vector2((travel-walk*offset)*smoothstep(0.,.36,walk)+narrow,-.062*lift*walk)
 var swing:float=clampf((steps[1].x-steps[0].x+2.*STEP_INSET*walk)*3.25,-1.,1.)
 var lag:float=.77*swing+.23*walk*cos(phase-.65)
 var load_shift:float=walk*cos(phase*2.-.67)
 var lean:float=clampf(m.body.x,-.23,.23)+.018*swing+.009*breath
 var drift:=Vector2(.68*m.body.w+.012*swing,clampf(m.body.y,-.04,.05)+.013*load_shift+.003*breath)
 var waist:Vector2=(BELT-FEET)*unit+drift
 var body:=pin(BELT,waist,lean)
 # Cada paño pivota sin escalar los pliegues. El delantero se recoge
 # sobre la rodilla y el trasero acompaña la salida del talón.
 var trailing:=pin(BELT,waist,.065*lag-.19*steps[0].x+.13*lean)
 var leading:=pin(BELT,waist,-.062*swing+.22*steps[1].y+.09*lean)
 for side:int in 2:
  var ankle:Vector2=ANKLES[side]
  var knee:Vector2=KNEES[side]
  var delta:Vector2=steps[side]
  var lift:float=-delta.y/.062
  var heel:Vector2=(ankle-FEET)*unit+delta
  # Resolver la rodilla desde los dos apoyos, independiente del paño.
  var hip_at:Vector2=waist+(HIPS[side]-BELT)*unit
  var axis:Vector2=hip_at.direction_to(heel)
  var span:float=maxf(.001,hip_at.distance_to(heel))
  var thigh:float=THIGH[side]*unit
  var calf:float=SHIN[side]*unit
  # Reservar flexión al final de la zancada para evitar bloquear la rodilla.
  var limit:float=thigh+calf-.009
  var margin:float=maxf(.0,.032-absf(span-limit))
  var reach:float=minf(span,limit)-margin*margin/.128
  var along:float=(reach*reach+thigh*thigh-calf*calf)/(2.*reach)
  var joint:Vector2=hip_at+axis*(along+.5*(span-reach))+axis.orthogonal()*sqrt(maxf(0.,thigh*thigh-along*along))
  var roll:float=.23*lift*cos(phase+PI*side)
  var shoe:=pin(ANKLES[1],heel,roll)
  put(Base.bone(HIPS[side],knee,hip_at,joint,unit))
  put(Base.bone(KNEES[1],ANKLES[1],joint,heel,unit))
  put(shoe)
 var cast:=Vector4.ZERO
 if m.state==Motion.State.ATTACK and CASTS.has(m.hunt_move):
  cast=Oracle.gesture(m.hunt_move,m.frame,CASTS)*(PI/180.)
 var shoulder:Vector2=body*SHOULDER
 var upper:=pin(SHOULDER,shoulder,lean+.21*swing-cast.x)
 var lower:=pin(ELBOW,upper*ELBOW,lean+.17*lag-cast.y)
 var palm:=pin(WRIST,lower*WRIST,lean+.09*lag-cast.z)
 hand=palm*HOOK
 var pendulum:=pin(HOOK,hand,.19*lag+.046*sin(m.seconds*2.35-.8)+.33*m.stroke.x-.47*m.stroke.y+.13*m.stroke.w)
 tip=pendulum*point
 put(upper)
 put(lower)
 put(pendulum)
 put(palm)
 put(pin(BELT,waist,.08*lean))
 put(trailing)
 put(leading)
 put(pin(BELT,waist,.033*lag+.11*lean))
 put(trailing)
 put(body)
 put(pin(Vector2(355,410),body*Vector2(355,410),lean+.046*lag+.013*breath+.055*m.stroke.y))
 var elbow:=Vector2(310,572)
 var sleeve:=Vector2(344,448)
 var free_upper:=pin(sleeve,body*sleeve,lean-.47*swing-.37*cast.w)
 put(free_upper)
 var free_arm:=pin(elbow,free_upper*elbow,lean-.51*lag-.16*walk-.85*cast.w)
 put(free_arm)
 var cuff:=Vector2(310,676)
 put(pin(cuff,free_arm*cuff,lean-.39*lag-.12*walk-.84*cast.w))
 put(body)
 var head:=pin(NECK,body*NECK,.52*lean+.021*lag+.016*breath+.36*m.detail.x)
 eye=head*Vector2(856,195)
 crown=head*Vector2(550,13)
 put(head)
 assert(cursor+1==ends.size())

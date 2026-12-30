extends RefCounted

# Dos soldados comparten los apoyos, pero cada ilustración tiene su propio
# despiece. Las coordenadas de las piezas y las bisagras están en píxeles.
const Base=preload("res://scripts/homunculus_skin.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Stride=preload("res://scripts/rival_stride.gd")
const KNIGHT=preload("res://art/conceptos/Vigia_sin_carne_Enemigo_v9.png")
const SENTRY=preload("res://art/conceptos/Vigia_sin_carne_F_v2.png")
var art:Texture2D
var veteran:bool
const SOLDIER_ART=preload("res://art/conceptos/Soldado24_v1.png")
const LANCE_ART=preload("res://art/conceptos/Lancero26_v3.png")

static func texture_for(id:int)->Texture2D:
 if id==Motion.Tactics.SOLDIER: return SOLDIER_ART
 if id==Motion.Tactics.LANCER: return LANCE_ART
 return KNIGHT if id==Motion.Tactics.SENTINEL else SENTRY

static func base_for(id:int)->Vector2:
 if id==Motion.Tactics.SOLDIER: return Vector2(586,1135)
 if id==Motion.Tactics.LANCER: return Vector2(504,990)
 return Vector2(425,1458) if id==Motion.Tactics.SENTINEL else Vector2(414,1341)

static func scale_for(id:int)->float:
 if id==Motion.Tactics.SOLDIER: return 1./1075.
 if id==Motion.Tactics.LANCER: return 1./975.
 return 1./(1310. if id==Motion.Tactics.SENTINEL else 1301.)

var unit:float
var origin:Vector2
var size:Vector2
var center_x:float
var src:=PackedVector2Array()
var vertices:=PackedVector2Array()
var uv:=PackedVector2Array()
var shade:=PackedVector2Array()
var colors:=PackedColorArray()
var masks:=PackedColorArray()
var faces:=PackedInt32Array()
var ends:=PackedInt32Array([0])
var cursor:int
var tip:Vector2
var hand:Vector2
var eye:Vector2
var crown:Vector2
var flare:float
var sweep:float
var arc:=PackedVector2Array()

func piece(poly:PackedVector2Array,ink:Color,fill:=Vector2.ZERO)->void:
 var triangles:=Geometry2D.triangulate_polygon(poly)
 assert(not triangles.is_empty(),"Recorte %d"%ends.size())
 for i:int in triangles: faces.append(src.size()+i)
 for v:Vector2 in poly:
  var sample:=v if fill==Vector2.ZERO else fill+(v-poly[0])*.009
  uv.append(sample/art.get_size()+Vector2(6,0))
  shade.append(sample/art.get_size()-Vector2(2,0))
  masks.append(ink)
 src.append_array(poly)

func polygon(coords:Array)->PackedVector2Array:
 var poly:=PackedVector2Array()
 for i:int in range(0,coords.size(),2): poly.append(Vector2(coords[i],coords[i+1]))
 return poly

# Las dos tibias y el faldón quedan parcialmente ocultos por la espada
# en reposo. Recortar el acero y reconstruir lo oculto en la capa inferior.
func shaft(a:Vector2,b:Vector2,radius:float)->void:
 var n:Vector2=(b-a).orthogonal().normalized()
 var sample:=Vector2(618,217) if veteran else Vector2(785,128)
 for band:int in range(3):
  var left:float=[-radius-6.,-radius,-radius*.38][band]
  var right:float=[radius+6.,radius,radius][band]
  var tone:Color=[Color(.16,.15,.18),Color(.61,.55,.57),Color(.94,.92,.89)][band]
  piece(PackedVector2Array([a+n*left,b+n*left,b+n*right,a+n*right]),tone,sample)

func cut(coords:Array,ink:=Color.WHITE,fill:=Vector2.ZERO)->void:
 var index:=ends.size()-1
 var poly:=polygon(coords)
 if index==5:
  if veteran: shaft(Vector2(736,1061),Vector2(663,1206),25.)
  else: shaft(Vector2(751,930),Vector2(678,1115),22.)
 if index==7:
  if veteran: shaft(Vector2(428,837),Vector2(330,1034),38.)
  else: shaft(Vector2(441,776),Vector2(351,955),27.)
 if index in [4,5,7,8,11,12] and fill==Vector2.ZERO:
  var blade:=polygon([184,980,301,789,359,806,321,837,979,1258,966,1346,265,954,234,1006]) if veteran else polygon([267,901,366,734,406,762,370,802,867,1050,853,1163,335,884,304,924])
  for part:PackedVector2Array in Geometry2D.clip_polygons(poly,blade): piece(part,ink)
 else: piece(poly,ink,fill)
 if index==10 and veteran:
  # Completar los pliegues que quedaban bajo la espada.
  piece(polygon([420,798,499,862,445,1172,392,1156]),Color(.205,.198,.245),Vector2(618,217))
  piece(polygon([533,822,597,951,577,1198,548,1236,545,1083]),Color(.24,.23,.27),Vector2(618,217))
  piece(polygon([464,792,497,936,462,1253,441,1204]),Color(.125,.12,.166),Vector2(618,217))
 ends.append(src.size())

func _init(elite:bool)->void:
 veteran=elite
 var id:=Motion.Tactics.SENTINEL if elite else Motion.Tactics.WATCHMAN
 art=texture_for(id)
 unit=scale_for(id)
 origin=-base_for(id)*unit
 size=art.get_size()*unit
 center_x=origin.x+size.x*.5
 if elite: knight()
 else: sentry()
 colors.resize(src.size())
 vertices.resize(src.size())

func knight()->void:
 # Capa, brazo libre y mano del fondo.
 cut([89,755,168,571,340,402,438,409,409,613,360,659,374,552,302,548,225,607,222,751])
 cut([608,448,693,494,681,615,698,655,653,679,593,668,598,603],Color(.85,.85,.89))
 cut([639,647,678,621,849,737,808,828,633,697])
 cut([775,794,822,750,983,777,972,941,778,938])
 # Pierna del fondo. La hoja tapa la tibia en la lámina original.
 cut([562,824,617,848,755,923,819,1000,771,1067,692,995,597,921])
 cut([742,1004,811,1017,763,1099,685,1364,566,1361,642,1131,699,1061])
 cut([534,1459,586,1343,672,1349,865,1410,878,1468])
 cut([281,1068,346,916,431,803,475,840,363,1088])
 cut([305,996,374,1043,255,1190,148,1405,61,1372,164,1153])
 cut([41,1467,95,1347,172,1373,313,1432,308,1480])
 # Faldón interior y dos secciones que dejan libre la trayectoria del acero.
 cut([385,718,565,702,629,1103,606,1244,462,1326,368,1233,387,945],Color(.68,.69,.7),Vector2(485,836))
 cut([367,694,574,686,752,946,605,870,631,1044,291,850,337,792])
 cut([383,997,632,1149,604,1329,451,1380,422,1340,260,1348,306,1241,380,1077])
 cut([342,613,473,661,543,648,603,755,347,728])
 # Columna, cráneo, cuello alto y hombrera.
 cut([368,466,488,377,668,433,643,550,559,656,535,681,423,660,437,590])
 cut([495,275,486,131,737,124,761,317,705,341,665,320,635,300,614,292,610,326,545,317])
 cut([609,291,631,294,658,314,704,338,720,347,714,376,666,367,620,347])
 cut([472,355,513,274,555,302,716,370,753,352,700,578,620,470,507,454])
 cut([274,527,332,355,482,263,593,351,574,439,493,462,394,531])
 # Húmero, antebrazo y espada con el puño en una pieza rígida.
 cut([288,552,380,487,427,483,366,599,323,615])
 cut([290,545,363,594,254,817,177,810,208,677])
 cut([87,782,160,797,191,782,248,803,267,857,303,798,345,818,319,859,963,1287,955,1314,262,939,233,995,195,977,216,923,158,893,94,866])

func sentry()->void:
 # El lino ha perdido el tinte. Oscurecer sólo la tela y mantener el hueso.
 var moss:=Color(.46,.48,.54)
 var cloth:=Color(.76,.74,.78)
 cut([167,570,249,318,562,212,493,348,409,397,339,482],moss)
 cut([689,413,748,417,742,533,712,600,641,578],Color(.81,.8,.83))
 cut([678,575,712,538,913,675,866,728,685,627])
 cut([847,693,899,659,1059,709,1080,873,842,868])
 cut([561,665,615,704,791,845,799,920,717,922,589,763])
 cut([744,865,810,877,699,1260,594,1254,654,1081,715,922])
 cut([584,1344,624,1236,694,1231,911,1290,913,1350])
 cut([295,963,403,741,469,770,398,979])
 cut([313,930,402,956,218,1252,95,1258,153,1125])
 cut([61,1357,92,1235,174,1220,355,1315,353,1360])
 cut([409,630,558,624,590,856,544,916,454,743,375,814],cloth,Vector2(532,773))
 cut([334,711,391,580,545,568,717,752,694,788,586,688,647,965,361,810],cloth)
 cut([500,822,548,858,537,977,526,946,510,1015,515,923],cloth,Vector2(531,792))
 cut([336,768,391,529,467,575,615,590,557,664,406,653],cloth)
 cut([438,553,513,298,587,247,717,380,696,462,631,540,555,518,513,599,436,576])
 cut([659,218,675,26,942,20,976,223,907,296,855,276,804,225,772,221,727,300])
 cut([774,215,807,226,837,262,853,281,892,304,858,348,765,276])
 cut([533,234,650,187,719,221,677,253,815,333,759,551,707,448,609,276],moss)
 cut([465,273,561,224,639,254,627,297,554,296,485,344],moss)
 cut([337,476,509,272,570,247,607,297,436,474,420,507,362,517])
 cut([361,461,405,490,306,732,232,727])
 cut([151,711,315,716,344,778,362,739,405,766,369,811,868,1059,859,1169,329,873,303,924,269,902,288,865,184,827])

func put(matrix:Transform2D)->void:
 for i:int in range(ends[cursor],ends[cursor+1]): vertices[i]=matrix*src[i]
 cursor+=1

# Sólo el extremo libre recibe toda la oscilación. La costura sigue el
# mismo anclaje que el hombro o el cinturón, también durante el golpe.
func fabric(matrix:Transform2D,anchor:Vector2,drop:float,drag:float,wave:float,phase:float)->void:
 for i:int in range(ends[cursor],ends[cursor+1]):
  var local:=src[i]-anchor
  var free:=smoothstep(.06,1.,local.length()/drop)
  var angle:=free*(drag+wave*sin(phase-free*1.65+local.x*.004))
  vertices[i]=matrix*(anchor+local.rotated(angle))
 cursor+=1

func pin(anchor:Vector2,to:Vector2,angle:float)->Transform2D:
 return Base.pin(anchor,to,angle,unit)

# Articulaciones del Soldado y el Lancero. La mano se coloca dentro del
# alcance antes de resolver el codo. Solo gira la ilustración de cada hueso.
func wrist_target(start:Vector2,target:Vector2,reach:float)->Vector2:
 var v:Vector2=target-start
 # Al plegar el brazo, pasar por debajo del hombro sin invertir el codo.
 var fold:float=.11*(1.-smoothstep(.085,.20,absf(v.x)))
 v.y=maxf(v.y,fold)
 var length:float=v.length()
 var slack:float=reach-length
 var extension:float=reach-.5*(slack+sqrt(slack*slack+.00016))
 return start+v*(extension/length)

func rigid_pair(a:Vector2,b:Vector2,c:Vector2,start:Vector2,end:Vector2,bend:float)->void:
 var upper:float=a.distance_to(b)*unit
 var lower:float=b.distance_to(c)*unit
 var axis:Vector2=start.direction_to(end)
 var length:float=clampf(start.distance_to(end),absf(upper-lower)+.001,upper+lower-.0005)
 var along:float=.5*(length+(upper*upper-lower*lower)/length)
 var height:float=sqrt(maxf(0.,upper*upper-along*along))
 var origin_joint:Vector2=end-axis*length
 var joint:Vector2=origin_joint+axis*along+axis.orthogonal()*height*bend
 put(pin(a,origin_joint,(b-a).angle_to(joint-origin_joint)))
 put(pin(b,joint,(c-b).angle_to(end-joint)))

func leg(boot:Stride.Boot,hip:Vector2,front:bool,swivel:Motion.Turn)->void:
 var root:=Vector2(523,771) if front else Vector2(429,788)
 var knee:=Vector2(763,1015) if front else Vector2(321,1057)
 var ankle:=Vector2(623,1364) if front else Vector2(127,1382)
 var sole:=Vector2(624,1440) if front else Vector2(129,1458)
 if not veteran:
  root=Vector2(542,654) if front else Vector2(458,681)
  knee=Vector2(749,889) if front else Vector2(360,957)
  ankle=Vector2(660,1246) if front else Vector2(148,1256)
  sole=Vector2(658,1332) if front else Vector2(142,1341)
 var contact:=swivel.plant(boot.contact,front,.165)
 var pitch:float=(boot.sole-boot.ankle).angle_to(contact-boot.hinge)
 pitch=clampf(pitch,-atan2(maxf(0.,-contact.y),.058),atan2(maxf(0.,-contact.y),.19))
 var foot:=pin(sole,contact,pitch)
 var hinge:=foot*ankle
 var axis:=hinge-hip
 var half:float=.279 if front else .292
 var extra:=half*half-axis.length_squared()*.25
 var bend:=sqrt(.5*(extra+sqrt(extra*extra+.000035)))
 var joint:=hip.lerp(hinge,.48)+axis.orthogonal().normalized()*bend*(1.-.72*swivel.yaw)
 put(Base.bone(root,knee,hip,joint,unit))
 put(Base.bone(knee,ankle,joint,hinge,unit))
 put(foot)

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var t:=m.seconds
 var pulse:=m.vital.x
 var swing:=m.weight*tanh((s.boots[1].contact.x-s.boots[0].contact.x)*3.6)
 var trail:=m.weight*sin(m.gait-.78)
 var limp:=0. if veteran else .017*m.weight*sin(m.gait+.35)
 var load:=m.balance
 var root:=Vector2(471,710) if veteran else Vector2(487,633)
 var hip:=Vector2(load.y*.73+.012*swing,-.551+load.z*.67+.012*m.weight*cos(2.*m.gait)+limp)
 hip+=Vector2(m.body.w*.34,m.body.y*.32+.022*m.landing+.042*m.intensity)
 var tilt:=.76*load.x+.36*m.body.x+.01*pulse+limp+.1*m.intensity-.08*m.tuck
 # El peso pasa por la cadera antes de llegar al cuello y al paño.
 var turn:=0.
 var drag:=0.
 if veteran:
  hip.y+=.005*m.weight*sin(2.*m.gait-.5)
  tilt+=.018*swing
  turn=.024*m.weight*sin(m.gait+.58)+.014*sin(2.2*t+.45)
  drag=.055*trail+.024*sin(2.2*t-.82)
  if m.state==Motion.State.ATTACK:
   var past:=Motion.Repertoire.trunk(Motion.Tactics.SENTINEL,m.hunt_move,maxf(0.,m.frame-3.))
   drag+=clampf((load.x-past.x)*.58,-.13,.13)
   turn-=.05*smoothstep(0.,9.,m.frame)*(1.-smoothstep(20.,34.,m.frame))
 # El hombro precede al corte. La cabeza fija el blanco y el paño sigue
 # el cambio de apoyo, incluso al ceder terreno.
 var coil:=m.stroke.x
 var release:=m.stroke.y
 tilt+=.035*release-.026*coil+.023*m.weight
 turn-=.038*coil+.019*release
 if not veteran:
  drag=.055*trail+.09*coil-.08*release
  turn+=.018*sin(3.2*t-.38)+.031*swing
 var spin:=m.swivel
 # El libro resuelve la pose directamente. En combate fundir el reposo
 # con la salida del paso o la carga sin alterar el cuadro de contacto.
 var rest:=m.live.rest_guard if m.live!=null else (1. if m.state==Motion.State.IDLE else 0.)
 rest=smoothstep(0.,1.,rest)*(1.-spin.yaw)
 var phase:=t*(2.08 if veteran else 2.54)+.29*sin(1.47*t)
 var shift:=rest*sin(phase)
 var follow:=rest*sin(phase-.65)
 var check:=rest*Motion.Homunculus.pulse(t,5.7 if veteran else 4.65,.58,.29)
 var a:=m.articulation
 if veteran:
  # Contrapeso bajo la coraza. Recoge la guardia y comprueba la distancia.
  hip+=Vector2(.021*shift-.012*check,.012*follow+.009*check)
  tilt+=.028*follow-.042*check
  turn+=.029*shift+.067*check
  a+=Vector4(4,6,8,-5)*follow+Vector4(3,10,14,-7)*check
 else:
  # Cede una rodilla. La muñeca y el maxilar se descuelgan antes de recobrar el apoyo.
  hip+=Vector2(.025*shift+.015*check,.016*follow+.023*check)
  tilt+=.041*follow+.049*check
  turn+=.045*shift+.082*check
  a+=Vector4(-5,7,9,7)*follow+Vector4(-6,-5,-8,9)*check
 drag+=.095*rest*sin(phase-1.18)+.049*check
 hip=spin.socket(hip,.012)
 tilt-=spin.yaw*(.24 if veteran else .43)
 turn+=.24*spin.lead-.055*spin.transfer
 # La rodilla recibe el peso antes del cruce. Las telas siguen al hombro.
 hip.y+=(.014 if veteran else .023)*maxf(0.,spin.transfer)
 drag+=.24*spin.transfer
 var body:=pin(root,hip,tilt)
 var neck:=Vector2(586,316) if veteran else Vector2(744,239)
 # La nuca dirige el giro. Desplazar el conjunto desde la pelvis para
 # que ambos perfiles crucen el mismo eje sin separar cráneo y collar.
 var pitch:=tilt*.43+turn+.42*m.detail.x+.012*m.vital.y+.065*m.intensity
 var head:=pin(neck,body*neck,pitch)
 if spin.lead>0.:
  var center:=head*(Vector2(627,242) if veteran else Vector2(817,172))
  var offset:=Vector2(-center.x*spin.lead,.016*spin.yaw)
  hip+=offset
  body.origin+=offset
  head.origin+=offset
 eye=head*(Vector2(687,280) if veteran else Vector2(890,196))
 crown=head*(Vector2(613,151) if veteran else Vector2(807,48))
 var folds:=m.live.folds if m.live!=null else Vector3.ZERO
 var cloth:=.025*sin(3.1*t)+.04*trail+.29*folds.x
 var ripple:=.026+.036*m.weight+.04*absf(folds.y)
 var seam:=Vector2(435,426) if veteran else Vector2(517,281)
 fabric(pin(seam,body*seam,tilt+cloth+.44*drag),seam,433.,.72*folds.y,ripple,4.2*t)
 # El codo se cierra antes de la media vuelta y deja pasar la hoja
 # por debajo de la línea de los ojos. Guardar la longitud del acero.
 a=a.lerp(Vector4(5,112,23,22),spin.yaw)
 # El brazo libre equilibra la rotación del hombro armado.
 var socket:=Vector2(645,494) if veteran else Vector2(716,417)
 var elbow:=Vector2(641,653) if veteran else Vector2(697,570)
 var wrist:=Vector2(807,788) if veteran else Vector2(880,698)
 var arm_angle:=tilt+.18*swing+.15*coil-.13*release-deg_to_rad(a.w)*.64
 var elbow_angle:=.08*trail-deg_to_rad(a.w)*.86+.038*pulse
 # Al orientar el pecho, el brazo libre recoge el otro lado de la guarda.
 var close:=smoothstep(.25,1.,spin.yaw)
 arm_angle=lerp_angle(arm_angle,-.58,close)
 elbow_angle=lerp_angle(elbow_angle,1.66,close)
 var arm:=pin(socket,spin.paired(body*socket,.073),arm_angle)
 var fore:=pin(elbow,arm*elbow,elbow_angle)
 put(arm)
 put(fore)
 put(pin(wrist,fore*wrist,lerp_angle(fore.get_rotation()+.06*m.vital.y+.13*m.stroke.y,1.9,close)))
 leg(s.boots[1],spin.paired(hip+Vector2(.065,.064),.05),true,spin)
 leg(s.boots[0],spin.paired(hip+Vector2(-.041,.059),-.05),false,spin)
 var hem:=.25*drag+.17*tilt+.035*trail+.018*sin(3.*t-.78)+.46*folds.z
 var drop:=580. if veteran else 334.
 for layer:int in range(3):
  var lag:=float(layer)*.57
  var sway:=lerpf(folds.z,folds.y,layer*.29)
  fabric(pin(root,hip,hem),root,drop,.38*sway,ripple*.72,3.8*t-lag)
 put(pin(root,hip,.27*tilt))
 put(body)
 put(head)
 var jaw:=Vector2(622,305) if veteran else Vector2(791,237)
 var slack:float=(.038 if veteran else .063)*(.6+.4*sin(3.2*t)+1.4*m.stroke.x+1.6*m.intensity)
 slack+=check*(.046 if veteran else .12)
 put(pin(jaw,head*jaw,head.get_rotation()+slack))
 if veteran:
  put(body)
 else:
  fabric(body,Vector2(636,269),287.,-.24*folds.y,.025,4.3*t-.6)
 # El hombro sale de debajo de la hombrera. La mano y la guarda
 # comparten la misma transformación incluso durante una interrupción.
 var shoulder:=Vector2(411,456) if veteran else Vector2(559,289)
 var joint:=Vector2(318,577) if veteran else Vector2(386,484)
 var fist:=Vector2(207,854) if veteran else Vector2(277,788)
 var point:=Vector2(942,1296) if veteran else Vector2(833,1138)
 var committed:=smoothstep(45.,106.,a.x)
 var pivot:=body*shoulder+Vector2(.079*committed+.008*swing,0)
 pivot=spin.paired(pivot,-.06)
 var upper:=pin(shoulder,pivot,tilt*.24-deg_to_rad(a.x)+.16*swing+.09*m.intensity+.52*spin.yaw)
 var fore_angle:=deg_to_rad(-a.y)+.11*trail+.026*m.vital.y
 if spin.yaw>0.:
  # Conducir la empuñadura por el eje. Resolver los dos segmentos del
  # brazo sin acortar la espada ni atravesar la losa.
  var radius:=joint.distance_to(shoulder)*unit
  var forearm:=fist.distance_to(joint)*unit
  var axis:=Vector2(.0,-.71 if veteran else -.62)-pivot
  var cosine:float=(radius*radius+axis.length_squared()-forearm*forearm)/(2.*radius*axis.length())
  var bend:=axis.angle()+acos(clampf(cosine,-1.,1.))
  var reach:=pivot+Vector2.from_angle(bend)*radius
  var lift:=bend-(joint-shoulder).angle()
  var aim:=(axis+pivot-reach).angle()-(fist-joint).angle()
  upper=pin(shoulder,pivot,lerp_angle(upper.get_rotation(),lift,spin.lead))
  fore_angle=lerp_angle(fore_angle,aim,spin.lead)
 var lower:=pin(joint,upper*joint,fore_angle)
 hand=lower*fist
 var base:float=(point-fist).angle()
 var blade_angle:=base-deg_to_rad(a.z)+.058*trail+.017*pulse
 blade_angle=lerpf(blade_angle,PI*.5,spin.lead)
 var length:=point.distance_to(fist)*unit
 # Límite del filo relativo a la losa, sin comprimir el brazo.
 var ground:=asin(clampf((-.014-hand.y)/length,-1.,1.))
 blade_angle=minf(blade_angle,ground)
 if veteran and m.state==Motion.State.ATTACK and m.hunt_move in [Motion.Tactics.Move.CRUSH,Motion.Tactics.Move.POUNCE]:
  # El remate continúa tras el primer contacto y se detiene sobre la losa.
  var stop:=smoothstep(22.,26.,m.frame)*(1.-smoothstep(31.,37.,m.frame))
  blade_angle=lerpf(blade_angle,ground,stop)
 var blade:=pin(fist,hand,blade_angle-base)
 tip=blade*point
 put(pin(shoulder,pivot,tilt*.76-deg_to_rad(a.x)*.18))
 put(upper)
 put(lower)
 put(blade)
 flare=m.flare
 sweep=0.
 if m.state==Motion.State.ATTACK:
  sweep=smoothstep(18.,23.,m.frame)*(1.-smoothstep(26.,33.,m.frame))
 arc.clear()
 if sweep>.001:
  var id:=Motion.Tactics.SENTINEL if veteran else Motion.Tactics.WATCHMAN
  for i:int in range(7):
   var earlier:=Motion.Repertoire.arms(id,m.hunt_move,maxf(0.,m.frame-.51*i))
   arc.append(hand+Vector2.from_angle(minf(ground,blade_angle+deg_to_rad(a.z-earlier.z)))*length)
 assert(cursor+1==ends.size())

func palette(tint:Color,shadow:=false)->PackedColorArray:
 for i:int in range(vertices.size()):
  colors[i]=Color(clampf(.25-.5*vertices[i].y,0.,1.),0.,0.,tint.a) if shadow else tint*masks[i]
 return colors

func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),faces,vertices,palette(tint,shadow),
  shade if shadow else uv,PackedInt32Array(),PackedFloat32Array(),art.get_rid())
 if shadow: return
 if flare>.001:
  canvas.draw_circle(eye,.014,Color(1.,.51,.1,.46*flare))
  canvas.draw_line(hand.lerp(tip,.29),tip,Color(1.,.91,.73,.68*flare),.008)
 for i:int in range(1,arc.size()):
  var fade:=1.-float(i)/arc.size()
  canvas.draw_line(arc[i-1],arc[i],Color(.81,.87,1.,.52*fade*sweep),.025*fade)
  canvas.draw_line(arc[i-1],arc[i],Color(1.,.97,.87,.9*fade*sweep),.006)

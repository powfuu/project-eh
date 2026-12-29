extends RefCounted

# Coreografía del Homúnculo. Cada golpe se arma con todo el cuerpo: se
# recoge, retiene un instante, descarga desde la cadera y arrastra las uñas
# hasta agotar el impulso. El dibujo, los huesos y el reloj no cambian.
const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move
const FRAMES:=48

# Guardia de depredador: codo recogido, garras abiertas y peso adelantado.
# Grados de elevación del brazo, antebrazo, uñas y garra del fondo.
const GUARD:=Vector4(4.,36.,33.,22.)
# Giro del tronco sobre la cadera (radianes), avance y descenso (alturas)
# y corrección del cuello para no perder de vista a la presa.
const CROUCH:=Vector4(.075,.004,.022,-.05)

# Pose de las claves en el reloj del ataque: 13 es la carga completa, 23 el
# contacto y 32 el final de la ventana activa. Brazos y después tronco.
const Hunt=Tactics.Hunt
const KEYS:={
 # Mordida. Las manos se abren hacia atrás para despejar la mandíbula.
 Hunt.BITE:[
  [0.,GUARD,CROUCH],
  [5.,Vector4(23,51,59,46),Vector4(.16,-.024,.045,-.22)],
  [13.,Vector4(49,83,106,65),Vector4(-.07,-.064,.014,-.15)],
  [23.,Vector4(-45,-42,-51,-50),Vector4(.34,.094,.084,-.28)],
  [27.,Vector4(-46,-39,-36,-39),Vector4(.35,.099,.085,-.33)],
  [34.,Vector4(-14,9,23,19),Vector4(.24,.049,.05,-.10)],
  [41.,Vector4(22,51,38,33),Vector4(.02,-.01,.012,.04)],
  [47.,GUARD,CROUCH]],
 # Cepo. Recoger las rodillas, abrir las manos en vuelo y clavar en X.
 Hunt.PIN:[
  [0.,GUARD,CROUCH],
  [2.,Vector4(21,51,43,14),Vector4(.034,-.018,.012,-.06)],
  [5.,Vector4(-57,-29,-57,11),Vector4(.26,-.069,.132,-.29)],
  [7.,Vector4(-74,-48,-81,-27),Vector4(.32,-.081,.162,-.34)],
  [10.,Vector4(-3,4,-33,64),Vector4(.19,.012,.027,-.21)],
  [13.,Vector4(64,84,38,96),Vector4(.069,.051,-.002,-.092)],
  [16.,Vector4(92,119,78,43),Vector4(.085,.044,.019,-.046)],
  [19.,Vector4(104,129,100,61),Vector4(.158,.058,.032,-.082)],
  [23.,Vector4(57,42,12,76),Vector4(.24,.067,.067,-.18)],
  [28.,Vector4(29,12,-16,44),Vector4(.37,.067,.159,-.26)],
  [34.,Vector4(39,26,10,60),Vector4(.25,.045,.099,-.18)],
  [41.,Vector4(34,58,27,40),Vector4(.14,.013,.047,-.15)],
  [47.,GUARD,CROUCH]],
 # Surco. Desgarra la losa hacia sí y deja correr la fractura.
 Hunt.RIFT:[
  [0.,GUARD,CROUCH],
  [5.,Vector4(42,68,31,9),Vector4(.02,.015,.017,-.08)],
  [13.,Vector4(102,88,58,-26),Vector4(.001,.036,-.006,.095)],
  [22.,Vector4(51,26,-6,-19),Vector4(.26,.044,.127,-.19)],
  [26.,Vector4(14,3,-12,16),Vector4(.29,.006,.136,-.23)],
  [31.,Vector4(-24,-17,-39,45),Vector4(.10,-.04,.082,-.16)],
  [38.,Vector4(-17,5,-11,52),Vector4(.015,-.029,.025,-.04)],
  [47.,GUARD,CROUCH]],
 # Mandíbulas altas. Una mano espera arriba y la otra cierra desde abajo.
 Hunt.SCISSORS:[
  [0.,GUARD,CROUCH],
  [6.,Vector4(8,9,2,71),Vector4(.18,-.034,.06,-.21)],
  [13.,Vector4(-23,-12,-25,125),Vector4(.16,-.047,.082,-.35)],
  [23.,Vector4(108,105,107,79),Vector4(-.125,.033,-.027,-.13)],
  [27.,Vector4(130,123,102,55),Vector4(-.17,.048,-.04,-.076)],
  [34.,Vector4(118,104,75,47),Vector4(-.096,.041,-.027,-.05)],
  [42.,Vector4(61,62,43,30),Vector4(.16,.019,.055,-.095)],
  [47.,GUARD,CROUCH]],
 # Sístole. Abraza el núcleo, arquea la espalda y abre ambos brazos.
 Hunt.HEART:[
  [0.,GUARD,CROUCH],
  [5.,Vector4(16,54,73,55),Vector4(.14,-.014,.042,-.13)],
  [9.,Vector4(41,121,145,98),Vector4(.27,-.049,.108,-.055)],
  [13.,Vector4(68,85,51,13),Vector4(.03,.017,.021,-.085)],
  [16.,Vector4(71,73,55,6),Vector4(.01,.025,.018,-.064)],
  [23.,Vector4(-29,-18,-49,-32),Vector4(-.18,.0,-.024,.016)],
  [27.,Vector4(-43,-31,-54,-35),Vector4(-.28,-.022,-.042,.085)],
  [31.,Vector4(3,23,11,19),Vector4(-.09,-.01,-.013,.018)],
  [34.,Vector4(-23,-14,-34,3),Vector4(-.165,-.035,-.03,.026)],
  [40.,Vector4(6,14,-4,18),Vector4(.20,.01,.083,-.085)],
  [47.,GUARD,CROUCH]],
 # Mirada. Oculta el ojo tras la muñeca, descubre el rostro y aguanta el rayo.
 Hunt.GAZE:[
  [0.,GUARD,CROUCH],
  [6.,Vector4(29,69,82,16),Vector4(-.12,-.034,-.016,.055)],
  [10.,Vector4(68,107,99,1),Vector4(-.08,-.041,.014,.026)],
  [14.,Vector4(67,123,118,-19),Vector4(.099,-.016,.074,-.105)],
  [22.,Vector4(-11,1,-29,-30),Vector4(.255,.059,.12,-.254)],
  [25.,Vector4(-32,-21,-45,-38),Vector4(.204,.018,.112,-.205)],
  [29.,Vector4(-17,-9,-28,-18),Vector4(.21,.036,.105,-.2)],
  [33.,Vector4(-16,-8,-28,-15),Vector4(.20,.031,.098,-.18)],
  [39.,Vector4(13,17,3,7),Vector4(.04,-.022,.028,.09)],
  [47.,GUARD,CROUCH]]}

# La descarga empieza dentro del aviso existente. Su velocidad al
# contacto se expresa en poses por segundo, también para la salida.
const SNAP:=.115
const COILED:=14.5
const CONTACT:=23.
const RELEASE:=32.
const DIVE_START:=.76
const DIVE_POSE:=19.
const DIVE_POWER:=1.55

static func snap_time(move:int)->float:
 match move:
  Hunt.HEART,Hunt.GAZE: return .195
  Hunt.RIFT: return .175
  Hunt.SCISSORS: return .118
  Hunt.BITE: return .075
  _: return SNAP

static func contact_speed(move:int)->float:
 match move:
  Hunt.PIN: return (CONTACT-DIVE_POSE)*DIVE_POWER/((1.-DIVE_START)*Tactics.PIN_FLIGHT)
  Hunt.HEART,Hunt.GAZE: return 40.
  Hunt.RIFT: return 49.
  Hunt.SCISSORS: return 127.
  Hunt.BITE: return 195.
  _: return 119.

static func windup_frame(left:float,wind:float,move:int=-1)->float:
 var snap:float=snap_time(move)
 if left<=snap:
  var k:float=clampf(1.-left/snap,0.,1.)
  return lerpf(COILED,CONTACT,smoothstep(0.,1.,k))+snap*contact_speed(move)*k*k*(k-1.)
 var t:float=(wind-left)/(wind-snap)
 return COILED*(.8*smoothstep(0.,.89,t)+.2*t)

static func follow_frame(t:float,move:int=-1)->float:
 if move<0: return CONTACT+(RELEASE-CONTACT)*(1.-pow(1.-clampf(t,0.,1.),2.4))
 var active:float=Tactics.HOMUNCULUS_TEMPO[move].y
 var k:float=clampf(t,0.,1.)
 var speed:float=active*contact_speed(move)
 if move==Hunt.PIN:
  # Conservar la velocidad y la tangente de la caída en el primer apoyo.
  return CONTACT+speed*k+(4.*(RELEASE-CONTACT)-3.*speed)*k*k*k+(2.*speed-3.*(RELEASE-CONTACT))*k*k*k*k
 var key:float=lerpf(CONTACT,RELEASE,smoothstep(0.,1.,k))+speed*k*(1.-k)*(1.-k)
 if move==Hunt.SCISSORS:
  # Conservar también la aceleración al enlazar la subida de las dos garras.
  # La corrección vale cero en ambos extremos y no altera sus tangentes.
  var ratio:float=active/snap_time(move)
  var curve:float=ratio*(2.*speed-3.*(CONTACT-COILED)*ratio)
  key+=(curve-3.*(RELEASE-CONTACT)+2.*speed)*k*k*(1.-k)*(1.-k)
 return key

# Se queda clavado en el final del golpe y luego recupera la guardia.
static func return_frame(t:float)->float:
 return lerpf(RELEASE,FRAMES-1.,lerpf(t,smoothstep(0.,1.,t),.35))

# La fuerza sube desde el suelo: la cadera se adelanta al hombro, el codo
# llega tarde y las uñas las últimas, como la punta de un látigo.
const LEAD:=1.
const LAG:=Vector4(0.,.4,.8,.4)

static func chain(points:PackedVector4Array,delay:Vector4)->PackedVector4Array:
 var result:=PackedVector4Array()
 for i:int in range(FRAMES):
  var amount:float=smoothstep(12.,20.,i)*(1.-smoothstep(23.,32.,i))
  var pose:Vector4
  for axis:int in range(4): pose[axis]=sample(points,i-delay[axis]*amount)[axis]
  result.append(pose)
 return result

class Track:
 var arms:=PackedVector4Array()
 var trunk:=PackedVector4Array()

static var tracks:Dictionary[int,Track]={}

# Una sola tangente por clave. Se anula en los extremos del gesto, así la
# carga y el remate frenan solos y el tajo cruza el contacto a plena velocidad.
static func tangent(before:float,after:float,left:float,right:float)->float:
 if before*after<=0.: return 0.
 var first:float=2.*right+left
 var second:float=right+2.*left
 return (first+second)/(first/before+second/after)

static func curve(keys:Array,column:int)->PackedVector4Array:
 var result:=PackedVector4Array()
 var count:int=keys.size()
 var slopes:=PackedVector4Array()
 slopes.resize(count)
 for k:int in range(1,count-1):
  var left:float=keys[k][0]-keys[k-1][0]
  var right:float=keys[k+1][0]-keys[k][0]
  var before:Vector4=(keys[k][column]-keys[k-1][column])/left
  var after:Vector4=(keys[k+1][column]-keys[k][column])/right
  for axis:int in range(4): slopes[k][axis]=tangent(before[axis],after[axis],left,right)
 var at:int=0
 for i:int in range(FRAMES):
  while at<count-2 and i>keys[at+1][0]: at+=1
  var span:float=keys[at+1][0]-keys[at][0]
  var t:float=clampf((i-keys[at][0])/span,0.,1.)
  var blend:float=t*t*(3.-2.*t)
  var from:Vector4=keys[at][column]
  var to:Vector4=keys[at+1][column]
  result.append(from.lerp(to,blend)+span*(slopes[at]*(t*(1.-t)*(1.-t))+slopes[at+1]*(t*t*(t-1.))))
 return result

# Dos pasadas cortas redondean los relevos entre claves. Sin ellas la muñeca
# cambia de velocidad en una sola pose y el tajo se ve cortado.
static func soften(points:PackedVector4Array)->PackedVector4Array:
 for turn:int in range(2):
  var last:Vector4=points[0]
  for i:int in range(1,FRAMES-1):
   var here:Vector4=points[i]
   points[i]=.25*last+.5*here+.25*points[i+1]
   last=here
 return points

static func track(move:int)->Track:
 var found:Track=tracks.get(move)
 if found!=null: return found
 found=Track.new()
 var keys:Array=KEYS.get(move,KEYS[Move.SWEEP])
 found.arms=soften(soften(chain(curve(keys,1),LAG)))
 found.trunk=soften(soften(chain(curve(keys,2),-LEAD*Vector4.ONE)))
 tracks[move]=found
 return found

static func sample(points:PackedVector4Array,frame:float)->Vector4:
 var at:float=clampf(frame,0.,FRAMES-1.)
 var index:int=int(at)
 return points[index].lerp(points[mini(index+1,FRAMES-1)],at-index)

# Interpolar entre las 48 poses sin esquinas ni sobrepasar los extremos.
static func strike_pose(points:PackedVector4Array,frame:float)->Vector4:
 var at:float=clampf(frame,0.,FRAMES-1.)
 var i:int=mini(int(at),FRAMES-2)
 var t:float=at-i
 var delta:Vector4=points[i+1]-points[i]
 var before:Vector4=points[i]-points[maxi(i-1,0)]
 var after:Vector4=points[mini(i+2,FRAMES-1)]-points[i+1]
 var result:Vector4=points[i].lerp(points[i+1],smoothstep(0.,1.,t))
 for axis:int in range(4):
  result[axis]+=t*(1.-t)*((1.-t)*tangent(before[axis],delta[axis],1.,1.)-t*tangent(delta[axis],after[axis],1.,1.))
 return result

# El amago enseña la carga verdadera y se arrepiente a mitad de camino.
static func feint_frame(frame:float)->float:
 return 13.*sin(PI*clampf(frame/(FRAMES-1.),0.,1.))

# Pulso breve dentro de un ciclo largo. Rompe la regularidad del reposo.
static func pulse(seconds:float,period:float,start:float,length:float)->float:
 return sin(PI*smoothstep(start,start+length,fposmod(seconds/period,1.)))

# Con el golpe armado los músculos tiemblan y las uñas se crispan. La carga
# larga sigue viva sin adelantar el momento de soltarla.
static func strain(frame:float,seconds:float)->Vector4:
 var held:float=smoothstep(7.,12.,frame)*(1.-smoothstep(14.,17.,frame))
 return held*(Vector4(.5,.8,1.9,1.1)*sin(43.*seconds)+Vector4(0.,0.,-7.,-5.))

# Cobertura. Los antebrazos se cruzan ante el pecho y el cuerpo se cierra.
const BLOCK:=Vector4(34.,96.,112.,74.)
const HUDDLE:=Vector4(.02,-.022,.05,-.03)

# Tras el golpe suelta el aire: los hombros caen y vuelven a la guardia.
static func exhale(t:float)->float:
 return sin(PI*smoothstep(0.,1.,t))

# Jadeo. Se nota al terminar una serie y no cesa cuando está malherido.
static func pant(seconds:float)->float:
 return sin(7.4*seconds+.5*sin(7.4*seconds))

# Reposo, acecho y carrera. El aliento sube por los hombros, llega tarde al
# codo y más tarde a las uñas. En marcha cada brazo se opone a su pierna.
# Al ceder terreno, el pecho se retira y los brazos cuelgan bajo la guardia.
static func arms(alert:float,vital:Vector4,seconds:float,gait:float,weight:float,run:float,retreat:float)->Vector4:
 var still:float=1.-.7*weight
 var back:=smoothstep(0.,1.,retreat)
 var pose:Vector4=GUARD.lerp(Vector4(-2.,14.,11.,6.),back*weight)*alert
 # Los dos brazos pesan lo mismo. El de delante reparte su recorrido entre
 # tres articulaciones y por eso cada una gira menos que la del fondo.
 pose+=Vector4(.4*vital.x,.3*vital.y,-.9*vital.y,7.2*vital.y)*still
 # Una mano tantea la distancia, la otra protege el pecho.
 var stalk:float=pulse(seconds,4.8,.24,.31)*alert*still
 pose+=Vector4(5.,10.,14.,-10.)*stalk
 var near:float=pulse(seconds,4.3,.12,.23)
 var far:float=pulse(seconds,5.9,.47,.19)
 pose+=Vector4(1.*near,2.2*near,3.*near,11.*far)*still
 # El brazo es un péndulo pesado: sale con la pierna contraria, el codo
 # llega después y la mano todavía se arrastra cuando el hombro ya vuelve.
 # La fase recorre el ciclo al revés al retroceder. Invertir el desfase
 # para que el codo y las uñas sigan llegando después del hombro.
 var direction:=1.-2.*back
 var lead:float=cos(gait-.48*direction)
 var lag:float=cos(gait-1.04*direction)
 var drag:float=cos(gait-1.54*direction)
 var reach:float=weight*(1.+.35*run-.50*back)
 pose+=Vector4(15.*lead,13.*lag,12.*drag,-20.*lag)*reach
 pose+=Vector4(-20.,-27.,-38.,-16.)*run*weight
 return pose

static func trunk(alert:float,vital:Vector4,seconds:float,gait:float,weight:float,run:float,retreat:float)->Vector4:
 var still:float=1.-.7*weight
 # El reposo ya recibe la respiración del esqueleto base. Mantener el
 # gesto del cuello al arrancar y transferir el peso sólo al dar el paso.
 var neck:float=CROUCH.w*alert+(.041*vital.y-.016*sin(.83*seconds))*still
 neck+=.075*(pulse(seconds,7.1,.30,.17)-.7*pulse(seconds,7.1,.52,.24))*still
 neck-=.085*pulse(seconds,4.8,.20,.31)*alert*still
 var fall:float=cos(2.*gait-.75)
 var twist:float=sin(gait-.35)
 var step:=Vector4(.052+.011*fall+.009*twist,.008*sin(2.*gait-.2),.014+.008*fall,-.07-.024*fall-.019*twist)
 var drive:=Vector4(.114+.017*fall,.016,.018+.006*fall,-.15-.02*fall)*run
 var brace:=Vector4(-.116,-.024,.008,.09)*retreat
 return Vector4(0.,0.,0.,neck)+(step+drive+brace)*weight

# El cuello adelanta a los hombros en la mordida. En la descarga del
# corazón el grito llega al abrirse el pecho y decae tras el pulso.
static func snarl(move:int,frame:float)->Vector2:
 var timing:=Vector4(3,12,16,23)
 var tilt:float=-.14
 match move:
  Hunt.RIFT:
   timing=Vector4(5,14,20,26)
   tilt=.09
  Hunt.SCISSORS:
   timing=Vector4(4,12,21,28)
   tilt=-.14
  Hunt.HEART:
   timing=Vector4(12,21,30,39)
   tilt=-.25
  Hunt.PIN:
   timing=Vector4(4,10,19,24)
   tilt=.12
  Hunt.GAZE:
   timing=Vector4(6,13,16,22)
   tilt=.035
 var gape:float=smoothstep(timing.x,timing.y,frame)*(1.-smoothstep(timing.z,timing.w,frame))
 var snap:float=smoothstep(timing.z,timing.w,frame)*(1.-smoothstep(timing.w,43.,frame))
 return Vector2(tilt*gape+(.16 if move==Hunt.BITE else .05)*snap,1.35*gape-.86*snap)

static func pin_frame(clock:float,wind:float,impact:float)->float:
 var launch:float=Tactics.pin_launch(wind,impact)
 var load:float=clock/launch
 # Contramovimiento, retención y extensión. Al dejar el suelo la
 # velocidad de la cadera ya acompaña al arco balístico.
 if load<.59: return 5.4*load/.59
 if load<.81: return lerpf(5.4,6.6,(load-.59)/.22)
 if load<1.: return lerpf(6.6,10.,pow((load-.81)/.19,1.52))
 var air:float=Tactics.pin_progress(clock,wind,impact)
 if air<.49: return lerpf(10.,16.,air/.49)
 if air<DIVE_START: return lerpf(16.,DIVE_POSE,(air-.49)/(DIVE_START-.49))
 return lerpf(DIVE_POSE,CONTACT,pow((air-DIVE_START)/(1.-DIVE_START),DIVE_POWER))

# La punta trasera deja la losa al final del impulso. La rodilla
# delantera sube antes y esa pierna se estira para recibir la caída.
static func pin_feet(clock:float,wind:float,impact:float,frame:float)->Vector4:
 var air:float=Tactics.pin_progress(clock,wind,impact)
 var lift:float=smoothstep(.0,.32,air)
 var tuck:float=smoothstep(.13,.56,air)*(1.-smoothstep(.65,1.,air))
 var plant:float=smoothstep(.54,.96,air)
 var settle:float=smoothstep(31.,44.,frame)
 var rear:float=-.15*lift*(1.-smoothstep(.48,1.,air))
 var toe:float=.085*plant*(1.-settle)
 var drive:float=smoothstep(.86,1.,clock/Tactics.pin_launch(wind,impact))
 var knee:float=(.23*drive+.77*smoothstep(.0,.34,air))*(1.-smoothstep(.47,.91,air))
 return Vector4(rear,-.128*tuck,toe+.076*knee,-.162*knee-.05*sin(PI*settle))

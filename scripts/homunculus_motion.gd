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
const KEYS:={
 # Tajo diagonal. La mano pasa por detrás de la cresta y cruza todo el cuerpo.
 Move.SWEEP:[
  [0.,GUARD,CROUCH],
  [2.5,Vector4(4,32,24,28),Vector4(.14,.004,.05,-.1)],
  [7.5,Vector4(74,108,78,46),Vector4(.0,-.022,.03,.01)],
  [13.,Vector4(148,182,136,62),Vector4(-.19,-.05,.0,.15)],
  [23.,Vector4(94,82,82,34),Vector4(.13,.064,.044,-.2)],
  [29.,Vector4(44,24,10,17),Vector4(.2,.076,.062,-.27)],
  [35.,Vector4(30,14,2,17),Vector4(.17,.06,.056,-.22)],
  [44.,GUARD,CROUCH],[47.,GUARD,CROUCH]],
 # Salto. Se aplasta contra el suelo, se abre en el aire y cae con las dos garras.
 Move.POUNCE:[
  [0.,GUARD,CROUCH],
  [4.,Vector4(12,34,24,20),Vector4(.17,-.03,.08,-.2)],
  [14.,Vector4(138,162,122,104),Vector4(-.14,.006,-.012,.11)],
  [23.,Vector4(100,94,88,70),Vector4(.08,.044,.02,-.13)],
  [29.,Vector4(60,40,34,46),Vector4(.17,.05,.06,-.25)],
  [34.,Vector4(44,28,22,36),Vector4(.14,.03,.06,-.21)],
  [45.,GUARD,CROUCH],[47.,GUARD,CROUCH]],
 # Zarpazo a ras de losa. El brazo se esconde tras la cadera antes de segar.
 Move.LOW:[
  [0.,GUARD,CROUCH],
  [7.,Vector4(-7,6,-4,40),Vector4(.12,-.03,.036,-.14)],
  [13.,Vector4(-24,-16,-28,64),Vector4(.13,-.074,.056,-.2)],
  [23.,Vector4(60,50,60,46),Vector4(.18,.074,.072,-.25)],
  [28.,Vector4(80,62,60,32),Vector4(.18,.084,.08,-.25)],
  [33.,Vector4(84,76,72,34),Vector4(.11,.04,.052,-.15)],
  [44.,GUARD,CROUCH],[47.,GUARD,CROUCH]],
 # Gancho. Las uñas parten del suelo y el cuerpo se estira tras ellas.
 Move.RISE:[
  [0.,GUARD,CROUCH],
  [6.,Vector4(-9,-2,-10,40),Vector4(.16,-.034,.064,-.19)],
  [13.,Vector4(-14,-8,-14,58),Vector4(.23,-.056,.1,-.29)],
  [23.,Vector4(96,105,102,6),Vector4(-.026,.062,-.004,-.05)],
  [30.,Vector4(134,140,136,-20),Vector4(-.21,.05,-.034,.15)],
  [33.5,Vector4(130,136,133,-17),Vector4(-.19,.04,-.026,.14)],
  [39.,Vector4(78,94,90,3),Vector4(-.06,.022,.0,.04)],
  [46.,GUARD,CROUCH],[47.,GUARD,CROUCH]],
 # Aplastamiento. Las dos garras suben, el pecho se arquea y todo cae a la vez.
 Move.SLAM:[
  [0.,GUARD,CROUCH],
  [3.,Vector4(4,30,20,14),Vector4(.17,.002,.07,-.13)],
  [13.,Vector4(149,171,118,120),Vector4(-.2,-.042,-.024,.16)],
  [23.,Vector4(96,84,76,70),Vector4(.09,.056,.058,-.18)],
  [30.,Vector4(58,42,36,41),Vector4(.19,.07,.112,-.3)],
  [36.,Vector4(52,38,32,38),Vector4(.2,.068,.098,-.29)],
  [41.,Vector4(26,31,24,26),Vector4(.12,.018,.056,-.14)],
  [47.,GUARD,CROUCH]],
 # Embestida. Corre con las garras atrás y las clava al alcanzar a la presa.
 Move.RUSH:[
  [0.,GUARD,CROUCH],
  [6.,Vector4(-6,2,-12,26),Vector4(.14,-.03,.044,-.16)],
  [12.5,Vector4(-16,-18,-28,40),Vector4(.18,-.03,.056,-.25)],
  [23.,Vector4(90,78,78,84),Vector4(.16,.07,.04,-.24)],
  [28.,Vector4(98,80,64,82),Vector4(.17,.076,.046,-.24)],
  [33.,Vector4(72,52,38,58),Vector4(.14,.046,.042,-.18)],
  [44.,GUARD,CROUCH],[47.,GUARD,CROUCH]]}

# Ritmo del golpe. Se arma, aguanta en tensión y lo descarga todo en SNAP
# segundos. La aceleración llega al máximo en el contacto y el peso del
# brazo lo frena después. El instante del contacto no cambia.
const SNAP:=.115
const COILED:=14.5
const CONTACT:=23.
const RELEASE:=32.

static func windup_frame(left:float,wind:float)->float:
 if left<=SNAP: return COILED+(CONTACT-COILED)*pow(1.-maxf(0.,left)/SNAP,1.6)
 var t:float=(wind-left)/(wind-SNAP)
 return COILED*(.8*smoothstep(0.,.89,t)+.2*t)

static func follow_frame(t:float)->float:
 return CONTACT+(RELEASE-CONTACT)*(1.-pow(1.-clampf(t,0.,1.),2.4))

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
# Con retroceso las garras se alzan entre el cuerpo y la presa.
static func arms(alert:float,vital:Vector4,seconds:float,gait:float,weight:float,run:float,retreat:float)->Vector4:
 var still:float=1.-.7*weight
 var pose:Vector4=GUARD*alert
 # Los dos brazos pesan lo mismo. El de delante reparte su recorrido entre
 # tres articulaciones y por eso cada una gira menos que la del fondo.
 pose+=Vector4(.4*vital.x,.3*vital.y,-.9*vital.y,7.2*vital.y)*still
 var near:float=pulse(seconds,4.3,.12,.23)
 var far:float=pulse(seconds,5.9,.47,.19)
 pose+=Vector4(1.*near,2.2*near,3.*near,11.*far)*still
 # El brazo es un péndulo pesado: sale con la pierna contraria, el codo
 # llega después y la mano todavía se arrastra cuando el hombro ya vuelve.
 var lead:float=cos(gait-.54)
 var lag:float=cos(gait-1.18)
 var drag:float=cos(gait-1.75)
 var reach:float=weight*(1.+.35*run)
 pose+=Vector4(17.*lead,15.*lag,14.*drag,-23.*lag)*reach
 pose+=Vector4(-20.,-27.,-38.,-16.)*run*weight
 return pose+Vector4(13.,27.,22.,19.)*retreat*weight

static func trunk(alert:float,vital:Vector4,seconds:float,gait:float,weight:float,run:float,retreat:float)->Vector4:
 var still:float=1.-.7*weight
 var pose:Vector4=CROUCH*alert
 # El pecho se abre al inspirar. El peso viaja entre los dos pies en un
 # ciclo que no coincide con el aliento, y la mirada queda clavada.
 var shift:float=sin(.83*seconds)
 pose+=Vector4(-.046*vital.x+.017*shift,.017*shift,-.0105*vital.x,.041*vital.y-.016*shift)*still
 # Cada tanto ladea la cabeza, como si escuchara el pulso de la presa.
 pose.w+=.075*(pulse(seconds,7.1,.30,.17)-.7*pulse(seconds,7.1,.52,.24))*still
 # Cada apoyo recibe el peso: el cuerpo cae al pisar y se eleva al pasar
 # sobre el pie. El cuello compensa y la mirada avanza a la misma altura.
 var fall:float=cos(2.*gait-.75)
 var twist:float=sin(gait-.35)
 pose+=Vector4(.085+.026*fall+.022*twist,.014*sin(2.*gait-.2),.026+.015*fall,-.07-.024*fall-.019*twist)*weight
 pose+=Vector4(.16+.03*fall,.02,.026+.008*fall,-.15-.02*fall)*run*weight
 return pose+Vector4(-.13,-.02,.006,.09)*retreat*weight

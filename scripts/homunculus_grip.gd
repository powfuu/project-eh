extends RefCounted

# Mano del Homúnculo. Los dedos no siguen una pista fija: buscan un gesto con
# un muelle y pesan, así que se quedan atrás cuando el brazo arranca y llegan
# después cuando frena. Ángulos en grados. Positivo cierra hacia la espalda.
enum Hand { NEAR, FAR }
# En la mano del fondo el primer dedo es el pulgar y se cierra al revés.
const FIST:=[Vector3(1.,1.08,1.15),Vector3(-.85,1.,1.1)]
const FAN:=Vector3(1.,.1,-1.)
# Paso máximo del muelle. Mantiene el mismo gesto a 30, 60 y 120 Hz.
const STEP:=1./240.
# Cuánto arrastra cada articulación al girar el brazo y hasta dónde cede.
const DRAG:=.016
const GIVE:=9.
const WRIST_DRAG:=.028
const WRIST_GIVE:=11.

var hand:int
var knuckles:=Vector3.ZERO
var talons:=Vector3.ZERO
# Sólo la mano del fondo: la muñeca cercana ya es una articulación del brazo.
var wrist:float=0.
var knuckle_speed:=Vector3.ZERO
var talon_speed:=Vector3.ZERO
var wrist_speed:float=0.
var arm:float=0.
var started:bool=false

# Gesto que la mano intenta alcanzar.
var aim:=Vector3.ZERO
var hook:=Vector3.ZERO
var poise:float=0.

func _init(side:int)->void:
 hand=side

# Al estirarse, primero se abre la mano y después se cierra despacio.
static func stretch(seconds:float,period:float,start:float)->float:
 var t:float=clampf((fposmod(seconds/period,1.)-start)/.27,0.,1.)
 return -sin(TAU*smoothstep(0.,1.,t))*(1.-.35*t)

# Mano suelta. Los tres dedos comparten la misma intención y se la pasan de
# fuera hacia dentro. Ante la presa se abren los nudillos y se tensan las uñas.
func rest(alert:float,vital:Vector4,seconds:float,weight:float)->void:
 var still:float=1.-.6*weight
 for i:int in range(3):
  var late:float=seconds-.11*(2-i)-.7*hand
  var idle:float=2.6*sin(.73*late+1.9*hand)+1.7*sin(1.19*late+.8)+2.*vital.y
  idle+=9.*stretch(late,7.7+2.3*hand,.22+.33*hand)
  aim[i]=FIST[hand][i]*(5.-6.*alert+idle*still)+FAN[i]*(1.+3.5*alert)
  hook[i]=FIST[hand][i]*(1.+5.*alert+.45*idle*still)
 poise=2.4*vital.x*still+3.*alert

# Carga: la palma se abre y las uñas se arquean. En el contacto llegan
# rectas, muerden y la mano se cierra sobre lo que haya encontrado.
func strike(frame:float,seconds:float)->void:
 var open:float=smoothstep(1.,11.,frame)*(1.-smoothstep(15.,22.,frame))
 var held:float=smoothstep(7.,12.,frame)*(1.-smoothstep(14.,17.,frame))
 var force:float=1. if hand==Hand.NEAR else .3
 for i:int in range(3):
  var bite:float=smoothstep(23.+.8*(2-i),30.+.8*(2-i),frame)*(1.-smoothstep(36.,46.,frame))
  aim[i]=FIST[hand][i]*(-5.*open+9.*bite*force)+FAN[i]*(2.+4.*open)
  hook[i]=FIST[hand][i]*(8.*open+8.*bite*force)+.8*held*sin(29.*seconds+1.3*i+hand)
 poise=-6.*open

# Sin fuerza: los dedos cuelgan medio cerrados y sólo los mueve el brazo.
func limp()->void:
 for i:int in range(3):
  aim[i]=FIST[hand][i]*(8.+1.5*i)
  hook[i]=FIST[hand][i]*5.
 poise=6.

func recoil(force:float)->void:
 aim+=(FAN*7.-FIST[hand]*6.)*force
 poise-=7.*force

# El brazo se mide en grados de elevación. Con dt nulo no avanza nada.
func advance(elevation:float,dt:float,strength:float)->void:
 if not started:
  started=true
  knuckles=aim
  talons=hook
  wrist=poise if hand==Hand.FAR else 0.
 elif dt>.00001:
  var turn:float=(elevation-arm)/dt
  var trail:Vector3=Vector3.ONE*GIVE*tanh(DRAG*turn/GIVE)
  var sway:float=WRIST_GIVE*tanh(WRIST_DRAG*turn/WRIST_GIVE)
  var count:int=ceili(dt/STEP)
  var h:float=dt/count
  # Rigidez y freno de cada articulación. La uña es ligera y rebota un poco.
  var grip:float=lerpf(15.,27.,strength)
  for step:int in range(count):
   knuckle_speed+=(grip*grip*(aim+trail-knuckles)-1.55*grip*knuckle_speed)*h
   knuckles+=knuckle_speed*h
   talon_speed+=(900.*(hook+.4*trail+.18*(aim-knuckles)-talons)-38.*talon_speed)*h
   talons+=talon_speed*h
   if hand==Hand.FAR:
    wrist_speed+=(196.*(poise+sway-wrist)-21.*wrist_speed)*h
    wrist+=wrist_speed*h
 arm=elevation

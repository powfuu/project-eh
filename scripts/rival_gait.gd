extends RefCounted

const Tactics=preload("res://scripts/rival_tactics.gd")
const REST_STEP:float=.28

# Un ciclo recorre dos pasos. Distancia en alturas del personaje, elevación
# del tobillo, fracción de apoyo y reparto del paso entre ambas piernas.
const STEP:Array[Vector4]=[
 Vector4(.37,.073,.47,.03),Vector4(.32,.048,.42,.09),Vector4(.47,.055,.56,-.11),
 Vector4(.49,.087,.48,-.06),Vector4(.56,.074,.37,.11),Vector4(.52,.095,.34,.15),
 Vector4(.54,.058,.57,.01),Vector4(.57,.033,.60,-.04),Vector4(.54,.049,.61,.07),
 Vector4(.555,.059,.59,.075),Vector4(.56,.083,.54,-.07),Vector4(.51,.058,.63,.17),
 Vector4(.53,.079,.45,.05),Vector4(.56,.052,.60,-.07),Vector4(.57,.104,.41,.07),
 Vector4(.554,.067,.56,.035),Vector4(.602,.085,.54,-.08),Vector4(.534,.063,.59,.085),
 Vector4(.57,.084,.44,-.05),Vector4(.61,.038,.57,.03),Vector4(.53,.048,.58,-.08),
 Vector4(.572,.054,.58,.04),Vector4(.54,.075,.49,.09),Vector4(.58,.041,.65,-.03),
 Vector4(0.5149,0.0652,0.5269,0.03), Vector4(.675,.043,.585,-.06), Vector4(0.5127,0.0642,0.5307,0.038),
 Vector4(0.5642,0.0768,0.4842,-0.042), Vector4(0.5012,0.0608,0.5432,0.046), Vector4(0.5095,0.0626,0.5365,-0.05),
 Vector4(0.523,0.0657,0.525,0.054), Vector4(0.565,0.076,0.487,-0.058), Vector4(0.5218,0.065,0.5278,0.062),
 Vector4(0.5083,0.0613,0.5413,-0.066), Vector4(0.5623,0.0746,0.4923,0.07), Vector4(0.5056,0.0602,0.5456,-0.074),
 Vector4(0.5035,0.0594,0.5485,0.078), Vector4(0.5388,0.0679,0.5168,-0.082), Vector4(0.5003,0.0581,0.5533,0.086),
 Vector4(0.5169,0.062,0.5389,-0.09), Vector4(0.5694,0.0748,0.4914,0.094), Vector4(0.5308,0.065,0.5278,-0.098),
 Vector4(0.5396,0.0669,0.5206,0.102), Vector4(0.5843,0.0778,0.4803,-0.106), Vector4(0.5047,0.0577,0.5547,0.11),
 Vector4(0.577,0.0755,0.489,-0.114), Vector4(0.5639,0.072,0.5019,0.118), Vector4(0.5322,0.0638,0.5322,-0.122),
 Vector4(0.5493,0.0678,0.5173,0.126), Vector4(0.557,0.0695,0.511,-0.13), Vector4(0.5222,0.0605,0.5442,0.134),
 Vector4(0.5325,0.0629,0.5355,-0.138), Vector4(0.5767,0.0737,0.4957,0.142), Vector4(0.5564,0.0683,0.5154,-0.146),
 Vector4(.51,.065,.51,-.08), Vector4(.49,.068,.51,.12)]

# Inclinación, caída al cargar el peso, contrapeso del brazo y balanceo lateral.
const SWAY:Array[Vector4]=[
 Vector4(.091,.027,.154,.024),Vector4(.115,.023,.13,.029),Vector4(.021,.017,.07,.012),
 Vector4(.059,.026,.16,.017),Vector4(.102,.039,.127,.032),Vector4(.038,.048,.168,.026),
 Vector4(.029,.017,.068,.011),Vector4(.035,.011,.061,.013),Vector4(.062,.009,.128,.021),
 Vector4(.041,.032,.066,.013),Vector4(.078,.042,.083,.022),Vector4(.054,.029,.127,.025),
 Vector4(.081,.031,.18,.019),Vector4(.052,.037,.139,.017),Vector4(.037,.045,.147,.024),
 Vector4(.023,.017,.051,.011),Vector4(.065,.033,.08,.019),Vector4(.031,.024,.094,.017),
 Vector4(.019,.032,.153,.018),Vector4(.011,.013,.047,.015),Vector4(.026,.015,.083,.017),
 Vector4(.009,.021,.044,.008),Vector4(.084,.035,.194,.022),Vector4(.014,.012,.057,.01),
 Vector4(0.0275,0.0219,0.1195,0.01), Vector4(0.025,0.0251,0.1027,0.015), Vector4(0.0285,0.0232,0.1163,0.02),
 Vector4(0.037,0.0196,0.156,0.025), Vector4(0.028,0.0275,0.1056,0.03), Vector4(0.0299,0.026,0.1113,0.01),
 Vector4(0.0326,0.0244,0.1212,0.015), Vector4(0.0398,0.0208,0.1536,0.02), Vector4(0.0338,0.0235,0.1187,0.025),
 Vector4(0.0323,0.0268,0.1072,0.03), Vector4(0.0413,0.0206,0.1491,0.01), Vector4(0.0332,0.0277,0.1036,0.015),
 Vector4(0.0335,0.0293,0.1011,0.02), Vector4(0.0396,0.0241,0.1282,0.025), Vector4(0.0343,0.0296,0.097,0.03),
 Vector4(0.0375,0.0262,0.1093,0.01), Vector4(0.0462,0.0217,0.1499,0.015), Vector4(0.041,0.0255,0.1187,0.02),
 Vector4(0.043,0.0268,0.1249,0.025), Vector4(0.0505,0.0199,0.1593,0.03), Vector4(0.0389,0.0309,0.0958,0.01),
 Vector4(0.0506,0.0201,0.1519,0.015), Vector4(0.0493,0.0226,0.1409,0.02), Vector4(0.045,0.0271,0.115,0.025),
 Vector4(0.0483,0.0262,0.1277,0.03), Vector4(0.0502,0.0242,0.1331,0.01), Vector4(0.0454,0.0304,0.1048,0.015),
 Vector4(0.0477,0.0284,0.1122,0.02), Vector4(0.0551,0.0214,0.1462,0.025), Vector4(0.0526,0.025,0.1294,0.03),
 Vector4(.032,.014,.078,.016), Vector4(.081,.022,.107,.04)]
const BREATH:=[.44,.58,.39,.61,.46,.49,.28,.34,.31,.37,.48,.42,
 .52,.285,.59,.35,.39,.29,.43,.32,.36,.30,.51,.26,
 0.3743, 0.3374, 0.3707, 0.4649, 0.35, 0.3653,
 0.3901, 0.4672, 0.3884, 0.3638, 0.4627, 0.3593,
 0.3556, 0.4203, 0.3501, 0.3806, 0.4766, 0.4064,
 0.4226, 0.5045, 0.3592, 0.4914, 0.4677, 0.4098,
 0.4413, 0.4556, 0.3921, 0.4112, 0.492, 0.4551,
 .32, .36]
const GLIDE:=[5,19,23]
const FLIGHT:={5:.43,19:.47,23:.21}
const WINGED:=[5,19]
# Frecuencia de la batida o del vaivén del manto. No depende de la marcha.
const HOVER:={5:1.20,19:1.27,23:.82}
const SHORT_STEP:=[6,7,8,19,20,23]
# Largo del ciclo al andar y al correr de los cazadores de la cripta.
const PACE:={54:Vector2(.74,1.12),0:Vector2(.71,1.1),1:Vector2(.58,.98),2:Vector2(.56,.82),4:Vector2(.7,1.14),
 Tactics.SPINNER:Vector2(.82,1.12)}
# Parte de su paso normal que conservan al acechar de cerca o retirarse.
const STALK:={27:.81,54:.69,0:.66,1:.72,2:.74,3:.89,4:.81,5:.68,Tactics.SPINNER:.45}

static func hips(id:int,a:float)->Vector4:
 var step:Vector4=STEP[id]
 var style:Vector4=SWAY[id]
 var stride:float=sin(a)
 var push:float=sin(2.*a)
 var load:float=cos(2.*a-.62)
 var drop:float=.5+.5*load
 var drive:float=.46*stride+.21*push
 var arm:float=-stride
 match id:
  0,1: # Pasos cortos con un segundo tirón de la muñeca.
   drive+=.23*sin(3.*a-.4)
   arm+=.43*sin(2.*a+.9)
  2,23,54: # La guardia mantiene la punta estable durante el apoyo.
   drive*=.64
   arm=.72*cos(a+.35)-.18*push
  3,4,12,22: # La espalda se estira durante el impulso de la pata trasera.
   drive+=.65*push
   drop+=.25*stride
   arm=cos(a-.87)+.33*load
  5,14,18: # Batida con suspensión y recogida de los hombros.
   drive-=.54*load
   arm=sin(a-.9)-.48*push
   drop-=.27*push
  6,7,8,19,20: # El manto y el arma siguen una órbita lenta.
   drive=.51*sin(a+.7)
   drop=.23+.74*cos(a)
   arm=-sin(a-.7)
  9: # El Verdugo arrastra el hombro del hacha y carga el talón.
   drop=drop*drop+.21*cos(a-.3)
   drive=.65*drop-.47*sin(a-.55)
   arm=.92*cos(a-.81)-.45*load
  13: # Dos apoyos profundos y una pausa de los puños al pasar el pie.
   drop=pow(.5+.5*cos(2.*a-.86),3.)+.12*cos(a)
   drive=.82*drop+.43*sin(a-1.)
   arm=-sin(a-.8)
  15: # Paso de guardia. La cadera gira bajo una espada estable.
   drive=.24*push+.34*cos(a+.48)
   drop*=.78
   arm=.78*cos(a-.34)-.25*push
  16: # El pico se adelanta antes del cambio de apoyo.
   drive=.49*sin(2.*a+.6)-.28*cos(a)
   drop=.5+.36*load+.19*sin(a-.54)
   arm=-.76*cos(a-.72)+.32*push
  17: # El brazo de la cadena frena más tarde que el otro.
   drive=.64*cos(a-.24)+.34*push
   drop=.85*drop*drop+.25*cos(a+.51)
   arm=-sin(a-1.11)-.28*load
  21: # Zancada larga del Rey con el torso erguido.
   drive=.45*stride+.21*cos(2.*a)
   drop=.4+.33*load
   arm=.53*sin(a+.42)
  10,11: # Peso concentrado justo después de plantar la suela.
   drop=drop*drop+.24*stride
   drive+=.47*drop
   arm-=.36*sin(2.*a-.78)
  24,30,33: # La mano adelantada retiene la herramienta al pasar la rodilla.
   drive=.6*stride-.29*load
   drop=drop*drop+.12*stride
   arm=-sin(a-.21)-.32*cos(2.*a-1.)
  28:
   # Dos apoyos bajos. El hombro acompaña a la pelvis con retraso.
   drive=.21*sin(a-.45)+.12*push
   drop=.44+.34*load
   arm=-.42*sin(a-.82)
  25,50: # Grilletes y mazas. El hombro queda bajo en el segundo apoyo.
   drive=.49*cos(a-.35)+.37*push
   drop=drop*drop-.28*cos(a)
   arm=-sin(a-1.19)+.18*load
  26,32,41,49: # Mantener una línea de punta legible al avanzar.
   drive=.36*sin(a+.45)-.21*load
   drop=.38+.29*load-.09*stride
   arm=.73*cos(a-.42)-.31*push
  27:
   drive=.21*stride+.08*push
   drop=.38+.25*load
   arm=.55*cos(a-.61)
  31,40: # El depredador se estira y repliega antes de pisar.
   drive+=.55*sin(2.*a+.9)
   drop-=.31*sin(a-.62)
   arm=.83*cos(a-.61)+.39*push
  29,35,39,51: # El peso va de un lado al otro por debajo de la túnica.
   drive=.47*cos(a-.53)+.16*push
   drop=.4+.53*sin(a-.45)
   arm=-.68*sin(a-.87)+.27*load
  34,43,46: # Apoyo rápido y un instante en extensión antes de bajar.
   drive-=.44*load
   drop=drop*drop-.17*push
   arm=.74*cos(a-.93)-.35*push
  36,38,44: # Puños de piedra o metal, contrapeso corto y pesado.
   drive=.68*drop+.33*cos(a)
   drop=drop*drop*drop+.21*stride
   arm=-.87*sin(a-.78)-.29*load
  37,42,48: # Impulso desde el talón y la espalda al cargar.
   drive+=.57*cos(2.*a-.17)
   drop=.74*drop+.16*stride
   arm=.57*sin(2.*a-.68)+.82*cos(a-.65)
  45,52,53: # La cola o los penachos frenan después del pecho.
   drive=.48*cos(a-.31)+.24*sin(3.*a-.8)
   drop+=.16*cos(a+.61)
   arm=cos(a-.76)+.19*push
  47: # El Relojero apoya en dos tiempos, sin romper la tangente.
   drive=.43*push+.11*sin(4.*a)
   arm=-stride*stride*stride
   drop=drop*drop
 return Vector4(style.x*(1.+drive),style.y*drop,style.z*arm,style.w*(push+step.w*stride))

# Un gesto espaciado sobre el ciclo respiratorio. Pecho, pelvis, arma, mirada.
# La frecuencia de estos gestos es independiente de la fase de los pies.
static func gesture(id:int,phase:float)->Vector4:
 var t:float=fposmod(phase,1.)
 var tilt:float=sin(PI*smoothstep(.04,.77,t))
 var follow:float=sin(PI*smoothstep(.21,.91,t))
 var twitch:float=sin(TAU*smoothstep(.16,.56,t))
 var beat:float=sin(PI*smoothstep(.25,.36,t))+.57*sin(PI*smoothstep(.40,.49,t))
 match id:
  0: return Vector4(.042*tilt,.014*tilt,-.147*twitch,-.075*follow) # tantea la daga
  1: return Vector4(.012*tilt,.003*tilt,-.021*follow,-.046*beat) # olfatea sin levantar la cuchilla
  2: return Vector4(-.019*tilt,0.,-.13*follow,.083*twitch) # vigila el camino
  3: return Vector4(-.052*beat,.018*beat,.114*beat,.069*follow) # latido de vidrio
  Tactics.ELDER_WOLF: return Vector4(.018*tilt,.009*tilt,-.021*follow,.045*tilt-.037*follow)
  4: return Vector4(.027*tilt,.007*tilt,-.024*follow,.051*tilt-.043*follow) # rastrea y recupera la mirada
  5: return Vector4(-.014*tilt,-.004*tilt,-.042*follow,.04*twitch) # escucha con las alas recogidas
  6: return Vector4(-.027*tilt,-.018*tilt,-.14*follow,.058*follow) # plegaria
  7: return Vector4(.039*tilt,.012*follow,.13*twitch,-.073*tilt) # recoge el hilo
  8: return Vector4(-.016*tilt,-.005*tilt,-.067*follow,-.036*tilt+.026*follow) # invocación lenta
  9: return Vector4(.019*tilt,.012*follow,-.126*tilt,.068*follow) # sopesa el hacha
  10: return Vector4(.065*tilt,.034*tilt,.068*tilt,.076*beat) # baja los cuernos
  11: return Vector4(-.035*tilt,.022*follow,.156*follow,-.041*twitch) # arrastra el filo
  12: return Vector4(.058*follow,.021*tilt,.09*twitch,-.116*tilt) # busca calor
  13: return Vector4(.04*tilt,.029*tilt,.106*follow,-.034*tilt) # apoya los puños
  14: return Vector4(-.04*tilt,-.014*tilt,.054*follow,-.124*twitch) # alza las astas
  15: return Vector4(-.023*tilt,.006*tilt,-.098*tilt,.057*follow) # guarda
  16: return Vector4(.013*follow,.003*follow,-.019*tilt,.064*twitch) # inspecciona sin arrastrar la lanza
  17: return Vector4(.011*tilt,.005*tilt,-.039*follow,-.022*tilt) # recoge la cadena tras cargar el peso
  18: return Vector4(-.058*tilt,-.019*tilt,-.125*follow,.081*tilt) # recuerda las alas
  19: return Vector4(-.026*follow,-.009*tilt,-.096*twitch,-.087*follow) # busca la luz
  20: return Vector4(.031*twitch,.009*follow,-.139*tilt,.055*twitch) # muda
  21: return Vector4(-.026*tilt,-.012*tilt,.062*follow,-.057*tilt) # levanta el mentón
  22: return Vector4(-.045*tilt,.021*beat,-.094*beat,.096*follow) # exhala
  23: return Vector4(.018*follow,.009*tilt,.114*tilt,.072*follow) # inclina la espada
  24: return Vector4(.038*tilt,.009*twitch,-.15*tilt,.058*follow) # comprueba la daga
  25: return Vector4(-.033*follow,.023*tilt,.18*follow,-.084*beat) # tira del grillete
  26: return Vector4(-.019*tilt,-.007*tilt,-.089*follow,.074*twitch)
  27: return Vector4(.028*beat,.014*tilt,-.085*twitch,-.077*beat)
  28: return Vector4(.044*tilt,.022*follow,-.21*tilt,-.057*follow)
  29: return Vector4(-.041*tilt,-.016*tilt,-.19*follow,.067*tilt)
  30: return Vector4(.054*follow,.024*follow,.13*tilt,-.08*twitch)
  31: return Vector4(.067*tilt,.031*tilt,-.13*twitch,-.11*beat)
  32: return Vector4(.026*tilt,.005*tilt,-.123*tilt,-.078*follow) # encara la ballesta
  33: return Vector4(-.033*tilt,.017*tilt,.177*follow,.054*tilt)
  34: return Vector4(-.018*tilt,-.006*follow,-.091*twitch,.087*follow)
  35: return Vector4(-.025*tilt,.004*follow,-.143*tilt,.104*follow)
  36: return Vector4(.051*beat,.035*beat,-.136*tilt,.047*beat) # sopla el horno
  37: return Vector4(.049*tilt,.016*tilt,.156*follow,-.11*tilt)
  38: return Vector4(.064*follow,.028*tilt,.12*tilt,-.044*beat)
  39: return Vector4(-.035*tilt,-.012*follow,-.17*tilt,.11*follow)
  40: return Vector4(.053*follow,.035*tilt,.148*twitch,-.123*tilt)
  41: return Vector4(.023*tilt,-.012*follow,-.093*tilt,-.072*twitch)
  42: return Vector4(.062*beat,.021*tilt,-.11*beat,.094*tilt)
  43: return Vector4(-.027*beat,.007*twitch,-.113*twitch,-.073*follow)
  44: return Vector4(-.039*follow,.031*tilt,.082*tilt,.064*follow)
  45: return Vector4(-.031*twitch,.013*follow,-.174*tilt,.122*twitch)
  46: return Vector4(.052*tilt,.012*follow,-.16*follow,-.113*beat)
  47: return Vector4(.022*beat,.012*beat,.096*beat,-.078*twitch)
  48: return Vector4(.074*tilt,.032*tilt,.15*follow,.087*beat)
  49: return Vector4(-.021*tilt,-.009*follow,-.108*tilt,.074*follow)
  50: return Vector4(.041*tilt,.025*follow,-.22*tilt,.088*twitch)
  51: return Vector4(-.057*follow,-.012*tilt,-.173*follow,-.062*tilt)
  52: return Vector4(.045*twitch,.014*tilt,-.14*twitch,.11*beat)
  54: return Vector4(-.022*tilt,.007*beat,.075*follow,-.046*twitch)
  53: return Vector4(-.056*tilt,.026*follow,-.12*beat,-.089*follow)
 return Vector4.ZERO

# La velocidad se conserva en coordenadas del mundo. En un cruce hay
# que frenar antes de salir hacia el otro lado. El retroceso es más corto.
static func travel(e:Dictionary,id:int,space:float,walk:float,top:float,dt:float)->float:
 id=Tactics.model_id(id)
 if id==Tactics.JAILER:
  walk*=.72
  top*=.69
 elif id==Tactics.GHOUL:
  walk*=.48
  top*=.52
 elif id==Tactics.LANCER:
  walk*=.62
  top*=.62
 elif id==Tactics.SOLDIER:
  walk*=.55
  top*=.55
 elif id==5:
  walk*=.75
  top*=.75
 var approach:float=smoothstep(.46,2.8,space)
 var speed:float=lerpf(minf(walk,top),top,approach)
 # De lejos corren; a pocos pasos bajan el ritmo y acechan.
 if STALK.has(id): speed=lerpf(STALK[id]*minf(walk,top),top,smoothstep(.6,4.2,space))
 if id==Tactics.GRAVEDIGGER: speed*=.70
 var target:float=signf(space)*e.side*minf(speed,absf(space)*7.)
 # El primer apoyo carga el peso. En corto y al retirarse se vuelve
 # a la marcha normal. El impulso de los ataques se calcula aparte.
 var inertia:float=STEP[id].z
 var accel:float=top/(.325+.36*inertia)
 if top<=walk: accel=top/(.14+.23*inertia)
 if id==1: accel=top/.43
 if id==4: accel=top/.255
 if id==3: accel=top/.58
 if id==5: accel=top/.65
 if id==Tactics.JAILER: accel=top/.61
 if absf(target)<absf(e.velocity) or target*e.velocity<0.:
  accel=maxf(top,absf(e.velocity))/(.105+.14*inertia)
  if id==1: accel=maxf(top,absf(e.velocity))/.115
  if id==4: accel=maxf(top,absf(e.velocity))/.13
  if id==3 or id==Tactics.JAILER: accel=maxf(top,absf(e.velocity))/.31
  if e.velocity*target<0.: target=0.
 e.velocity=move_toward(e.velocity,target,accel*dt)
 var dx:float=e.velocity*dt
 if dx*space*e.side>0. and absf(dx)>absf(space):
  e.velocity=0.
  return space*e.side
 return dx

static func fly(e:Dictionary,id:int,distance:float,speed:float,dt:float,diving:bool)->void:
 if id not in GLIDE or e.stun>0.:
  e.flight=0.
  if id in GLIDE: e.climb=0.
  return
 var cruise:float=smoothstep(.02,1.08,distance/(speed*maxf(dt,.00001))) if e.clock<=0. else 0.
 if diving:
  # El picado parte de la altura actual. Al subir por el arco de ataque,
  # sustituye la sustentación de las alas sin pasar de nuevo por el suelo.
  e.climb=minf(e.climb,1.-clampf((e.clock-.22)/.27,0.,1.))
 else:
  e.climb=move_toward(e.climb,cruise,dt/(.43 if cruise>e.climb else .32))
 e.flight=FLIGHT[id]*smoothstep(0.,1.,e.climb)

# Cuánto se ha soltado a correr. Los cazadores de la cripta alargan la
# zancada en cuanto cogen velocidad, o acabarían pataleando en el sitio.
static func haste(id:int,ratio:float)->float:
 id=Tactics.model_id(id)
 if id in [Tactics.PORTER,Tactics.JAILER]: return 0.
 return smoothstep(.45,1.12,ratio) if PACE.has(id) else smoothstep(1.,1.68,ratio)

static func stride(id:int,run:float)->Vector4:
 id=Tactics.model_id(id)
 var step:Vector4=STEP[id]
 if id in GLIDE:
  step.y*=.28
 else:
  # Dos apoyos por ciclo. En carrera se alarga primero la zancada,
  # evitando compensar toda la velocidad con la frecuencia de los pies.
  step.x=maxf(.52,step.x)+.31*run
  if PACE.has(id): step.x=lerpf(PACE[id].x,PACE[id].y,run)
  elif id==Tactics.GRAVEDIGGER:
   step.x=lerpf(.70,.81,run)
   step.y=.052
   step.z=.56
  elif id==27:
   # Dos apoyos bajos por ciclo, con solape al cambiar el peso.
   step.x=.57+.08*run
   step.y=.048
   step.z=.56
  elif id==Tactics.GHOUL:
   # Paso bajo con doble apoyo. Mantener la extensión de la embestida.
   step.x=lerpf(.76,.875,run)
   step.y=lerpf(.052,step.y,run)
   step.z=.56
  elif id==Tactics.WIDOW:
   step.x=lerpf(.69,.8,run)
   step.y=.052
   step.z=.57
  elif id==Tactics.JAILER:
   step.x=.78
   step.y=.049
   step.z=.58
  elif id in [Tactics.SOLDIER,Tactics.LANCER,Tactics.ACOLYTE]:
   step.x=lerpf(.80,1.02,run)
   step.y*=.79
  elif id==3:
   # El Homúnculo arrastra el peso con pasos bajos. Al correr despeja la rodilla.
   step.x+=.17+.1*run
   step.y*=lerpf(.98,1.19,run)
  # Paso bajo de acecho. Conservar el despeje en carrera.
  if id==0: step.y*=lerpf(.76,1.,run)
  step.y*=.89+.72*run
  step.z=lerpf(roundf(clampf(step.z,.54,.60)*48.)/48.,.50,run)
 return step

static func advance(e:Dictionary,id:int,walking:float,speed:float,height:float,dt:float)->void:
 var ratio:float=absf(walking)/(maxf(dt,.00001)*speed)
 if Tactics.is_wolf(id) or id==1:
  # Un par diagonal sostiene el cuerpo, el contrario recoge las patas.
  # Acumular metros y conservar la fase al parar, incluso durante la carga.
  var length:float=lerpf(.44,.94,smoothstep(.35,1.15,ratio))
  var size:=Tactics.wolf_scale(id) if Tactics.is_wolf(id) else 1.
  if Tactics.is_wolf(id): length=lerpf(1.24,2.12,smoothstep(.24,1.14,ratio))*size
  var moving:float=smoothstep(.01,.38,ratio)
  e.paw_stride=move_toward(e.get("paw_stride",1.24*size if Tactics.is_wolf(id) else .44),length,dt*2.2*size)
  if Tactics.is_wolf(id):
   e.paw_travel=e.get("paw_travel",0.)+walking*e.side
   # Completar el cambio de apoyo incluso al pasar al acecho lento.
   var moving_paws:bool=ratio>.04 or (ratio>.012 and e.get("paw_weight",0.)>.5)
   e.paw_weight=move_toward(e.get("paw_weight",0.),1. if moving_paws else 0.,dt*4.5)
  else:
   e.paw_weight=move_toward(e.get("paw_weight",0.),moving,dt*9.)
  e.paw_phase=fposmod(e.get("paw_phase",0.)+walking/e.paw_stride,1.)
 var previous:=stride(id,e.run)
 e.run=move_toward(e.run,haste(id,ratio),dt*5.2)
 var stride_speed:float=clampf(walking/(maxf(dt,.00001)*speed),-1.,1.)
 var drive:float=smoothstep(.01,.37,absf(stride_speed))
 var step:Vector4=stride(id,e.run)
 var support:float=step.z
 var previous_motion:float=e.motion
 e.motion=move_toward(e.motion,drive,dt/(.087+.088*support if drive>e.motion else .095+.24*support))
 e.drive=move_toward(e.drive,signf(stride_speed)*drive,dt*6.8)
 var before:float=e.stride/TAU
 var after:float=before+walking/(height*step.x)
 e.stride=fposmod(after,1.)*TAU
 if id in GLIDE: return
 var resting:bool=e.motion==0. and absf(walking)<.00001
 if previous_motion>=REST_STEP and e.motion<REST_STEP:
  # Una acción interrumpida puede seguir cargando el pie de la carrera.
  # Su reloj de mezcla libera el apoyo cuando termina de absorber el golpe.
  resting=resting or (e.get("clock",0.)<=0. and e.get("brace",0.)<=0. and e.get("stun",0.)<=0. and e.get("dazed",0.)<=0.)
 if resting:
  # Al terminar la frenada los dos pies ya vuelven a la guardia.
  # Reiniciar la fase antes de que un nuevo paso herede las piernas cruzadas.
  e.stride=0.
 # Al acelerar cambia la longitud del paso. Conservar la planta en
 # coordenadas del mundo hasta despegar, incluso al frenar o retroceder.
 var lock:Vector2=e.get("foot_lock",Vector2.ZERO)
 for i:int in range(2):
  var offset:float=.5 if i==0 else 0.
  var p:float=fposmod(before+offset,1.)
  var q:float=fposmod(after+offset,1.)
  if resting or e.motion<.001 or absf(q-p)>.5:
   lock[i]=0.
  elif p<=previous.z and q<=support:
   lock[i]+=(previous.z*.5-p)*previous.x-walking/height-(support*.5-q)*step.x
  else:
   lock[i]=move_toward(lock[i],0.,absf(walking)/height)
 e.foot_lock=lock
 # El polvo del apoyo anterior sigue en el mundo al invertir la marcha.
 var marks:PackedVector4Array=e.get("footfalls",PackedVector4Array())
 for j:int in range(marks.size()-1,-1,-1):
  marks[j].y+=dt
  if marks[j].y>=.36: marks.remove_at(j)
 if e.has("footfalls"): e.footfalls=marks
 if absf(walking)<.00001 or e.motion<REST_STEP: return
 # En marcha atrás el pie toca el suelo por el extremo opuesto del arco.
 var edge:float=0. if walking>0. else support
 if floori((before-edge)*2.)==floori((after-edge)*2.): return
 var leg:float=1. if roundi((after-edge)*2.)%2==0 else -1.
 var reach:float=step.x*support*.5
 var sole:float=.018*leg+signf(walking)*reach-absf(after-edge-roundf((after-edge)*2.)*.5)*step.x*signf(walking)
 if marks.size()>=4: marks.remove_at(0)
 marks.append(Vector4(e.x+sole*height*e.side,0.,signf(walking)*e.side,e.motion))
 e.footfalls=marks

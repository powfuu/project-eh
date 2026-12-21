extends RefCounted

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
 Vector4(.572,.054,.58,.04),Vector4(.54,.075,.49,.09),Vector4(.58,.041,.65,-.03)]

# Inclinación, caída al cargar el peso, contrapeso del brazo y balanceo lateral.
const SWAY:Array[Vector4]=[
 Vector4(.091,.027,.154,.024),Vector4(.115,.023,.13,.029),Vector4(.021,.017,.07,.012),
 Vector4(.082,.036,.19,.021),Vector4(.102,.039,.127,.032),Vector4(.038,.048,.168,.026),
 Vector4(.029,.017,.068,.011),Vector4(.035,.011,.061,.013),Vector4(.062,.009,.128,.021),
 Vector4(.041,.032,.066,.013),Vector4(.078,.042,.083,.022),Vector4(.054,.029,.127,.025),
 Vector4(.081,.031,.18,.019),Vector4(.052,.037,.139,.017),Vector4(.037,.045,.147,.024),
 Vector4(.023,.017,.051,.011),Vector4(.065,.033,.08,.019),Vector4(.031,.024,.094,.017),
 Vector4(.019,.032,.153,.018),Vector4(.011,.013,.047,.015),Vector4(.026,.015,.083,.017),
 Vector4(.009,.021,.044,.008),Vector4(.084,.035,.194,.022),Vector4(.014,.012,.057,.01)]
const BREATH:=[.68,.58,.39,.61,.46,.49,.28,.34,.31,.37,.48,.42,
 .52,.285,.59,.35,.39,.29,.43,.32,.36,.30,.51,.26]
const GLIDE:=[5,19,23]
const FLIGHT:={5:.43,19:.47,23:.21}
const WINGED:=[5,19]
# Frecuencia de la batida o del vaivén del manto. No depende de la marcha.
const HOVER:={5:2.24,19:1.27,23:.82}
const SHORT_STEP:=[6,7,8,19,20,23]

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
  2,23: # La guardia mantiene la punta estable durante el apoyo.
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
 return Vector4.ZERO

# La velocidad se conserva en coordenadas del mundo. En un cruce hay
# que frenar antes de salir hacia el otro lado. El retroceso es más corto.
static func travel(e:Dictionary,id:int,space:float,walk:float,top:float,dt:float)->float:
 var approach:float=smoothstep(.46,2.8,space)
 var speed:float=lerpf(minf(walk,top),top,approach)
 var target:float=signf(space)*e.side*minf(speed,absf(space)*7.)
 # El primer apoyo carga el peso. En corto y al retirarse se vuelve
 # a la marcha normal. El impulso de los ataques se calcula aparte.
 var inertia:float=STEP[id].z
 var accel:float=top/(.325+.36*inertia)
 if top<=walk: accel=top/(.14+.23*inertia)
 if absf(target)<absf(e.velocity) or target*e.velocity<0.:
  accel=maxf(top,absf(e.velocity))/(.105+.14*inertia)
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

static func stride(id:int,run:float)->Vector4:
 var step:Vector4=STEP[id]
 if id in GLIDE:
  step.y*=.28
 else:
  # Dos apoyos por ciclo. En carrera se alarga primero la zancada,
  # evitando compensar toda la velocidad con la frecuencia de los pies.
  step.x=maxf(.52,step.x)+.31*run
  if id in [0,1,4]: step.x+=.073+.115*run
  step.y*=.89+.72*run
  step.z=lerpf(roundf(clampf(step.z,.54,.60)*48.)/48.,.50,run)
 return step

static func advance(e:Dictionary,id:int,walking:float,speed:float,height:float,dt:float)->void:
 var ratio:float=absf(walking)/(maxf(dt,.00001)*speed)
 var previous:=stride(id,e.run)
 e.run=move_toward(e.run,smoothstep(1.,1.68,ratio),dt*5.2)
 var stride_speed:float=clampf(walking/(maxf(dt,.00001)*speed),-1.,1.)
 var drive:float=smoothstep(.01,.37,absf(stride_speed))
 var step:Vector4=stride(id,e.run)
 var support:float=step.z
 e.motion=move_toward(e.motion,drive,dt/(.087+.088*support if drive>e.motion else .095+.24*support))
 e.drive=move_toward(e.drive,signf(stride_speed)*drive,dt*6.8)
 var before:float=e.stride/TAU
 var after:float=before+walking/(height*step.x)
 e.stride=fposmod(after,1.)*TAU
 if id in GLIDE: return
 if e.motion==0. and absf(walking)<.00001:
  # Volver a la fase con ambas suelas abiertas sólo con el dibujo en reposo.
  e.stride=0.
 # Al acelerar cambia la longitud del paso. Conservar la planta en
 # coordenadas del mundo hasta despegar, incluso al frenar o retroceder.
 var lock:Vector2=e.get("foot_lock",Vector2.ZERO)
 for i:int in range(2):
  var offset:float=.5 if i==0 else 0.
  var p:float=fposmod(before+offset,1.)
  var q:float=fposmod(after+offset,1.)
  if e.motion<.001 or absf(q-p)>.5:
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
 if absf(walking)<.00001 or e.motion<.28: return
 # En marcha atrás el pie toca el suelo por el extremo opuesto del arco.
 var edge:float=0. if walking>0. else support
 if floori((before-edge)*2.)==floori((after-edge)*2.): return
 var leg:float=1. if roundi((after-edge)*2.)%2==0 else -1.
 var reach:float=step.x*support*.5
 var sole:float=.018*leg+signf(walking)*reach-absf(after-edge-roundf((after-edge)*2.)*.5)*step.x*signf(walking)
 if marks.size()>=4: marks.remove_at(0)
 marks.append(Vector4(e.x+sole*height*e.side,0.,signf(walking)*e.side,e.motion))
 e.footfalls=marks

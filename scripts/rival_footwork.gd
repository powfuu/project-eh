extends RefCounted

const Gait=preload("res://scripts/rival_gait.gd")

# La malla se comparte entre rivales. Los dos últimos apoyos, en cambio,
# pertenecen a la criatura que recorre el suelo, incluso en pausa de impacto.
var time:float
var position:float
var side:float
var goal:float
var previous_side:float
var turning:bool=false
var pivot_step:bool=false
var pivot_seconds:=0.
var swing_limit:=INF
var running:float=0.
var landing:float
var correction:float
var heel:Vector2
var walking:bool
var last_time:float=-INF
var last_position:float
var last_weight:float
var active:bool=false
var cached:bool=false
var distance:float=0.
var soles:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var requested:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var pitch:=Vector2.ZERO
var start_pitch:=Vector2.ZERO
var offset:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var start:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var carry:=Vector2.ZERO
var recenter:float
var rise:float=1.
var release:float=1.
var stop_charge:bool=false
var brake:float=1.
var lead:int=0
var advance:float=0.
var pace:float=-1.
var dash:float=0.
var striking:bool=false
var keep_support:bool=false
var previous_strike:bool=false
var from_step:bool=false
var support_step:=Vector4.ZERO
var gather_phase:float=0.
var lead_phase:float=0.
var entry:float=0.
var catching:float=0.

# El reloj de la embestida desplaza la cadera. Cargar el talón de atrás
# antes de empujar, entregar el peso al delantero y recoger el otro pie
# cuando el filo ya ha pasado. Las distancias se expresan en alturas.
func strike(clock:float,impact:float,launch:float,length:float,frame:float,reach:Vector2)->void:
 var t:float=smoothstep(launch,impact,clock)
 var push:float=length*t
 var left:float=length-push
 # En un paso corto las dos suelas se encuentran en el relevo. Para
 # cubrir más terreno hay un instante de vuelo entre impulso y recepción.
 var back:float=minf(.59*length,.157)-.035*smoothstep(.33,.57,length)
 var front:float=minf(.41*length,.111 if launch>.4 else .093)
 var gather:float=.84*back*smoothstep(.03,.16,length)
 # Reservar el primer apoyo para la pierna que estaba en vuelo.
 # Si ya venía adelantada, el talón de atrás puede salir antes.
 if not previous_strike and time>last_time:
  # Conservar la planta que ya recibió el peso en la frenada.
  # Si aún viene en el aire, completar el paso antes del impulso.
  var behind:float=0. if keep_support else 1.-smoothstep(-.156,.0,soles[1].x)
  catching=maxf(behind,smoothstep(.0,.018,-soles[1].y))*smoothstep(-.012,0.,soles[0].y)
 var loading:float=inverse_lerp(.028,.267,clock)
 var leave:float=lerpf(launch,impact,phase(back,length))
 var land:float=lerpf(launch,impact,1.-phase(front,length))
 var trail:float=smoothstep(leave,impact,clock)*(1.-smoothstep(23.,31.,frame))
 var settle:float=smoothstep(23.,31.,frame)
 lead_phase=smoothstep(.267,land,clock)
 # Sin avance físico, seguir el reloj del dibujo. Así el pie permanece
 # suspendido durante la pausa que anuncia el temblor.
 if length<.00001 or launch>.4:
  loading=inverse_lerp(.5,9.,frame)
  var plant:float=smoothstep(0.,.09,length)
  var arc:float=smoothstep(9.,23.-4.*plant,frame)
  lead_phase=lerpf(arc,lead_phase,.34*plant)
 entry=smoothstep(-.08,.38,loading)
 gather_phase=smoothstep(.38*catching,1.,loading)
 var return_step:float=smoothstep(30.,43.,frame)
 # Acotar la extensión por detrás de la cadera sin un tope brusco.
 # Hasta despegar, cada centímetro que avanza el cuerpo se descuenta
 # exactamente en el pie apoyado.
 if push>back:
  var roll:float=.041+.047*smoothstep(.33,.57,length)
  push=back+roll*tanh((push-back)/roll)
 if left>front: left=front+.034*tanh((left-front)/.034)
 var heel:float=(gather*gather_phase-push)*(1.-settle)
 var toe:float=(reach.x-.68*front+left)*lead_phase*(1.-return_step)
 var height:float=.056*smoothstep(.01,.17,length)
 var rear_lift:float=height*(.73*sin(PI*gather_phase)+trail)
 var fore_lift:float=reach.y*sin(PI*lead_phase)+minf(.043,reach.y)*sin(PI*return_step)
 support_step=Vector4(heel,-rear_lift,toe,-fore_lift)

# Inversa de la curva de avance físico para situar cada contacto.
static func phase(distance_to_step:float,length:float)->float:
 if length<.00001: return .0
 return .5-sin(asin(1.-2.*distance_to_step/length)/3.)

func begin(weight:float,step:Vector4)->void:
 var dt:float=time-last_time
 cached=dt<.00001
 if cached: return
 var reverse:bool=walking and not turning and side!=goal
 var cancel:bool=walking and turning and side==goal and side==previous_side
 turning=walking and side!=goal
 var exchange:bool=side!=previous_side and pivot_step
 swing_limit=2.4*dt if exchange and pivot_seconds>0. else INF
 var interrupted:bool=previous_strike and not striking
 var planting:bool=striking and not previous_strike
 previous_strike=striking
 previous_side=side
 distance=(position-last_position)*side
 last_position=position
 last_time=time
 dash=0.
 if dt>.12 or absf(distance)>.18:
  active=false
  rise=1.
  brake=1.
  release=1.
  offset.fill(Vector2.ZERO)
  from_step=false
  pivot_step=false
  last_weight=weight
  return
 recenter=6.*absf(distance)/(step.x*(1.-step.z))
 if pace>=0.: dash=smoothstep(1.34,3.54,absf(distance)/dt)
 if exchange:
  # Ahora el pie lejano es el cercano. Conservar su ubicación en el
  # mundo y la fracción del paso que le quedaba al cambiar de perfil.
  mirror_pair(soles)
  mirror_pair(start)
  mirror_pair(offset)
  lead=1-lead
  advance=-advance
  landing=-landing
 if cancel and pivot_step:
  # Al deshacer un amago aún se conserva el apoyo anterior.
  # La pierna libre puede continuar su recorrido sin otro relevo.
  heel=Vector2.ZERO
  heel[lead]=soles[lead].y
  brake=1.
  rise=0.
 var landed:bool=pivot_step and brake>=1.
 if landed: pivot_step=false
 var halt:bool=active and brake>=1. and weight<smoothstep(0.,1.,Gait.REST_STEP)
 halt=halt and (weight<last_weight-.0001 or (landed and running>0.))
 if striking:
  if planting:
   start[0]=soles[0]
   start[1]=soles[1]
   advance=0.
   from_step=true
  if gather_phase<1.: advance+=distance
  pivot_step=false
  active=false
  brake=1.
  release=1.
 elif not walking:
  # El salto o la estocada asumen el apoyo. Entregarles la diferencia
  # entre la postura dibujada y la nominal sin cortar el paso a medias.
  if active or interrupted:
   if stop_charge:
    lead=0 if soles[0].y<soles[1].y else 1
    start[0]=soles[0]
    start[1]=soles[1]
   else:
    start[0]=offset[0]
    start[1]=offset[1]
   start_pitch=pitch
   release=0.
  release=minf(1.,release+dt/(.24 if stop_charge else .145))
  pivot_step=false
  brake=1.
  active=false
 elif reverse or halt:
  # Frenar con el pie que ya estaba en el aire. El otro no se mueve
  # del suelo hasta que el primero haya recibido el peso.
  pivot_step=reverse
  running=maxf(last_weight,weight)
  active=true
  release=1.
  brake=0.
  if not landed or reverse:
   lead=0 if soles[0].y<soles[1].y else 1
   if reverse and is_equal_approx(soles[0].y,soles[1].y): lead=0 if soles[0].x<soles[1].x else 1
  if reverse and pace>=0.:
   # En una carga el impulso ya va hacia el lado opuesto. Liberar el
   # pie que quedaría rezagado antes de que la cadera lo rebase.
   running=1.
   lead=1 if soles[0].x<soles[1].x else 0
  start[0]=soles[0]
  start[1]=soles[1]
  advance=0.
 elif not active:
  active=true
  brake=1.
  release=1.
 if brake<1.:
  heel=Vector2.ZERO
  advance+=distance
  correction=1.42*dt
  var span:=pivot_seconds if pivot_seconds>0. else .282
  brake=minf(1.,brake+dt/(span if pivot_step else .242))
  rise=0.
 rise=minf(1.,rise+dt/.092)
 if release>=1.: stop_charge=false
 last_weight=weight

func mirror_pair(pair:Array[Vector2])->void:
 var near:Vector2=pair[0]
 pair[0]=Vector2(-pair[1].x,pair[1].y)
 pair[1]=Vector2(-near.x,near.y)

# El pie ha cedido porque la pierna no daba más de sí. Recordar dónde queda.
func yield_to(i:int,drag:Vector2)->void:
 if cached: return
 soles[i]+=drag
 offset[i]+=drag

func strike_step(i:int,home:float)->Vector2:
 var at:Vector2=Vector2(support_step.x,support_step.y) if i==0 else Vector2(support_step.z,support_step.w)
 at.x+=home
 if from_step:
  # El pie delantero recibe el último paso de la carrera. Conservar
  # ese apoyo en el mundo hasta que el de atrás termine de armarse.
  var delta:float=start[i].x-advance-home
  at.y+=start[i].y*(1.-entry)
  if i==0:
   at.x+=delta*(1.-gather_phase)
   at.y=minf(at.y,-.054*sin(PI*gather_phase)*smoothstep(.011,.15,absf(delta)))
  else:
   var catch_step:float=clampf(home-start[i].x,.046,.136)*catching
   at.x+=(delta+catch_step*entry)*(1.-lead_phase)
   at.y=minf(at.y,-.038*catching*sin(PI*entry))
   # Al cerrar la zancada para lanzar el sello, levantar el pie sólo
   # si aún le queda recorrido hasta su apoyo de guardia.
   if keep_support:
    var gap:float=absf(delta+catch_step*entry)
    at.y=minf(at.y,-.046*sin(PI*lead_phase)*smoothstep(.011,.15,gap))
 return at

func place(i:int,nominal:Vector2,rest:Vector2,path:Vector3,target:Vector2,home:float,other:float,jump:Vector2)->Vector2:
 # Al repetir una pose, resolver el tobillo desde el apoyo original.
 # La cesión de la planta sólo se acumula al avanzar el reloj.
 if cached: return requested[i]
 var foot:Vector2=nominal
 if pace>=0.:
  # La carrera de la embestida ya incluye el avance del cuerpo.
  # Completar el paso pendiente antes de volver a la guardia.
  rest=Vector2(home,0.)
  foot=rest
 elif striking:
  foot=strike_step(i,home)+jump
 if release<1.:
  if stop_charge:
   # Caer sobre el pie libre y cruzar el otro sólo después del apoyo.
   var phase:float=clampf(2.*release-(0. if i==lead else 1.),0.,1.)
   foot=start[i].lerp(Vector2(home,0.),smoothstep(0.,1.,phase))
   foot.y-=.056*tanh(absf(start[i].x-home)/.13)*sin(PI*phase)**2
  else:
   foot+=start[i]*(1.-smoothstep(0.,1.,release))
  foot.y=minf(foot.y,0.)
 elif active and (brake<1. or pivot_step):
  var t:float=clampf(brake*2.-(0. if i==lead else 1.),0.,1.)
  if pivot_step:
   # La primera planta cae al otro lado del centro de gravedad.
   # El pie de apoyo se libera después de que termine el giro.
   var guard:float=-other if turning else home
   var center:float=clampf(advance-start[1-i].x,-.24,.24)
   var arc:float=lerpf(guard,center,running)
   if i==lead:
    # Reservar parte del siguiente paso cuando la frenada acaba
    # con los tobillos juntos, sin llevar la cadera al límite.
    var room:float=1.-smoothstep(.15,.24,absf(center))
    arc+=.083*running*room*tanh((target.x-center)/.083)
   else:
    # Al reanudar la carrera, la aceleración no puede invertir el
    # recorrido de la rodilla justo cuando va a posarse el talón.
    var next:float=lerpf(guard,target.x,smoothstep(.15,.55,last_weight))
    landing=next if t<=0. else move_toward(landing,next,correction)
    arc=landing
   rest=Vector2(arc+advance,0.)
  foot=start[i].lerp(rest,smoothstep(0.,1.,t))
  foot.x-=advance
  if pivot_step and i==lead and t>=1.: foot.x=soles[i].x-distance
  # Incluso al ajustar la guardia unos centímetros se libera la suela.
  var height:float=.056*tanh(absf(start[i].x-rest.x)/.13)
  if pivot_step: height=maxf(height,.044*running)
  foot.y-=height*sin(PI*t)**2
  # Al intercambiar profundidad sólo el pie en vuelo puede seguir avanzando.
  if foot.y<-.0002 and is_finite(swing_limit):
   # Descontar la traslación de la cadera antes de limitar la velocidad
   # de la suela en pantalla durante el intercambio.
   foot=(soles[i]-Vector2(distance,0.)).move_toward(foot,swing_limit)
 elif active and last_weight>0.:
  # Conservar la suela en coordenadas del mundo. Al levantar el talón
  # se absorbe la diferencia entre la guardia y la anchura del paso.
  # Liberar el desfase según el arco recorrido. Cambiar de sentido a
  # media zancada nunca reinicia la interpolación desde el otro extremo.
  var spring:float=smoothstep(0.,1.,rise)
  foot.x=target.x+carry[i]*exp(-recenter*path.y*spring)
  foot.y=target.y*last_weight*spring
  if rise<1. and heel!=Vector2.ZERO:
   if heel[i]<0.: foot.y=lerpf(heel[i],target.y*last_weight,smoothstep(0.,.61,rise))
   else: foot.y=target.y*last_weight*smoothstep(.61,1.,rise)
  if foot.y>=-.0002 and soles[i].y>=-.0002 and absf(distance)>.000001:
   foot.x=soles[i].x-distance
 carry[i]=foot.x-target.x
 offset[i]=foot-nominal
 requested[i]=foot
 soles[i]=foot
 return foot

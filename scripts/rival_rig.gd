extends RefCounted

const Motion=preload("res://scripts/rival_motion.gd")
const Cel=Motion.Cel
const Stride=preload("res://scripts/rival_stride.gd")
const Flight=preload("res://scripts/rival_flight.gd")
const MeshLayer=preload("res://scripts/rival_mesh.gd")
const Dynamics=preload("res://scripts/rival_dynamics.gd")
const Art=preload("res://scripts/rival_art.gd")
var dynamics:Dynamics
const HomunculusSkin=preload("res://scripts/homunculus_skin.gd")
var homunculus_skin:HomunculusSkin
const RateroSkin=preload("res://scripts/ratero_skin.gd")
var ratero_skin:RateroSkin
const TurnArt=preload("res://scripts/rival_turn_art.gd")
const WIDOW_TURN=preload("res://art/conceptos/Viuda6_giro.res")
var turn_art:TurnArt
var turn_view:TurnArt.Cel
const GuardSkin=preload("res://scripts/guard_skin.gd")
var soft_ink:bool
var guard_skin:GuardSkin:
 set(value):
  guard_skin=value
  if value!=null and soft_ink: mark_ink(value.uv)

static func mark_ink(coords:PackedVector2Array)->void:
 if coords.is_empty() or coords[0].y>=128.: return
 for i:int in coords.size(): coords[i].y+=128.
const RoedorSkin=preload("res://scripts/roedor_skin.gd")
var roedor_skin:RoedorSkin
const WolfSkin=preload("res://scripts/wolf_skin.gd")
var wolf_skin:WolfSkin
var stride:Stride
var paths:Array[Vector3]=[Vector3.ZERO,Vector3.ZERO]
var wing:Flight
var long_robe:=false
# Brillo que le toca al arma en esta pose.
var flare:float=0.
# Vértices locales en alturas del personaje. Origen entre las plantas.
const ROWS:=21
const COLS:=24
const HIP:=Vector2(0.,-.43)
const ANKLE_Y:=-.054
const THIGH:=.219
const SHIN:=.198
# Calibración fija de las láminas respecto al reposo. Se midió el área
# opaca, dejando margen para la capa y el arma desplegadas. La distancia
# entre la coronilla y el suelo cambia al agacharse y no sirve como escala.
# Filas de ARMED, seguidas del homúnculo. Columnas en orden de Cel.
const ATLAS_SCALE:=[
 [1.,1.,.972,.947,.968,.959,.992,1.029],
 [1.,1.032,1.036,.961,.974,.938,.972,1.037],
 [1.,1.016,.913,.88,.969,.91,.968,.963],
 [1.,.992,.932,.933,.946,.943,.955,.989],
 [1.,1.,.951,.91,.96,.96,1.,.943]]
# En el bestiario las tres columnas son reposo, preparación y extensión.
const FORM_SCALE:=[
 1.,.94,.95, 1.,.99,.951, 1.,1.,.935, 1.,.956,.917,
 1.,.972,.985, 1.,.935,.91, 1.,.981,.935, 1.,.951,.935,
 1.,.959,.965, 1.,.935,.902, 1.,.99,1., 1.,.99,.975,
 1.,.985,.99, 1.,.938,.936, 1.,1.,.901, 1.,.977,1.046]
# Altura libre del extremo inferior del arma en la ilustración extendida.
# En el tajo bajo las hojas de nueve poses ya tocan el suelo.
const EDGE:=[.48,.29,.35,.47,.42,.33,.41,.22,.46,.32,.28,.23,
 .47,.27,.39,.45,.37,.31,.47,.39,.32,.45,.37,.39]
var points:=PackedVector2Array()
var posed:=PackedVector2Array()
var weights:=PackedVector4Array()
var legs:=PackedVector4Array()
var uv:=PackedVector2Array()
var floor_uv:=PackedVector2Array()
var floor_colors:=PackedColorArray()
var indices:=PackedInt32Array()
var shoulder:Vector2
var neck:Vector2
var shoulder_pose:Transform2D
var head_pose:Transform2D
var torso:Transform2D
var source:Texture2D
var offset:Vector2
var height:float
var anchors:Array[Vector2]=[]
var bones:Array[Transform2D]=[]
var stride_scale:=1.
var tip:=Vector2.ZERO
var upper:=Vector4.ZERO
var feet:=Vector2.ZERO
var arm_weight:=PackedFloat32Array()
var rigid:=PackedFloat32Array()
var weapon:=Vector2.ZERO
var two_handed:=false
var border:=PackedVector3Array()
var split:bool
var stride_weights:=PackedVector4Array()
var flying:bool
var inv_cell:=Vector2.ZERO
var residual:=PackedVector2Array()

static func around(pivot:Vector2,angle:float,to:Vector2)->Transform2D:
 return Transform2D(angle,to-pivot.rotated(angle))

static func knee(hip:Vector2,ankle:Vector2)->Vector2:
 var axis:Vector2=ankle-hip
 var distance:float=maxf(.01,axis.length())
 var along:float=(THIGH*THIGH-SHIN*SHIN+distance*distance)/(2.*distance)
 var bend:float=sqrt(maxf(0.,THIGH*THIGH-along*along))
 return hip+axis.normalized().rotated(-atan2(bend,along))*THIGH

func _init(id:int,cel:int,tex:Texture2D,src:Rect2,pivot:Vector2,ref_height:float,sheet:int,index:int,mask:BitMap,limb:=Rect2())->void:
 source=tex
 soft_ink=id in [0,1,2,3,4,5,6,24,25,26,27,28,29,Motion.Tactics.GRAVEDIGGER,Motion.Tactics.GHOUL,55]
 if id==Motion.Tactics.WIDOW and cel==Cel.REST:
  turn_art=TurnArt.new(false,WIDOW_TURN)
 flying=id in Motion.Gait.GLIDE
 long_robe=id in [6,7,8,20,26,29,30,32,33,34,35,37,38,39,41,46,47,49,51,53]
 # Las celdas que se recortan en dos rectángulos deben compartir exactamente
 # la misma transformación en la costura, incluso en la desintegración.
 split=index<0 and ((sheet<0 and cel in [Cel.LOW,Cel.RECOIL]) or (sheet==0 and cel==Cel.LOW))
 if id in Motion.Gait.SHORT_STEP: stride_scale=.58
 var scale:float=FORM_SCALE[index] if index>=0 else ATLAS_SCALE[sheet if sheet>=0 else 4][cel]
 height=ref_height/scale
 inv_cell=Vector2(COLS,ROWS)*height/src.size
 offset=-pivot/height
 var extended:bool=cel in [Cel.STRIKE,Cel.LOW]
 var shoulder_y:float=Motion.BODY[id].w
 if extended: shoulder_y-=.096
 if cel==Cel.CROUCH and index<0: shoulder_y-=.069
 shoulder=Vector2(.091 if extended else .023,-shoulder_y)
 neck=shoulder+Vector2(.064,-.074)
 if extended:
  var clearance:float=.016 if cel==Cel.LOW and id%3==0 else EDGE[id]
  tip=Vector2((src.size.x-pivot.x)/height,-clearance)
 bones.resize(6)
 for j:int in range(ROWS+1):
  for i:int in range(COLS+1):
   var f:=Vector2(float(i)/COLS,float(j)/ROWS)
   var p:Vector2=offset+src.size*f/height
   points.append(p)
   var st:Vector2=(src.position+src.size*f)/tex.get_size()
   uv.append(st+Vector2(6,0))
   floor_uv.append(st-Vector2(2,0))
   floor_colors.append(Color(0,f.x,f.y,0))
   # El borde del arma sigue al puño. El rostro compensa el giro del pecho.
   var y:float=-p.y
   var hand:float=smoothstep(.102,.31,p.x-shoulder.x)*smoothstep(.08,.38,y)
   if id in [1,3,4,5,7,9,10,11,12,13,14,16,17,18,19,20,22,23]:
    hand=maxf(hand,smoothstep(.11,.29,p.x)*smoothstep(.014,.19,y))
   if cel==Cel.LOAD:
    hand=maxf(hand,smoothstep(.76,.97,y)*(1.-smoothstep(-.13,.14,p.x)))
   var head:float=smoothstep(-neck.y-.061,-neck.y+.081,y)*(1.-hand)
   var cape:float=(1.-smoothstep(-.36,-.093,p.x))*smoothstep(.03,.31,y)*(1.-smoothstep(.58,.82,y))
   if id==5:
    cape=(1.-smoothstep(-.31,-.025,p.x))*smoothstep(.32,.54,y)
    hand*=1.-cape
    head*=1.-cape
   var trunk:float=maxf(smoothstep(.29,.57,y),maxf(hand,cape))
   weights.append(Vector4(trunk,hand,head,cape))
   legs.append(Vector4(smoothstep(-.135,.121,p.x),smoothstep(.106,.35,y),1.-smoothstep(.049,.146,y),0.))
   if j>0 and i>0:
    var k:int=points.size()-1
    indices.append_array(PackedInt32Array([k-COLS-2,k-COLS-1,k,k-COLS-2,k,k-1]))
 posed.resize(points.size())
 residual.resize(points.size())
 register_pose(sheet,index,cel,src,id)
 bind_contour(mask,src)
 if cel==Cel.REST and limb.has_area():
  stride=Stride.new(id,src,pivot,height,tex,COLS,ROWS,limb,mask)
 elif cel==Cel.REST and flying:
  wing=Flight.new(id,src,pivot,height,tex,COLS,ROWS)
 if stride!=null or wing!=null:
  dynamics=Dynamics.new(id,stride if stride!=null else wing,points)

# Integral de área sobre el contorno. Los lados comunes de dos celdas
# ocupadas se cancelan. Sólo se guardan las aristas con cobertura distinta.
func edge(a:int,b:int,coverage:float)->void:
 if coverage==0.: return
 border.append(Vector3(a,b,coverage))

func bind_contour(mask:BitMap,src:Rect2)->void:
 const STRIDE:=COLS+1
 var fill:=PackedFloat32Array()
 fill.resize((ROWS+2)*(COLS+2))
 var cell:Vector2=src.size/Vector2(COLS,ROWS)
 var bounds:Vector2i=mask.get_size()
 for y:int in range(ROWS):
  for x:int in range(COLS):
   var covered:=0
   for j:int in range(4):
    for i:int in range(4):
     var p:=Vector2i(src.position+cell*Vector2(x+(i+.5)*.25,y+(j+.5)*.25))
     if p.x<bounds.x and p.y<bounds.y and mask.get_bitv(p): covered+=1
   fill[(y+1)*(COLS+2)+x+1]=covered/16.
 for y:int in range(ROWS+1):
  for x:int in range(COLS+1):
   var k:int=y*STRIDE+x
   var f:int=(y+1)*(COLS+2)+x+1
   if x<COLS: edge(k,k+1,fill[f]-fill[f-COLS-2])
   if y<ROWS: edge(k+STRIDE,k,fill[f]-fill[f-1])

func silhouette_area()->float:
 var area:=0.
 for e:Vector3 in border:
  area+=posed[int(e.x)].cross(posed[int(e.y)])*e.z
 return area*.5

# El movimiento principal sólo admite traslación y giro. La distancia
# entre dos puntos del dibujo no puede cambiar por ese movimiento.
func support_pose(m:Motion,face:Vector2)->Transform2D:
 var slope:float=.62*m.body.x+.13*m.body.z+.54*face.x
 var limit:float=.122+.072*m.run*m.weight
 var action:float=m.stroke.x+m.stroke.y
 slope+=m.stroke.dot(Vector4(-.063,.16,.022,.076))
 limit+=.28*action
 var angle:float=limit*tanh(slope/limit)
 # Los depredadores van encorvados. Antes de invertir el apoyo se
 # enderezan sobre la cadera para que el hocico pase cerca del centro.
 angle-=clampf(upper.x-.174,0.,.26)*m.tuck*(.48 if flying else .85)
 if stride!=null and stride.rival==Motion.Tactics.WOLF:
  angle+=.018*m.weight*sin(2.*m.gait-.59)
 var axis:float=feet.y if angle>0. else feet.x
 if tip!=Vector2.ZERO and tip.x>axis and angle>0.:
  angle=minf(angle,atan2(-tip.y,tip.x-axis))
 var x:float=.61*m.body.w+.59*face.x
 var bounce:float=.01*tanh(m.body.y*11.)+.045*tanh(face.y*7.)
 if stride!=null:
  # Girar el pecho sobre la pelvis. Al correr, adelantar los hombros
  # sin sacar la cadera de la articulación de la pierna trasera.
  x-=sin(angle)*.39+.031*m.run*m.weight
  x+=m.stroke.dot(Vector4(-.019,.063,.021,0.))
  bounce+=axis*sin(angle)+.71*m.body.y*action+.032*m.stroke.y+.025*m.stroke.w
  if stride.rival==13: bounce-=.056*m.stroke.y
  # Ante una rotura de guardia el cuerpo baja sólo hasta que la
  # mano o el manto toca el suelo. El peso restante flexiona el cuello.
  var sink:float=.066
  match stride.rival:
   4: sink=-.03
   8,20: sink=.003
   14,17,22: sink=.033
  bounce+=sink*m.intensity
  if stride.striking_arm!=null:
   # Con grebas cortas el peso queda entre las rodillas al descargar.
   bounce=axis*sin(angle)+.074*tanh((bounce-axis*sin(angle))/.074)
  if long_robe:
   # La túnica roza el suelo y oculta los apoyos. Pivotar sobre el dobladillo.
   angle*=1.-.43*action
   bounce*=1.-.91*action
   x*=1.-.42*action
   if stride.oracle!=null and not m.articulation.is_zero_approx():
    bounce+=.012*action
    angle*=1.-.27*action
 elif not flying:
  bounce=0.
 var base:=Transform2D(angle,Vector2(x,bounce-axis*sin(angle)))
 if tip!=Vector2.ZERO: base.origin.y-=maxf(0.,(base*tip).y)
 return base

# Cada triángulo de la cuadrícula tiene una arista horizontal y una
# vertical. Acotar las dos derivadas de la desviación respecto al cuerpo
# rígido limita la deformación local, incluso entre dos claves lejanas.
# No se infla el contorno para compensar pliegues en otras partes.
const MAX_STRAIN:=.075

func constrain_skin(base:Transform2D,prop_pose:Transform2D)->void:
 var dx:=0.
 var dy:=0.
 for i:int in range(points.size()):
  var v:Vector2=posed[i]-base*points[i]
  residual[i]=v
  if i%(COLS+1)>0: dx=maxf(dx,v.distance_squared_to(residual[i-1]))
  if i>COLS: dy=maxf(dy,v.distance_squared_to(residual[i-COLS-1]))
 var strain_sq:float=dx*inv_cell.x*inv_cell.x+dy*inv_cell.y*inv_cell.y
 var budget:float=MAX_STRAIN
 if weapon!=Vector2.ZERO:
  # Reservar margen para la rotación alrededor de la empuñadura.
  budget*=1.-.37*(1.-base.x.dot(prop_pose.x))
 var amount:float=budget/sqrt(budget*budget+strain_sq)
 # Interpolar el giro del arma una sola vez. Mezclar las posiciones
 # de sus extremos por separado acortaría la hoja al girar.
 var prop:Transform2D=base.interpolate_with(prop_pose,amount)
 var correction:=Transform2D(prop.x-base.x.lerp(prop_pose.x,amount),
  prop.y-base.y.lerp(prop_pose.y,amount),Vector2.ZERO)
 correction.origin=-correction.basis_xform(Vector2(upper.z,upper.w))
 var excess:float=1.-amount
 for i:int in range(points.size()):
  posed[i]-=residual[i]*excess
  if rigid[i]>0.: posed[i]+=(correction*points[i])*rigid[i]
 # Los detalles externos, como el ojo del draco, siguen la misma cara.
 var head:=Vector2(upper.x,upper.y)
 head_pose=around(head,lerp_angle(base.get_rotation(),head_pose.get_rotation(),amount),
  (base*head).lerp(head_pose*head,amount))

# Al despegar y al plantar la velocidad horizontal coincide con la del
# apoyo. La misma curva recorrida al revés sirve para la retirada.
static func foot_path(phase:float,support:float)->Vector3:
 if phase<=support: return Vector3(.5-phase/support,0.,0.)
 var t:float=(phase-support)/(1.-support)
 var roll:float=sin(PI*t)
 var carry:float=t*(1.-t)*(1.-2.*t)*(1.-support)/support
 return Vector3(smoothstep(0.,1.,t)-.5-carry,roll*roll,sin(TAU*t)*roll)

func solve_leg(m:Motion,s:int,shift:Vector2,plant:float)->void:
 var base:int=0 if s<0 else 3
 var hip:Vector2=HIP+Vector2(.042*s,0)+shift
 var ankle:=Vector2((feet.x if s<0 else feet.y)+m.detail.z*s,ANKLE_Y)
 ankle.x+=plant
 if s==1: ankle.y-=m.detail.w
 var joint:=knee(hip,ankle)
 # Cada mitad gira desde su apoyo. Cerca de la extensión total la rodilla
 # geométrica cambia de ángulo muy deprisa. Acotar el giro evita pliegues.
 var thigh:Vector2=anchors[base]
 var bend:Vector2=anchors[base+1]
 var foot:Vector2=anchors[base+2]
 var upper_turn:float=(bend-thigh).angle_to(joint-hip)
 var lower_turn:float=(bend-foot).angle_to(joint-ankle)
 bones[base]=around(thigh,.31*tanh(upper_turn/.31),hip)
 bones[base+1]=around(foot,.31*tanh(lower_turn/.31),ankle)
 bones[base+2]=around(foot,0.,ankle)

# Separar el ciclo de apoyo de las correcciones entre ilustraciones.
# Un pliegue pequeño en la capa no debe inmovilizar las dos piernas.
func step_pose(m:Motion,s:int)->Transform2D:
 var phase:float=fposmod(m.gait/TAU+(.5 if s<0 else 0.),1.)
 var path:Vector3=foot_path(phase,m.step.z)
 var ankle:=Vector2(feet.x if s<0 else feet.y,ANKLE_Y)
 var reach:float=minf(m.step.x*m.step.z,.16+.026*m.run)
 reach=minf(reach,.39*(feet.y-feet.x))
 var bias:float=(1.+m.step.w*s)*stride_scale*m.weight
 var stride:=Vector2(path.x*reach,-path.y*m.step.y*(.98 if stride_scale<1. else .77))*bias
 var pitch:float=-stride.x*.72+.045*path.z*bias
 return around(ankle,pitch,ankle+stride)

const STRIDE_STRAIN:=.225

func articulate_stride(m:Motion)->void:
 var use_legs:bool=stride==null and not flying
 var rear:=step_pose(m,-1) if use_legs else Transform2D.IDENTITY
 var front:=step_pose(m,1) if use_legs else Transform2D.IDENTITY
 var pulse:float=sin(2.*m.gait-.74)
 var lift:float=m.weight*m.step.y*(.32+.25*pulse)
 var arm:float=-(.081+.095*m.run)*sin(m.gait-.32)*m.weight
 var train:float=(.082+.052*m.run)*sin(m.gait-.92)*m.weight
 if stride!=null and stride.rival==Motion.Tactics.WOLF:
  train=(.16*sin(m.gait-1.42)+.074*sin(2.*m.gait-1.18))*m.weight
 if flying:
  lift=0.
  arm=-m.wing*.42*m.weight
  train=m.wing*.64*m.weight
 var hand:=around(shoulder,arm,shoulder)
 var mantle:=around(HIP,train,HIP)
 var carry:=Vector2(-.036*cos(m.gait-.6),-.01*sin(m.gait))*m.weight
 # Un báculo vertical acompaña al pie delantero, dejando que el
 # dobladillo del lado opuesto avance al retirar el apoyo.
 if weapon.y>absf(weapon.x) and weapon.y>.22: carry.x*=-.72
 if long_robe:
  carry*=.53
  train*=.5
 if flying: carry=Vector2(-.017*m.wing_lag,.008*m.wing)*m.weight
 # El centro de masa pasa sobre cada apoyo dos veces por ciclo.
 var push:float=0. if flying else .019*m.weight*sin(2.*m.gait-.32)
 var balance:=Vector2(push,-lift)
 if stride!=null:
  # El peso baja al contactar y se eleva al pasar sobre el apoyo.
  var compression:float=cos(2.*m.gait-.58)
  balance=Vector2(.009*sin(2.*m.gait),(.012+.011*m.run)*compression-.006)*m.weight
  # El coloso hunde el peso al recibirlo. Los caballeros desplazan
  # la cadera bajo la coraza manteniendo la mirada a la misma altura.
  var landing:float=.5+.5*cos(2.*m.gait-.86)
  match stride.rival:
   # El rebote del Ratero va entero en su coreografía.
   Motion.Repertoire.THIEF: balance=Vector2.ZERO
   Motion.Tactics.WOLF:
    # La pelvis absorbe el apoyo antes de que baje el pecho.
    balance=Vector2(.012*sin(2.*m.gait-.7),.013*compression-.004)*m.weight
   9: balance.y=(.022*landing*landing-.009)*m.weight
   13: balance.y=(.032*landing*landing-.012)*m.weight
   15,21: balance.y=(.007*compression-.003)*m.weight
   16: balance.y=(.011*cos(2.*m.gait-.31)-.004)*m.weight
   17: balance.y=(.019*landing-.008+.004*sin(m.gait))*m.weight
 head_pose.origin+=balance
 var dx:=0.
 var dy:=0.
 for i:int in range(points.size()):
  var p:Vector2=points[i]
  var w:Vector4=stride_weights[i]
  var step:=Vector2.ZERO
  if use_legs:
   var travel:Vector2=(rear*p).lerp(front*p,w.x)
   step=(travel-p+Vector2.DOWN*lift+(p-posed[i])*m.weight)*(1.-w.y)
  var upper_move:Vector2=(hand*p-p)*w.z+(mantle*p-p)*w.w
  if long_robe:
   # Al pasar la rodilla arrastra primero el pliegue interior y luego
   # el extremo libre. El lado opuesto vuelve a rozar las losas.
   var hem:float=(1.-smoothstep(.0,.38,-p.y))*m.weight
   var fold:float=m.gait-4.*p.x+2.6*p.y
   upper_move+=Vector2(.029*sin(fold),-.019*(1.+cos(fold)))*hem
  # El arma puede ocultar un pie en la lámina. Sólo los vértices libres
  # de la hoja y del casco reciben el movimiento relativo de las piernas.
  var delta:Vector2=(step+upper_move).lerp(carry,rigid[i])
  residual[i]=delta
  if i%(COLS+1)>0: dx=maxf(dx,delta.distance_squared_to(residual[i-1]))
  if i>COLS: dy=maxf(dy,delta.distance_squared_to(residual[i-COLS-1]))
 # La zancada es la última transformación. Limitar aquí su gradiente
 # conserva el balanceo común incluso cuando el pie cruza bajo el arma.
 var budget:float=.135 if long_robe else STRIDE_STRAIN
 var ratio:float=(dx*inv_cell.x*inv_cell.x+dy*inv_cell.y*inv_cell.y)/(budget*budget)
 var gain:float=1./sqrt(sqrt(1.+ratio*ratio))
 for i:int in range(points.size()):
  posed[i]+=balance+residual[i]*gain

func pose(m:Motion,flow:Motion.Flow=null)->void:
 turn_view=null
 flare=m.flare
 var adjust:bool=flow!=null and flow.registered and flow.progress<1.
 var face:=Vector2.ZERO
 var grip:=Vector2.ZERO
 var sole:=Vector2.ZERO
 if adjust:
  var delta:Vector4=flow.upper-upper
  var travel:float=flow.travel
  face=Vector2(delta.x,delta.y).rotated(m.body.x).limit_length(.245*travel)
  # Al bajar la cabeza bajo el hacha, el codo sigue subiendo. Compartir
  # sólo la parte del movimiento de la cara que acompaña al agarre.
  var hand_delta:=Vector2(delta.z,delta.w).rotated(m.body.x)
  var follow:=face.clamp(hand_delta.min(Vector2.ZERO),hand_delta.max(Vector2.ZERO))
  grip=follow+(hand_delta-follow).limit_length((.071 if two_handed else .102)*travel)
  # El codo mantiene unido el puño al hombro cuando sus trayectorias
  # se cruzan, en especial al pasar el arma por detrás del casco.
  grip=face+(grip-face).limit_length(.082 if two_handed else .116)
  sole=(flow.feet-feet).clamp(Vector2.ONE*-.20*travel,Vector2.ONE*.20*travel)
 var shift:=Vector2(m.body.w,m.body.y)
 if m.pivot>0.:
  # Recoger la mirada hacia el eje antes de invertir la silueta. Los dos
  # talones intercambian su función alrededor del centro del apoyo.
  var center:float=upper.x+face.x-.068
  var tuck:float=clampf(center,-.084,.163)*m.pivot
  shift.x-=clampf(center-.163,0.,.079)*m.pivot
  face.x-=tuck
  grip.x-=tuck
  sole-=Vector2.ONE*(feet.x+feet.y+sole.x+sole.y)*.5*m.pivot
 var base:Transform2D=support_pose(m,face)
 if adjust and m.pivot==0.:
  # Transferir el peso hacia el agarre sin separar la planta del suelo.
  var reach:float=flow.upper.z-upper.z
  var lean:float=.15*tanh(2.4*reach)
  var support:=Vector2(feet.y if lean>0. else feet.x,0.)
  if stride!=null: support=HIP
  base=around(support,base.get_rotation()+lean,base*support)
  if stride!=null: base.origin.y+=.10*tanh(3.*face.y)
  if tip!=Vector2.ZERO: base.origin.y-=maxf(0.,(base*tip).y)
 if split:
  torso=base
  shoulder_pose=base
  head_pose=base
  for i:int in range(points.size()): posed[i]=base*points[i]
  return
 # El pecho y la pelvis se trasladan juntos. La rodilla absorbe el
 # cambio de altura, en lugar de estirar la textura hasta la planta.
 shift+=face
 torso=around(HIP,m.body.x,HIP+shift)
 var arm_angle:float=m.body.z
 if tip!=Vector2.ZERO:
  # Frenar la rotación manteniendo el largo del arma y el agarre.
  var lever:Vector2=tip-shoulder
  var limit:float=asin(clampf(-(torso*shoulder).y/lever.length(),-1.,1.))
  arm_angle=minf(arm_angle,limit-lever.angle()-m.body.x)
 shoulder_pose=torso*around(shoulder,arm_angle,shoulder)
 var hinge:=Vector2(upper.x-.042,upper.y+.074)
 head_pose=torso*around(hinge,m.detail.x,hinge)
 var prop_pose:Transform2D=shoulder_pose
 if weapon!=Vector2.ZERO:
  var hand:=Vector2(upper.z,upper.w)
  # El arma gira desde la muñeca. En un agarre doble el segundo puño
  # limita el giro y el desplazamiento del mango con respecto al pecho.
  var wrist:Vector2=torso*hand+grip-face+(shoulder_pose*hand-torso*hand).limit_length(.052)
  var low_grip:bool=hand.y+weapon.y>-.18 and weapon.length()<.48
  if low_grip: wrist=torso*hand+(wrist-torso*hand).limit_length(.061)
  var max_turn:float=.105 if two_handed else .23
  var turn:float=clampf(angle_difference(weapon.angle(),flow.weapon_angle),-max_turn*flow.travel,max_turn*flow.travel) if adjust else 0.
  if adjust and flow.cel==Cel.LOAD and flow.drawing!=Cel.LOAD:
   # Antes de armar por encima del hombro, la punta se levanta primero.
   # Así el cambio de agarre cae dentro del arco ascendente del filo.
   var lead:float=smoothstep(.04,.54,flow.progress)
   var rise:float=clampf((flow.start_upper.w-flow.upper.w)*4.,0.,1.)
   var tilt:float=-.23 if two_handed else -.41
   if low_grip:
    # Una daga baja debe despejar la rodilla antes de levantar la punta.
    tilt=-.15
   turn=lerpf(turn,tilt,lead*rise)
  if adjust and flow.start_travel>0. and flow.progress<.5:
   turn=lerpf(flow.start_turn,turn,smoothstep(0.,.42,flow.progress))
  if flow!=null: flow.wrist_turn=turn
  var angle:float=shoulder_pose.get_rotation()+turn
  if weapon.x<0.:
   # Las mazas y espadas que pasan por detrás del cuerpo tienen menos
   # espacio para girar sin atravesar el manto o el pie trasero.
   angle=m.body.x+clampf(angle-m.body.x,-.14,.14)
   wrist=torso*hand+(wrist-torso*hand).limit_length(.046)
  # Al recoger una hoja larga que toca el suelo, pivotar sobre el puño
  # antes de levantar el codo. Así no se incrusta el mango en el torso.
  if weapon.x>.12 and weapon.y>0.:
   var clearance:float=asin(clampf(-wrist.y/weapon.length(),0.,1.))
   angle=minf(angle,clearance-weapon.angle())
  var low:float=maxf(wrist.y,(wrist+weapon.rotated(angle)).y)
  if low>0.: wrist.y-=low
  prop_pose=around(hand,angle,wrist)
 solve_leg(m,-1,shift,sole.x)
 solve_leg(m,1,shift,sole.y)
 var wing_pose:Transform2D=torso*around(shoulder,m.wing,shoulder)
 for i:int in range(points.size()):
  var v:Vector2=points[i]
  var w:Vector4=weights[i]
  var at:Vector2=torso*v
  if w.y>0.: at=at.lerp(shoulder_pose*v,w.y)
  if w.z>0.: at=at.lerp(head_pose*v,w.z)
  if w.w>0.:
   if wing==null and flying: at=at.lerp(wing_pose*v,w.w)
   at+=Vector2(1.,.51+v.x)*m.detail.y*w.w
  if w.x<1.:
   var leg:Vector4=legs[i]
   var left:Vector2=(bones[1]*v).lerp(bones[0]*v,leg.y).lerp(bones[2]*v,leg.z)
   var right:Vector2=(bones[4]*v).lerp(bones[3]*v,leg.y).lerp(bones[5]*v,leg.z)
   at=left.lerp(right,leg.x).lerp(at,w.x)
  if adjust: at+=(grip-face)*arm_weight[i]
  if rigid[i]>0.: at=at.lerp(prop_pose*v,rigid[i])
  posed[i]=at
 constrain_skin(base,prop_pose)
 if m.weight>.0001: articulate_stride(m)
 if dynamics==null: return
 var rival:int=stride.rival if stride!=null else wing.rival
 var staged:bool=Motion.Repertoire.has(rival)
 if staged or rival==Motion.Tactics.HOMUNCULUS: hinge_trunk(m.balance)
 var layer:MeshLayer=stride if stride!=null else wing
 dynamics.pose(layer,posed,m)
 head_pose=dynamics.head*head_pose
 layer.follow(dynamics.skin)
 if stride!=null:
  var cycle:float=fposmod(m.gait/TAU,1.)
  var gait:Vector4=m.step
  var amount:float=m.weight
  if m.footwork!=null:
   if m.footwork.pace>=0.: amount=m.footwork.pace
   m.footwork.begin(amount,gait)
   # En plena carga el pie despega antes y vuelve más tarde. Recortar
   # ambos extremos por igual mantiene el centro del apoyo en el mundo.
   var airborne:float=.128*m.footwork.dash
   cycle=fposmod(cycle-.5*airborne,1.)
   gait.z-=airborne
  for i:int in range(2):
   var phase:float=fposmod(cycle+.5,1.) if i==0 else cycle
   paths[i]=stride.foot_arc(phase,gait.z,foot_path(phase,gait.z))
  # Mantener el talón de atrás fijo y dar el paso con la pierna libre.
  var advance:float=.018*m.stroke.x+.124*m.stroke.y+.032*m.stroke.z
  if stride.oracle!=null and not m.articulation.is_zero_approx(): advance*=.21
  sole.y+=advance*(.61 if stride.scythe!=null else 1.)
  stride.update(posed,gait,amount,m.run,m.foot_lock,sole,paths,m.detail.w,m.effort.x,m.footwork)
  if rival in [Motion.Tactics.LANCER,Motion.Tactics.SOLDIER] and guard_skin!=null:
   guard_skin.position_skin(stride,m)
   if m.live!=null: m.live.edge=guard_skin.tip
   return
  if stride.striking_arm!=null: stride.crypt_arm(posed,dynamics.skin,m)
  if stride.free_hand!=null: stride.counterweight(posed,dynamics.skin,m)
  if stride.striking_arm!=null:
   if stride.appendages!=null: stride.appendages.pose(stride,dynamics.skin,m,stride.gauntlet)
   if guard_skin!=null:
    guard_skin.position_skin(stride,m)
    if m.live!=null: m.live.edge=guard_skin.tip
   return
  if stride.appendages!=null: stride.appendages.pose(stride,dynamics.skin,m,null)
  var rake:Vector4=m.articulation
  var arm_stroke:Vector4=m.stroke
  if staged:
   # Las claves miden contra el suelo, no contra el pecho.
   arm_stroke=Vector4.ZERO
   rake+=Vector4.ONE*rad_to_deg(m.balance.x)
  if stride.rival==3 or stride.rival==Motion.Tactics.WOLF or stride.oracle!=null:
   if rake!=Vector4.ZERO: arm_stroke=Vector4.ZERO
   if stride.oracle==null:
    # Antes de tensar la zarpa, la palma acompaña el aliento un
    # instante después del hombro. Las uñas se pliegan al inspirar.
    var grasp:float=1.-smoothstep(.0,.32,m.stroke.x+m.stroke.y)
    rake+=Vector4(1.7*m.vital.x,2.4*m.vital.y,3.8*m.vital.y,-2.1*m.vital.x)*grasp
   # Las claves del Homúnculo miden contra el suelo, no contra el pecho.
   if stride.rival==Motion.Tactics.HOMUNCULUS: rake+=Vector4.ONE*rad_to_deg(m.balance.x)
  elif stride.scythe!=null:
   var lead:float=m.weight*cos(m.gait-.61)
   var trail:float=m.weight*cos(m.gait-1.18)
   var poise:=Vector4(6.*lead,10.*trail+2.4*m.vital.x,4.+4.8*trail+2.6*m.vital.y,0.)
   rake+=poise*(1.-smoothstep(.0,.47,m.stroke.x+m.stroke.y))
  else:
   var carry:Vector4=Motion.Gesture.carry(stride.rival,m.gait,m.weight,m.run,m.vital,m.effort,m.pivot)
   rake+=carry*(1.-smoothstep(.0,.85,m.stroke.x+m.stroke.y))
  if stride.rival==Motion.Tactics.WOLF and m.weight>0.:
   rake+=Motion.Repertoire.paws(m.gait,m.run)*m.weight*(1.-smoothstep(0.,.78,m.stroke.x+m.stroke.y))
  if m.tuck>0.:
   # La guadaña aún se está desplegando al cerrar el conjuro.
   # Apoyar el peso en la cadera antes de recoger el mango.
   var hold:float=m.tuck
   if stride.scythe!=null: hold*=m.tuck*(2.-m.tuck)
   rake=rake.lerp(Motion.Gesture.TURN[stride.rival],hold)
  # El eje de un mango rígido se toma del esqueleto, nunca de un pliegue
  # del manto que pase por el mismo píxel que el codo.
  var garment:PackedVector2Array=dynamics.skin if stride.oracle!=null else posed
  stride.equipment(garment,m.gait,m.weight,m.run,m.detail.y,m.body.z,arm_stroke,rake,m.tuck)
  if stride.axe!=null: stride.axe.pose(stride,posed,m.stroke,rake,m.tuck)
  if stride.scythe!=null: stride.scythe.pose(stride,posed,rake)
  if stride.weapons!=null: stride.weapons.pose(stride,posed,arm_stroke,stride.upper_arm,rake,m.tuck,m.stroke.y)
  var wind:float=flow.travel if adjust and flow.cel in [Cel.LOAD,Cel.READY] else 0.
  if stride.near_talons!=null:
   var ready:bool=not m.grips.is_empty()
   stride.near_talons.flex(stride,m.grips[0] if ready else null)
   stride.far_talons.flex(stride,m.grips[1] if ready else null)
  stride.swing_claw(posed,m.gait,m.weight,m.run,m.body.z,wind,arm_stroke,rake,m.clearance)
  if stride.near_talons!=null:
   if homunculus_skin==null:
    homunculus_skin=HomunculusSkin.new()
    mark_ink(homunculus_skin.uv)
   head_pose=homunculus_skin.anchor_head(stride,head_pose,m)
   homunculus_skin.position_skin(stride,head_pose,m)
 elif wing!=null:
  wing.update(posed,dynamics.skin,m)
 # El tajo se dibuja desde la punta real del arma.
 if guard_skin!=null:
  guard_skin.position_skin(stride,m)
  if m.live!=null: m.live.edge=guard_skin.tip
 elif rival==Motion.Tactics.WOLF:
  if wolf_skin==null: wolf_skin=WolfSkin.new()
  wolf_skin.position_skin(m)
  if m.live!=null: m.live.edge=wolf_skin.edge
 elif rival==Motion.Tactics.RODENT:
  if roedor_skin==null:
   roedor_skin=RoedorSkin.new()
   mark_ink(roedor_skin.uv)
   for view:MeshLayer in roedor_skin.views: mark_ink(view.uv)
  roedor_skin.position_skin(m)
  if m.live!=null: m.live.edge=roedor_skin.tooth
 elif stride!=null and stride.rival==Motion.Repertoire.THIEF:
  if ratero_skin==null:
   ratero_skin=RateroSkin.new()
   mark_ink(ratero_skin.uv)
  ratero_skin.position_skin(stride,m)
  if m.live!=null: m.live.edge=ratero_skin.tip
 elif staged and m.live!=null and POINTS.has(rival): m.live.edge=weapon_tip(layer,rival)
 elif m.live!=null and POINTS.has(rival) and m.state==Motion.State.ATTACK:
  if Motion.Tactics.ranged(m.hunt_move) or m.hunt_move==Motion.Tactics.Move.FROST:
   m.live.edge=weapon_tip(layer,rival)
 if rival==Motion.Tactics.WIDOW and turn_art!=null and m.pivot>0.:
  turn_art.widow_pose(m,guard_skin.tip)
  turn_view=turn_art.view
  if turn_view!=null:
   guard_skin.eye=turn_art.eye
   guard_skin.crown=turn_art.eye+Vector2.UP*.16
   if m.live!=null:
    m.live.edge=turn_art.bell
 if m.pivot>0. and (ratero_skin!=null or homunculus_skin!=null):
  if turn_art==null: turn_art=TurnArt.new(ratero_skin!=null)
  turn_art.pose(m,ratero_skin.eye if ratero_skin!=null else homunculus_skin.eye,stride.boots[0].contact,stride.boots[1].contact)
  turn_view=turn_art.view

# Girar la piel entera alrededor de la cadera conserva todas las distancias
# del dibujo. Las piernas resuelven después su apoyo desde el nuevo anclaje.
func hinge_trunk(lean:Vector3)->void:
 var bend:=around(HIP,lean.x,HIP+Vector2(lean.y,lean.z))
 for i:int in range(posed.size()): posed[i]=bend*posed[i]
 head_pose=bend*head_pose

# Extremo de la pieza que golpea, en % de la celda de reposo.
const POINTS:={
 0:Vector2(52.9,79.3),1:Vector2(80.3,97.5),2:Vector2(64.,84.),5:Vector2(94.1,93.7),6:Vector2(93.,65.),
 7:Vector2(87.7,93.2),8:Vector2(60.,72.),9:Vector2(97.3,57.2),10:Vector2(95.9,61.1),11:Vector2(92.2,87.8),
 12:Vector2(38.,85.),13:Vector2(81.,84.),14:Vector2(48.,93.9),15:Vector2(98.3,32.5),16:Vector2(96.8,68.7),
 17:Vector2(10.8,96.7),18:Vector2(38.,85.),19:Vector2(90.9,98.3),20:Vector2(95.,28.),21:Vector2(98.3,32.5),
 22:Vector2(87.5,81.3),23:Vector2(86.8,97.9)}

func weapon_tip(mesh:MeshLayer,id:int)->Vector2:
 var at:Vector2=mesh.local(POINTS[id])
 var piece:MeshLayer.Part
 if stride==null: piece=wing.blade if wing.blade!=null else wing.claw
 elif stride.scythe!=null: piece=stride.scythe.shaft
 elif stride.oracle!=null: piece=stride.oracle.palm
 elif stride.axe!=null: piece=stride.axe.shaft
 elif stride.casting!=null: piece=stride.casting
 elif stride.weapons!=null: piece=stride.weapons.weapon if stride.weapons.weapon!=null else stride.weapons.ball
 else:
  for limb:MeshLayer.Part in stride.held:
   if piece==null or limb.pivot.x>piece.pivot.x: piece=limb
 if piece!=null: return piece.pose*at
 # La zarpa no guarda su transformación, pero gira como un sólido.
 var a:int=stride.claw_start
 var b:int=a+1
 var turn:float=(mesh.points[b]-mesh.points[a]).angle_to(mesh.posed[b]-mesh.posed[a])
 return mesh.posed[a]+(at-mesh.points[a]).rotated(turn)

func gleam(canvas:Node2D,mount:Transform2D,mesh:MeshLayer,id:int)->void:
 # El Homúnculo, el lobo y la cripta ya encienden sus propias puntas.
 if flare<=0. or not POINTS.has(id): return
 canvas.draw_set_transform(Vector2.ZERO)
 Art.glint(canvas,mount*weapon_tip(mesh,id),signf(mount.x.x),flare,.55*mount.y.y,Art.MARK[id])

func draw(canvas:Node2D,mount:Transform2D,tint:Color)->void:
 canvas.draw_set_transform_matrix(mount)
 if turn_view!=null:
  turn_art.draw(canvas,tint)
  return
 if guard_skin!=null:
  guard_skin.draw(canvas,tint)
  return
 if wolf_skin!=null:
  wolf_skin.draw(canvas,tint)
  return
 if roedor_skin!=null:
  roedor_skin.draw(canvas,tint)
  return
 if stride!=null and stride.active:
  if ratero_skin!=null:
   ratero_skin.draw(canvas,tint)
   return
  if homunculus_skin!=null:
   homunculus_skin.draw(canvas,tint)
   return
  stride.draw(canvas,tint,source.get_rid())
  gleam(canvas,mount,stride,stride.rival)
  return
 if wing!=null and wing.active:
  RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),wing.indices,wing.posed,wing.palette(tint),
   wing.uv,PackedInt32Array(),PackedFloat32Array(),source.get_rid())
  gleam(canvas,mount,wing,wing.rival)
  return
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,posed,PackedColorArray([tint]),
  uv,PackedInt32Array(),PackedFloat32Array(),source.get_rid())

func shadow(canvas:Node2D,mount:Transform2D,projection:Transform2D,opacity:float)->void:
 canvas.draw_set_transform_matrix(projection*mount)
 if turn_view!=null:
  turn_art.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 if guard_skin!=null:
  guard_skin.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 if wolf_skin!=null:
  wolf_skin.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 if roedor_skin!=null:
  roedor_skin.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 if ratero_skin!=null:
  ratero_skin.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 if homunculus_skin!=null:
  homunculus_skin.draw(canvas,Color(Color.WHITE,opacity),true)
  return
 var mesh:MeshLayer=stride if stride!=null else wing
 if mesh!=null and mesh.active:
  for i:int in range(mesh.posed.size()):
   mesh.colors[i].r=clampf(.25-.5*mesh.posed[i].y,0.,1.)
   mesh.colors[i].a=opacity
  RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),mesh.indices,mesh.posed,mesh.colors,
   mesh.floor_uv,PackedInt32Array(),PackedFloat32Array(),source.get_rid())
  return
 for i:int in range(posed.size()):
  floor_colors[i].r=clampf(.25-.5*posed[i].y,0.,1.)
  floor_colors[i].a=opacity
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,posed,floor_colors,
  floor_uv,PackedInt32Array(),PackedFloat32Array(),source.get_rid())

# Puntos de registro en la frente, medidos sobre cada atlas a escala 1:3.
# Permiten pasar entre siluetas de tamaños distintos manteniendo la mirada.
const FACES:=[
 [Vector2(87,32),Vector2(94,199),Vector2(211,188),Vector2(350,183),Vector2(94,333),Vector2(190,293),Vector2(369,320),Vector2(374,34)],
 [Vector2(82,30),Vector2(81,199),Vector2(210,186),Vector2(341,180),Vector2(83,337),Vector2(177,295),Vector2(363,327),Vector2(365,35)],
 [Vector2(82,21),Vector2(88,197),Vector2(211,186),Vector2(352,180),Vector2(87,339),Vector2(180,296),Vector2(371,319),Vector2(362,24)],
 [Vector2(70,23),Vector2(77,192),Vector2(193,175),Vector2(332,177),Vector2(82,326),Vector2(172,307),Vector2(353,325),Vector2(342,24)],
 [Vector2(85,28),Vector2(90,202),Vector2(204,186),Vector2(346,182),Vector2(84,340),Vector2(179,310),Vector2(90,202),Vector2(370,33)]]
const FORMS:=[
 Vector2(87,43),Vector2(215,39),Vector2(363,48),Vector2(75,132),Vector2(205,132),Vector2(351,138),
 Vector2(89,251),Vector2(214,243),Vector2(357,238),Vector2(85,355),Vector2(207,345),Vector2(362,355),
 Vector2(79,24),Vector2(206,34),Vector2(342,43),Vector2(72,136),Vector2(200,145),Vector2(344,139),
 Vector2(77,227),Vector2(216,236),Vector2(343,235),Vector2(73,328),Vector2(203,342),Vector2(339,349),
 Vector2(82,32),Vector2(219,35),Vector2(361,41),Vector2(78,136),Vector2(214,140),Vector2(352,139),
 Vector2(76,228),Vector2(198,233),Vector2(337,234),Vector2(62,325),Vector2(195,330),Vector2(324,341),
 Vector2(72,19),Vector2(210,28),Vector2(345,38),Vector2(78,116),Vector2(206,127),Vector2(354,136),
 Vector2(80,224),Vector2(209,224),Vector2(346,223),Vector2(71,319),Vector2(202,327),Vector2(345,338)]

# Anclas en el mismo espacio que FACES y FORMS. X de cada planta, X e Y
# de la mano armada (garra o foco de magia en los rivales sin arma).
const SUPPORT:=[
 [Vector4(35,77,34,88),Vector4(24,62,62,245),Vector4(147,207,176,154),Vector4(252,372,384,188),
  Vector4(26,104,108,380),Vector4(174,227,225,323),Vector4(303,362,309,363),Vector4(316,382,343,81)],
 [Vector4(32,74,83,81),Vector4(17,68,82,243),Vector4(143,216,173,157),Vector4(252,361,377,197),
  Vector4(19,81,91,375),Vector4(178,224,220,327),Vector4(302,350,362,368),Vector4(312,358,358,80)],
 [Vector4(42,75,91,79),Vector4(25,77,104,247),Vector4(152,209,204,160),Vector4(263,374,396,187),
  Vector4(21,83,119,380),Vector4(174,228,220,313),Vector4(307,366,378,367),Vector4(312,369,372,77)],
 [Vector4(53,76,80,61),Vector4(41,81,84,219),Vector4(159,216,181,156),Vector4(257,354,365,190),
  Vector4(28,101,92,349),Vector4(183,225,214,330),Vector4(325,363,356,346),Vector4(315,375,351,62)],
 [Vector4(36,69,55,98),Vector4(18,76,82,253),Vector4(145,207,182,155),Vector4(250,368,384,190),
  Vector4(25,89,126,386),Vector4(177,235,215,335),Vector4(18,76,82,253),Vector4(309,379,341,93)]]
const FORM_SUPPORT:=[
 Vector4(37,76,55,82),Vector4(169,218,170,24),Vector4(276,351,382,62),
 Vector4(37,72,37,173),Vector4(162,216,172,124),Vector4(280,361,376,155),
 Vector4(27,79,79,295),Vector4(157,212,190,218),Vector4(268,371,383,248),
 Vector4(35,81,78,395),Vector4(153,211,182,325),Vector4(265,354,391,369),
 Vector4(43,83,68,64),Vector4(166,220,182,15),Vector4(296,357,342,59),
 Vector4(44,76,86,163),Vector4(170,215,208,156),Vector4(286,359,379,142),
 Vector4(39,81,74,269),Vector4(162,226,194,228),Vector4(266,351,367,254),
 Vector4(44,82,55,376),Vector4(158,224,182,333),Vector4(265,352,363,367),
 Vector4(39,76,34,74),Vector4(161,226,184,22),Vector4(292,364,388,52),
 Vector4(34,65,58,176),Vector4(158,212,186,126),Vector4(282,355,375,151),
 Vector4(48,76,74,266),Vector4(157,210,177,222),Vector4(272,342,358,246),
 Vector4(46,78,33,368),Vector4(164,215,168,325),Vector4(262,343,355,350),
 Vector4(42,82,83,61),Vector4(161,224,201,21),Vector4(298,363,368,48),
 Vector4(39,72,78,151),Vector4(166,225,192,126),Vector4(288,357,355,149),
 Vector4(38,77,41,265),Vector4(157,216,175,223),Vector4(268,365,392,235),
 Vector4(47,76,89,354),Vector4(169,215,201,310),Vector4(280,348,356,345)]

# Extremo del arma, longitud detrás del puño y radio de la hoja en el atlas.
# Una única transformación rígida desde la empuñadura hasta la punta.
const WEAPONS:={
 0:[Vector4(62,107,6,9),Vector4(92,262,5,8),Vector4(213,150,6,8),Vector4(416,181,5,7),
    Vector4(145,391,5,8),Vector4(232,299,4,7),Vector4(341,380,5,7),Vector4(388,100,6,9)],
 1:[Vector4(103,81,47,19),Vector4(105,245,47,19),Vector4(196,151,35,15),Vector4(398,195,53,18),
    Vector4(117,383,51,18),Vector4(245,320,49,18),Vector4(387,369,46,19),Vector4(383,81,47,19)],
 3:[Vector4(125,43,9,6),Vector4(126,201,9,6),Vector4(230,172,11,6),Vector4(414,189,12,6),
    Vector4(138,357,9,6),Vector4(253,302,9,6),Vector4(406,328,9,6),Vector4(397,44,9,6)]}
const FORM_WEAPONS:={
 0:Vector4(91,100,6,9),1:Vector4(204,7,5,8),2:Vector4(416,62,8,9),
 3:Vector4(68,194,5,6),4:Vector4(210,107,7,6),5:Vector4(415,151,6,6),
 12:Vector4(99,83,27,9),13:Vector4(220,33,24,10),14:Vector4(399,42,37,9),
 18:Vector4(98,271,39,12),19:Vector4(151,222,21,12),20:Vector4(403,251,35,14),
 21:Vector4(96,405,12,12),22:Vector4(137,318,33,12),23:Vector4(412,364,42,13),
 30:Vector4(112,266,42,7),31:Vector4(231,224,31,7),32:Vector4(410,242,49,7),
 33:Vector4(25,399,11,12),34:Vector4(143,320,27,11),35:Vector4(400,346,56,13),
 36:Vector4(91,94,12,6),37:Vector4(158,1,25,7),38:Vector4(413,48,35,7),
 39:Vector4(84,123,38,10),40:Vector4(156,109,40,9),41:Vector4(401,149,38,10),
 45:Vector4(88,412,8,8),46:Vector4(130,325,12,8),47:Vector4(416,345,12,8)}

func register_pose(sheet:int,index:int,cel:int,src:Rect2,id:int)->void:
 var row:int=sheet if sheet>=0 else 4
 var point:Vector2=FORMS[index] if index>=0 else FACES[row][cel]
 var contact:Vector4=FORM_SUPPORT[index] if index>=0 else SUPPORT[row][cel]
 var origin:Vector2=offset-src.position/height
 var face:Vector2=origin+point*3./height
 var hand:Vector2=origin+Vector2(contact.z,contact.w)*3./height
 upper=Vector4(face.x,face.y,hand.x,hand.y)
 feet=Vector2.ONE*origin.x+Vector2(contact.x,contact.y)*3./height
 if id>=Stride.Crypt.FIRST:
  var n:int=id-Stride.Crypt.FIRST
  var row_data:Array=Stride.Crypt.STANCE[n]
  var arm:Array=Stride.Crypt.ARMS[n]
  face=offset+Vector2(row_data[6],row_data[7])*src.size*.01/height
  hand=offset+Vector2(arm[2],arm[3])*src.size*.01/height
  upper=Vector4(face.x,face.y,hand.x,hand.y)
  feet=Vector2(row_data[3],row_data[4])*src.size.x*.01/height+Vector2.ONE*offset.x
 # Resolver las dos piernas sobre los tobillos del dibujo. Durante una
 # estocada, el talón puede quedar muy por delante de la cadera.
 for s:int in [-1,1]:
  var hip:=HIP+Vector2(.042*s,0)
  var ankle:=Vector2(feet.x if s<0 else feet.y,ANKLE_Y)
  var joint:=knee(hip,ankle)
  anchors.append(hip)
  anchors.append(joint)
  anchors.append(ankle)
 # Calcular una sola vez cuánto acompaña cada vértice a los cuatro apoyos.
 var prop:Vector4=FORM_WEAPONS.get(index,Vector4.ZERO)
 if id<Stride.Crypt.FIRST and index<0 and WEAPONS.has(row): prop=WEAPONS[row][cel]
 var base:Vector2=hand
 var width:float=prop.w*3./height
 if width>0.:
  two_handed=prop.z>=20.
  weapon=origin+Vector2(prop.x,prop.y)*3./height-hand
  base-=weapon.normalized()*prop.z*3./height
 rigid.resize(points.size())
 arm_weight.resize(points.size())
 for i:int in range(points.size()):
  var v:Vector2=points[i]
  var front:float=smoothstep(feet.x,feet.y,v.x)
  var shoe:float=minf(absf(v.x-feet.x),absf(v.x-feet.y))
  var planted:float=(1.-smoothstep(.073,.21,-v.y))*(1.-smoothstep(.085,.19,shoe))
  weights[i]*=1.-planted
  legs[i].z=maxf(legs[i].z,planted)
  legs[i].x=lerpf(legs[i].x,front,planted)
  var head:float=1.-smoothstep(.108,.247,v.distance_to(face))
  if head>0.:
   weights[i]=weights[i].lerp(Vector4(1.,0.,1.,0.),head)
  var grip:float=1.-smoothstep(.07,.32,v.distance_to(hand))
  arm_weight[i]=grip*(1.-head)*(1.-planted)
  # El punto de separación está entre los dos tobillos de cada lámina.
  # El torso carga el peso sobre el muslo y la suela conserva su apoyo.
  var side:float=clampf(inverse_lerp(feet.x,feet.y,v.x),0.,1.)
  var pelvis:float=smoothstep(.096,.49,-v.y)
  var wrist:float=smoothstep(.06,.36,v.x)*smoothstep(.0,.32,-v.y)*(1.-head)
  var cloth:float=smoothstep(.08,.38,-v.x)*smoothstep(.04,.31,-v.y)
  stride_weights.append(Vector4(side,maxf(head,pelvis),wrist,cloth*(1.-head)))
  if width>0.:
   var near:Vector2=Geometry2D.get_closest_point_to_segment(v,base,hand+weapon)
   var radius:float=lerpf(minf(width,.078),width,smoothstep(.0,.45,(near-hand).dot(weapon)/weapon.length_squared()))
   var distance:float=v.distance_to(near)
   # Reservar el borde de los triángulos que comparten filo y bota.
   # La prioridad del arma continúa hasta la punta aunque toque el piso.
   rigid[i]=1.-smoothstep(radius+.037,radius+.23,distance)

# Resolver una trayectoria en el espacio del esqueleto. El dibujo de partida y el
# de llegada consultan la misma posición aunque cambie la anatomía del atlas.
func guide_pose(flow:Motion.Flow)->void:
 if not flow.registered or flow.progress>=1.:
  flow.travel=0.
  flow.wrist_turn=0.
  flow.upper=upper
  flow.feet=feet
  flow.weapon_angle=weapon.angle()
  flow.registered=true
  return
 var phase:float=flow.progress
 # Reservar recorrido hasta el relevo, incluso cuando el nuevo destino
 # interrumpe otro enlace a medias. Un límite fijo detendría el puño antes.
 flow.travel=lerpf(flow.start_travel,1.,smoothstep(0.,.48,phase)) if phase<.5 else 1.-smoothstep(.52,1.,phase)
 var chest:float=phase
 var wrist:float=phase
 var stance:float=phase
 flow.upper=flow.start_upper.lerp(upper,chest)
 # La cabeza sigue un arco suave sobre el apoyo. Evitar que el torso
 # absorba toda la diferencia de altura en las posturas más bajas.
 flow.upper.y-=minf(.022,absf(upper.y-flow.start_upper.y)*.11)*4.*chest*(1.-chest)
 var grip:Vector4=flow.start_upper.lerp(upper,wrist)
 var arc:float=4.*wrist*(1.-wrist)
 flow.upper.z=grip.z+minf(.084,absf(upper.w-flow.start_upper.w)*.18)*arc
 flow.upper.w=grip.w-minf(.073,absf(upper.z-flow.start_upper.z)*.18)*arc
 flow.feet=flow.start_feet.lerp(feet,stance)
 flow.weapon_angle=lerp_angle(flow.start_angle,weapon.angle(),wrist)

# Conservar el dibujo del último apoyo al iniciarse la desintegración.
# El material de ceniza recibe vértices en coordenadas 0..1 del dibujo.
func ash(canvas:Node2D,foot:Vector2,scale_px:Vector2,ink:Color,age:float,rank:int,forming:bool=false)->void:
 var extent:Vector2=points[points.size()-1]-offset
 var mesh:MeshLayer=stride if stride!=null else wing
 var articulated:bool=mesh!=null and mesh.active
 var vertices:PackedVector2Array=mesh.posed if articulated else posed
 var atlas:PackedVector2Array=mesh.uv if articulated else uv
 var triangles:PackedInt32Array=mesh.indices if articulated else indices
 var texture:Texture2D=source
 var tone:=Color(ink,maxf(.004,age))
 var pigment:PackedColorArray
 var start:=offset
 if turn_view!=null or roedor_skin!=null or wolf_skin!=null:
  if turn_view!=null:
   mesh=turn_view
   texture=turn_view.art
  else:
   mesh=wolf_skin.visible_mesh() if wolf_skin!=null else roedor_skin.visible_mesh()
   texture=wolf_skin.visible_sheet() if wolf_skin!=null else roedor_skin.visible_sheet()
  vertices=mesh.posed
  atlas=mesh.uv
  triangles=mesh.indices
  start=mesh.origin
  extent=mesh.size
 elif guard_skin!=null and articulated:
  vertices=guard_skin.vertices
  atlas=guard_skin.uv
  triangles=guard_skin.faces
  texture=guard_skin.art
  start=guard_skin.origin
  extent=guard_skin.size
  if forming: pigment=guard_skin.palette(tone)
 elif ratero_skin!=null and articulated:
  vertices=ratero_skin.vertices
  atlas=ratero_skin.uv
  triangles=ratero_skin.faces
  texture=RateroSkin.ART
  if forming: pigment=ratero_skin.palette(tone)
 elif homunculus_skin!=null and mesh==stride and articulated:
  vertices=homunculus_skin.vertices
  atlas=homunculus_skin.uv
  triangles=homunculus_skin.faces
  texture=HomunculusSkin.ART
  if forming: pigment=homunculus_skin.palette(tone)
 elif forming and articulated:
  pigment=stride.palette(tone) if stride!=null else wing.palette(tone)
 if pigment.is_empty(): pigment=PackedColorArray([tone])
 # Las bandas 16–31 conservan la disolución y 32–47 llevan la tinta de aparición.
 var tag:=Vector2(0,(32 if forming else 16)+2*rank)
 var normalized:=PackedVector2Array()
 var tagged:=PackedVector2Array()
 normalized.resize(vertices.size())
 tagged.resize(vertices.size())
 for i:int in range(vertices.size()):
  normalized[i]=(vertices[i]-start)/extent
  tagged[i]=atlas[i]+tag
 canvas.draw_set_transform(foot+start*scale_px,0.,extent*scale_px)
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,normalized,
  pigment,tagged,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())
 if wolf_skin!=null and wolf_skin.axe!=null:
  wolf_skin.axe.draw(canvas,tone,false,tag,Rect2(start,extent))
 canvas.draw_set_transform(Vector2.ZERO)

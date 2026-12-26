extends RefCounted

# El origen es el apoyo en la losa. Medir los signos en unidades del
# combate permite que el borde de la tinta coincida con el de la herida.
const T=preload("res://scripts/rival_tactics.gd")
const Hunt=T.Hunt
const FX=preload("res://scripts/combat_fx.gd")
const Stride=preload("res://scripts/rival_stride.gd")
const WHITE:=Color("fff3d8")
const RUBY:=Color("ff214b")
const PETAL:=Color("ff9c89")
const BLACK:=Color("210f29")

static var STRIP:PackedInt32Array=strip_indices()

static func strip_indices()->PackedInt32Array:
 var indices:=PackedInt32Array()
 for i:int in range(0,32,2):
  indices.append_array(PackedInt32Array([i,i+1,i+2,i+1,i+3,i+2]))
 return indices

# Pincel afilado en ambos extremos, con el nervio desplazado del centro.
static func blade(c:Node2D,a:Vector2,b:Vector2,bow:float,width:float,energy:float)->void:
 if energy<.015 or a.distance_squared_to(b)<2.: return
 var across:Vector2=a.direction_to(b).orthogonal()
 var points:=PackedVector2Array()
 var colors:=PackedColorArray()
 for i:int in range(17):
  var t:float=i/16.
  var arc:float=4.*t*(1.-t)
  var p:Vector2=a.lerp(b,t)+across*bow*arc
  var w:float=width*(.03+arc*(1.3-.7*t))
  points.append(p-across*w)
  points.append(p+across*w)
  colors.append(Color(BLACK,.92*energy))
  colors.append(Color(RUBY,energy))
 # Toda la cinta se envía en una sola malla.
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),STRIP,points,colors)
 var spine:=PackedVector2Array()
 for i:int in range(17): spine.append(points[2*i].lerp(points[2*i+1],.78))
 c.draw_polyline(spine,Color(WHITE,energy),maxf(.75,width*.23),true)

static func halo(c:Node2D,p:Vector2,r:float,energy:float)->void:
 for i:int in range(1,7):
  c.draw_circle(p,r*i/6.,Color(RUBY,.052*(7-i)*energy))
 FX.star(c,p,-.21,r*1.35,r*.085,Color(PETAL,energy))
 FX.star(c,p,-.21,r*.79,r*.041,Color(WHITE,energy))

static func teeth(c:Node2D,p:Vector2,axis:Vector2,rise:Vector2,power:float)->void:
 if power<.02: return
 var tip:Vector2=p+rise+axis*.78
 var ridge:Vector2=p+rise*.54-axis*.15
 c.draw_colored_polygon(PackedVector2Array([p-axis,ridge-axis*.53,tip,p+axis]),Color(BLACK,power))
 c.draw_colored_polygon(PackedVector2Array([p-axis*.64,ridge-axis*.32,tip,p+axis*.67]),Color(RUBY,power*.85))
 c.draw_colored_polygon(PackedVector2Array([p+axis*.6,ridge,tip]),Color(WHITE,power))

# Cinta de presión. Las dos orillas tienen fases distintas; el nervio
# viaja hacia delante y deja bordes de tinta al perder energía.
static func stream(c:Node2D,a:Vector2,b:Vector2,r:float,phase:float,bend:float,power:float)->void:
 if r<.25 or power<.01 or a.distance_squared_to(b)<2.: return
 var n:Vector2=a.direction_to(b).orthogonal()
 var pts:=PackedVector2Array()
 var col:=PackedColorArray()
 pts.resize(34)
 col.resize(34)
 for layer:int in range(-1,4):
  var scale:float=[2.65,1.14,.72,.32][maxi(0,layer)]
  var pigment:Color=[Color("ff1438"),Color("bb002f"),RUBY,WHITE][maxi(0,layer)]
  for i:int in range(17):
   var k:float=i/16.
   var envelope:float=sin(PI*k)
   var roll:float=sin(16.*k-phase*31.)+.44*sin(30.*k-phase*62.)
   var center:Vector2=a.lerp(b,k)+n*(4.*k*(1.-k)*bend+.116*r*roll*envelope)
   var w:float=r*scale*pow(maxf(0.,envelope),.31)*(1.+.18*roll)
   pts[2*i]=center+n*w
   pts[2*i+1]=center-n*w*(1.-.19*sin(24.*k-phase*45.))
   # Dos degradados simétricos sin borde duro en el resplandor.
   if layer<=0:
    pts[2*i]=center
    pts[2*i+1]=center+n*r*scale*envelope*(1. if layer==0 else -1.)
    col[2*i]=Color(pigment,.57*power)
    col[2*i+1]=Color(pigment,0.)
    continue
   var alpha:float=power*.96
   col[2*i]=Color(pigment,alpha)
   col[2*i+1]=Color(pigment.lerp(PETAL,.27 if layer==2 else .0),alpha)
  RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),STRIP,pts,col)

# Perfil continuo desde la pupila hasta la punta. La cola se afila
# al cortarse la emisión y una onda recorre el filo de cada lado.
static func beam(c:Node2D,tail:Vector2,front:Vector2,width:float,t:float,fade:float)->void:
 var normal:Vector2=tail.direction_to(front).orthogonal()
 var pts:=PackedVector2Array()
 var col:=PackedColorArray()
 pts.resize(34)
 col.resize(34)
 for layer:int in range(5):
  var scale:float=[3.7,3.7,1.,.61,.32][layer]
  var ink:Color=[RUBY,RUBY,RUBY,PETAL,WHITE][layer]
  for i:int in range(17):
   var k:float=i/16.
   var center:Vector2=tail.lerp(front,k)
   var start:float=lerpf(.18,.48,smoothstep(.48,.69,t))
   var envelope:float=sin(PI*.5*minf(1.,k/start))*sqrt(maxf(0.,1.-k*k*k*k))
   var ripple:float=sin(15.*k-t*21.)*.12+sin(28.*k-t*42.)*.048
   var w:float=width*scale*envelope
   if layer<2:
    pts[i*2]=center
    pts[i*2+1]=center+normal*w*(1. if layer==0 else -1.)
    col[i*2]=Color(ink,fade*.79)
    col[i*2+1]=Color(ink,0.)
   else:
    pts[i*2]=center+normal*w*(1.+ripple)
    pts[i*2+1]=center-normal*w*(1.-ripple*.63)
    col[i*2]=Color(ink,fade)
    col[i*2+1]=Color(ink,fade)
  RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),STRIP,pts,col)

# La pupila se contrae antes de soltar un núcleo recto. El frente
# arrastra dos estelas y se dispersa al agotar el alcance.
static func gaze(c:Node2D,p:Vector2,x:Vector2,y:Vector2,eye:Vector2,wind:float,t:float)->void:
 var u:float=x.length()
 var reach:float=T.HUNT_SHAPE[Hunt.GAZE].x
 var tip:Vector2=p+x*reach+y*.98
 var dir:Vector2=eye.direction_to(tip)
 var n:Vector2=dir.orthogonal()
 var charge:float=smoothstep(.14,.79,wind)
 var focus:float=charge*(1.-smoothstep(.48,T.GAZE_RELEASE,t))
 var pinch:float=smoothstep(.74,.97,wind)
 var flash:float=sin(PI*smoothstep(0.,.32,t))
 if focus>.01:
  halo(c,eye,u*(.08+.23*charge-.16*pinch+.21*flash),focus)
  FX.star(c,eye,dir.angle(),u*(.21+.52*pinch+.35*flash),u*.025,Color(WHITE,focus))
  for i:int in range(10):
   var k:float=fposmod(i*.618-wind*1.38,1.)
   var radial:Vector2=dir.rotated(i*2.4+wind*1.4+k*.62)
   var point:Vector2=eye+radial*u*(.06+.77*k*k)
   var power:float=charge*sin(PI*k)*(1.-pinch)
   FX.spike(c,point,radial.rotated(.23)*u*(.03+.16*k),u*.013,Color(PETAL,power))
  for side:float in [-1.,1.]:
   var wing:Vector2=eye-dir*u*.23+n*side*u*(.59-.48*pinch)
   plume(c,eye,wing,side*u*.19,u*.027,wind*5.,charge*(1.-pinch))
 if wind<1.:
  var aim:float=smoothstep(.58,.93,wind)
  if aim>.01:
   var target:Vector2=eye.lerp(tip,aim)
   c.draw_line(eye,target,Color(RUBY,.57*aim),maxf(1.,u*.012),true)
   FX.star(c,target,dir.angle(),u*.12,u*.011,Color(PETAL,aim))
  return
 var limits:=T.beam_limits(t)
 var front:Vector2=eye.lerp(tip,inverse_lerp(T.GAZE_INNER,reach,limits.y))
 var tail:Vector2=eye.lerp(tip,inverse_lerp(T.GAZE_INNER,reach,limits.x))
 var span:float=front.distance_to(tail)
 var fade:float=1.-smoothstep(.76,T.GAZE_END,t)
 var width:float=u*(.066+.062*flash+.019*sin(PI*t))*(.44+.56*fade)
 if span>1. and fade>.01:
  beam(c,tail,front,width,t,fade)
  for side:float in [-1.,1.]:
   var sweep:float=clampf(t/T.GAZE_TRAVEL,0.,1.)
   var root:Vector2=tail.lerp(front,sweep)
   var fin:Vector2=root-dir*minf(u*.71,span*.87*sweep)+n*side*width*(2.+1.8*sin(PI*sweep))
   plume(c,root,fin,side*width*1.35,width*.38,t*12.,fade)
   for i:int in range(6):
    var k:float=fposmod(i*.618+t*1.82+.13*side,1.)
    var pos:Vector2=tail.lerp(front,k)+n*side*width*(1.12+.94*sin(PI*k)+.43*sin(i*7.))
    var size:float=minf(k*span,u*(.15+.45*k))
    FX.spike(c,pos,-dir*size,width*.115,Color(PETAL,fade*sin(PI*k)))
  halo(c,front,width*2.42,fade)
  FX.star(c,front,dir.angle()+.36,width*3.1,width*.18,Color(WHITE,fade))
 var burst:float=clampf((t-T.GAZE_TRAVEL)/.54,0.,1.)
 if burst<=0. or burst>=1.: return
 for i:int in range(14):
  var ray:Vector2=dir.rotated(i*2.399)
  var at:Vector2=tip+ray*u*(.32+.25*cos(i*3.1))*sqrt(burst)+dir*u*.22*burst
  FX.spike(c,at,-ray*u*(.06+.13*burst),u*.014,Color(PETAL,1.-burst))

# La rotura queda en coordenadas del mundo durante el retroceso. Cada
# fragmento tiene su propio instante de llegada del frente, en segundos.
static func stone(c:Node2D,p:Vector2,a:Vector2,b:Vector2,heat:float,alpha:float)->void:
 var l:Vector2=p-a
 var r:Vector2=p+a*.88+b*.16
 var peak:Vector2=p-a*.34+b
 var corner:Vector2=p+a*.65+b*.73
 var base:Vector2=p+a*.23-b*.35
 c.draw_colored_polygon(PackedVector2Array([l,peak,corner,r,base]),Color("100e1e",alpha))
 c.draw_colored_polygon(PackedVector2Array([l,peak,corner,r]),Color(Color("615369").lerp(Color("ff5960"),heat),alpha))
 c.draw_colored_polygon(PackedVector2Array([l,corner,r]),Color(Color("362c49").lerp(Color("851337"),heat),alpha))
 c.draw_line(peak,corner,Color(Color("a596ac").lerp(WHITE,heat),alpha),maxf(.75,a.length()*.13),true)

static func rupture(c:Node2D,p:Vector2,x:Vector2,y:Vector2,length:float,elapsed:float,duration:float,fade:float,seed_offset:int,lead:float=0.)->void:
 var count:int=ceili(length/.18)
 var u:float=x.length()
 for i:int in range(count):
  var seed_n:float=(i+seed_offset)*17.31
  var k:float=.5+.5*sin(seed_n)
  var start:float=i*length/count
  var end:float=(i+1)*length/count
  var age:float=minf(elapsed,elapsed-duration*i/count+lead)
  if age<0.: break
  var opening:float=smoothstep(0.,.047,age)
  var heat:float=1.-smoothstep(.06,.38,age)
  var jump:float=clampf(age/(.21+.13*k),0.,1.)
  var lift:float=4.*jump*(1.-jump)
  if opening<.001: continue
  var a:Vector2=p+x*start
  var b:Vector2=p+x*end
  var depth:float=(.072+.035*sin(4.7*i))*opening
  var crack:Vector2=a.lerp(b,.35+.27*k)-y*depth
  var left:Vector2=a-y*(.054+.037*cos(i*8.3))*opening
  var right:Vector2=b-y*(.054+.037*cos((i+1)*8.3))*opening
  var fissure:=PackedVector2Array([left,crack,right])
  c.draw_polyline(fissure,Color("090718",fade),u*.054,true)
  c.draw_polyline(fissure,Color(RUBY,heat*fade),u*.022,true)
  var fork:Vector2=crack+(x*(k-.38)-y)*(.04+.09*k)*opening
  c.draw_polyline(PackedVector2Array([crack,fork,fork-y*.045+x*.057]),Color(BLACK,fade),u*.015,true)
  var mid:Vector2=a.lerp(b,.5)
  if heat>.01:
   c.draw_colored_polygon(PackedVector2Array([a,b,right,left]),Color("630e36",heat*fade))
   c.draw_line(a,b,Color(WHITE,heat*fade),u*.026,true)
  var tilt:float=(k-.47)*(.85+1.6*lift)
  var offset:Vector2=y*((.06+.19*k)*lift+.015*opening)+x*(k-.51)*.13*lift
  stone(c,mid+offset,(x*cos(tilt)+y*sin(tilt))*.097,(y*cos(tilt)-x*sin(tilt))*(.047+.055*k)*opening,heat,fade*opening)
  # Dos esquirlas por placa, con velocidad inicial distinta y gravedad común.
  for j:int in range(2):
   var vx:float=cos(seed_n*4.3+j*2.)*1.63
   var vy:float=2.1+3.1*absf(sin(seed_n+j*5.6))
   var h:float=age*(vy-11.*age)
   if h<=0.: continue
   var at:Vector2=mid+x*vx*age+y*h
   var size:float=(.028+.027*k)*(1.-.45*j)
   var spin:float=age*(9.+vx*6.)+seed_n
   stone(c,at,x.rotated(spin)*size,y.rotated(spin)*size*1.54,heat,fade*smoothstep(0.,.07,h))

static func ground(c:Node2D,p:Vector2,x:Vector2,y:Vector2,move:int,t:float,recovery:float)->void:
 var fade:float=1.-smoothstep(.18,.92,recovery)
 if fade<=.01: return
 var seconds:float=T.HOMUNCULUS_TEMPO[move].y*t+recovery*T.HOMUNCULUS_TEMPO[move].z
 if move==Hunt.RIFT:
  var start:float=T.rift_front(0.)-T.RIFT_RADIUS
  var length:float=T.HUNT_SHAPE[move].x-start
  var duration:float=T.HOMUNCULUS_TEMPO[move].y*length/(T.rift_front(1.)-T.rift_front(0.))
  rupture(c,p+x*start,x,y,length,seconds,duration,fade,3,duration*2.*T.RIFT_RADIUS/length)
 elif move==Hunt.HEART:
  var half:float=(T.HUNT_SHAPE[move].x-T.HEART_SAFE)*.5
  for side:float in [-1.,1.]:
   var center:Vector2=p+x*(T.HEART_SAFE+half)*side
   for dir:float in [-1.,1.]:
    rupture(c,center,x*dir,y,half,seconds,.079,fade,8 if dir==side else 15)

# El arañazo de las uñas baja hasta la losa. Una cresta de energía
# se desplaza sobre la misma frontera que calcula el combate.
static func fracture(c:Node2D,p:Vector2,x:Vector2,y:Vector2,claw:Vector2,wind:float,t:float)->void:
 var edge:float=T.rift_front(t)
 var reach:float=T.HUNT_SHAPE[Hunt.RIFT].x
 var start:Vector2=p+x*T.rift_front(0.)
 var u:float=x.length()
 var sign_x:float=signf(x.x)
 var charge:float=smoothstep(.24,.91,wind)
 var power:float=charge*(1.-smoothstep(.77,1.,t))
 var strike:float=smoothstep(.72,1.,wind)*(1.-smoothstep(0.,.19,t))
 if wind<1.:
  halo(c,claw,u*(.06+.12*charge),charge)
  var ahead:Vector2=start.lerp(p+x*reach,charge)
  FX.spike(c,start,ahead-start,u*.028,Color(RUBY,charge))
  FX.star(c,ahead,.25*sign_x,u*.11,u*.013,Color(PETAL,charge))
 if strike>.01:
  plume(c,claw,start,sign_x*u*.15,u*.046,wind*7.,strike)
  halo(c,start,u*.32,strike)
 if wind<1.: return
 var front:Vector2=p+x*edge
 var wake:float=minf(.99,edge-.4)
 var tip:Vector2=front+x*.31+y*.027
 var tail:Vector2=front-x*wake
 stream(c,tail,tip,u*.085,t,u*.034*sign_x,power)
 for i:int in range(3):
  var base:Vector2=tip-x*(.11+i*.135)
  var height:float=(.56-i*.087+.04*sin(t*16.+i))*power
  var end:Vector2=base-x*(.33+.14*i)+y*height
  plume(c,base,end,u*sign_x*.108,u*(.076-i*.016),t*9.+i,power)
 halo(c,tip,u*.178,power)
 for i:int in range(13):
  var age:float=fposmod(t*1.83+i*.618,1.)
  var pos:Vector2=tip-x*age*(.72+.35*cos(i*3.))+y*age*(1.-age)*(1.36+.88*sin(i*7.))
  FX.spike(c,pos,x*.12+y*.078*(2.*age-1.),u*.012,Color(PETAL,power*sin(PI*age)))
 ground(c,p,x,y,Hunt.RIFT,t,0.)

# Mecha sinuosa con contorno de tinta y filo incandescente.
static func plume(c:Node2D,a:Vector2,b:Vector2,bow:float,w:float,phase:float,alpha:float)->void:
 if alpha<.01 or w<.28 or a.distance_squared_to(b)<2.: return
 var n:Vector2=a.direction_to(b).orthogonal()
 var pts:=PackedVector2Array()
 var col:=PackedColorArray()
 for i:int in range(17):
  var k:float=i/16.
  var arc:float=4.*k*(1.-k)
  var axis:Vector2=a.lerp(b,k)+n*(bow*arc+w*arc*.53*sin(phase-7.*k))
  var width:float=w*(1.-k)*(.48+1.24*sin(k*PI))*(1.+.21*sin(phase-14.*k))
  pts.append(axis-n*width)
  pts.append(axis+n*width)
  col.append(Color(Color("650026").lerp(RUBY,k),alpha))
  col.append(Color(WHITE.lerp(PETAL,k),alpha))
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),STRIP,pts,col)
 var lip:=PackedVector2Array()
 for i:int in range(17): lip.append(pts[2*i+1])
 c.draw_polyline(lip,Color(WHITE,alpha*.94),maxf(.68,w*.16),true)

static func ember(c:Node2D,p:Vector2,dir:Vector2,r:float,time:float,power:float)->void:
 if r<.25 or power<.01: return
 for i:int in range(10,0,-1):
  c.draw_circle(p,r*(1.+i*.24),Color(RUBY,power*.019*(11-i)))
 c.draw_circle(p,r,Color("97032d",power),true,-1.,true)
 for i:int in range(3):
  var spin:float=time+TAU*i/3.
  var v:Vector2=dir.rotated(spin)*r
  plume(c,p+v*.45,p-v*.98,v.length()*.81,r*.37,spin,power)
 c.draw_circle(p,r*.63,Color(WHITE,power),true,-1.,true)
 FX.star(c,p,dir.angle()+.36,r*2.7,r*.13,Color(WHITE,power))

const ARC_HEIGHT:=4.12
static func trajectory(start:Vector2,end:Vector2,y:Vector2,t:float)->Vector2:
 return start.lerp(end,t)+y*ARC_HEIGHT*t*(1.-t)

static func pulse(c:Node2D,p:Vector2,x:Vector2,y:Vector2,heart:Vector2,wind:float,t:float)->void:
 var u:float=x.length()
 var charge:float=smoothstep(.12,.53,wind)
 var beat:float=sin(PI*smoothstep(.15,.55,wind))
 var half:float=(T.HUNT_SHAPE[Hunt.HEART].x-T.HEART_SAFE)*.5
 var flight:float=clampf((wind-.53)/.47,0.,1.)
 var phase:float=wind*18.+t*9.
 ember(c,heart,x.normalized(),u*(.04+.117*beat),phase,charge*(1.-smoothstep(.0,.32,flight)))
 for side:float in [-1.,1.]:
  var axis:Vector2=x*side
  var middle:Vector2=p+axis*(T.HEART_SAFE+half)
  var sign_x:float=signf(axis.x)
  # Marcar las dos orillas sin anticipar la rotura.
  for dir:float in [-1.,1.]:
   var edge:Vector2=middle+axis*half*dir
   var mark:float=charge*(1.-smoothstep(0.,.14,t))
   blade(c,edge,edge-axis*half*dir,.043*u*sign_x*dir,u*.016,mark)
   FX.star(c,edge,.24,u*.074,u*.012,Color(PETAL,mark))
  if flight>0. and t<.24:
   # Al separarse del núcleo, el proyectil deja de seguir el retroceso.
   var launch:Vector2=heart.lerp(p+x*.13+y*1.37,smoothstep(.0,.24,flight))
   var head:Vector2=trajectory(launch,middle,y,flight)
   var trail:float=clampf(flight-.39+t*1.72,0.,flight)
   var tail:Vector2=trajectory(launch,middle,y,trail)
   var tangent:Vector2=(middle-launch+y*ARC_HEIGHT*(1.-2.*flight)).normalized()
   var power:float=smoothstep(0.,.13,flight)*(1.-smoothstep(0.,.24,t))
   var arc:float=sign_x*u*ARC_HEIGHT*.25*pow(flight-trail,2.)*absf(tangent.x)
   plume(c,head,tail,-arc,u*.073,phase,power)
   var wing:Vector2=tangent.orthogonal()*u*.13
   for dir:float in [-1.,1.]:
    var curl:float=dir*sin(phase+flight*4.)
    plume(c,head+wing*curl*.48,tail-wing*curl,-arc+curl*u*.12,u*.021,phase,power)
   halo(c,head,u*.245,power)
   c.draw_circle(head,u*.074,Color(WHITE,power),true,-1.,true)
  if wind<1.: continue
  var fade:float=1.-smoothstep(.59,.91,t)
  var flare:float=sin(PI*smoothstep(0.,.33,t))
  # La onda se abre por la piedra y dos filos se cierran como tenazas.
  var lift:float=smoothstep(.045,.29,t)*(1.-smoothstep(.60,.91,t))
  for dir:float in [-1.,1.]:
   var out:Vector2=axis*dir
   var root:Vector2=middle+out*half*.87*smoothstep(0.,.17,t)
   var end:Vector2=root+y*(1.73+.12*dir)*lift-out*(.31+.46*smoothstep(.25,.62,t))*lift
   var curve:float=sign_x*dir*u*.33*lift
   stream(c,root,end,u*.106*lift,t,curve,fade)
   plume(c,root,end,curve,u*.105*lift,phase*.6,fade)
   var inner:Vector2=middle+out*.07
   plume(c,inner,inner+y*lift*1.24+out*lift*.31,curve*.48,u*.041*lift,phase,fade)
   FX.spike(c,middle,out*(.47+flare*.55),u*.073*flare,Color(PETAL,flare))
  halo(c,middle+y*.043,u*(.19+.52*flare),fade)
  for i:int in range(13):
   var k:float=sin(i*12.61+i*i)
   var life:float=clampf((t-.05*(i%4))*(1.05+.43*absf(k)),0.,1.)
   var pos:Vector2=middle+axis*k*(.19+.78*life)+y*life*(3.52+.57*cos(i*3.)-2.36*life)
   FX.star(c,pos,.41+life*3.,u*.066,u*.012,Color(PETAL,sin(PI*life)*fade))
 if wind>=1.: ground(c,p,x,y,Hunt.HEART,t,0.)

# Empuje contra la losa y caída. La primera nube se queda en el origen.
static func takeoff(c:Node2D,p:Vector2,x:Vector2,y:Vector2,e:Dictionary,t:float)->void:
 var air:float=T.pin_progress(e.clock,e.wind,FX.Game.CLAW_START)
 var u:float=x.length()
 var age:float=air if t<=0. else t
 if age<=0.: return
 var origin:Vector2=p+x*((e.origin-e.x)*e.side+e.plant-.23) if t<=0. else p
 var fade:float=1.-smoothstep(.22,1.,age)
 var outward:float=1.-pow(1.-age,2.)
 for i:int in range(16):
  var dir:float=-1. if i%2 or t<=0. else 1.
  var k:float=.5+.5*cos(i*8.21)
  var at:Vector2=origin+x*dir*(.08+outward*(.31+k*.86))+y*(.02+(.08+.27*absf(sin(i*3.79)))*sin(PI*age))
  var radius:float=u*(.035+.113*age)*(.65+.82*k)
  var cloud:Color=Color("aba1b5",.24*fade)
  c.draw_circle(at,radius,cloud,true,-1.,true)
  FX.crescent(c,at,Vector2.ONE*radius,PI,PI*1.86,u*.012,Color("ffe2cd",fade*.61))
  if i%3==0:
   stone(c,at+y*.12*sin(PI*age),x.rotated(age*i)*.036,y.rotated(age*i)*.052,0.,fade)
 for i:int in range(3):
  var start:Vector2=origin-x*(.09*i)
  var end:Vector2=start-x*(.31+.8*outward)+y*(.18+.16*i)*outward
  var mid:Vector2=start.lerp(end,.39)-y*.065*outward
  var ink:=Color("f9d1c1",fade*(1.-age)*.66)
  FX.spike(c,mid,end-mid,u*.018,ink)
  FX.spike(c,mid,start-mid,u*.018,ink)

static func present(c:Node2D,e:Dictionary,p:Vector2,u:float,wind:float,t:float,s:Stride,brow:Transform2D)->void:
 var x:=Vector2(e.side*u,0)
 var y:=Vector2.UP*u
 var eye:Vector2=p+y*e.lift+(brow*s.local(Stride.HOMUNCULUS_EYE))*Vector2(e.side,1)*FX.Game.ENEMY_HEIGHT[e.kind]*u
 var power:float=smoothstep(.38,.93,wind)
 var fade:float=1.-smoothstep(.38,1.,t)
 var active:bool=wind>=1.
 var reach:float=T.HUNT_SHAPE[e.move].x
 match e.move:
  Hunt.BITE:
   # Dos colmillos cierran en sentidos contrarios. Ningún arco de muñeca.
   var jaw:Vector2=eye+x*.095-y*.17
   if active:
    var gap:float=.24*(1.-smoothstep(0.,.51,t))
    for sign_y:float in [-1.,1.]:
     blade(c,jaw-x*.24+y*sign_y*(gap+.12),jaw+x*.33+y*sign_y*gap,sign_y*e.side*u*.073,u*.039,fade)
    halo(c,jaw+x*.23,u*.22,fade)
   else: halo(c,jaw,u*.12,power)
  Hunt.PIN:
   takeoff(c,p,x,y,e,t)
   var lock:float=(e.origin-e.x)*e.side+e.lunge
   var at:Vector2=p+x*(lock+.5*(T.PIN_INNER+reach))
   var width:float=.5*(reach-T.PIN_INNER)
   for direction:float in [-1.,1.]:
    var edge:Vector2=at+x*width*direction
    teeth(c,edge,-x*direction*.061,y*(.13+.16*power),power*fade)
    if active:
     plume(c,edge,edge-x*direction*.51+y*(1.31-.78*t),direction*e.side*u*.19,u*.054,t*7.,fade)
   if active: halo(c,at+y*.055,u*.38,fade)
  Hunt.RIFT:
   var claw:Vector2=s.claw_pose*s.near_talons.tip(1)
   fracture(c,p,x,y,p+claw*Vector2(e.side,1)*FX.Game.ENEMY_HEIGHT[e.kind]*u,wind,t)
  Hunt.SCISSORS:
   if active:
    var seam:Vector2=p+x*1.15+y*1.94
    for side:float in [-1.,1.]:
     blade(c,seam-x*.78+y*side*.78,seam+x*.68-y*side*.43,side*e.side*u*.19,u*.083,fade)
    halo(c,seam,u*.3,fade)
  Hunt.HEART:
   var socket:Vector2=p+s.core_socket*Vector2(e.side,1)*FX.Game.ENEMY_HEIGHT[e.kind]*u
   pulse(c,p,x,y,socket,wind,t)
  Hunt.GAZE: gaze(c,p,x,y,eye,wind,t)

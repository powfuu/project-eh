extends RefCounted

# Efectos de las garras del Homúnculo. Guarda por dónde ha pasado cada punta
# durante el último instante y dibuja un surco por uña, las brasas que suelta
# el filo y el arañazo que deja en la losa.
# Usa el reloj del juego: en la pausa de impacto el tajo queda suspendido.
const Stride=preload("res://scripts/rival_stride.gd")
const FX=preload("res://scripts/combat_fx.gd")
const INK:=Color("221926")
enum { NEAR, NEAR_BACK, NEAR_FRONT, FAR, EYE, TRACKS }
const FIRST_FRAME:=9.
const LIFE:=.17
const STEEL_LIFE:=.11
const SAMPLES:=20
const DETAIL:=3
# Un salto mayor que éste entre dos fotogramas no es un tajo (alturas de juego).
const BREAK:=1.6
# El destello de aviso aparece siempre con la misma antelación al contacto.
const CUE:=.20
# Uñas que dibujan surco: pista, separación lateral y grosor.
const CLAWS:Array[Vector3]=[
 Vector3(NEAR_BACK,-.15,.062),Vector3(NEAR_FRONT,.15,.062),Vector3(NEAR,0.,.105)]
const FAR_CLAWS:Array[Vector3]=[Vector3(FAR,-.11,.044),Vector3(FAR,.11,.044),Vector3(FAR,0.,.075)]
const EMBERS:=48
const SCRATCHES:=6
const SCRATCH_LIFE:=.55
# Altura de la uña sobre la losa a la que empieza a rozarla.
const GRAZE:=.15

var times:=PackedFloat64Array()
var powers:=PackedFloat32Array()
var paths:Array[PackedVector2Array]=[]
var count:int=0
# Número de muestra más reciente. Las mellas del filo quedan fijas en el
# trazo en vez de resbalar con la garra.
var serial:int=0
var edge_step:int=-1
var edge_side:float=0.
const Hunt=FX.Game.Tactics.Hunt
var move:int=-1
var both:bool=false
# Intensidad del destello en garras y ojos, y del brillo de la carga.
var flare:float=0.
var gleam:float=0.

var ember_born:=PackedFloat64Array()
var ember_life:=PackedFloat32Array()
var ember_from:=PackedVector2Array()
var ember_speed:=PackedVector2Array()
var ember_next:int=0
var scratch_born:=PackedFloat64Array()
var scratch_span:=PackedVector2Array()
var scratch_next:int=0

# Mallas reutilizadas entre surcos.
var points:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()

func _init()->void:
 times.resize(SAMPLES)
 powers.resize(SAMPLES)
 for track:int in range(TRACKS):
  var path:=PackedVector2Array()
  path.resize(SAMPLES)
  paths.append(path)
 ember_born.resize(EMBERS)
 ember_life.resize(EMBERS)
 ember_from.resize(EMBERS)
 ember_speed.resize(EMBERS)
 scratch_born.resize(SCRATCHES)
 scratch_span.resize(SCRATCHES)
 scratch_born.fill(-INF)

static func noise(value:float)->float:
 return fposmod(sin(value*12.9898)*43758.5453,1.)

func record_edge(time:float,power:float,tip:Vector2,step:int,side:float)->void:
 # El acero usa un único surco. Nunca unir dos golpes ni los lados de un giro.
 var path:PackedVector2Array=paths[NEAR]
 if edge_step!=step or edge_side!=side: count=0
 if count>0:
  if time==times[0]: return
  if time<times[0] or time-times[0]>STEEL_LIFE or tip.distance_to(path[0])>BREAK: count=0
 edge_step=step
 edge_side=side
 count=mini(count+1,SAMPLES)
 serial+=1
 for i:int in range(count-1,0,-1):
  times[i]=times[i-1]
  powers[i]=powers[i-1]
  path[i]=path[i-1]
 times[0]=time
 powers[0]=power
 path[0]=tip

func record(time:float,power:float,mount:Transform2D,stride:Stride,brow:Transform2D)->void:
 if count>0:
  if time==times[0]: return
  if time<times[0] or time-times[0]>LIFE: count=0
 var near:Transform2D=mount*stride.claw_pose
 var tip:Vector2=near*stride.near_talons.tip(1)
 if count>0 and tip.distance_to(paths[NEAR][0])>BREAK: count=0
 count=mini(count+1,SAMPLES)
 serial+=1
 for i:int in range(count-1,0,-1):
  times[i]=times[i-1]
  powers[i]=powers[i-1]
  for path:PackedVector2Array in paths: path[i]=path[i-1]
 times[0]=time
 powers[0]=power
 paths[NEAR][0]=tip
 paths[NEAR_BACK][0]=near*stride.near_talons.tip(0)
 paths[NEAR_FRONT][0]=near*stride.near_talons.tip(2)
 paths[FAR][0]=mount*stride.far_claw.pose*stride.far_talons.tip(2)
 paths[EYE][0]=mount*brow*stride.local(Stride.HOMUNCULUS_EYE)
 if count>1 and power>.25 and move in [Hunt.PIN,Hunt.RIFT,Hunt.SCISSORS]:
  shed(NEAR)
  if both: shed(FAR)

# Una uña rápida suelta brasas en la dirección del tajo. Si además roza la
# losa, la araña y las chispas saltan hacia arriba.
func shed(track:int)->void:
 var tip:Vector2=paths[track][0]
 var step:Vector2=tip-paths[track][1]
 var speed:Vector2=step/maxf(.004,times[0]-times[1])
 if speed.length()<5.: return
 var grazing:bool=tip.y>-GRAZE and absf(speed.x)>4.
 for i:int in range(4 if grazing else 2):
  var a:float=noise(serial*3.+i+track*7.)
  var b:float=noise(serial*5.+i*2.+track*11.)
  var fly:Vector2=(speed*lerpf(.10,.27,a)).limit_length(5.).rotated(lerpf(-.5,.5,b))
  if grazing: fly=Vector2(signf(speed.x)*lerpf(.8,3.6,a),-lerpf(1.2,3.8,b))
  ember_born[ember_next]=times[0]
  ember_life[ember_next]=lerpf(.24,.50,b)
  ember_from[ember_next]=tip-step*a
  ember_speed[ember_next]=fly
  ember_next=(ember_next+1)%EMBERS
 if not grazing: return
 # Mientras la uña no se levanta, alarga la misma raya.
 for i:int in range(SCRATCHES):
  if scratch_born[i]==times[1] and absf(scratch_span[i].y-(tip.x-step.x))<.001:
   scratch_born[i]=times[0]
   scratch_span[i].y=tip.x
   return
 scratch_born[scratch_next]=times[0]
 scratch_span[scratch_next]=Vector2(tip.x-step.x,tip.x)
 scratch_next=(scratch_next+1)%SCRATCHES

# Todo lo que pasa por delante de los cuerpos. Sigue vivo unas décimas
# después del golpe, aunque el ataque se interrumpa.
func present(canvas:Node2D,view:Transform2D,time:float,side:float,ink:Color)->void:
 scratches(canvas,view,time,ink)
 var claws:bool=move in [Hunt.PIN,Hunt.RIFT,Hunt.SCISSORS]
 if move in [Hunt.BITE,Hunt.PIN]: ribbon(canvas,view,time,Vector3(EYE,0.,.018),FX.RED,FX.PEARL,.82)
 if both:
  ribbon(canvas,view,time,Vector3(FAR,0.,.04),ink,FX.PEARL,.66)
 if claws: ribbon(canvas,view,time,CLAWS[2]*Vector3(1.,1.,.51),ink,FX.PEARL,.82)
 embers(canvas,view,time,ink)
 if count==0 or time-times[0]>.05: return
 var u:float=view.get_scale().x
 if claws and gleam>.01:
  for claw:Vector3 in CLAWS: glint(canvas,view*paths[int(claw.x)][0],side,u*.115*gleam,ink,gleam)
  if both: glint(canvas,view*paths[FAR][0],side,u*.115*gleam,ink,gleam)
 if flare>.01:
  if claws: glint(canvas,view*paths[NEAR][0],side,u*.40*flare,ink,flare)
  if both: glint(canvas,view*paths[FAR][0],side,u*.36*flare,ink,flare)
  # La mirada se enciende a la vez que el filo.
  var eye:Vector2=view*paths[EYE][0]
  FX.star(canvas,eye,-.12*side,u*.34*flare,u*.026*flare,Color(FX.RED,flare))
  FX.star(canvas,eye,-.12*side,u*.17*flare,u*.013*flare,Color(FX.PEARL,flare))

static func glint(canvas:Node2D,at:Vector2,side:float,radius:float,ink:Color,opacity:float)->void:
 FX.star(canvas,at,-.62*side,radius,radius*.15,Color(ink,opacity))
 FX.star(canvas,at,-.62*side,radius*.62,radius*.08,Color(FX.PEARL,opacity))

# Un surco: borde de tinta, color del golpe y núcleo claro en una sola malla.
# Cada frontera se funde en poco más de un píxel, así el filo sale limpio sin
# depender del suavizado de la ventana. Nace fino en la uña, se separa de sus
# vecinos al alejarse, y el lado interior se deshilacha antes de apagarse.
func ribbon(canvas:Node2D,view:Transform2D,time:float,claw:Vector3,ink:Color,core:Color,opacity:float,life:float=LIFE)->void:
 var path:PackedVector2Array=paths[int(claw.x)]
 var alive:int=0
 while alive<count and time-times[alive]<life: alive+=1
 if alive<3: return
 var u:float=view.get_scale().x
 var steps:int=(alive-1)*DETAIL+1
 const ROWS:=10
 points.resize(steps*ROWS)
 colors.resize(steps*ROWS)
 # El lado exterior de la curva es el que corta.
 var bend:float=(path[0]-path[alive/2]).cross(path[alive/2]-path[alive-1])
 var outer:float=-1. if bend>0. else 1.
 var bright:Color=ink.lerp(core,.80)
 for i:int in range(steps):
  var k:int=mini(i/DETAIL,alive-2)
  var t:float=float(i-k*DETAIL)/DETAIL
  var a:Vector2=path[maxi(k-1,0)]
  var b:Vector2=path[k]
  var c:Vector2=path[k+1]
  var d:Vector2=path[mini(k+2,alive-1)]
  # El tajo recorre tramos muy desiguales. Interpolar según la distancia
  # entre muestras evita quiebros donde la garra acelera o frena.
  var gap:float=maxf(.0001,sqrt(b.distance_to(c)))
  var before:float=-maxf(.0001,sqrt(a.distance_to(b))) if k>0 else -gap
  var after:float=gap+(maxf(.0001,sqrt(c.distance_to(d))) if k+2<alive else gap)
  var spot:Vector2=b.cubic_interpolate_in_time(c,a,d,t,gap,before,after)
  var ahead:Vector2=b.cubic_interpolate_in_time(c,a,d,minf(1.,t+.1),gap,before,after)-b.cubic_interpolate_in_time(c,a,d,maxf(0.,t-.1),gap,before,after)
  var normal:Vector2=ahead.normalized().orthogonal()
  var age:float=clampf((time-lerpf(times[k],times[k+1],t))/life,0.,1.)
  # Donde la uña casi no se mueve no hay surco que dibujar.
  var pace:float=smoothstep(.02,.09,b.distance_to(c)*.0166/maxf(.004,times[k]-times[k+1]))
  var power:float=pace*lerpf(powers[k],powers[k+1],t)
  var body:float=u*claw.z*power*(.12+.88*smoothstep(0.,.30,age))*(1.-age)**1.1
  var fade:float=opacity*smoothstep(0.,.25,power)*(1.-smoothstep(.55,1.,age))
  var at:Vector2=view*(spot+normal*claw.y*smoothstep(0.,.42,age))
  var side:Vector2=normal*outer
  var worn:float=1.-.62*smoothstep(.12,.8,age)*noise(serial*DETAIL-i+31.*claw.x)
  var out:float=body*.62
  var back:float=-body*worn
  var rim:float=minf(1.6+.10*body,body*.4)
  var soft:float=minf(1.3,body*.5)
  var hot:float=body*.17*(1.-.55*age)
  var row:int=i*ROWS
  # Del filo exterior al borde deshilachado.
  points[row]=at+side*(out+rim+soft)
  points[row+1]=at+side*(out+rim)
  points[row+2]=at+side*(out+soft*.5)
  points[row+3]=at+side*(out-soft*.5)
  points[row+4]=at+side*(hot+soft*.5)
  points[row+5]=at+side*(hot-soft*.5)
  points[row+6]=at+side*(-hot*worn)
  points[row+7]=at+side*(-hot*worn-soft)
  points[row+8]=at+side*back
  points[row+9]=at+side*(back-soft-rim*.5)
  var dark:=Color(INK,.62*fade)
  var tone:=Color(ink,.96*fade)
  var light:=Color(bright,fade)
  colors[row]=Color(INK,0.)
  colors[row+1]=dark
  colors[row+2]=dark
  colors[row+3]=tone
  colors[row+4]=tone
  colors[row+5]=light
  colors[row+6]=light
  colors[row+7]=tone
  colors[row+8]=Color(ink.darkened(.22),.8*fade)
  colors[row+9]=Color(INK,0.)
 # Los índices sólo dependen del largo del trazo.
 var size:int=(steps-1)*(ROWS-1)*6
 if indices.size()!=size:
  indices.resize(size)
  var n:int=0
  for i:int in range(steps-1):
   for j:int in range(ROWS-1):
    var p:int=i*ROWS+j
    indices[n]=p
    indices[n+1]=p+1
    indices[n+2]=p+ROWS+1
    indices[n+3]=p
    indices[n+4]=p+ROWS+1
    indices[n+5]=p+ROWS
    n+=6
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,points,colors)

func embers(canvas:Node2D,view:Transform2D,time:float,ink:Color)->void:
 var u:float=view.get_scale().x
 for i:int in range(EMBERS):
  var life:float=ember_life[i]
  if life<=0.: continue
  var age:float=time-ember_born[i]
  if age<0. or age>=life: continue
  var t:float=age/life
  # El aire las frena enseguida y después caen.
  var drag:float=exp(-5.*age)
  var speed:Vector2=ember_speed[i]*drag+Vector2.DOWN*4.4*age
  var at:Vector2=ember_from[i]+ember_speed[i]*(1.-drag)/5.+Vector2.DOWN*2.2*age*age
  at.y=minf(at.y,-.01)
  # Chispa alargada, nunca un punto: aun frenada conserva cuatro anchos.
  var width:float=u*.013*(1.-.8*t)
  var tail:Vector2=-speed.normalized()*maxf(speed.length()*u*.034,width*4.)
  var hot:Color=FX.PEARL.lerp(ink,smoothstep(0.,.35,t)).lerp(ink.darkened(.45),smoothstep(.5,1.,t))
  FX.spike(canvas,view*at,tail,width,Color(hot,1.-smoothstep(.7,1.,t)))
  FX.spike(canvas,view*at,-tail*.4,width,Color(hot,1.-smoothstep(.7,1.,t)))

# Una raya por uña sobre la losa, afilada en los extremos. Nacen al rojo y se enfrían.
func scratches(canvas:Node2D,view:Transform2D,time:float,ink:Color)->void:
 var u:float=view.get_scale().x
 for i:int in range(SCRATCHES):
  var age:float=(time-scratch_born[i])/SCRATCH_LIFE
  if age<0. or age>=1.: continue
  var span:Vector2=scratch_span[i]
  var tone:Color=FX.PEARL.lerp(ink,.45+.55*smoothstep(0.,.12,age)).lerp(INK,smoothstep(.35,.9,age))
  var ray:float=span.y-span.x
  for line:int in range(3):
   # Cada uña muerde la piedra en un punto y con una fuerza distinta.
   var bite:float=noise(i*3.+line)
   var from:Vector2=view*Vector2(lerpf(span.x,span.y,.45+.3*bite),.015+.05*line)
   var width:float=u*lerpf(.009,.017,bite)*(1.-.4*age)
   var shade:=Color(tone,1.-smoothstep(.6,1.,age))
   FX.spike(canvas,from,Vector2(ray*u*(.35+.2*bite),0.),width,shade)
   FX.spike(canvas,from,Vector2(-ray*u*(.4+.2*bite),0.),width,shade)

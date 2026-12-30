extends RefCounted

const Forge=preload("res://scripts/ember_forge.gd")
const Field=preload("res://scripts/impact_field.gd")
const Move=Field.Move
const Tactics=Field.Tactics
const LIGHT:=Color("fffbe6")
enum Layer { SCAR, CHARGE, RING, FIRE, SEAL, ICE, DUST, BOLT, WAVE, BEAM, GUST, SPIRAL, RIFT }

static func tint(move:int,base:Color)->Color:
 match move:
  Field.PARRY: return Color("81fff3")
  Field.WAKE: return Color("78ffe2").lerp(base,.46)
 # La silueta indica el elemento. La tinta identifica a quien lo lanza.
 return base

# La banda X identifica la pasada de tinta, Y la variación de ruido.
# Usar vectores de base permite inclinar las estelas sin tocar el transform del actor.
static func sheet(c:Node2D,layer:int,p:Vector2,w:Vector2,h:Vector2,ink:Color,t:float,key:int,tiles:Texture2D=null)->void:
 # U=34 pertenece al giro del Ratero. La grieta sigue a las llamas de U=124.
 var uv:=Vector2(126 if layer==Layer.RIFT else 10+2*layer,2*key)
 c.draw_colored_polygon(PackedVector2Array([p-w-h,p+w-h,p+w+h,p-w+h]),
  Color(ink,clampf(t,.004,1.)),PackedVector2Array([uv,uv+Vector2.RIGHT,uv+Vector2.ONE,uv+Vector2.DOWN]),tiles)

static func ring(c:Node2D,p:Vector2,r:float,h:float,ink:Color,t:float,key:int,charge:bool=false)->void:
 sheet(c,Layer.CHARGE if charge else Layer.RING,p,Vector2.RIGHT*r,Vector2.DOWN*h,ink,t,key)

static func trail(c:Node2D,head:Vector2,ray:Vector2,width:float,ink:Color,t:float,layer:int,key:int)->void:
 if ray.length_squared()<1. or width<.25: return
 sheet(c,layer,head-ray*.375,ray*.625,ray.normalized().orthogonal()*width,ink,t,key)

static func mote(c:Node2D,p:Vector2,v:Vector2,r:float,ink:Color,alpha:float)->void:
 if alpha<.035: return
 c.draw_line(p,p-v,Color(ink,.3*alpha),r*3.,true)
 c.draw_line(p,p-v*.73,Color(ink.lerp(LIGHT,.71),alpha),r,true)

const Flames=preload("res://scripts/patriarch_flames.gd")
const Clip=Flames.Clip

static func magic_warning(c:Node2D,p:Vector2,span:float,u:float,ink:Color,t:float,seconds:float,frost:bool=false)->void:
 if t>=1. or t<=.01: return
 var strength:float=smoothstep(.01,.24,t)
 var charge:float=smoothstep(.34,.95,t)
 for side:float in [-1.,1.]:
  var edge:Vector2=p+Vector2.RIGHT*span*side
  var light:=Color(ink,strength)
  Flames.cel(c,Clip.WAVE,edge,Vector2(span*1.1,u*.31),seconds,light,side)
  if frost:
   Flames.cel(c,Clip.SPEAR,edge,Vector2(.36,.54)*u,seconds,light,side,PI*side*.08)
  else:
   Flames.cel(c,Clip.FIRE,edge,Vector2(.4,.61)*u,seconds,light,side)
  var center:Vector2=p+Vector2(side*span*(.88-.68*charge),-.34*u)
  Flames.cel(c,Clip.CRESCENT,center,Vector2(.63,.78)*u,seconds,Color(ink,charge),-side)

static func warning(c:Node2D,p:Vector2,span:float,u:float,ink:Color,t:float,key:int)->void:
 if t>=1. or t<=.02: return
 # El borde exterior permanece en el alcance del ataque mientras se cierra el interior.
 ring(c,p,span/.79,u*.19,ink,t,key,true)
 ring(c,p,span*(1.17-.84*t),u*(.21-.15*t),ink,t,key+1,true)
 for i:int in range(19):
  var a:float=i*2.4+t*1.35
  var s:float=fposmod(i*.618+t*1.36,1.)
  var at:=p+Vector2(cos(a)*span*(1.-s*.6),u*(sin(a)*.12-s*s*.47))
  mote(c,at,Vector2(-sin(a)*.035,-.028-s*.067)*u,.011*u,ink,sin(PI*s)*t)

static func debris(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color)->void:
 # Gravedad común para todos los fragmentos. Tras el primer rebote quedan
 # en la línea de contacto y se apagan junto a la piedra partida.
 var age:float=tr.age
 var fade:float=1.-smoothstep(1.6,3.8,age) if tr.fractures else 1.-smoothstep(.42,1.22,age)
 if fade<=0.: return
 var shade:=PackedColorArray([Color("211d2b",fade)])
 var uv:=PackedVector2Array()
 var count:int=3 if tr.move==Field.STRIKE else (14 if tr.fractures else 5)
 for i:int in range(count):
  var k:float=tr.variant*58.+i*7.93
  var side:float=cos(k*3.13)
  var time:float=age-absf(side)*.065
  if time<0.: continue
  var flight:float=(.35+.23*sin(k*15.3))*sqrt(tr.power)
  var bounce:float=maxf(0.,time-flight)
  var lift:float=9.4*maxf(0.,maxf(time*(flight-time),bounce*(.32*flight-bounce)))
  var depth:float=(.043+.119*sin(k*12.7))*tr.power
  var x:float=side*(tr.span*.46+(1.6+.84*sin(k))*minf(time,flight+.21)*tr.power)
  var foot:=p+Vector2(x,depth)*u
  var r:float=u*(.038+.026*cos(k*8.6))*tr.power
  c.draw_line(foot-Vector2.RIGHT*r,foot+Vector2.RIGHT*r,Color("14142a",.64*fade/(1.+lift*5.)),r*.64,true)
  var at:=foot+Vector2.UP*(lift*u+r*.48)
  var a:float=sin(k)*1.57+minf(time,flight*1.32)*side*13.
  var v:=Vector2.from_angle(a)*r
  var h:=v.orthogonal()
  var rim:=at+h*.68-v*.61
  var left:=at-v*1.32
  var right:=at+v*.93+h*.22
  var top:=at+v*.24-h*.84
  var color:=Color("433c49").lerp(ink,.38*exp(-age*3.))
  # El contorno es convexo. Dibujarlo directamente evita perder la
  # triangulación de fragmentos subpíxel lejos del origen de la cámara.
  c.draw_primitive(PackedVector2Array([left,rim,right,top]),shade,uv)
  if r>.55:
   c.draw_colored_polygon(PackedVector2Array([left,rim,at]),Color(color,fade))
   c.draw_colored_polygon(PackedVector2Array([rim,right,at]),Color(color,fade))
  c.draw_line(left,rim,Color(ink.lerp(LIGHT,.36),fade*(.37+.62*exp(-age*2.))),maxf(.6,r*.19),true)

# Las esquirlas describen arcos cortos hacia las juntas que se están cerrando.
static func mend(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color,t:float)->void:
 var pearl:Color=ink.lerp(Color("ffedc1"),.65)
 var radius:float=u*tr.span
 for i:int in range(18):
  var a:float=i*2.4+tr.variant*.83
  var distance:float=.12+.83*fposmod(i*.618+tr.variant*.31,1.)
  var start:float=.62*(1.-distance)+.08*absf(sin(a))
  var f:float=(t-start)/.34
  if f<=0. or f>=1.: continue
  var ray:Vector2=Vector2.from_angle(a)*Vector2(radius,minf(44.,radius*.33))
  var joint:Vector2=p+ray*distance
  var pull:float=smoothstep(.03,1.,f)
  var lift:float=sin(PI*f)*u*(.12+.27*absf(cos(3.1*a)))
  var at:Vector2=joint+ray*.29*(1.-pull)+Vector2.UP*lift
  var fade:float=sin(PI*f)
  var velocity:Vector2=ray*(-.032*fade)+Vector2.UP*.044*u*cos(PI*f)
  mote(c,at,velocity,u*.012,pearl,fade*.9)
  if i%3!=0: continue
  var r:float=u*.035*sqrt(fade)
  var v:Vector2=Vector2.from_angle(a+f*3.1)*r
  var h:Vector2=v.orthogonal()*.73
  c.draw_colored_polygon(PackedVector2Array([at-v,at+h,at+v,at-h]),Color("3b3444",fade))
  c.draw_line(at-v,at+h,Color(pearl,fade),maxf(.6,r*.35),true)

static func ground(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color,tiles:Texture2D=null)->void:
 var r:float=tr.span*u
 var age:float=tr.age
 if tr.fractures:
  # Reservar media banda para cada animación. La piedra fría conserva la pose intermedia.
  var repair:float=tr.restoration()
  var life:float=.5*minf(1.,age/.86)+.5*repair
  if tr.fault:
   var travel:=Tactics.Magic.CHASE_TIME
   life=.25*clampf(age/travel,0.,1.)+.25*clampf((age-travel)/.86,0.,1.)+.5*repair
   sheet(c,Layer.RIFT,p,Vector2.RIGHT*r*tr.side,Vector2.DOWN*minf(52.,u*.31),Color("a31b37"),life,tr.variant,tiles)
  elif tr.source==Tactics.HOMUNCULUS and tr.move==Tactics.Hunt.RIFT:
   # Una sola superficie fija. La coordenada horizontal sigue al ataque
   # y la primera cuarta parte del reloj recorre la longitud del surco.
   var duration:float=Tactics.HOMUNCULUS_TEMPO[Tactics.Hunt.RIFT].y
   life=.25*clampf(age/duration,0.,1.)+.25*clampf((age-duration)/.86,0.,1.)+.5*repair
   sheet(c,Layer.RIFT,p,Vector2.RIGHT*r*tr.side,Vector2.DOWN*minf(50.,u*.27),ink,life,tr.variant,tiles)
  else:
   sheet(c,Layer.SCAR,p,Vector2.RIGHT*r*1.26,Vector2.DOWN*minf(50.,r*.39),ink,life,tr.variant,tiles)
  if repair>0.: mend(c,p,u,tr,ink,repair)
 # El eclipse tiene su propia descarga. Conservar la fractura bajo los filos.
 if tr.source==Tactics.ELDER_WOLF and tr.move==Move.SIGIL: return
 # El Homúnculo ya dibuja el polvo y los fragmentos junto a sus garras.
 if tr.source==Tactics.HOMUNCULUS and tr.move!=Tactics.Hunt.PIN: return
 if age>.94: return
 var shot:bool=Tactics.projectile(tr.move)
 if age<.52 and tr.power>=.46 and not shot and not Tactics.marked(tr.move) and tr.move!=Move.FROST:
  ring(c,p,r*(1.14+.26*age),u*.26*tr.power,ink,age/.52,tr.variant)
 if tr.move==Move.BOLT: return
 var layer:=Layer.DUST
 var height:float=tr.power*.92
 match tr.move:
  Move.ERUPTION: layer=Layer.FIRE
  Move.SIGIL: layer=Layer.SEAL
  Move.FROST: layer=Layer.ICE
 if layer!=Layer.DUST: height=Tactics.SHAPE[tr.move].y*1.31
 var life:float=.94 if layer!=Layer.DUST else (.43 if shot else .72)
 if age<life:
  var h:=Vector2.DOWN*height*u*.5
  if layer==Layer.DUST:
   sheet(c,layer,p-h+Vector2.DOWN*.036*u,Vector2.RIGHT*r*1.24,h,ink,age/life,tr.variant)
  else:
   var progress:=age/life
   var fade:float=1.-smoothstep(.52,.98,progress)
   if layer==Layer.ICE:
    Forge.play(c,Forge.Spell.ICE,p-h*.56,Vector2(2.28*r,h.y*2.),progress,fade,tr.side,ink)
   else:
    var light:=Color(ink,fade)
    Flames.cel(c,Clip.BURST,p,Vector2(2.44*r,1.63*r),age,ink,tr.side)
    if layer==Layer.FIRE:
     Flames.cel(c,Clip.FIRE,p,Vector2(2.1*r,h.y*2.),age,light,tr.side)
    else:
     for side:float in [-1.,1.]:
      var at:Vector2=p+Vector2(side*r*.29,-h.y*.83)
      Flames.cel(c,Clip.CRESCENT,at,Vector2(r*1.45,h.y*1.82),age,light,-side)

static func foreground(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color)->void:
 # El choque del jugador ya lleva esquirlas en el filo. Mantener el polvo
 # a ras del suelo y reservar los trozos de losa para un golpe que la rompe.
 if tr.move==Field.PARRY or (tr.move==Field.STRIKE and not tr.fractures): return
 if tr.source==Tactics.ELDER_WOLF and tr.move==Move.SIGIL: return
 if tr.source==Tactics.HOMUNCULUS and tr.move!=Tactics.Hunt.PIN: return
 var shot:bool=Tactics.projectile(tr.move)
 if tr.source==Tactics.RODENT: return
 if Tactics.marked(tr.move) or tr.move==Move.FROST: return
 if shot:
  var f:=clampf(tr.age/.31,0.,1.)
  p.y-=(.22 if tr.move==Move.WAVE else 1.08)*u
  if tr.source==Tactics.CROSSBOW and tr.move==Move.BOLT:
   Forge.play(c,Forge.Spell.SPIRIT,p,Vector2.ONE*u*(.48+.65*f),f,1.-f,tr.side,ink)
   return
  var base:Vector2=p+Vector2.DOWN*u*(.22 if tr.move==Move.WAVE else .44)
  Flames.cel(c,Clip.BURST,base,Vector2(1.38,1.21)*u,tr.age,Color(ink,1.-smoothstep(.7,1.,f)),tr.side)
  return
 debris(c,p,u,tr,ink)
 if tr.age>1.23: return
 var time:float=tr.age
 if tr.fractures and time<.51:
  var half:=Vector2.DOWN*u*.44*tr.power
  var wide:=Vector2.RIGHT*tr.span*u*1.48
  sheet(c,Layer.GUST,p-half+Vector2.DOWN*u*.12,wide,half,ink,time/.51,tr.variant)
 if tr.move==Field.STRIKE: return
 var count:=38 if tr.fractures else 13
 for i:int in range(count):
  var k:float=i*23.32+tr.variant*4.29
  var side:float=sin(k*3.3)
  var age:float=time-absf(side)*.08
  if age<=0.: continue
  var life:float=(.57+.32*cos(k*1.15))*tr.power
  var f:float=age/life
  if f>=1.: continue
  var vx:float=side*3.8*tr.power
  var vy:float=-(.55+.45*cos(k*.73))*5.2*tr.power
  var gravity:=6.
  var dy:float=age*(vy+age*gravity)
  if dy>.06: continue
  var dx:float=side*tr.span*.61+age*vx
  var velocity:=Vector2(vx,vy+2.*age*gravity)
  var at:=p+Vector2(dx,dy)*u
  mote(c,at,velocity*u*(.011+.027*(1.-f)),u*(.011+.006*sin(k)),ink,1.-f*f)

extends RefCounted

const Field=preload("res://scripts/impact_field.gd")
const Move=Field.Move
const Tactics=Field.Tactics
const LIGHT:=Color("fffbe6")
enum Layer { SCAR, CHARGE, RING, FIRE, SEAL, ICE, DUST, BOLT, WAVE, BEAM, GUST, SPIRAL, RIFT }

static func tint(move:int,base:Color)->Color:
 match move:
  Field.PARRY: return Color("81fff3")
  Move.ERUPTION: return Color("ff913b").lerp(base,.18)
  Move.FROST: return Color("6cdeff")
  Move.SIGIL: return Color("7ce3ff").lerp(base,.51)
  Move.WAVE,Field.WAKE: return Color("78ffe2").lerp(base,.46)
 return base

# La banda X identifica la pasada de tinta, Y la variación de ruido.
# Usar vectores de base permite inclinar las estelas sin tocar el transform del actor.
static func sheet(c:Node2D,layer:int,p:Vector2,w:Vector2,h:Vector2,ink:Color,t:float,key:int)->void:
 var uv:=Vector2(10+2*layer,2*key)
 c.draw_colored_polygon(PackedVector2Array([p-w-h,p+w-h,p+w+h,p-w+h]),
  Color(ink,clampf(t,.004,1.)),PackedVector2Array([uv,uv+Vector2.RIGHT,uv+Vector2.ONE,uv+Vector2.DOWN]))

static func ring(c:Node2D,p:Vector2,r:float,h:float,ink:Color,t:float,key:int,charge:bool=false)->void:
 sheet(c,Layer.CHARGE if charge else Layer.RING,p,Vector2.RIGHT*r,Vector2.DOWN*h,ink,t,key)

static func trail(c:Node2D,head:Vector2,ray:Vector2,width:float,ink:Color,t:float,layer:int,key:int)->void:
 if ray.length_squared()<1. or width<.25: return
 sheet(c,layer,head-ray*.375,ray*.625,ray.normalized().orthogonal()*width,ink,t,key)

static func mote(c:Node2D,p:Vector2,v:Vector2,r:float,ink:Color,alpha:float)->void:
 if alpha<.035: return
 c.draw_line(p,p-v,Color(ink,.3*alpha),r*3.,true)
 c.draw_line(p,p-v*.73,Color(ink.lerp(LIGHT,.71),alpha),r,true)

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
 for i:int in range(14 if tr.fractures else 5):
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
  c.draw_colored_polygon(PackedVector2Array([left,rim,right,top]),Color("211d2b",fade))
  # Two explicit facets keep the concave highlight stable at subpixel sizes.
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

static func ground(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color)->void:
 var r:float=tr.span*u
 var age:float=tr.age
 if tr.fractures:
  # Reservar media banda para cada animación. La piedra fría conserva la pose intermedia.
  var repair:float=tr.restoration()
  var life:float=.5*minf(1.,age/.86)+.5*repair
  if tr.source==Tactics.HOMUNCULUS and tr.move==Tactics.Hunt.RIFT:
   # Una sola superficie fija. La coordenada horizontal sigue al ataque
   # y la primera cuarta parte del reloj recorre la longitud del surco.
   var duration:float=Tactics.HOMUNCULUS_TEMPO[Tactics.Hunt.RIFT].y
   life=.25*clampf(age/duration,0.,1.)+.25*clampf((age-duration)/.86,0.,1.)+.5*repair
   sheet(c,Layer.RIFT,p,Vector2.RIGHT*r*tr.side,Vector2.DOWN*minf(50.,u*.27),ink,life,tr.variant)
  else:
   sheet(c,Layer.SCAR,p,Vector2.RIGHT*r*1.26,Vector2.DOWN*minf(50.,r*.39),ink,life,tr.variant)
  if repair>0.: mend(c,p,u,tr,ink,repair)
 # El Homúnculo ya dibuja el polvo y los fragmentos junto a sus garras.
 if tr.source==Tactics.HOMUNCULUS and tr.move!=Tactics.Hunt.PIN: return
 if age>.94: return
 var shot:bool=Tactics.projectile(tr.move)
 if age<.52 and tr.power>=.46 and tr.move!=Move.BOLT:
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
  sheet(c,layer,p-h+Vector2.DOWN*.036*u,Vector2.RIGHT*r*1.24,h,ink,age/life,tr.variant)

static func foreground(c:Node2D,p:Vector2,u:float,tr:Field.Trace,ink:Color)->void:
 if tr.source==Tactics.HOMUNCULUS and tr.move!=Tactics.Hunt.PIN: return
 var shot:bool=Tactics.projectile(tr.move)
 if tr.source==Tactics.RODENT: return
 if not shot: debris(c,p,u,tr,ink)
 if tr.age>1.23: return
 var tall:bool=Tactics.marked(tr.move)
 var time:float=tr.age
 if tr.fractures and time<.51:
  # Una cinta pasa delante de los pies. El volumen principal queda tras los actores.
  var half:=Vector2.DOWN*u*(.28 if tall else .44)*tr.power
  var wide:=Vector2.RIGHT*tr.span*u*(1.21 if tall else 1.48)
  sheet(c,Layer.GUST,p-half+Vector2.DOWN*u*.12,wide,half,ink,time/.51,tr.variant)
  if tall:
   var rise:=Vector2.DOWN*u*Tactics.SHAPE[tr.move].y*.58
   sheet(c,Layer.SPIRAL,p-rise,wide,rise,ink,time/.51,tr.variant)
 if shot:
  p.y-=(.22 if tr.move==Move.WAVE else 1.08)*u
  trail(c,p,Vector2.RIGHT*tr.side*u*1.49,u*.39,ink,time/tr.duration,Layer.BEAM,tr.variant)
 var count:int=43 if tall else (38 if tr.fractures else 13)
 for i:int in range(count):
  var k:float=i*23.32+tr.variant*4.29
  var side:float=sin(k*3.3)
  var age:float=time-absf(side)*.08
  if age<=0.: continue
  var life:float=(.57+.32*cos(k*1.15))*(1.36 if tall else tr.power)
  if shot: life=minf(.35,life)
  var f:float=age/life
  if f>=1.: continue
  var vx:float=side*(1.8 if tall else 3.8)*tr.power
  var vy:float=-(.55+.45*cos(k*.73))*(6.6 if tall else 5.2)*tr.power
  var gravity:float=1.6 if tall else 6.
  if shot:
   vx=-tr.side*(1.2+side*2.7)
   vy=sin(k)*3.
  var dy:float=age*(vy+age*gravity)
  if not shot and dy>.06: continue
  var dx:float=side*tr.span*(.08 if shot else .61)+age*vx
  var velocity:=Vector2(vx,vy+2.*age*gravity)
  var at:=p+Vector2(dx,dy)*u
  mote(c,at,velocity*u*(.011+.027*(1.-f)),u*(.011+.006*sin(k)),ink,1.-f*f)

extends RefCounted

const Impact=preload("res://scripts/impact_art.gd")
const Forge=preload("res://scripts/ember_forge.gd")
const Game=preload("res://scripts/game.gd")
const Duel=Game.Duel
const ICE:=Color("82ffed")
const SUN:=Color("ffc267")
const PEARL:=Color("fffbe5")
const RED:=Color("ff5548")
const SHOW_ENEMY_HIT_WARNING:bool=false

static func spike(c:Node2D,p:Vector2,ray:Vector2,w:float,ink:Color)->void:
 if w<.12 or ray.length_squared()<1.: return
 var normal:Vector2=ray.orthogonal().normalized()*w
 c.draw_polygon(PackedVector2Array([p-normal,p+ray,p+normal]),
  PackedColorArray([ink,Color(ink,.07*ink.a),ink]))

static func star(c:Node2D,p:Vector2,angle:float,r:float,w:float,ink:Color)->void:
 var dir:Vector2=Vector2.from_angle(angle)
 for sign_x:int in [-1,1]:
  spike(c,p,dir*r*sign_x,w,ink)
  spike(c,p,dir.orthogonal()*r*.48*sign_x,w*.79,ink)

# Dos bordes de una cinta elíptica. La punta y la cola se afinan al avanzar.
static func crescent(c:Node2D,origin:Vector2,radius:Vector2,first:float,last:float,width:float,ink:Color)->void:
 if width<.25 or last-first<.03: return
 const N:=25
 var points:=PackedVector2Array()
 var colors:=PackedColorArray()
 points.resize(N*2)
 colors.resize(N*2)
 for i:int in range(N):
  var t:float=float(i)/(N-1)
  var ray:Vector2=Vector2.from_angle(lerpf(first,last,t))*radius
  var thickness:float=width*(.015+sin(PI*t)*(.32+t))
  points[i]=origin+ray
  points[2*N-1-i]=origin+ray-ray.normalized()*thickness
  colors[i]=Color(ink,ink.a*smoothstep(0.,.5,t))
  colors[2*N-1-i]=Color(ink,ink.a*t*.48)
 c.draw_polygon(points,colors)

# Un único trazo sobre el torso. La cola alcanza la punta al apagarse.
static func wound(c:Node2D,chest:Vector2,u:float,age:float,axis:Vector2,heavy:bool)->void:
 var t:float=age/(.24 if heavy else .19)
 if t<0. or t>=1.: return
 var side:float=-1. if axis.x<0. else 1.
 var size:float=u*(1.15 if heavy else 1.)
 var cut:=Vector2(side,-.58).normalized()
 var fade:float=1.-smoothstep(.32,1.,t)
 var front:float=.22+.53*smoothstep(-.05,.41,t)
 var back:float=-.54+.98*smoothstep(.16,1.,t)
 var center:Vector2=chest+cut*size*lerpf(back,front,.55)
 var width:float=size*.069*fade
 var core:float=1.-smoothstep(.08,.62,t)
 for end:float in [back,front]:
  var ray:Vector2=chest+cut*size*end-center
  spike(c,center,ray,width,Color("790f2b",fade))
  spike(c,center,ray*.94,width*.58,Color(RED,fade))
  spike(c,center,ray*.78,width*.23,Color(PEARL,core))
 var glint:Vector2=chest+cut*size*front*.62
 star(c,glint,cut.angle()+PI*.5,size*.19*core,size*.022*core,Color(PEARL,core))

static func shot(c:Node2D,g:Game,source:Vector2,u:float,tip:Vector2)->void:
 var age:float=g.phase()-Duel.impact(g.strong)
 if age<-.2 or age>.29: return
 var ink:Color=SUN
 match g.duel.weapon:
  6: ink=Color("69ddff")
  10: ink=Color("b672ff")
  11: ink=Color("ff3751")
 if g.duel.magic_shot():
  if age>=.25: return
  var t:=clampf(age/.25,0.,1.)
  var charge:float=smoothstep(-.2,0.,age)*(1.-smoothstep(0.,.32,t))
  var focus:float=u*charge
  Forge.play(c,Forge.Spell.SPIRIT,source-Vector2(0,.23*focus),Vector2(.73,.92)*focus,smoothstep(-.2,.12,age),1.,g.side,ink)
  var flight:float=g.duel.magic_flight(age)
  if flight<=0.: return
  var path:=tip-source
  var height:=u*(1.04 if g.strong else .78)
  var remaining:float=1.-smoothstep(0.,1.,t)
  var size:=Vector2(path.length()*1.08*remaining*flight,height*sqrt(remaining)*smoothstep(0.,.3,flight))
  Forge.comet(c,source.lerp(tip,flight),path,size,lerpf(.4*flight,1.,t),1.,ink)
  if g.duel.released:
   var flare:float=height*(1.-smoothstep(.42,1.,t))
   Forge.play(c,Forge.Spell.SPIRIT,tip-Vector2(0,flare*.22),Vector2.ONE*flare,t,1.,g.side,ink)
  return
 var k:float=smoothstep(-.2,0.,age)*(1.-smoothstep(.0,.25,age))
 star(c,source,g.side*age*2.,.4*u*k,6.*k,Color(ink,k))
 if not g.duel.released: return
 var ray:Vector2=tip-source
 var width:float=.09 if g.duel.weapon==5 else (.057 if g.duel.weapon==8 else .29)
 Impact.trail(c,tip,ray,u*width*(1.4 if g.strong else 1.),ink,age/.25,Impact.Layer.BEAM,g.duel.weapon)
 for i:int in range(9):
  var at:Vector2=source.lerp(tip,(i+.5)/9.)
  var offset:Vector2=ray.orthogonal().normalized()*sin(i*4.45+age*7.)*u*(.04+age)
  Impact.mote(c,at+offset,ray*.068,.012*u,ink,k)

static func blade(c:Node2D,g:Game,p:Vector2,u:float,accent:Color)->void:
 var a:float=g.phase()-Duel.impact(g.strong)
 if a<=-.145 or a>=.31: return
 var motion:Game.Duel=g.duel
 var big:bool=g.strong or g.combo==3
 var direction:float=-1. if g.combo==2 or motion.cut==Duel.Cut.ECLIPSE else 1.
 var k:float=smoothstep(-.145,.135,a)
 var fade:float=smoothstep(-.145,-.038,a)*(1.-smoothstep(.085,.31,a))
 var ink:Color=ICE if motion.countering() or motion.on_beat else accent.lerp(SUN,.22)
 var origin:Vector2=p-Vector2(0,1.22*u)
 var end:float=lerpf(-1.78,1.59,k)
 var first:float=lerpf(-1.98,1.51,smoothstep(-.02,.31,a))
 var radius:Vector2=Vector2(g.side*motion.reach*.96,direction*(1.59 if big else 1.16))*u
 var width:float=(.29 if big else .157)*u*fade
 if motion.cut==Duel.Cut.LUNGE or motion.cut==Duel.Cut.REPLY:
  radius.y*=.38
  origin.y+=.21*u
  var tip:Vector2=origin+Vector2(g.side*radius.length()*(.61+.56*k),-u*.22)
  spike(c,tip,Vector2(-g.side*3.,.31)*u,.145*u*fade,Color(ink,.72*fade))
  spike(c,tip,Vector2(-g.side*3.,.31)*u,.04*u*fade,Color(PEARL,fade))
 crescent(c,origin,radius*1.04,first,end,width*1.84,Color(ink,.27*fade))
 crescent(c,origin,radius,first,end,width,Color(ink,.92*fade))
 crescent(c,origin,radius*.987,first+.12,end,width*.33,Color(PEARL,fade))
 crescent(c,origin,radius*1.065,first-.21,end-.2,2.*fade,Color(PEARL,.86*fade))
 if big:
  crescent(c,origin,radius*.81,first-.25,end-.39,width*.21,Color(SUN,.8*fade))
  if motion.cut==Duel.Cut.ECLIPSE and not motion.precise:
   crescent(c,origin,radius*Vector2(.94,-.77),first,end,width*.64,Color(SUN,.95*fade))
 for i:int in range(10):
  var theta:float=lerpf(first,end,(i+.5)*.1)
  var delta:Vector2=Vector2.from_angle(theta)*radius
  var spark:Vector2=origin+delta*(1.+.18*sin(i*7.4)+.13*k)
  spike(c,spark,delta.orthogonal()*(.07+.015*(i%4)),(1.+i%3)*fade,Color(PEARL,.92*fade))

static func warning(c:Node2D,e:Dictionary,p:Vector2,u:float)->void:
 if not SHOW_ENEMY_HIT_WARNING: return
 var left:float=e.wind*(1.-e.clock/Game.CLAW_START)
 if left<=0. or left>.37: return
 var f:float=1.-smoothstep(.22,.37,left)
 var hot:float=1.-smoothstep(.09,Duel.WARNING,left)
 var ink:Color=RED.lerp(SUN,hot)
 var at:Vector2=p+Vector2(e.side*.57,-Game.ENEMY_HEIGHT[e.kind]*.77)*u
 var radius:float=(.072+left*.89)*u
 c.draw_circle(at,10.,Color("160e1c",f*.8),true,-1.,true)
 for i:int in range(4):
  var angle:float=i*PI/2.
  var normal:Vector2=Vector2.from_angle(angle)
  var tip:Vector2=at+normal*radius
  var edge:Vector2=normal.orthogonal()*6.
  c.draw_polyline(PackedVector2Array([tip+normal*6.-edge,tip,tip+normal*6.+edge]),Color(ink,f),2.,true)
  c.draw_arc(at,radius+4.,angle+.27,angle+1.31,9,Color(ink,.8*f),1.25,true)
 star(c,at,-.34*e.side,16.+hot*35.,5.,Color(ink,f))
 star(c,at,-.34*e.side,10.+hot*21.,2.8,Color(PEARL,f))

static func shield(c:Node2D,e:Dictionary,p:Vector2,u:float)->void:
 var at:Vector2=p+Vector2(e.side*.24,-1.23)*u
 var f:float=smoothstep(0.,.13,e.brace)
 var r:Vector2=Vector2(e.side*.52,.91)*u
 crescent(c,at,r,-1.35,1.35,u*.15,Color("98ceff",.85*f))
 crescent(c,at,r*1.07,-1.12,1.12,3.,Color(PEARL,f))
 star(c,at+Vector2(r.x,0),PI*.5,22.,5.,Color(PEARL,f))

# Un trazo de acero con canto claro y sombra interior. Una malla por escenario
# sirve para el arco de parada, las dos mitades de la guardia y la esquiva.
const STEPS:=20
const BANDS:=6
const STEEL:=Color("171728")
const DEFLECT_TIME:=.19
const PERFECT_TIME:=.255
const ROLL_TIME:=.26
const BREAK_TIME:=.27
const BLOCK_TIME:=.15
const ECHO_TIME:=.21
var points:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()

func _init()->void:
 points.resize((STEPS+1)*BANDS)
 colors.resize(points.size())
 indices.resize(STEPS*(BANDS-1)*6)
 var n:int=0
 for row:int in range(STEPS):
  for band:int in range(BANDS-1):
   var k:int=row*BANDS+band
   indices[n]=k
   indices[n+1]=k+1
   indices[n+2]=k+BANDS
   indices[n+3]=k+BANDS
   indices[n+4]=k+1
   indices[n+5]=k+BANDS+1
   n+=6

func stroke(c:Node2D,a:Vector2,b:Vector2,end:Vector2,width:float,ink:Color,alpha:float)->void:
 if width<.35 or alpha<.015: return
 var pearl:=Color(ink.lerp(PEARL,.87),alpha)
 var tint:=Color(ink,alpha)
 for i:int in range(STEPS+1):
  var t:float=float(i)/STEPS
  var left:Vector2=a.lerp(b,t)
  var right:Vector2=b.lerp(end,t)
  var p:Vector2=left.lerp(right,t)
  var n:Vector2=left.direction_to(right).orthogonal()
  var r:float=width*sin(PI*t)*(.32+.45*t)
  var k:int=i*BANDS
  var rim:float=minf(1.15,r*.56)
  points[k]=p-n*(r+rim)
  points[k+1]=p-n*r
  points[k+2]=p-n*r*.50
  points[k+3]=p-n*r*.13
  points[k+4]=p+n*r*.62
  points[k+5]=p+n*r*1.65
  colors[k]=Color(STEEL,0.)
  colors[k+1]=Color(STEEL,.78*alpha)
  colors[k+2]=pearl
  colors[k+3]=pearl
  colors[k+4]=tint
  colors[k+5]=Color(ink,0.)
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),indices,points,colors)

# Las esquirlas siguen el impulso del golpe. Su posición solo depende de la
# edad del evento, incluso durante la pausa de impacto o al girar el personaje.
const CHIPS:=[Vector2(.59,-.84),Vector2(.93,.32),Vector2(-.54,-.58),Vector2(-.69,.36)]

static func chips(c:Node2D,p:Vector2,u:float,age:float,d:float,ink:Color,count:int)->void:
 for i:int in range(count):
  var t:float=age/(.14+.017*i)
  if t<=0. or t>=1.: continue
  var v:Vector2=CHIPS[i]*Vector2(d,1.)
  var fade:float=1.-smoothstep(.34,1.,t)
  var head:Vector2=p+(v*(.14+.94*(1.-(1.-t)**2))+Vector2.DOWN*.39*t*t)*u
  var tail:Vector2=(v+Vector2.DOWN*.42*t)*u*(.29-.22*t)
  spike(c,head,-tail,u*.041*fade,Color(ink,fade))
  spike(c,head,tail*.31,u*.041*fade,Color(PEARL,fade))

# El núcleo se apaga antes que las esquirlas.
static func flash(c:Node2D,at:Vector2,u:float,age:float,axis:Vector2,ink:Color)->void:
 var f:float=1.-smoothstep(.006,.071,age)
 if f<.01: return
 var v:=axis*u
 spike(c,at,v*(.62+.54*f),u*.081*f,Color(ink,f))
 spike(c,at,-v*.68*f,u*.081*f,Color(ink,f))
 star(c,at,axis.angle(),u*.69*f,u*.048*f,Color(PEARL,1.-smoothstep(.008,.04,age)))

const SILVER:=Color("d4d3d5")

func deflection(c:Node2D,at:Vector2,u:float,age:float,d:float,precise:bool,source:Color)->void:
 var span:float=PERFECT_TIME if precise else DEFLECT_TIME
 if age>=span: return
 var t:float=age/span
 var fade:float=1.-smoothstep(.05,.76,t)
 var axis:=Vector2(d*.56,-.83)
 var scale:float=u*(.84 if precise else .59)
 var ink:Color=SILVER.lerp(source,.08)
 flash(c,at,scale,age,axis,ink)
 if precise:
  var ray:Vector2=axis*scale
  var head:Vector2=at+ray*(.38+.75*(1.-(1.-t)**3))
  spike(c,head,-ray*.72*fade,scale*.022*fade,Color(SILVER,fade))
  spike(c,at,-ray*.58*fade,scale*.014*fade,Color(SILVER,fade))
 chips(c,at,scale,age,d,ink,4 if precise else 3)

func perfect_roll(c:Node2D,at:Vector2,hero:Vector2,u:float,age:float,d:float)->void:
 var t:float=age/ROLL_TIME
 if t>=1.: return
 # La cola nace donde habría impactado el arma. La punta alcanza el
 # talón durante la rodada, sin anticipar el final ni seguir un giro.
 var fade:float=1.-smoothstep(.28,1.,t)
 var travel:float=clampf((hero.x-at.x)*d/u,0.,3.2)
 var lift:float=clampf((hero.y-at.y)/u,-.36,.36)
 var mount:=Vector2(d,1.)*u
 var start:Vector2=at+mount*Vector2(.06-1.08*t+.54*t*travel,-.65+1.23*t)
 var mid:Vector2=at+mount*Vector2(-1.32+.92*t,1.04-.08*t)
 var tip:Vector2=at+mount*Vector2(.34+travel-.67*t,.46+lift-.13*t)
 stroke(c,start,mid,tip,u*.149*fade,ICE,fade)
 var wake:Vector2=mount*Vector2(-.16,.06)
 stroke(c,start.lerp(mid,.16)+wake,mid+wake,mid.lerp(tip,.80)+wake,u*.045*fade,ICE,.74*fade)
 flash(c,at,u*.67,age,Vector2(d,-.16),ICE)
 chips(c,at,u*.72,age,-d,ICE,2)

func rupture(c:Node2D,at:Vector2,u:float,age:float,d:float)->void:
 var t:float=age/BREAK_TIME
 if t>=1.: return
 # El propio golpe ya dibuja el núcleo. El borde de la guardia cede
 # en dos direcciones y conserva la muesca de la fractura.
 var split:float=1.-(1.-t)**3
 var fade:float=1.-smoothstep(.28,1.,t)
 var size:float=u*(.44+.21*split)
 var axis:=Vector2(d,-.55).normalized()
 var normal:=Vector2(.55*d,1.).normalized()
 for sign_x:float in [-1.,1.]:
  var tilt:float=sign_x*d*split*.42
  var center:Vector2=at+(normal*sign_x*.78-axis*.19)*(split*size)
  var rim:Vector2=normal.rotated(tilt)*sign_x*size
  var half:Vector2=axis.rotated(tilt)*size*sign_x
  stroke(c,center-half*.84,center+rim*1.52,center+half,size*.24*fade,SUN,fade)
  var corner:Vector2=center+half
  spike(c,corner,-half*.32+rim*.055,size*.052*fade,Color(PEARL,fade))
  spike(c,corner,-rim*.21-half*.18,size*.052*fade,Color(SUN,fade))
 flash(c,at,u*1.15,age,axis,SUN)
 # Tres caras de metal se desprenden por la grieta y vuelven a caer.
 for i:int in range(3):
  var v:Vector2=CHIPS[i]*Vector2(d,1.)
  var p:Vector2=at+(v*(.23+split)+Vector2.DOWN*.74*t*t)*u
  var edge:Vector2=v.rotated(d*(i-1.4)*3.1*t)*u*(.155-.025*i)*fade
  var ridge:Vector2=edge.orthogonal()*.39
  c.draw_primitive(PackedVector2Array([p-edge,p+ridge,p+edge,p-ridge]),
   PackedColorArray([Color(SUN,fade),Color(PEARL,fade),Color(PEARL,fade),Color("a36333",fade)]),PackedVector2Array())

func block(c:Node2D,at:Vector2,u:float,age:float,d:float,fenced:bool)->void:
 var t:float=age/BLOCK_TIME
 if t>=1.: return
 var fade:float=1.-t*t
 var mount:=Vector2(-d,1.)*u
 var ink:=Color.LIGHT_BLUE
 stroke(c,at+mount*Vector2(-.14,.42),at+mount*Vector2(.23,-.1*t),at+mount*Vector2(-.14,-.51),u*.09*fade,ink,fade)
 flash(c,at,u*(.82 if fenced else .54),age,Vector2(-d,-.34),ink)
 chips(c,at,u*.66,age,-d,ink,2)

func echo(c:Node2D,at:Vector2,u:float,age:float,d:float)->void:
 var t:float=age/ECHO_TIME
 if t>=1.: return
 var axis:=Vector2(d,-.68).normalized()
 var fade:float=1.-smoothstep(.17,1.,t)
 var tip:Vector2=at+axis*u*(1.23+.82*(1.-(1.-t)**3))
 var tail:Vector2=at-axis*u*(1.42-2.55*t)
 stroke(c,tail,tail.lerp(tip,.6)+Vector2.UP*.16*u,tip,u*.172*fade,ICE,fade)
 flash(c,at,u*1.08,age,Vector2(d,.62),SUN)
 star(c,tip,axis.angle(),u*.25*fade,u*.027*fade,Color(PEARL,fade))

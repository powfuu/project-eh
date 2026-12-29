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

static func echo(c:Node2D,at:Vector2,u:float,q:float,d:float)->void:
 var k:float=1.-q
 var axis:=Vector2(d,-.68).normalized()
 var length:float=u*(2.68+q)
 for n:int in [-1,1]:
  var v:Vector2=axis*n
  spike(c,at,v*length,21.*k*k,Color(ICE,.55*k))
  spike(c,at,v*length,5.*k,Color(PEARL,k))
  spike(c,at+v.orthogonal()*19.*k,v*length*.72,3.*k,Color(SUN,k))
  for j:int in range(7):
   var pos:Vector2=at+v*length*(j+.45)/8.+v.orthogonal()*u*q*sin(j*9.)*.8
   star(c,pos,.13,u*k*(.10+.07*sin(j*7.)),3.*k,Color(PEARL,k))

static func burst(c:Node2D,at:Vector2,u:float,q:float,d:float,ink:Color,large:bool)->void:
 var fade:float=(1.-q)**2
 var extent:float=u*(1.36 if large else .77)
 var t:float=1.-(1.-q)**3
 var angle:float=-.24*d if large else (.64 if ink==ICE else -.68)*d
 star(c,at,angle,extent*(1.81 if large else 1.3)*fade,10.*fade,Color(ink,fade))
 star(c,at,angle,extent*1.15*fade,5.*fade,Color(PEARL,fade))
 for i:int in range(31 if large else 16):
  var theta:float=2.4*i-.4
  var ray:=Vector2(cos(theta)*d,sin(theta)*.84)
  var pos:Vector2=at+ray*extent*(.36+t)*(.56+.74*absf(sin(i*3.811)))+Vector2.DOWN*u*q*q
  var tint:Color=PEARL if i%3==0 else ink
  var size:float=(2.+i%4)*fade
  spike(c,pos,-ray*extent*(.06+.048*(i%6))*fade,size,Color(tint,1.-q))
  spike(c,pos,ray*size*2.,size,Color(tint,1.-q))

static func deflection(c:Node2D,at:Vector2,u:float,q:float,precise:bool)->void:
 # El filo aparece al contacto. La onda se abre detrás de las primeras chispas.
 if precise and q<.38:
  var flash:float=1.-smoothstep(0.,.38,q)
  star(c,at,.04,5.2*u*flash,6.*flash,Color(ICE,.87*flash))
  star(c,at,.04,3.8*u*flash,2.4*flash,Color(PEARL,flash))
 var t:float=clampf((q-.065)/.935,0.,1.)
 var fade:float=smoothstep(0.,.09,t)*(1.-t)**2
 if fade<.01: return
 var radius:float=u*(.32+(1.75 if precise else 1.16)*(1.-(1.-t)**3))
 var gleam:float=smoothstep(.12,.31,t)*(1.-smoothstep(.31,.67,t))
 for i:int in range(6):
  var angle:float=TAU*i/6+t*.89
  var ink:Color=ICE if i%2==0 else PEARL
  crescent(c,at,Vector2.ONE*radius,angle,angle+.94,10.*fade,Color(ink,fade))
  c.draw_arc(at,radius+6.,angle+.34,angle+1.13,18,Color(ink,.76*fade),1.4,true)
  if precise and gleam>.01:
   var ray:Vector2=Vector2.from_angle(angle)
   var point:Vector2=at+ray*radius
   spike(c,point,ray*.41*u*gleam,4.*gleam,Color(SUN,gleam))
   spike(c,point,-ray*.17*u*gleam,3.*gleam,Color(PEARL,gleam))

# Astillas de cristal. La trayectoria depende sólo de la edad del impacto
# para conservar el mismo dibujo durante hitstop y a distintas frecuencias.
static func splinters(c:Node2D,at:Vector2,u:float,q:float,d:float,ink:Color,count:int)->void:
 for i:int in range(count):
  var seed_value:float=absf(sin(i*12.713+1.))
  var t:float=clampf((q-seed_value*.068)*(1.+.41*seed_value),0.,1.)
  if t<=0. or t>=1.: continue
  var fade:float=1.-smoothstep(.38,1.,t)
  var angle:float=-1.42+2.25*absf(sin(i*2.319))
  var axis:Vector2=Vector2(cos(angle)*d,sin(angle))
  if i%4==0: axis.x*=-.72
  var speed:float=.62+seed_value*1.72
  var path:Vector2=axis*speed*(1.-(1.-t)**3)+Vector2.DOWN*t*t*1.65
  var pos:Vector2=at+path*u
  var blade:Vector2=axis.rotated(t*(4.+i%9))*u*fade*(.041+.089*seed_value)
  var width:float=u*fade*(.012+.024*seed_value)
  if width<.25: continue
  var normal:Vector2=blade.orthogonal().normalized()*width
  c.draw_colored_polygon(PackedVector2Array([pos+blade,pos+normal,pos-blade*.61,pos-normal]),Color(ink,fade))
  c.draw_line(pos+normal,pos+blade,Color(PEARL,fade),1.25,true)
  if i%4==1:
   star(c,pos,t*PI,u*.16*fade*absf(sin(13.*t)),width*.48,Color(PEARL,fade))

static func clash(c:Node2D,at:Vector2,u:float,t:float,side:float,ink:Color,perfect:bool)->void:
 var f:float=(1.-t)**3
 var radius:float=u*(.28+1.15*(1.-f))
 var orbit:=Vector2(radius*side,radius*.7)
 for i:int in range(2):
  var angle:float=-1.95+i*PI+t*1.7
  crescent(c,at,orbit,angle,angle+2.55,u*.14*f,Color(ink,f))
  crescent(c,at,orbit*.99,angle+.12,angle+2.48,u*.048*f,Color(PEARL,f))
 if perfect:
  var dir:=Vector2(side,-.45).normalized()
  for sign_x:int in [-1,1]:
   var axis:Vector2=dir*sign_x
   spike(c,at,axis*3.1*u*f,u*.12*f,Color(SUN,.75*f))
   spike(c,at,axis*2.81*u*f,u*.041*f,Color(PEARL,f))
 splinters(c,at,u,t,side,ink,18 if perfect else 10)

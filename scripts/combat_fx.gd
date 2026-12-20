extends RefCounted

const Game=preload("res://scripts/game.gd")
const Duel=Game.Duel
const ICE:=Color("82ffed")
const SUN:=Color("ffc267")
const PEARL:=Color("fffbe5")
const RED:=Color("ff5548")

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

static func shot(c:Node2D,g:Game,source:Vector2,u:float,tip:Vector2)->void:
 var age:float=g.phase()-Duel.impact(g.strong)
 if age<-.2 or age>.29: return
 var ink:Color=SUN
 match g.duel.weapon:
  6: ink=Color("69ddff")
  10: ink=Color("b672ff")
  11: ink=Color("ff3751")
 var k:float=smoothstep(-.2,0.,age)*(1.-smoothstep(.0,.25,age))
 star(c,source,g.side*age*2.,.4*u*k,6.*k,Color(ink,k))
 if not g.duel.released: return
 var ray:Vector2=tip-source
 var size:float=u*k*(.19 if g.strong else .1)
 spike(c,tip,-ray,size,Color(ink,k*.59))
 c.draw_line(source,tip,Color(ink,k*.85),size*.52,true)
 c.draw_line(source,tip,Color(PEARL,k),size*.16,true)
 for i:int in range(7):
  var at:Vector2=source.lerp(tip,(i+.5)/7.)
  var offset:Vector2=ray.orthogonal().normalized()*sin(i*4.45+age*7.)*u*(.04+age)
  spike(c,at+offset,-ray*.18,2.*k,Color(ink,k))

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
 var fade:float=(1.-q)**2
 var radius:float=u*(.53+1.31*(1.-(1.-q)**4))
 for i:int in range(6):
  var angle:float=TAU*i/6+q*.89
  var ink:Color=ICE if i%2==0 else PEARL
  crescent(c,at,Vector2.ONE*radius,angle,angle+.94,10.*fade,Color(ink,fade))
  c.draw_arc(at,radius+6.,angle+.34,angle+1.13,18,Color(ink,.76*fade),1.4,true)
  if precise:
   var ray:Vector2=Vector2.from_angle(angle)
   spike(c,at+ray*radius,ray*.41*u*fade,5.*fade,Color(SUN,fade))
 if precise:
  star(c,at,.04,5.2*u*fade,6.*fade,Color(ICE,.87*fade))
  star(c,at,.04,3.8*u*fade,2.4*fade,Color(PEARL,fade))

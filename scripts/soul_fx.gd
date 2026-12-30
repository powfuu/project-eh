extends Node2D

const Game=preload("res://scripts/game.gd")
const ARRIVAL:=Game.SoulFlight.ARRIVAL
const AFTERGLOW:=Game.SoulFlight.AFTERGLOW

const FIRST_ARRIVAL:=ARRIVAL-.45
const STEPS:=26
const TIP:=(STEPS+1)*2
var indices:=PackedInt32Array()
var vertices:=PackedVector2Array()
var colors:=PackedColorArray()
var uv:=PackedVector2Array()
var ember_uv:=PackedVector2Array()
var boss_uv:=PackedVector2Array()

var grade:int=-1
var palette:=PackedColorArray([Color.WHITE])

func setup(noise:Texture2D,rank_colors:Dictionary)->void:
 name="Almas"
 var ink:=ShaderMaterial.new()
 ink.shader=preload("res://scripts/soul_mist.gdshader")
 ink.set_shader_parameter("mist",noise)
 for rank:String in Game.RANKS:
  palette.append(rank_colors[rank])
 ink.set_shader_parameter("palette",palette)
 ink.set_shader_parameter("boss_tint",rank_colors[Game.BOSS_RANK])
 material=ink
 vertices.resize(TIP+4)
 colors.resize(vertices.size())
 for i:int in range(STEPS+1):
  var s:float=float(i)/STEPS
  uv.append(Vector2(2.+s,-1.))
  uv.append(Vector2(2.+s,1.))
  if i==STEPS: break
  var j:int=i*2
  indices.append_array(PackedInt32Array([j,j+1,j+2,j+2,j+1,j+3]))
 # Una sola malla para la estela y el núcleo, que conserva su tamaño en curvas cerradas.
 uv.append_array(PackedVector2Array([Vector2(4.,-1.),Vector2(4.,1.),Vector2(6.,-1.),Vector2(6.,1.)]))
 indices.append_array(PackedInt32Array([TIP,TIP+1,TIP+2,TIP+2,TIP+1,TIP+3]))
 # Bandas de UV distintas para las almas de enemigos y guardianes.
 for point:Vector2 in uv:
  ember_uv.append(point+Vector2(8.,0.))
  boss_uv.append(point+Vector2(16.,0.))

func light(glow:Texture2D,p:Vector2,r:float,energy:float)->void:
 if r<.6 or energy<.005: return
 draw_texture_rect(glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(palette[grade+1],energy))

static func mote_count(reward:int)->int:
 return 10+roundi(6.*smoothstep(Game.SOUL_REWARDS[0],Game.SOUL_REWARDS[-1],reward))

func draw_flight(glow:Texture2D,flight:Game.SoulFlight,source:Vector2,heart:Vector2,u:float)->void:
 var age:float=flight.age
 if flight.recovery and age<.42:
  var fade:float=1.-smoothstep(.03,.42,age)
  var radius:float=u*(.32+.54*fade)
  draw_texture_rect(glow,Rect2(source-Vector2.ONE*radius,Vector2.ONE*radius*2.),false,Color("ffe5a7",.54*fade))
  light(glow,source,u*.22*fade,fade)
 var count:int=mote_count(flight.reward)
 var released:bool=flight.drop_tile>=0
 if released: count=10 if flight.boss else 6+flight.grade/2
 var axis:=Vector2(flight.direction,1.)*u*(1.38 if flight.boss else 1.)
 # En combate cuerpo a cuerpo hay más solapamiento de velos aditivos.
 var crowding:float=(1.-smoothstep(1.3*u,3.8*u,source.distance_to(heart)))*count/16.
 for i:int in range(count):
  # El ángulo áureo separa las luces sucesivas sin saltos de posición entre fotogramas.
  var angle:float=i*2.39996+.67
  var order:float=float(i)/(count-1)
  var start:float=.045+.31*order+.05*sin(angle*2.)
  if flight.recovery: start=.24*order
  var finish:float=lerpf(FIRST_ARRIVAL,ARRIVAL,order)
  if age<=start or age>=finish+.13: continue
  var drift:=Vector2.from_angle(angle)
  var origin:Vector2=source+axis*Vector2(.23*drift.x,.46*drift.y)
  var left:Vector2=origin+axis*Vector2(.83*drift.x,-1.19+1.16*drift.y)
  var right:Vector2=heart+axis*Vector2(-1.18+.48*sin(3.*angle),.16+.86*sin(angle+.78))
  var t:float=minf(1.,inverse_lerp(start,finish,age))
  var fade:float=smoothstep(0.,.21,t)*(1.-smoothstep(finish,finish+.13,age))*(1.-.29*crowding)
  var size:float=u*(.31+.078*cos(angle*1.6))*(1.-.12*crowding)*(1.32 if flight.boss else 1.)
  var head:float=t*(.54+.46*t)
  if released:
   origin=source
   left=source+axis*Vector2(1.05*drift.x,-1.05+.95*drift.y)
   right=heart+axis*Vector2(-.64+.62*sin(3.*angle),.06+.99*sin(angle+.78))
   size*=1.24*(1.-.64*smoothstep(.72,1.,t))
   fade*=1.-smoothstep(.91,1.,t)
  if flight.recovery:
   origin=source
   left=source.lerp(heart,.32)+axis*Vector2(.32*drift.x,-.34+.23*drift.y)
   right=source.lerp(heart,.73)+axis*Vector2(.21*drift.x,-.24+.24*drift.y)
   head=smoothstep(0.,1.,t)
  var tail:float=lerpf(maxf(0.,head-.46-.08*drift.x),head,smoothstep(finish,finish+.13,age))
  mist_trail(origin,left,right,heart,tail,head,size,fade,i,flight.boss if released else false,released)
  if released: continue
  dust(glow,origin,left,right,heart,tail,head,size,fade,i)
 if not released and age>FIRST_ARRIVAL: absorb(glow,heart,age,u)

func mist_trail(start:Vector2,a:Vector2,b:Vector2,end:Vector2,tail:float,head:float,size:float,alpha:float,lane:int,boss:bool=false,released:bool=false)->void:
 # Mantener los dos bordes dentro del radio de curvatura en giros cerrados.
 var bend_start:Vector2=(start-2.*a+b)*6.
 var bend_end:Vector2=(a-2.*b+end)*6.
 for i:int in range(STEPS+1):
  var s:float=float(i)/STEPS
  var t:float=lerpf(tail,head,s)
  var point:Vector2=start.bezier_interpolate(a,b,end,t)
  var tangent:Vector2=start.bezier_derivative(a,b,end,t)
  var normal:Vector2=tangent.orthogonal().normalized()
  var bend:float=absf(normal.dot(bend_start.lerp(bend_end,t)))
  var radius:float=tangent.length_squared()/maxf(bend,.001)
  var width:float=minf(size*(.93-.47*s),tangent.length()*(head-tail)*.59)
  var offset:Vector2=normal*minf(width,radius*.82)
  vertices[i*2]=point-offset
  vertices[i*2+1]=point+offset
 var tip:Vector2=start.bezier_interpolate(a,b,end,head)
 var along:Vector2=start.bezier_derivative(a,b,end,head).normalized()*size
 var across:Vector2=along.orthogonal()
 vertices[TIP]=tip-along-across
 vertices[TIP+1]=tip-along+across
 vertices[TIP+2]=tip+along-across
 vertices[TIP+3]=tip+along+across
 colors.fill(Color(head,fposmod(lane*.61803,1.),float(grade+1)/Game.RANKS.size(),alpha))
 RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,vertices,colors,boss_uv if boss else (ember_uv if released else uv))

func dust(glow:Texture2D,start:Vector2,a:Vector2,b:Vector2,end:Vector2,tail:float,head:float,size:float,alpha:float,lane:int)->void:
 # Las motas próximas al núcleo avanzan juntas. Las otras se rezagan y flotan.
 for j:int in range(7):
  var seed:float=j*2.39996+lane*1.41
  var lag:float=fposmod(j*.61803+.07,1.)
  var t:float=lerpf(head,tail,lag*lag)
  var p:Vector2=start.bezier_interpolate(a,b,end,t)
  var phase:float=seed+head*(2.+j%5)
  var radius:float=size*(.10+lag*.62)*(.68+.32*sin(seed*5.4))
  p+=Vector2(cos(phase),.82*sin(phase)-lag*.44)*radius
  var opacity:float=alpha*(.32+.22*sin(seed*8.6+head*11.))*(1.-lag*lag)
  light(glow,p,size*(.049+.013*(j%4)),opacity)

func hand_flame(glow:Texture2D,p:Vector2,u:float,power:float,age:float)->void:
 var flare:float=1.-smoothstep(0.,.16,absf(age-ARRIVAL))
 var radius:float=u*(.066+.009*sin(age*24.)+.042*flare)*power
 draw_circle(p,radius,Color(Color.WHITE,power),true,-1.,true)
 light(glow,p,u*.25,power*(.85+.15*flare))
 light(glow,p,u*.42,power*.46)
 light(glow,p,u*.15,power*.95)
 for i:int in range(14):
  var t:float=fposmod(age*1.65+i*.618,1.)
  var angle:float=i*2.4+t*4.
  var tip:Vector2=p+Vector2(cos(angle)*.095*(1.-t),.045*sin(angle)-.29*t*t)*u
  light(glow,tip,u*lerpf(.085,.018,t),power*sin(PI*t)*.72)

func absorb(glow:Texture2D,p:Vector2,age:float,size:float)->void:
 var t:float=clampf((age-ARRIVAL)/AFTERGLOW,0.,1.)
 var power:float=smoothstep(FIRST_ARRIVAL,ARRIVAL,age)*(1.-smoothstep(0.,.76,t))
 light(glow,p,size*.8,.09*power)
 light(glow,p,size*.38,.21*power)
 light(glow,p,size*.11,.45*power)
 # Un último remolino de polvo de plata asciende alrededor del torso.
 var progress:float=inverse_lerp(FIRST_ARRIVAL,ARRIVAL+AFTERGLOW,age)
 for i:int in range(38):
  var life:float=clampf((progress-.25*fposmod(i*.618,1.))/.75,0.,1.)
  var angle:float=i*2.39996+life*3.1
  var span:float=(.16+.75*life)*(.83+.38*cos(i*4.11))
  var pos:Vector2=p+Vector2(cos(angle)*span,.54*sin(angle)*span+.15-life*life*1.23)*size
  var opacity:float=sin(PI*life)*(.6+.4*sin(i+life*15.))
  light(glow,pos,size*(.021+.006*(i%4)),opacity*.78)
  if i%3==0: light(glow,pos,size*.10,opacity*.14)

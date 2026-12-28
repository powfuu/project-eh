extends RefCounted

const Art:=preload("res://scripts/weather_art.gd")
const RainContact:=preload("res://scripts/rain_contact.gd")
enum { CLEAR, RAIN, BREEZE, GALE, SNOW, EMBERS, ICE, GALAXY }
const COUNT:=[0,315,54,76,290,92,65,58]
const LIFETIME:=[1.,.98,12.,3.45,9.,5.4,11.,12.]
const AIR:=[0.,.72,.53,1.58,.38,.44,.24,.14]
const BANK_SIZE:=1024
const STORM_WINDOW:=12.
const SPLASHES:=64
const SPLASH_SECONDS:=.24
const DRIP_SECONDS:=1.1
const MAX_LANES:=5
# Mitad de la aceleración, en píxeles del lienzo por segundo al cuadrado.
const GRAVITY:=560.

# Movimiento de una figura y último ciclo ya resuelto de cada una de sus gotas.
class Soaked:
 var x:float
 var y:float
 var time:=-1.
 var speed:float
 var falls:=PackedInt32Array()
 var drips:=PackedInt32Array()

 func _init()->void:
  falls.resize(MAX_LANES)
  drips.resize(RainContact.OUTLETS)

var sheet:Texture2D
var noise:Texture2D
var bank:=PackedVector4Array()
var vertices:=PackedVector2Array()
var colors:=PackedColorArray()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()
var time:float
var mode:int
var strength:float
var exposure:float=1.
var scroll:float
var floor_y:float
var eye:Vector2
var flow:float
var pressure:float
var flash:float
var impulses:=PackedVector4Array()
var bodies:Dictionary[int,Soaked]={}
var splash_at:=PackedVector4Array()
var splash_data:=PackedVector4Array()
# Figura mojada y su posición en el momento del impacto.
var splash_body:Array[Soaked]=[]
var splash_from:=PackedVector2Array()
var next_splash:int
var bare_surface:=PackedVector2Array()
var bare_outlets:=PackedVector2Array()

# Campo de desplazamiento local. Siempre parte de la trayectoria ambiental
# original para que la pausa y el movimiento de cámara no acumulen deriva.
func impulse(at:Vector2,reach:float,age:float,power:float)->void:
 var phase:=clampf(age/.8,0.,1.)
 var amplitude:=power*reach*.33*sin(PI*sqrt(phase))*(1.-phase)
 if amplitude>.1:
  impulses.append(Vector4(at.x,at.y,reach*(.16+.84*sqrt(phase)),amplitude))

func displacement(p:Vector2)->Vector2:
 var offset:=Vector2.ZERO
 for wave:Vector4 in impulses:
  var delta:=p-Vector2(wave.x,wave.y)
  var distance:=delta.length()
  if distance>=wave.z: continue
  var direction:=Vector2(delta.x,minf(delta.y,-.19*wave.z)).normalized()
  offset+=direction*wave.w*(1.-smoothstep(.2*wave.z,wave.z,distance))
 return offset

func _init(sequence:int=-1)->void:
 splash_at.resize(SPLASHES)
 splash_at.fill(Vector4(0.,0.,-100.,0.))
 splash_data.resize(SPLASHES)
 splash_body.resize(SPLASHES)
 splash_from.resize(SPLASHES)
 var rng:=RandomNumberGenerator.new()
 if sequence>=0: rng.seed=sequence
 for i:int in range(BANK_SIZE):
  bank.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))

func build()->void:
 sheet=Art.sheet()
 var field:=FastNoiseLite.new()
 field.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
 field.frequency=.021
 field.fractal_octaves=5
 noise=ImageTexture.create_from_image(field.get_seamless_image(384,384))

# Integral of the same travelling gust used for the trees, bell and cloth.
# A change of wind alters velocity, never the displacement already travelled.
static func drift(t:float)->float:
 return .65*t-.31/.83*cos(.83*t)-.18/1.93*cos(1.93*t+.61)-.09/3.73*cos(3.73*t)

static func gust(t:float)->float:
 return .65+.31*sin(.83*t)+.18*sin(1.93*t+.61)+.09*sin(3.73*t)

# One strike per window, with a variable propagation delay for the thunder.
func lightning_age(t:float)->float:
 var storm:=bank[floori(t/STORM_WINDOW)%BANK_SIZE]
 return fposmod(t,STORM_WINDOW)-1.6-storm.y*8.

func thunder_cycle(t:float)->int:
 var cycle:=floori(t/STORM_WINDOW)
 var delay:=.36+1.23*bank[cycle%BANK_SIZE].z
 return cycle if lightning_age(t)>=delay else cycle-1

func update(t:float,climate:int,amount:float,center:Vector2,focus:Vector2,dusk:float)->void:
 impulses.clear()
 time=t
 mode=climate
 strength=amount
 exposure=1.
 scroll=800.-center.x
 floor_y=center.y
 eye=focus
 flow=drift(t)
 pressure=gust(t)*lerpf(.16,AIR[mode],amount)
 flash=0.
 if mode==RAIN:
  var age:=lightning_age(t)
  if age>0.:
   flash=amount*(1.-dusk*.56)*(exp(-age*7.)+.44*exp(-absf(age-.21)*23.))

# Send the textured quads for one depth plane in a single draw command.
func stamp(cell:int,p:Vector2,w:float,h:float,angle:float,tint:Color)->void:
 if tint.a<.009: return
 var axis:=Vector2.from_angle(angle)
 var x:=axis*(w*.5)
 var y:=-axis.orthogonal()*(h*.5)
 var k:=vertices.size()
 vertices.append(p-x-y)
 vertices.append(p+x-y)
 vertices.append(p+x+y)
 vertices.append(p-x+y)
 var a:=Vector2(cell%4,cell/4)*.25+Vector2.ONE*.002
 uv.append(a)
 uv.append(a+Vector2(.246,0))
 uv.append(a+Vector2(.246,.246))
 uv.append(a+Vector2(0,.246))
 for j:int in range(4): colors.append(tint)
 indices.append(k)
 indices.append(k+1)
 indices.append(k+2)
 indices.append(k)
 indices.append(k+2)
 indices.append(k+3)

func flush(canvas:Node2D)->void:
 if vertices.is_empty(): return
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,vertices,colors,uv,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())
 vertices.clear()
 colors.clear()
 uv.clear()
 indices.clear()

# Permanent stream properties and an independent new sample on every rebirth.
# Events are clock-based, so skipped frames never synchronise the particles.
func sample_at(i:int,cycle:int)->Vector4:
 return bank[(i*307+cycle*173+131)&(BANK_SIZE-1)]

func layer(canvas:Node2D,near:bool)->void:
 if strength<=0.: return
 var split:int=int(COUNT[mode]*.84)
 for i:int in range(split if near else 0,COUNT[mode] if near else split):
  # Mantener cada trayectoria y su impacto juntos al pasar bajo las copas.
  var visible_fraction:float=1.
  if exposure<1.:
   visible_fraction=smoothstep(0.,.12,exposure+.12-bank[i+COUNT[mode]].x)
   if visible_fraction<=0.: continue
  var a:=bank[i]
  var d:float=.93+.59*a.x if near else .35+.57*a.x
  var life:float=LIFETIME[mode]*(1.31-.53*a.x-.24*a.z)
  var phase:=time/life+a.y
  var f:=phase-floorf(phase)
  var b:=sample_at(i,floori(phase))
  var z:=.54+d*.45
  var x:=b.x*1870.
  var y:=floor_y-51.+(67.+232.*a.x if near else 47.*a.x)
  var opacity:=strength*visible_fraction*sqrt(exposure)
  if mode==RAIN:
   y=floor_y-50.+(75.+235.*a.x if near else 270.*a.x*a.x)
   x=b.x*1748.-scroll*(1.+(y-floor_y)*.00155)
   rain(x,y,d,b,f,life,near,visible_fraction)
   continue
  var t:=f*life
  var wave:=TAU*b.w+t*(.72+a.w*1.17)
  var sway:=sin(wave)+.36*cos(wave*1.87+b.z*TAU)
  var r:float=d*(.65+.74*b.z)
  var travel:=flow-drift(time-t)
  opacity*=smoothstep(0.,.09,f)*(1.-smoothstep(.82,1.,f))
  match mode:
   BREEZE,GALE:
    var strong:=mode==GALE
    x+=travel*(810. if strong else 148.)*z+31.*sway
    y+=b.y*968.-892.+(f-.5)*(127.+a.w*173.)+(61. if strong else 28.)*sway
    if strong: y+=95.*sin(x*.004+b.w*3.-time*1.2)
   SNOW,ICE:
    x+=travel*(67. if mode==SNOW else 24.)*z+33.*sway
    y-=1050.*(1.-f)+10.*sin(wave*.65)
   EMBERS:
    x+=travel*(50.+92.*a.w)+sway*(19.+43.*f)
    y-=(f*f*.38+f*.62)*(675.+530.*b.y)-52.
   GALAXY:
    x+=66.*sway+185.*f
    y+=b.y*920.-695.-f*229.+39.*cos(wave*.59)
  var p:=Vector2(fposmod(x-scroll*z+135.,1870.)-135.,y)
  if p.y< -70. or p.y>966.: continue
  if not impulses.is_empty(): p+=displacement(p)
  if near: opacity*=.18+.82*smoothstep(29.,125.,p.distance_to(eye))
  match mode:
   BREEZE,GALE: foliage(p,d,r,wave,a,b,opacity)
   SNOW:
    # Los copos lejanos son menores, más fríos y tenues que los cercanos.
    var size:=r*(5.4+3.2*a.w if near else 6.)*sqrt(exposure)
    var frost:=Color("cfdff0").lerp(Color("f6fbff"),minf(1.,d))
    stamp(Art.SNOW,p,size,size,0.,Color(frost,opacity*(.94 if near else .42+.5*d)))
   EMBERS:
    if a.w<.16:
     stamp(Art.ASH,p,14.*r,10.*r,wave,Color(Color.WHITE,opacity*.82))
    else: spark(p,r,wave,opacity*(.77+.22*sin(wave*3.)),b.y)
   ICE:
    var sheen:=pow(maxf(0.,cos(wave*1.5)),12.)
    stamp(Art.SHARD,p,r*18.,r*(5.+7.*absf(cos(wave))),wave*.55,Color(Color.WHITE,opacity*.84))
    if sheen>.03:
     stamp(Art.GLINT,p,r*17.,r*23.,.32,Color("deffff",sheen*opacity))
   GALAXY:
    var pulse:=.5+.5*cos(wave)
    var hue:=Color("8cfaff").lerp(Color("ef9dff"),b.z)
    var size:=r*(7.+14.*pulse)
    stamp(Art.HALO,p,size*1.65,size*1.65,0.,Color(hue,opacity*(.1+.25*pulse)))
    var star:=Art.STAR if b.y>.78 else Art.MOTE
    stamp(star,p,size,size*1.3,sin(wave)*.27,Color("fffaff",opacity*(.46+.54*pulse)))
 flush(canvas)

func stone_precipitation(canvas:Node2D,rect:Rect2,hits:PackedVector2Array,gaps:PackedVector3Array,key:int)->void:
 if mode==RAIN:
  stone_rain(canvas,rect,hits,gaps,key)
 elif mode==SNOW and strength>0. and rect.end.x>=0. and rect.position.x<=1600.:
  var count:=mini(hits.size(),clampi(roundi(rect.size.x/19.),5,18))
  for i:int in count:
   var stream:=key+i+301
   var cycle:=time*(.48+.31*sample_at(stream,5).x)+sample_at(stream,3).w
   var flake:=sample_at(stream,floori(cycle))
   var index:=mini(hits.size()-1,int((i+flake.x)*hits.size()/count))
   settle_snow(rect.position+rect.size*hits[index],cycle-floorf(cycle),flake)
  flush(canvas)

func stone_rain(canvas:Node2D,rect:Rect2,hits:PackedVector2Array,gaps:PackedVector3Array,key:int)->void:
 if mode!=RAIN or strength<=0. or hits.is_empty() or rect.end.x<0. or rect.position.x>1600.: return
 var count:=clampi(roundi(rect.size.x/14.),8,20)
 for i:int in count:
  var stream:int=key+i
  var phase:=sample_at(stream,0)
  var period:=.48+.38*phase.x
  var cycle:=time/period+phase.y
  var b:=sample_at(stream,floori(cycle))
  var variation:=sample_at(stream,floori(cycle)+67)
  var age:float=(cycle-floorf(cycle))*period-.17-.12*variation.x
  var hit:=rect.position+rect.size*hits[mini(hits.size()-1,int(b.z*hits.size()))]
  var alpha:=strength*(.32+.28*b.w)
  if age<0.:
   var axis:=Vector2(.12,1.)
   var length:=11.+15.*b.x
   var tip:=hit+axis*(age*(680.+660.*b.y)+320.*age*age)
   stamp(Art.DROP,tip-axis*length*.5,length,8.,axis.angle(),Color("cbe4ff",alpha*smoothstep(-.17,-.09,age)))
  elif age<.14:
   var t:=age/.14
   var tint:=Color("d9efff",alpha*(1.-smoothstep(0.,1.,t)))
   stamp(Art.SPRAY,hit,8.+13.*t,9.,variation.y*.4-.2,tint)
   for side:int in [-1,1]:
    var scatter:float=variation.z if side<0 else variation.w
    var velocity:=Vector2(side*(30.+scatter*40.)+pressure*12.,-56.-36.*scatter)
    var at:=hit+velocity*age+Vector2.DOWN*640.*age*age
    stamp(Art.DROP,at,4.,4.,(velocity+Vector2.DOWN*1280.*age).angle(),tint)
 var outlets:=mini(6,gaps.size())
 for i:int in outlets:
  var phase:=sample_at(key+i,21)
  var period:=.87+.34*phase.w
  var cycle:=time/period+phase.x
  var b:=sample_at(key+i,floori(cycle)+43)
  var gap:=gaps[mini(gaps.size()-1,int((i+b.y)*gaps.size()/outlets))]
  var edge:=rect.position+rect.size*Vector2(gap.x,gap.y)
  var distance:=gap.z*rect.size.y
  var acceleration:float=maxf(450.+430.*b.x,distance/((period-.30)*(period-.30)))
  var duration:=sqrt(distance/acceleration)
  var age:float=(cycle-floorf(cycle))*period-.13
  var alpha:=strength*(.36+.28*b.z)
  if age<duration:
   var fall:=maxf(0.,age)
   var length:=minf(4.+fall*(25.+20.*b.w),4.+acceleration*fall*fall)
   var tip:=edge+Vector2.DOWN*(acceleration*fall*fall)
   stamp(Art.DROP,tip+Vector2.DOWN*(1.-length*.5),length,8.,PI*.5,Color("d8efff",alpha*smoothstep(-.13,0.,age)))
  elif age<duration+.16:
   var t:float=(age-duration)/.16
   var at:=edge+Vector2.DOWN*distance
   if gap.y+gap.z>.999:
    var expansion:=smoothstep(0.,1.,t)
    var tint:=Color("cae5ff",alpha*ground_fade(t))
    stamp(Art.SPRAY,at,9.+13.*expansion,10.,0.,tint)
    stamp(Art.RING,at,10.+22.*expansion,4.+5.*expansion,0.,tint)
   else:
    stamp(Art.SPRAY,at,9.+13.*t,10.,0.,Color("cae5ff",alpha*(1.-t)))
 flush(canvas)

func actor_precipitation(crown:Vector2,height:float,key:int,contact:RainContact=null)->void:
 if mode==RAIN:
  actor_rain(crown,height,key,contact)
 elif mode==SNOW and strength>0. and crown.x>=-80. and crown.x<=1680.:
  for lane:int in 3:
   var stream:=key*3+lane
   var cycle:=time*(.81-.11*lane)+sample_at(stream,3).w
   var flake:=sample_at(stream+91,floori(cycle))
   var x:float=(flake.x-.5)*.10
   var offset:=Vector2(x,x*x*7.+.006)
   if lane>0:
    offset=Vector2((.067+.034*flake.x)*(-1. if lane==1 else 1.),.163+.021*flake.x)
   var rest:=crown+offset*height
   if contact!=null and not contact.surface.is_empty():
    rest=contact.surface[mini(contact.surface.size()-1,int((lane+flake.x)*contact.surface.size()/3.))]
   settle_snow(rest,cycle-floorf(cycle),flake)

func settle_snow(contact:Vector2,t:float,flake:Vector4)->void:
 var fall:=maxf(0.,1.-t/.55)
 var drift_x:=fall*(7.*sin(time*3.+flake.z*TAU)-pressure*12.)
 var at:=contact+Vector2(drift_x,-fall*(51.+25.*flake.w))
 var alpha:=strength*smoothstep(0.,.16,t)*(1.-smoothstep(.68,1.,t))
 var size:=4.5+3.*flake.y
 stamp(Art.SNOW,at,size,size*(.58+.42*smoothstep(0.,.09,fall)),0.,Color("effaff",alpha*.87))

# Sin contorno medido, repartir los impactos entre la coronilla y los hombros.
func plain_contact(crown:Vector2,height:float)->void:
 bare_surface.clear()
 for x:float in [-.125,-.095,-.066,-.042,-.022,0.,.022,.042,.066,.095,.125]:
  var y:float=x*x*7. if absf(x)<.05 else .165+absf(x)*.22
  bare_surface.append(crown+Vector2(x,y)*height)
 bare_outlets.clear()
 for side:float in [-.12,.12]: bare_outlets.append(crown+Vector2(side,.52)*height)

func actor_rain(crown:Vector2,height:float,key:int,contact:RainContact=null)->void:
 if mode!=RAIN or strength<=0. or crown.x< -80. or crown.x>1680.: return
 var surface:PackedVector2Array
 var outlets:PackedVector2Array
 if contact!=null and not contact.surface.is_empty():
  surface=contact.surface
  outlets=contact.outlets
 else:
  plain_contact(crown,height)
  surface=bare_surface
  outlets=bare_outlets
 var body:Soaked=bodies.get(key)
 if body==null:
  body=Soaked.new()
  bodies[key]=body
 var world_x:float=crown.x+scroll
 var dt:float=time-body.time
 # Al entrar en escena no se recuperan los impactos que nadie vio.
 var fresh:bool=dt<0. or dt>.12
 if fresh: body.speed=0.
 elif dt>0.:
  var speed:float=(world_x-body.x)/dt
  body.speed=lerpf(body.speed,speed if absf(speed)<1500. else 0.,1.-exp(-18.*dt))
 body.x=world_x
 body.y=crown.y-floor_y
 body.time=time
 var lanes:int=clampi(roundi(height/65.),2,MAX_LANES)
 var size:float=clampf(height*.04,7.,12.)
 for lane:int in lanes:
  var stream:int=key*37+lane*11
  var base:=sample_at(stream,0)
  var frequency:float=.75+.55*base.x
  var cycle:float=time*frequency+base.w
  var turn:int=floori(cycle)
  if not fresh and turn==body.falls[lane]+1:
   var last:=sample_at(stream,turn-1)
   var n:int=mini(surface.size()-1,int((lane+last.x)*surface.size()/lanes))
   splash(body,crown,surface[n],normal_at(surface,n),size*(.8+.35*last.y),stream+turn*3)
  body.falls[lane]=turn
  var b:=sample_at(stream,turn)
  var until:float=(turn+1-cycle)/frequency
  if until>.095: continue
  var hit:Vector2=surface[mini(surface.size()-1,int((lane+b.x)*surface.size()/lanes))]
  var velocity:=Vector2(.055+.16*b.z+.14*pressure,1.)*(1110.+420.*b.y)
  # El impacto ocurre donde estará el cuerpo, no donde está ahora.
  var tip:=hit-velocity*until+Vector2(body.speed*until,0.)
  var length:float=14.+10.*b.y
  stamp(Art.DROP,tip-velocity.normalized()*length*.5,length,4.6,velocity.angle(),Color("cbe4ff",strength*(.34+.2*b.w)*smoothstep(.095,.05,until)))
 for n:int in outlets.size():
  var base:=sample_at(key*37+n*5,21)
  var cycle:float=time*(.2+.16*base.x)+base.w
  var turn:int=floori(cycle)
  if not fresh and turn==body.drips[n]+1:
   store(body,crown,outlets[n],Vector4(body.speed*.55,0.,size*.36,-1.))
  body.drips[n]=turn
  # La gota engorda en el borde antes de soltarse.
  var swell:float=smoothstep(.86,1.,cycle-turn)
  if swell>0.:
   var length:float=size*(.18+.34*swell)
   stamp(Art.DROP,outlets[n]+Vector2(0.,length*.3),length,3.4+1.2*swell,PI*.5,Color("d8efff",strength*.55*swell))

static func normal_at(surface:PackedVector2Array,n:int)->Vector2:
 var along:Vector2=surface[mini(n+1,surface.size()-1)]-surface[maxi(n-1,0)]
 var normal:=Vector2(along.y,-along.x).normalized()
 if normal.y>0.: normal=-normal
 return Vector2(clampf(normal.x,-.75,.75),minf(normal.y,-.6)).normalized()

# Guardar el suceso en el mundo: la salpicadura queda atrás cuando el cuerpo avanza.
func store(body:Soaked,crown:Vector2,at:Vector2,data:Vector4)->void:
 splash_body[next_splash]=body
 splash_from[next_splash]=Vector2(crown.x+scroll,crown.y-floor_y)
 splash_at[next_splash]=Vector4(at.x+scroll,at.y-floor_y,time,next_splash)
 splash_data[next_splash]=data
 next_splash=(next_splash+1)%SPLASHES

func splash(body:Soaked,crown:Vector2,at:Vector2,normal:Vector2,size:float,key:int)->void:
 store(body,crown,at,Vector4(body.speed,normal.angle(),size,key&(BANK_SIZE-1)))

func draw_splashes(canvas:Node2D)->void:
 if mode!=RAIN or strength<=0.: return
 for i:int in SPLASHES:
  var origin:Vector4=splash_at[i]
  var age:float=time-origin.z
  if age<0. or age>DRIP_SECONDS: continue
  var data:Vector4=splash_data[i]
  var at:=Vector2(origin.x-scroll,origin.y+floor_y)
  if at.x< -60. or at.x>1660.: continue
  if data.w<0.: falling_drip(at,age,data)
  elif age<SPLASH_SECONDS: crown_splash(at,at+Vector2(splash_body[i].x,splash_body[i].y)-splash_from[i],age,data)
 canvas.draw_set_transform(Vector2.ZERO)
 flush(canvas)

func falling_drip(at:Vector2,age:float,data:Vector4)->void:
 var landing:float=sqrt(maxf(0.,-(at.y-floor_y))/GRAVITY)
 var fall:float=minf(age,landing)
 at+=Vector2(data.x*fall,GRAVITY*fall*fall)
 if age<landing:
  var velocity:=Vector2(data.x,2.*GRAVITY*fall)
  var length:float=clampf(velocity.length()*.018,data.z*1.5,12.)
  stamp(Art.DROP,at-velocity.normalized()*length*.5,length,4.6,velocity.angle() if fall>.01 else PI*.5,Color("d8efff",strength*.55))
  return
 var t:float=(age-landing)/.24
 if t>=1.: return
 var tint:=Color("cae5ff",strength*.45*ground_fade(t))
 var expansion:=smoothstep(0.,1.,t)
 stamp(Art.RING,at,data.z*(2.+5.*expansion),data.z*(.6+1.5*expansion),0.,tint)

# Un trazo breve en el punto de contacto y dos o tres gotas finas que saltan.
func crown_splash(at:Vector2,skin:Vector2,age:float,data:Vector4)->void:
 var normal:=Vector2.from_angle(data.y)
 var size:float=data.z
 # El trazo sigue pegado al cuerpo. Las gotas se sueltan y el aire las frena.
 at.x+=data.x*(1.-exp(-13.*age))/13.
 var t:float=age/.13
 if t<1.:
  var tall:float=size*(.75+.35*sin(PI*t))
  stamp(Art.SPRAY,skin+normal*tall*.3,size*(.95+.6*sqrt(t)),tall,(data.y+PI*.5)*.8,Color("d3e9fa",strength*(1.-t*t)*.72))
 var fade:float=1.-smoothstep(.35,1.,age/SPLASH_SECONDS)
 var count:int=2+int(bank[int(data.w)].x*2.)
 for k:int in count:
  var c:=bank[(int(data.w)+k*53+7)&(BANK_SIZE-1)]
  var direction:=normal.rotated(lerpf(-.95,.95,(k+.25+.5*c.x)/count))
  var velocity:Vector2=direction*(5.5+4.*c.y)*size+Vector2(data.x*.3+pressure*16.,0.)
  var p:=at+velocity*age+Vector2(0.,GRAVITY*age*age)
  velocity.y+=2.*GRAVITY*age
  stamp(Art.DROP,p,clampf(velocity.length()*.05,4.5,7.),5.2,velocity.angle(),Color("dcedfb",strength*fade*.8))

static func ground_fade(age:float)->float:
 return lerpf(.08,.5,smoothstep(0.,.16,age))*(1.-smoothstep(.16,1.,age))

func rain(x:float,y:float,d:float,b:Vector4,f:float,life:float,near:bool,visibility:float=1.)->void:
 # The streak ends at a fixed point on the paving. Spray and rings share it.
 var impact:=life*.79
 var until:=impact-f*life
 var at:=Vector2(fposmod(x+74.,1748.)-74.,y)
 if until>0.:
  var speed:=1060./impact
  var tilt:=.055+.16*b.z
  var vx:=speed*(tilt+.14*pressure)
  var p:=at-Vector2(speed*(until*tilt+.10*(drift(time+until)-flow)),speed*until)
  p.x=fposmod(p.x+74.,1748.)-74.
  if p.y< -36.: return
  if not impulses.is_empty():
   # La última parte vuelve a la posición de la salpicadura.
   var drift_px:=displacement(p)*smoothstep(0.,.11,until)
   p+=drift_px
   vx-=drift_px.x/maxf(.06,until)
  var axis:=Vector2(vx,speed)
  var length:=minf(68.,axis.length()*(.012+.019*b.y)*(.52+.55*d))*sqrt(exposure)
  var alpha:=strength*visibility*sqrt(exposure)*(.32+.54*b.w)*minf(1.,.34+d)
  if near: alpha*=.24+.76*smoothstep(32.,116.,p.distance_to(eye))
  stamp(Art.DROP,p-axis.normalized()*length*.5,length,4.7+5.9*d,axis.angle(),Color("cbe4ff",alpha))
 elif b.y>.46:
  var age:=(-until)/(.21*life)
  var size:=(13.+39.*smoothstep(0.,1.,age))*d
  var alpha:=strength*visibility*exposure*ground_fade(age)
  stamp(Art.RING,at,size,size*.31,0.,Color("bde6ff",alpha*.92))
  if age<.62:
   var spray_alpha:=alpha*.88*(1.-smoothstep(.22,.62,age))
   stamp(Art.SPRAY,at-Vector2(0,age*9.*d),size*.88,size*.62,b.z*.32-.16,Color("d9f6ff",spray_alpha))

func foliage(p:Vector2,d:float,r:float,wave:float,a:Vector4,b:Vector4,alpha:float)->void:
 var gale:=mode==GALE
 if gale and a.w<.35:
  stamp(Art.GUST,p,223.*r,52.*d,.18*cos(wave)-.13,Color("caf6ff",alpha*(.16+.22*pressure)))
  return
 if b.y<.34:
  stamp(Art.MOTE,p,12.*r,12.*r,0.,Color("fff1a4",alpha))
  return
 var petal:=b.z<(.21 if gale else .7)
 var roll:=.16+.84*absf(sin(wave*1.75))
 var size:=(15.+8.*a.z)*r
 var angle:=.32+sin(wave)*.85+cos(1.47*wave)*.36
 # In the strongest eddies, a few smaller leaves follow the same stream.
 if a.y>.76:
  var offset:=Vector2(-59.+26.*sin(wave*1.17),31.*cos(wave*.84))*d
  stamp(Art.PETAL if petal else Art.LEAF,p+offset,size*.58,size*(.58-.44*roll),angle+.91,Color(Color.WHITE,alpha*.73))
 var hue:=Color.WHITE if petal else Color("beffbb").lerp(Color("ffb589"),b.x)
 if gale: hue=hue.lerp(Color("67ceda"),a.y*.65)
 stamp(Art.PETAL if petal else Art.LEAF,p,size,size*roll,angle,Color(hue,alpha*minf(1.,.44+.5*d)))

func spark(p:Vector2,r:float,wave:float,alpha:float,heat:float)->void:
 var angle:=-1.24+.42*cos(wave)
 var axis:=Vector2.from_angle(angle)
 if heat>.4:
  stamp(Art.HALO,p,r*41.,r*41.,0.,Color("ff5516",.54*alpha))
  stamp(Art.COMET,p-axis*10.*r,24.*r,4.*r,angle,Color("ff9533",.62*alpha))
 stamp(Art.COAL,p,12.*r,7.*r,angle+.6*sin(wave),Color(Color.WHITE,alpha))

func refuge_embers(canvas:Node2D,wood:Vector2,unit:float)->void:
 # Trayectorias independientes y estelas orientadas según la velocidad local.
 for i:int in range(7):
  var seed:Vector4=bank[820+i]
  var cycle:float=time*(.48+.65*seed.x)+seed.y
  var b:Vector4=sample_at(820+i,floori(cycle))
  var age:float=fposmod(cycle,1.)
  var wave:float=b.y*TAU+age*7.
  var lift:float=1.05+1.68*b.z
  var drift_x:float=(b.x-.5)*.57+pressure*.65
  var x:float=(b.w-.5)*.61+age*(drift_x+.14*sin(wave))
  var p:Vector2=wood+unit*Vector2(x,-.045-lift*age*(1.34-.34*age))
  var angle:float=atan2(-lift*(1.34-.68*age),drift_x+.14*sin(wave)+.98*age*cos(wave))
  var alpha:float=smoothstep(0.,.09,age)*(1.-smoothstep(.38,1.,age))*(.81+.19*sin(3.*wave))
  var size:float=unit*(.018+.035*seed.w)*(1.-.52*age)
  stamp(Art.HALO,p,size*6.,size*6.,0.,Color("e47639",alpha*.65))
  if seed.w>.54:
   stamp(Art.COMET,p-Vector2.from_angle(angle)*size,size*2.5,size*.48,angle,Color("faac61",alpha*.8))
  stamp(Art.COAL,p,size*1.3,size*.82,angle+.45*sin(wave),Color(1.,.79-.44*age,.36,alpha*.8))
 flush(canvas)

func hearth(canvas:Node2D,core:Vector2,unit:float)->void:
 for i:int in range(18):
  var a:=bank[820+i]
  var phase:=time*(.34+a.x*.74)+a.y
  var b:=sample_at(820+i,floori(phase))
  var age:=fposmod(phase,1.)
  var wave:=b.y*TAU+age*6.4
  var x:=(b.x-.5)*.49+age*(.28*sin(wave)+.21*cos(wave*1.5)+pressure*.72)
  var p:=core+unit*Vector2(x,.23-age*(.81+b.z*1.9))
  spark(p,(.21+.53*a.w)*(1.-.52*age),wave,sin(age*PI),b.w)
 flush(canvas)

func dust(canvas:Node2D,origin:Vector2,scale_px:float)->void:
 for i:int in range(32):
  var a:=bank[690+i]
  var phase:=time*(.046+.12*a.x)+a.y
  var age:=fposmod(phase,1.)
  var b:=sample_at(690+i,floori(phase))
  var wave:=a.w*TAU+age*7.
  var x:=b.x*512.+25.*sin(wave)+age*91.
  var p:=origin+Vector2(626.+x,147.+b.z*493.-age*101.+17.*cos(wave))*scale_px
  if not impulses.is_empty(): p+=displacement(p)
  var r:=7.+16.*a.z
  var alpha:=sin(PI*age)*(.52+.48*b.y)*(1.-.83*strength)
  stamp(Art.MOTE,p,r,r,0.,Color("fff2be",alpha))
  if a.x>.83:
   var glimmer:=pow(maxf(0.,cos(wave*2.)),8.)
   stamp(Art.GLINT,p,r*.97,r*1.26,.24,Color("fff9de",alpha*glimmer))
 flush(canvas)

func footprint(canvas:Node2D,p:Vector2,age:float)->void:
 var span:=19.+age*131.
 stamp(Art.RING,p,span,span*.28,0.,Color("b1dcff",(.62-age)*strength))
 flush(canvas)

func kick(canvas:Node2D,p:Vector2,age:float,dir:float,key:int,amount:float,kind:int)->void:
 for i:int in range(4):
  var a:=sample_at(key+i*7,31)
  var f:=age*(.84+.54*a.w)
  if f>=1.: continue
  var x:=dir*(a.x-.69)*(66.+23.*a.y)*f
  var at:=p+Vector2(x,-(41.+87.*a.y)*f*(1.-f))
  var alpha:=amount*(1.-f)
  var angle:=atan2((2.*f-1.)*39.,x)
  var r:=(4.+9.*a.z)*(1.-f*.49)
  match kind:
   RAIN: stamp(Art.DROP,at,r,5.,angle,Color("cbe9ff",alpha))
   BREEZE,GALE: stamp(Art.LEAF if kind==GALE else Art.PETAL,at,r,r*.75,angle,Color(Color.WHITE,alpha))
   SNOW: stamp(Art.SNOW,at,r,r,angle,Color("deefff",alpha))
   EMBERS: spark(at,r*.06,angle,alpha,a.y)
   ICE: stamp(Art.SHARD,at,r,r*.7,angle,Color(Color.WHITE,alpha))
   GALAXY: stamp(Art.GLINT,at,r*1.6,r*2.,angle,Color("dfd0ff",alpha))
   _: stamp(Art.HALO,at,r*2.,r*1.7,angle,Color("eed2ac",alpha*.55))
 flush(canvas)

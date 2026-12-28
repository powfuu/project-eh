extends RefCounted

const FIRE:=Color("ff521b")
const LIGHT:=Color("ffe1a0")
const INK:=Color("100910")
const ENTER_SECONDS:float=.88
const HOLD_SECONDS:float=.65
const EXIT_SECONDS:float=1.08
var target:Dictionary={}
var opacity:=0.
var reveal:float=0.
var hold:float=0.
var meter:=preload("res://scripts/vital_motion.gd").new()

func advance(g,dt:float)->void:
 if g.life<=0 or g.remaining("death_reveal")>0.:
  if not target.is_empty():
   target={}
   hold=0.
   reveal=0.
   opacity=0.
  return
 var next:Dictionary={}
 var distance:float=g.LOCK_RANGE
 for e:Dictionary in g.foes:
  if e.tile!=g.tile or e.arrival>0. or e.hp<=0 or not g.is_boss(e) or not g.in_combat_area(e): continue
  if is_same(target,e) and e.has("arena"):
   next=e
   break
  if absf(e.x-g.x)<distance:
   distance=absf(e.x-g.x)
   next=e
 if not next.is_empty() and not is_same(target,next):
  target=next
  reveal=0.
  meter.hp=float(next.hp)/next.max
  meter.target_hp=meter.hp
  meter.trail=meter.hp
  meter.hit=0.
  meter.heal=0.
 if target.is_empty(): return
 meter.advance(dt,clampf(float(target.hp)/target.max,0.,1.),1.)
 var dying:bool=target.hp<=0 and target.tile==g.tile and (meter.hit>0. or meter.trail>.001)
 # Completar la entrada aunque el jugador cruce brevemente el límite del encuentro.
 if dying or not next.is_empty():
  hold=HOLD_SECONDS
 else:
  hold=maxf(0.,hold-dt)
 if hold>0.:
  reveal=move_toward(reveal,1.,dt/ENTER_SECONDS)
 else:
  reveal=move_toward(reveal,0.,dt/EXIT_SECONDS)
 opacity=smoothstep(0.,1.,reveal)
 if opacity<=0.: target={}

func rank(s,p:Vector2,r:float,a:float=1.)->void:
 var t:float=s.clock
 var glow:float=.5+.5*sin(t*4.)
 s.shine(p,r*3.,Color(FIRE,a*(.34+.23*glow)))
 for d:float in [-1.,1.]:
  var verts:=PackedVector2Array()
  for v:Vector2 in [Vector2(-1,-1),Vector2(-.42,-.9),Vector2(.94,1),Vector2(.41,.89)]:
   verts.append(p+v*Vector2(d*.88,1.)*r)
  var hot:=Color(LIGHT.lerp(FIRE,.33*glow),a)
  var dark:=Color("cd1315",a)
  s.canvas.draw_polygon(verts,PackedColorArray([hot,hot,dark,dark]))
 for i:int in range(14):
  var age:=fposmod(t*(.45+.03*i)+i*.618,1.)
  var at:=p+Vector2(sin(14.*i+age*2.)*1.1,.9-2.7*age)*r
  s.diamond(at,r*.13,Color(FIRE.lerp(LIGHT,age),a*sin(PI*age)))

var lock_rim:PackedVector2Array=PackedVector2Array([
 Vector2(0,-17),Vector2(12,0),Vector2(0,17),Vector2(-12,0),Vector2(0,-17)])
var lock_core:PackedVector2Array=PackedVector2Array([
 Vector2(0,-13),Vector2(9,0),Vector2(0,13),Vector2(-9,0),Vector2(0,-13)])

func lock(s:Node2D,p:Vector2,r:float,a:float)->void:
 if a<=0.: return
 var c:Node2D=s.canvas
 var rank_color:Color=s.RANK_COLORS[s.game.BOSS_RANK]
 var tint:Color=Color(rank_color,a)
 var pulse:float=.5+.5*sin(s.clock*3.1)
 s.shine(p,r*2.7,Color(rank_color,a*(.22+.16*pulse)))
 c.draw_set_transform(p,0.,Vector2.ONE*(r*.1))
 c.draw_colored_polygon(lock_rim,Color(INK,a))
 c.draw_polyline(lock_rim,Color(INK,a),3.,true)
 c.draw_polyline(lock_rim,tint,1.35,true)
 c.draw_colored_polygon(lock_core,Color(rank_color.darkened(.68),a))
 c.draw_polyline(lock_core,Color(rank_color,a*.7),1.,true)
 s.shine(Vector2.ZERO,11.,Color(rank_color,a*(.55+.28*pulse)))
 c.draw_set_transform(p,0.,Vector2(.065,.078)*r)
 c.draw_colored_polygon(lock_core,tint)
 c.draw_set_transform(p,0.,Vector2(.021,.048)*r)
 c.draw_colored_polygon(lock_core,Color(LIGHT,a*(.82+.18*pulse)))
 c.draw_set_transform(Vector2.ZERO)

func garnet(c:Node2D,at:Vector2,w:float,h:float,top:Color,base:Color)->void:
 if w<.5: return
 var x:=Vector2(w,0)
 var y:=Vector2(0,h)
 var cut:=Vector2(minf(w*.45,h*.55),0)
 c.draw_polygon(PackedVector2Array([at,at+x,at+x+y-cut,at+y+cut]),PackedColorArray([top,top,base,base]))

func draw(s)->void:
 if opacity<=0.: return
 var a:float=smoothstep(.12,1.,reveal)
 var title_alpha:float=smoothstep(0.,.86,reveal)
 var y:float=797.+(1.-opacity)*8.
 var c:Node2D=s.canvas
 var name:String=s.tr(s.game.CREATURES[s.game.creature_id(target)][0]).to_upper()
 var font:Font=s.capitals
 var width:=font.get_string_size(name,0,-1,25).x
 var label:=Vector2(800.-width*.5,762.+(1.-title_alpha)*6.).round()
 c.draw_string_outline(font,label,name,0,-1,25,4,Color(INK,title_alpha*.82))
 c.draw_string(font,label,name,0,-1,25,Color("ffeedd",title_alpha))
 if a<=0.: return
 var half:float=lerpf(392.,422.,a)
 var at:=Vector2(800.-half,y-8.)
 var kick:=meter.hit*meter.hit
 var beat:=1.-smoothstep(.0,.32,meter.hp)
 var ruby:=Color("ac3543").lerp(Color("ce3027"),beat*pow(.5+.5*sin(s.clock*6.),4.))
 var w:=half*2.
 garnet(c,at,w,16.,Color("230e18",a),Color("100a10",a))
 garnet(c,at,w*meter.trail,16.,Color("cd783f",a),Color("73202a",a))
 garnet(c,at,w*meter.hp,16.,Color(ruby.lerp(LIGHT,kick),a),Color("561222",a))
 if w*meter.hp>3.:
  c.draw_line(at+Vector2(1,1),at+Vector2(w*meter.hp-1.,1),Color("e0544b",a*.62),1.,true)
 var end:=at+Vector2(half*2.*meter.hp,0.)
 if end.x-at.x<14.: return
 s.shine(end+Vector2(-7,8),22.+kick*56.,Color(FIRE,a*(.46+kick*.5)))
 var gleam:float=fposmod(s.clock*.29,1.)
 var x:=lerpf(at.x,end.x-14.,gleam)
 s.shine(Vector2(x,y),22.,Color(LIGHT,.18*a*sin(PI*gleam)))
 for i:int in range(26):
  var u:=fposmod(s.clock*.72+i*.618,1.)
  var pos:=Vector2(lerpf(at.x,end.x-8.,fposmod(.414*i,1.))+sin(i*8.+u*4.)*6.,y+6.-u*(19.+i%5*4.))
  s.diamond(pos,2.,Color(FIRE.lerp(LIGHT,u),a*sin(u*PI)*.74))
 if meter.hit>0.:
  for i:int in range(16):
   var offset:=Vector2.from_angle(PI*(1.+i/15.))*(1.-meter.hit)*(36.+i%4*11.)
   s.diamond(end+offset,3.,Color(LIGHT,a*meter.hit))

const Magic=preload("res://scripts/patriarch_magic.gd")
const Flames=preload("res://scripts/patriarch_flames.gd")
const Clip=Flames.Clip
const CRIMSON:=Color("ec1122")

# El plano posterior anuncia el área sin ocultar al jugador. La descarga
# comparte el reloj y las coordenadas del daño incluso con el juego en pausa.
func sigil(s,e:Dictionary,behind:bool=false)->void:
 if e.clock<=0. or e.stun>0.: return
 var p:Vector2=s.pos(e.mark,0.)
 var k:float=e.clock/s.game.CLAW_START
 var t:float=(e.clock-s.game.CLAW_START)/(s.game.CLAW_END-s.game.CLAW_START)
 var a:=smoothstep(0.,.17,k)*(1.-smoothstep(1.,1.54,t))
 if a<.01: return
 var style:int=e.get("spell",0)
 var c:Node2D=s.canvas
 var u:float=s.u
 var w:float=Magic.RADIUS[style]*u
 var h:float=Magic.HEIGHT[style]*u
 var charge:=smoothstep(0.,1.,k)
 # En recuperación el reloj vuelve a otra escala. Conservar la velocidad
 # de las llamas y dejar que los fragmentos terminen su trayectoria.
 var age:float=minf(k,1.)*e.wind+clampf(t,0.,1.)*e.active
 age+=maxf(0.,e.clock-s.game.CLAW_END)*e.recovery/.26
 var elapsed:float=age-e.wind
 if style==Magic.Art.FAULT:
  fault(s,e,behind,p,age,elapsed,t,a,charge)
  return
 for i:int in range(Magic.count(e)):
  var d:float=-1. if i%2 else 1.
  var base:=p+Vector2(u*Magic.offset(style,i,t),0.)
  var local:float=elapsed-Magic.delay(i)*e.active if style==Magic.Art.RAIN else elapsed
  var power:=a
  if style==Magic.Art.RAIN: power*=1.-smoothstep(.24,.42,local)
  if power<.01: continue
  var release:=smoothstep(-.16,0.,local)
  var clock:=age+i*.137
  if behind:
   s.shine(base,w*2.15,Color(CRIMSON,power*(.46+.33*charge)))
   Flames.draw(c,Clip.ECLIPSE,4.+6.*charge,base,Vector2(2.54*w,.49*w),power)
   for side:float in [-1.,1.]:
    Flames.fire(c,base+Vector2(side*w*.8,0),Vector2(w*.59,.37*u),clock+.11*side+.12,power,side)
   if style==Magic.Art.ECLIPSE:
    var center:=base-Vector2(0,h*(.42+.32*charge-.28*release))
    var size:=w*(1.17+1.4*charge+.49*release)
    s.shine(center,size*.86,Color(CRIMSON,power*.76))
    var frame:float=k*12. if local<0. else 12.+local*16.
    Flames.draw(c,Clip.ECLIPSE,frame,center,Vector2.ONE*size*(1.-smoothstep(.06,.27,local))*power,1.,1.,-age*2.6)
   continue
  match style:
   Magic.Art.ECLIPSE:
    var close:=smoothstep(-.15,.03,local)
    var center:=p-Vector2(0,h*.46)
    for side:float in [-1.,1.]:
     var head:=p+Vector2(side*w*(.83-1.11*close),-h*(.13+.34*close))
     var scale:=Vector2(w*(.46+1.18*close),h*(.23+.82*close))
     Flames.draw(c,Clip.CRESCENT,age*24.,head,scale*(1.-smoothstep(.13,.33,local))*power,1.,-side,side*(.14+.7*close))
    Flames.burst(c,center,w*2.37,local/.31,power)
    Flames.cinders(c,center,w*1.14,local/.48,power)
    s.shine(center,h*.55,Color(FIRE,power*release*(1.-smoothstep(.0,.13,local))))
   Magic.Art.RAIN:
    # Anticipación ascendente y caída acelerada. La punta toca la losa
    # en el instante cero de cada pareja y se fragmenta in situ.
    var fall:=pow(clampf(1.+local/.21,0.,1.),2.)
    var build:=clampf((age-.05*absf(Magic.offset(style,i,0.)))/.44,0.,1.)
    var lift:=.55+.096*charge+.073*sin(PI*release)+.021*sin(clock*8.)
    var point:=base-Vector2(0,h*lift*(1.-fall))
    var length:=u*(.87+.39*build)
    var frame:float=5.*build
    if build>=1.: frame=5.+pingpong((local+.205)*16.,2.)
    if local>=-.205: frame=5.+clampf((local+.205)*3./.205,0.,2.)
    var live:=power*smoothstep(0.,.21,build)
    var flame:=smoothstep(.35,1.,build)*(1.-smoothstep(.12,.31,local))
    length*=1.-smoothstep(.0,.11,local)
    Flames.fire(c,point-Vector2(0,length*.53),Vector2(w*2.55,u*(.82+1.54*fall))*live*flame,clock,1.,d)
    Flames.draw(c,Clip.SPEAR,frame,point,Vector2(w*3.23,length)*live,1.)
    s.shine(point,w*1.6,Color(FIRE,power*(.23+.56*release)))
    Flames.burst(c,base-Vector2(0,w*.71),w*2.45,local/.28,power)
    Flames.cinders(c,base,w*1.57,local/.42,power,d*.12)
   Magic.Art.TIDE:
    var strength:=.34+.32*charge+.34*release
    # La espuma queda en la posición que ocupaba la ola al desprenderse.
    for j:int in range(6):
     var since:float=elapsed-j*.115
     if since<0. or since>.29: continue
     var origin:=p+Vector2(u*Magic.offset(style,i,j*.115/e.active),0.)
     Flames.fire(c,origin,Vector2(w*1.25,h*.73)*power*(1.-since/.29),since,.86,d)
     Flames.cinders(c,origin,w*.86,since/.29,power,-d*.48)
    Flames.draw(c,Clip.WAVE,age*24.,base-Vector2(d*w*.62*power,0),Vector2(w*3.34,h*1.32)*strength*power,1.,d)
    Flames.burst(c,base-Vector2(0,h*.33),w*2.31,(t-.94)*2.1,power)
   Magic.Art.PINCER:
    var height:=h*(.21+.79*charge)*power
    var angle:=d*(.32*(1.-release)+.21*sin(PI*clampf(t,0.,1.)))
    var at:=base+Vector2(d*w*.39,-height*.5)
    var frame:=age*24.
    for j:int in range(3):
     var y:=.23+j*.25
     var origin:=base-Vector2(0,height*y)
     Flames.fire(c,origin,Vector2(w*1.17,w*(1.3+1.44*release))*power,clock+j*.084,.87,d,d*1.26)
    Flames.draw(c,Clip.CRESCENT,frame,at,Vector2(3.44*w*power,height*1.1),1.,-d,angle)
    s.shine(at,w*1.86,Color(CRIMSON,.57*power))
    if i==0:
     var collision:float=elapsed-.73*e.active
     var hit:=p-Vector2(0,h*.49)
     Flames.burst(c,hit,h*.8,collision/.31,power)
     Flames.cinders(c,hit,w*2.38,collision/.44,power)

func fault(s,e:Dictionary,behind:bool,p:Vector2,age:float,elapsed:float,t:float,a:float,charge:float)->void:
 var c:Node2D=s.canvas
 var u:float=s.u
 var d:float=e.fault_side
 var front:=p+Vector2((Magic.front(e,t)-e.mark)*u,0)
 var w:float=u*Magic.RADIUS[Magic.Art.FAULT]
 var active:=smoothstep(-.05,.015,elapsed)*(1.-smoothstep(1.,1.43,t))
 if behind:
  s.shine(p,w*2.5,Color(CRIMSON,a*charge))
  for side:float in [-1.,1.]:
   Flames.fire(c,p+Vector2(side*w*.68,0),Vector2(w*.7,w*charge),age+side*.12,a,side)
  # Cada llama queda en su losa y se apaga al pasar el frente.
  for i:int in range(14):
   var at:=i/14.
   var since:float=elapsed-at*e.active
   if since<0. or since>.36: continue
   var pos:=p+Vector2(d*at*e.fault_length*u,0.)
   var heat:=1.-smoothstep(.04,.36,since)
   Flames.fire(c,pos,Vector2(.64,.13+.75*heat*heat)*u*heat,age+.083*i,a,d,d*.18)
   if i%3==0: Flames.cinders(c,pos,w*.86,since/.34,a,d*.42)
  return
 Flames.burst(c,p-Vector2(0,w*.51),w*2.9,elapsed/.34,a)
 Flames.cinders(c,p,w*1.54,elapsed/.54,a)
 if active<=0.: return
 s.shine(front-Vector2(0,w*.43),w*2.26,Color(CRIMSON,active*.72))
 Flames.draw(c,Clip.WAVE,age*24.,front-Vector2(d*w*.73*active,0),Vector2(w*3.59,u*1.34)*active,1.,d)
 Flames.fire(c,front,Vector2(.78,1.21)*u*active,age,1.,d,d*.18)
 Flames.burst(c,front-Vector2(0,w*.68),w*2.48,(t-.95)*2.35,a)

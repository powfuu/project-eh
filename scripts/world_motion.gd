extends RefCounted

const WorldWeather=preload("res://scripts/world_weather.gd")
const PARTS=preload("res://art/mundo/Ornamentos.png")
const EMBER:=Color("ff993c")
const LIGHT:=Color("ffe8a6")
const HAZE:=Color("fffbec")
const INK:=Color("211829")
const ICE:=Color("94f9ff")
const SPRITES:=[Rect2(213,118,178,390),Rect2(616,2,305,508),Rect2(1078,1,405,496),Rect2(22,528,468,472),Rect2(501,600,530,303),Rect2(1030,514,500,500)]

static func cloud(s:Node2D,at:Vector2,w:float,tone:Color)->void:
 var size:=Vector2(w,w*.54)
 s.canvas.draw_texture_rect_region(PARTS,Rect2(at-size*.5,size),SPRITES[4],tone)

# Both wings hinge at the shoulders, with a delayed tip on the downstroke.
static func flock(s:Node2D,at:Vector2,t:float,span:float,tint:Color,n:int)->void:
 for i:int in n:
  var k:=float(i)
  var p:=at+Vector2(-k*span*2.35,span*(sin(k*4.)*2.+.72*sin(t*1.7+k*1.9)))
  var beat:float=t*(5.8+.6*cos(k*8.))+k*2.1
  var scale:float=span*(1.-.065*k)
  var glide:=smoothstep(-.8,.5,sin(t*1.3+k))
  var lift:=lerpf(-.22,.71*sin(beat),glide)
  for side:int in [-1,1]:
   var elbow:=p+Vector2(side*.54,-.22+lift*.48)*scale
   var tip:=p+Vector2(side*(1.-absf(lift)*.32),lift-.19*glide*cos(beat))*scale
   s.canvas.draw_colored_polygon(PackedVector2Array([p,elbow,tip,elbow+Vector2(0,scale*.19),p+Vector2(0,scale*.12)]),tint)

static func sparkle(s:Node2D,pos:Vector2,radius:float,col:Color)->void:
 if radius<.7: return
 var h:=Vector2(radius,0)
 var v:=Vector2(0,radius*1.6)
 s.shine(pos,radius*3.4,Color(col,col.a*.5))
 # Convex strokes keep subpixel highlights stable at high map zoom.
 s.canvas.draw_colored_polygon(PackedVector2Array([pos-v,pos+.23*h,pos+v,pos-.23*h]),col)
 s.canvas.draw_colored_polygon(PackedVector2Array([pos-h,pos-.20*v,pos+h,pos+.20*v]),col)

static func flame(s:Node2D,wick:Vector2,h:float,phase:float,wind:float=0.)->void:
 var t:float=s.clock
 var beat:=sin(t*12.+phase)*.08+sin(t*20.8-phase)*.11
 var size:=h*(1.+beat)
 var bend:=h*(wind*.22+sin(t*5.8+phase)*.12+sin(t*9.-phase)*.069)
 s.shine(wick,size*3.7,Color(EMBER,.56+beat))
 for i:int in 3:
  var a:=size*(1.-i*.26)
  var b:=bend*(1.-i*.37)
  var points:=PackedVector2Array([Vector2(0,.05),Vector2(-.18,-.13),Vector2(-.15,-.4),Vector2(-.085,-.58),Vector2(0,-1),Vector2(.16,-.48),Vector2(.18,-.12)])
  for j:int in points.size():
   var y:float=points[j].y
   points[j]=wick+points[j]*a+Vector2(b*y*y,0)
  s.canvas.draw_colored_polygon(points,[Color("ff6021"),Color("ffbd39"),Color("fffad5")][i])
 for j:int in 4:
  var life:=fposmod(t*(.71+.11*j)+phase+j*.29,1.)
  var p:=wick+Vector2(sin(j+phase+t*4.)*.52+wind*.4,-2.8)*h*life
  s.diamond(p,h*.06*(1.-life),Color(LIGHT,1.-life))

static func candles(s:Node2D,base:Vector2,scale:float,phase:float)->void:
 s.shine(base,110.*scale,Color(EMBER,.24+.04*sin(s.clock*6.)))
 for k:int in 3:
  var height:float=[32.,51.,25.][k]*scale
  var p:=base+Vector2((k-1)*16.*scale,-height)
  s.box(Rect2(p-Vector2(7.,0)*scale,Vector2(14.*scale,height)),Color("735043"),INK)
  s.wash(Rect2(p-Vector2(6.*scale,0),Vector2(10.*scale,height)),Color("fff4b7"),Color("876554"))
  s.box(Rect2(p+Vector2(2,0)*scale,Vector2(2,10+k*2)*scale),Color("fff2cc"))
  flame(s,p,scale*(16.+k*3.),phase+k*21.,s.breeze()*.6)

static func sparks(s:Node2D,origin:Vector2,seed_value:float,c:Color,radius:float)->void:
 for j:int in 9:
  var phase:=j*3.87+seed_value
  var life:=fposmod(s.clock*(.32+.06*cos(phase))+phase,1.)
  var p:=origin+Vector2(sin(life*4.+phase)*.32,-life)*radius
  sparkle(s,p,(2.75+cos(phase))*sin(PI*life),c)

static func falling_leaf(s:Node2D,pos:Vector2,size:float,t:float,tint:Color)->void:
 var a:=Vector2.from_angle(t*.64+sin(t))*size
 var b:=a.orthogonal()*(.34*cos(t*2.2))
 if b.length()<.35: return
 s.canvas.draw_colored_polygon(PackedVector2Array([pos-a,pos+b,pos+a,pos-b]),tint)
 s.canvas.draw_line(pos-a,pos+a,Color(HAZE,.44*tint.a),.76,true)

static func flutter(s:Node2D,at:Vector2,t:float,tint:Color)->void:
 var x:=cos(t*3.)*32.
 var p:=at+Vector2(x,14.*sin(t*4.6)+4.*sin(t*11.))
 var wing:=Vector2(7.*absf(sin(t*19.))+1.2,-8.)
 s.shine(p,22.,Color(tint,.48*tint.a))
 for side:int in [-1,1]:
  var end:=p+Vector2(wing.x*side,wing.y)
  s.canvas.draw_colored_polygon(PackedVector2Array([p,end,end+Vector2(0,6),p+Vector2(0,3)]),tint)


static func give(s:Node2D,body:WorldWeather.Body)->float:
 return WorldWeather.give(body,s.climate(),s.weather_strength)

static func rime(s:Node2D,color:Color)->Color:
 return WorldWeather.rime(color,s.climate(),s.weather_strength)

# El mundo usa la banda de piedra del shader. El mapa dibuja el atlas tal cual.
static func ornament(s:Node2D,dst:Rect2,src:Rect2,tone:Color)->void:
 if s.canvas==s and s.material!=null:
  src.position.x-=4.*PARTS.get_width()
  RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),dst,PARTS.get_rid(),src,tone,false,false)
 else: s.canvas.draw_texture_rect_region(PARTS,dst,src,tone)

static func suspended(s:Node2D,top:Vector2,kind:int,h:float,phase:float,tone:Color,origin:=Vector2.ZERO,scale_by:=Vector2.ONE)->void:
 var wind:float=s.breeze()
 var t:float=s.clock
 var arm:float=74.+42.*sin(phase)
 var bob:float=give(s,WorldWeather.Body.METAL)*(.075*sin(t*sqrt(790./(arm+h*.48))+phase)+.032*sin(t*4.2+phase))-.055*wind
 var pendulum:=Vector2.DOWN.rotated(bob)
 var anchor:=top+pendulum*arm
 s.canvas.draw_line(top,anchor,INK,4.,true)
 s.canvas.draw_dashed_line(top,anchor,rime(s,Color("cca069")),1.4,5.,true)
 var src:Rect2=SPRITES[kind]
 var w:=h*src.size.x/src.size.y
 s.canvas.draw_set_transform(origin+anchor*scale_by,bob,scale_by)
 ornament(s,Rect2(-w*.5,-4,w,h),src,tone)
 s.canvas.draw_set_transform(origin,0.,scale_by)
 if kind==2:
  var tip:=anchor+pendulum*h*.87
  var end:=tip+Vector2.DOWN.rotated(bob+.18*give(s,WorldWeather.Body.CLOTH)*sin(t*3.3+phase)-.2*wind)*h*.39
  s.canvas.draw_line(tip,end,rime(s,Color("7e253d")),h*.037,true)
  s.diamond(end,h*.055,LIGHT)
 else:
  var core:=anchor+pendulum*h*.41
  s.shine(core,h*.89,Color(EMBER,.51+.11*sin(phase+t*8.)))
  s.shine(core,h*.3,Color(LIGHT,.57))

static func wheel(s:Node2D,foot:Vector2,phase:float,stars:bool)->void:
 var radius:=119. if stars else 139.
 var pivot:=foot-Vector2(0,radius)
 var t:float=s.clock
 s.canvas.draw_set_transform(pivot,phase+t*(.21 if stars else -.39))
 ornament(s,Rect2(-radius,-radius,2.*radius,2.*radius),SPRITES[5 if stars else 3],Color.WHITE)
 s.canvas.draw_set_transform(Vector2.ZERO)
 if stars:
  s.shine(pivot,radius,Color(ICE,.55))
  for j:int in 7:
   sparkle(s,pivot+Vector2.from_angle(j*TAU/7.+phase-t*.25)*radius,5.,LIGHT)
 else:
  for side:int in [-1,1]: s.canvas.draw_line(foot-Vector2(side*53,0),pivot,INK,19,true)
  s.canvas.draw_circle(pivot,13.,Color("b0805a"),true,-1,true)
  for j:int in 18:
   var age:=fposmod(t*1.72+j*.37,1.)
   var pos:=foot+Vector2(-age*78.-j*3.5,-(98.+j*3.)*age*(1.-age))
   s.canvas.draw_line(pos,pos+Vector2(2.,age*5.-3.),Color(ICE,1.-age),1.85,true)

# A seam of small festival pennants. Their top edges stay on the cable.
static func garland(s:Node2D,a:Vector2,b:Vector2,seed_value:float,tone:Color)->void:
 var wind:float=s.breeze()
 var loose:float=give(s,WorldWeather.Body.CLOTH)
 for j:int in range(1,10):
  var top:=a.lerp(b,j*.1)
  if top.x< -40. or top.x>1640.: continue
  var phase:float=seed_value+j*.82+s.clock*3.
  var lift:=sin(phase)+.27*sin(phase*2.7)
  var tip:=top+Vector2(7.*lift*minf(loose,2.4)-24.*wind*minf(1.,loose),49.+6.*sin(j)-3.*absf(lift))
  var hem:=(b-a).normalized()*17.
  var mid:=top.lerp(tip,.54)+Vector2(4.*cos(phase)*minf(loose,2.4),0)
  var shade:Color=rime(s,[Color("932f42"),Color("e8b867"),Color("394579")][j%3])*tone
  var cloth:=PackedVector2Array([top-hem,top+hem,mid+hem*.48,tip,mid-hem*.48])
  s.canvas.draw_colored_polygon(cloth,shade)
  s.canvas.draw_colored_polygon(PackedVector2Array([top-hem,top,mid,tip,mid-hem*.48]),Color("160e304f"))
  s.canvas.draw_polyline(cloth,INK,1.55,true)
  s.diamond(mid-Vector2(0,6),4.,LIGHT)

# Bend strips of the painted wildflowers and the torn banners, with fixed roots or crossbar.
static func ripple(s:Node2D,tex:Texture2D,src:Rect2,rect:Rect2,tone:Color,phase:float,banner:bool)->void:
 var wind:float=s.breeze()
 var time:float=s.clock
 var loose:float=give(s,WorldWeather.Body.CLOTH if banner else WorldWeather.Body.LEAF)
 var left:=rect.position
 var right:=Vector2(rect.size.x,0)
 var uv0:=src.position/tex.get_size()
 var uv_width:=Vector2(src.size.x/tex.get_width(),0)
 for j:int in range(1,13):
  var ratio:=j/12.
  var weight:=sin(PI*clampf((ratio-.14)/.76,0.,1.)) if banner else 1.-ratio
  var angle:=time*3.1+phase-ratio*5.7
  var bend:=weight*((sin(angle)+.35*sin(2.4*angle))*minf(loose,2.6)-wind*2.2*minf(1.,loose))
  var next:=rect.position+Vector2(bend*rect.size.x*.041,ratio*rect.size.y)
  var uv1:=uv0+Vector2(0,src.size.y/(12.*tex.get_height()))
  var vertices:=PackedVector2Array([left,left+right,next+right,next])
  var uv:=PackedVector2Array([uv0,uv0+uv_width,uv1+uv_width,uv1])
  s.canvas.draw_colored_polygon(vertices,tone*(1.+.075*weight*cos(angle)),uv,tex)
  left=next
  uv0=uv1

static func fixtures(s:Node2D,view:int,ground:float,tone:Color,shift:float,width:float)->void:
 var cam:float=s.game.cam.x-shift
 var phase:=float(view)*1.76
 var tavern:=view==28 or view in [32,33,34,35,36]
 var shrine:=view in [3,20,21,24,27,30]
 if view in [3,4,5,14,17,20,21,24,26,27,28,29,30] or view>=32:
  var pitch:=350. if tavern else 573.
  var offset:=cam*46.
  var first:=floori(offset/pitch)
  var low:float=109.+17.*cos(phase)
  for i:int in range(first-1,first+6):
   var x:=pitch*(i+.44)-offset
   if x< -pitch or x>1700.: continue
   if is_finite(width) and (x+offset<800. or x+offset>=800.+width*46.): continue
   var y:=low+42.*sin(i*2.7+phase)
   var end_y:=low+42.*sin((i+1)*2.7+phase)
   s.canvas.draw_line(Vector2(x,y),Vector2(x+pitch,end_y),Color("1a1624da"),4.,true)
   if view in [4,5,14,17,21]: garland(s,Vector2(x,y),Vector2(x+pitch,end_y),i+phase,tone)
   if x< -120: continue
   var kind:=1 if view in [20,21,36] else 2 if shrine and posmod(i,3)==0 else 0
   suspended(s,Vector2(x,y),kind,(148. if kind==2 else 98.)+18.*cos(i),i*1.41+phase,tone)
 if tavern or shrine or view in [15,26,29,37]:
  var x0:float=fposmod(-cam*69.+phase*142.,790.)
  for i:int in range(-1,3):
   var x:=x0+790*i
   if x< -200. or x>1800.: continue
   if is_finite(width) and (x+cam*69.<800. or x+cam*69.>=800.+width*69.): continue
   var base:=Vector2(x,ground-76.)
   s.box(Rect2(base-Vector2(65,0),Vector2(130,100)),Color("2b2132"))
   s.box(Rect2(base-Vector2(76,0),Vector2(152,12)),Color("64474a"),INK)
   s.box(Rect2(base-Vector2(76,0),Vector2(152,3)),Color("c89662"))
   candles(s,base+Vector2(0,2),1.18,phase+i*1.14)
 if view in [4,14,17,15,29,37]:
  var x:=fposmod(550.-cam*29.,1930.)-130.
  if not is_finite(width) or (x+cam*29.>=800. and x+cam*29.<800.+width*29.):
   wheel(s,Vector2(x,ground-52.),phase,view in [15,29,37])

static func nature(s:Node2D,view:int,ground:float,opacity:float=1.)->void:
 var t:float=s.clock
 var cam:float=s.game.cam.x
 var fauna:float=opacity*WorldWeather.level(WorldWeather.FAUNA,s.climate(),s.weather_strength)
 if fauna>.01 and view<24 and view!=19:
  var pale:bool=view in [2,7,9,10,16,22,23]
  var p:=Vector2(fposmod(t*74.+view*86.-cam*13.+550.,2140.)-100.,166.+42.*sin(t*.72+view))
  flock(s,p,t,13.,Color(Color("eae8ff") if pale else Color("171327"),.74*fauna),6)
 if fauna>.01 and view in [0,1,3,6,7,20,31]:
  var color:=ICE if view in [6,7,31] else Color("ffe189")
  for i:int in 6:
   var x:=fposmod(i*397.8+t*22.+view*37.-cam*67.,1780.)-90.
   flutter(s,Vector2(x,ground-124.+51.*sin(t+float(i))),t*.82+i*13.,Color(color,fauna))
 if view in [7,10,16,17,18,19,25,31]:
  for i:int in 32:
   var x:=fposmod(i*413.-cam*26.+t*7.,1650.)
   var y:float=ground-95.-fposmod(38.*t+i*127.,397.)
   var a:float=opacity*(.34+.3*cos(t*2.+i))
   if view in [7,16,17,18,19]:
    s.canvas.draw_arc(Vector2(x+8.*sin(t+i),y),2.+i%5,0,TAU,12,Color(ICE,a),1.,true)
   else: sparkle(s,Vector2(x,y),4.*a,ICE)
 if view in [2,7,9,19,24,25,30,31]:
  for i:int in 6:
   var x:=fposmod(t*(23.+i*5.)-cam*32.+i*813.,2390.)-395.
   s.canvas.draw_texture_rect(s.glow,Rect2(x-400.,ground-204.+62.*sin(i+t*.4),820.,165.),false,Color(Color("c9e6ff"),.227*opacity))

static func foreground(s:Node2D,view:int,opacity:float)->void:
 var t:float=s.clock
 var cam:float=s.game.cam.x
 var ash:=view in [13,22,23,26,30,37]
 var leaf:=view in [0,1,2,3,4,6,7,20,21,31,36]
 var snow:=view in [8,9,10,11]
 var sand:=view in [12,14,15]
 var col:=Color("ffa54c") if ash else Color("f4d893") if sand else Color("ecfaff") if snow else Color("ebc6ff") if view in [3,6,31] else Color("f56244") if view in [20,21,36] else Color("cbe682") if leaf else LIGHT
 if view==0: col=Color("ffbbd3")
 var wind:float=s.breeze()
 var amount:=46 if ash or leaf or snow else 23
 var litter:float=WorldWeather.level(WorldWeather.LITTER,s.climate(),s.weather_strength)*amount if leaf else float(amount)
 for i:int in amount:
  var seed_value:=i*21.91
  var depth:=fposmod(seed_value,.97)
  var h:=t*(.86+.44*depth)+seed_value
  var x:=fposmod(i*592.8-cam*(69.+depth*39.)+h*58.+wind*43.+46.*cos(h*1.9),1760.)-80.
  var y:=fposmod(i*839.7+h*(-103. if ash else 70. if leaf or snow else -21.)+23.*sin(h),822.)
  var pos:=Vector2(x,y)
  var a:float=opacity*smoothstep(0.,114.,y)*(1.-smoothstep(550.,810.,y))*(.45+.53*depth)*clampf(litter-i,0.,1.)
  if a<=.01: continue
  if leaf: falling_leaf(s,pos,3.8+depth*7.,h*1.9,Color(col,a))
  elif sand: s.canvas.draw_line(pos,pos+Vector2(22*depth,-3),Color(col,a*.67),1.,true)
  else:
   s.shine(pos,16.+depth*8.,Color(col,a*.54))
   if snow: s.canvas.draw_circle(pos,1.3+depth*2.,Color(col,a),true,-1,true)
   else: sparkle(s,pos,(1.7+depth*3.2)*absf(sin(h*2.)),Color(col,a))

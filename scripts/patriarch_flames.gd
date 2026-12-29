extends RefCounted

enum Clip { WAVE, CRESCENT, FIRE, BURST, ECLIPSE, SPEAR }
const ASH=preload("res://art/conceptos/Patriarca_Ascuas.png")
# Exclusivos del Patriarca. Nunca elegir estos dibujos por el ID genérico SIGIL.
const NIGHT=preload("res://art/conceptos/Magia_Eclipse.png")
const IRON=preload("res://art/conceptos/Magia_Hierro.png")
const CEL_U:=130.
const EMERALD:=Color("35efad")
const PHASES=preload("res://scripts/ember_forge.gd").PHASES
const ATLAS:=[
 preload("res://art/conceptos/Patriarca_Surco.png"),
 NIGHT,
 preload("res://art/conceptos/Patriarca_Fuego.png"),
 IRON,NIGHT,IRON]

# El reloj original conserva los tiempos de impacto. La tinta interpola
# entre celdas y sólo vuelve al primer dibujo en las secuencias cíclicas.
static func draw(c:Node2D,clip:int,frame:float,at:Vector2,size:Vector2,alpha:float,dir:float=1.,angle:float=0.)->void:
 if alpha<.01 or size.x<1. or size.y<1.: return
 var sheet:Texture2D=ATLAS[clip]
 var count:=4
 var period:int=8 if clip in [Clip.CRESCENT,Clip.SPEAR,Clip.BURST] else 16
 var looping:bool=clip in [Clip.WAVE,Clip.FIRE,Clip.CRESCENT]
 var local:float=frame-8. if clip==Clip.BURST else frame
 var steps:int=PHASES/period
 var tick:int=roundi(local*steps)
 tick=posmod(tick,PHASES) if looping else clampi(tick,0,PHASES-1)
 var idx:int=tick/steps
 if clip==Clip.ECLIPSE: idx=8+(idx>>1)
 if clip==Clip.BURST: idx+=8
 var extent:=sheet.get_size()
 var cell:=extent/count
 var start:=cell*Vector2(idx%count,floori(float(idx)/count))
 var end:=start+cell
 var pivot:=Vector2(.5,.5)
 if clip==Clip.WAVE or clip==Clip.FIRE or clip==Clip.SPEAR: pivot.y=.956
 var tag:=Vector2(CEL_U,2.*(PHASES*clip+tick)) if c.material!=null or c.use_parent_material else Vector2.ZERO
 var a:=tag+(start+Vector2.ONE*1.5)/extent
 var b:=tag+(end-Vector2.ONE*1.5)/extent
 var x:=Vector2.from_angle(angle)*size.x*dir
 var y:=Vector2.from_angle(angle+PI*.5)*size.y
 var o:=at-x*pivot.x-y*pivot.y
 var tint:=Color(Color.WHITE,alpha)
 if clip==Clip.ECLIPSE:
  # Desvanecer el borde de la corona antes del límite de su celda.
  var center:=a.lerp(b,.5)
  var points:=PackedVector2Array([at])
  var coords:=PackedVector2Array([center])
  var colors:=PackedColorArray([Color(Color.WHITE,alpha)])
  var ids:=PackedInt32Array()
  for i:int in range(32):
   var ray:=Vector2.from_angle(i*TAU/32.)
   for r:float in [.34,.49]:
    points.append(at+(x*ray.x+y*ray.y)*r)
    coords.append(center+(b-a)*ray*r)
    colors.append(Color(Color.WHITE,alpha if r<.4 else 0.))
   var j:=1+i*2
   var next:=1+((i+1)%32)*2
   ids.append_array(PackedInt32Array([0,j,next,j,j+1,next,next,j+1,next+1]))
  RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),ids,points,colors,coords,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())
  return
 if clip==Clip.FIRE:
  var edge:=a.lerp(b,.21)
  var top:=PackedVector2Array([o,o+x,o+x+y*.21,o+y*.21])
  var clear:=Color(tint,0.)
  c.draw_polygon(top,PackedColorArray([clear,clear,tint,tint]),PackedVector2Array([a,Vector2(b.x,a.y),Vector2(b.x,edge.y),Vector2(a.x,edge.y)]),sheet)
  o+=y*.21
  y*=.79
  a.y=edge.y
 c.draw_polygon(PackedVector2Array([o,o+x,o+x+y,o+y]),PackedColorArray([tint]),PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),sheet)

# Las variantes usan las celdas dibujadas a 24 fps con la tinta del rival.
# La punta del hierro y la base de las llamas quedan fijas entre dibujos.
static func cel(c:Node2D,clip:int,at:Vector2,size:Vector2,seconds:float,ink:Color,side:float=1.,angle:float=0.)->void:
 if ink.a<.01 or size.x<1. or size.y<1.: return
 var frame:int=maxi(0,floori(seconds*24.))
 var pivot:=Vector2(.5,.956)
 var channel:=2
 match clip:
  Clip.WAVE:
   pivot=Vector2(.94,.94)
   channel=3
   frame%=16
  Clip.SPEAR:
   frame=mini(frame,7)
   channel=1
  Clip.BURST:
   if frame>=8: return
   frame+=8
  Clip.CRESCENT:
   pivot=Vector2(.5,.5)
   frame%=8
  _: frame%=16
 var sheet:Texture2D=ATLAS[clip]
 var pad:=Vector2.ONE*1.5/sheet.get_size()
 var uv:=Vector2(frame%4,frame>>2)*.25
 # Canales 4–7 reservados para la magia del pico, incluida su disipación.
 if ink.r==EMERALD.r and ink.g==EMERALD.g and ink.b==EMERALD.b: channel+=4
 if c.material!=null or c.use_parent_material: uv+=Vector2(128.,channel*256.)
 var a:=uv+pad
 var b:=uv+Vector2.ONE*.25-pad
 var x:=Vector2.from_angle(angle)*size.x*side
 var y:=Vector2.DOWN.rotated(angle)*size.y
 var o:=at-x*pivot.x-y*pivot.y
 c.draw_polygon(PackedVector2Array([o,o+x,o+x+y,o+y]),PackedColorArray([ink]),PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),sheet)

static func fire(c:Node2D,at:Vector2,size:Vector2,seconds:float,a:float,d:float=1.,angle:float=0.)->void:
 draw(c,Clip.FIRE,seconds*24.,at,size,a,d,angle)

static func burst(c:Node2D,at:Vector2,scale:float,time:float,a:float)->void:
 if time<0. or time>=1.: return
 draw(c,Clip.BURST,8.+time*8.,at,Vector2.ONE*scale*(1.-smoothstep(.76,1.,time)),a)

static func cinders(c:Node2D,at:Vector2,scale:float,t:float,a:float,dir:float=0.)->void:
 if t<0. or t>=1.: return
 var uv:=Rect2(1042,1054,52,61)
 var tag:=Vector2(134.,0.) if c.material!=null or c.use_parent_material else Vector2.ZERO
 var start:=tag+uv.position/ASH.get_size()
 var end:=tag+uv.end/ASH.get_size()
 var coords:=PackedVector2Array([start,Vector2(end.x,start.y),end,Vector2(start.x,end.y)])
 for i:int in range(11):
  var age:=clampf((t-.038*(i%4))*(1.12+.09*(i%4)),0.,1.)
  if age<=0. or age>=1.: continue
  var v:=Vector2(cos(i*2.4)*1.14+dir,-(.77+1.91*absf(sin(i*7.7))))
  var p:=at+scale*(age*v+Vector2(0,age*age*1.72))
  if p.y>at.y: continue
  var x:=Vector2.from_angle(i*4.+age*7.)*scale*(.03+.013*(i%4))*(1.-age*.64)
  var y:=x.orthogonal()*1.37
  c.draw_polygon(PackedVector2Array([p-x-y,p+x-y,p+x+y,p-x+y]),PackedColorArray([Color(Color.WHITE,a*sin(PI*age))]),coords,ASH)

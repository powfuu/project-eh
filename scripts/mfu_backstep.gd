extends RefCounted

# Contorno interior de la pierna cercana en la primera celda de ambos retrocesos.
# Cada par indica la altura de corte y el límite antes de la pierna del fondo.
const EDGE: Array[Vector2] = [
 Vector2(260,209),Vector2(268,213),Vector2(280,216),Vector2(295,219),Vector2(310,220),Vector2(325,221),Vector2(340,225),Vector2(345,226),Vector2(350,227),
 Vector2(355,225),Vector2(365,218),Vector2(375,209),Vector2(385,201),
 Vector2(395,195),Vector2(400,192),Vector2(410,190),Vector2(440,185),
 Vector2(460,182),Vector2(475,186),Vector2(480,189),Vector2(494,193)]
const OUTER:Array[int]=[138,138,141,153,162,171,180,185,184,179,168,161,156,153,151,149,140,132,126,126,126]
const HIP:=Vector2(177,260)
const KNEE:=Vector2(209,349)
const LIFT:=20.
const THIGH_LENGTH:=96.
const SHIN_LENGTH:=124.
const ANKLE:=Vector2(152,458)
const HAND_X:Array[int]=[202,203,204,205,206,207,207,206,204,201,199,196,193,190,189,188,188,188,189,191,193,195,197,198,199,199,200,199,199,200,200,201]
const HIP_X:Array[int]=[141,142,143,144,144,145,145,145,144,144,143,142,142,141,141,142,142,143,144,145,145,146,146,146,146,145,144,143,142,141,141,141]
const HURT_HIP_X:Array[int]=[143,144,145,145,146,146,146,146,145,145,144,143,143,143,143,144,145,146,147,148,148,149,149,149,148,147,146,145,144,143,143,143]
const PIVOT:=Vector2(192,492)
var torso:=Transform2D.IDENTITY
var points:=PackedVector2Array()
var grid:=PackedVector2Array()
var uv:=PackedVector2Array()
var colors:=PackedColorArray()
var triangles:=PackedInt32Array()
var upper:=PackedVector2Array()
var upper_colors:=PackedColorArray()
var upper_points:=PackedVector2Array()
var upper_uv:=PackedVector2Array()
var upper_triangles:=PackedInt32Array([0,1,2,1,3,2,4,5,6,5,7,6,6,7,8,7,9,8,8,9,10,9,11,10])

func _init()->void:
 upper.resize(12)
 upper_colors.resize(upper.size())
 upper_points.resize(upper.size())
 upper_uv.resize(upper.size())
 for leg:int in 2:
  for edge:Vector2 in EDGE:
   var i:int=grid.size()
   if edge!=EDGE[0]:
    triangles.append_array(PackedInt32Array([i-2,i-1,i,i-1,i+1,i]))
   grid.append(Vector2(OUTER[(i>>1)%EDGE.size()],edge.x))
   grid.append(Vector2(edge.y,edge.x))
 points.resize(grid.size())
 colors.resize(grid.size())
 uv.resize(grid.size())
static func foot(phase:float,distance:float)->Vector2:
 # El pie plantado compensa exactamente el desplazamiento del cuerpo.
 var swing:float=clampf((phase-.46)/.54,0.,1.)
 var lift:float=sin(PI*swing)
 return Vector2(178.+distance*(phase-.23-smoothstep(0.,1.,swing)),461.-LIFT*lift*lift)

func sample(phase:float,distance:float,index:int,wounded:bool)->void:
 # Mantener las manos en la celda original por delante de las piernas.
 var hand:float=HAND_X[index] if not wounded else 223.+5.*sin(TAU*phase)
 upper[0]=Vector2.ZERO
 upper[1]=Vector2(384,0)
 upper[2]=Vector2(0,260)
 upper[3]=Vector2(384,260)
 upper[4]=Vector2(hand-2.,260)
 upper[5]=Vector2(270,260)
 var tip:float=298.-6.*sin(TAU*phase)
 upper[6]=Vector2(hand,tip-16.)
 upper[7]=Vector2(hand+39.,tip-16.)
 upper[8]=Vector2(hand+10.,tip-5.)
 upper[9]=Vector2(hand+28.,tip-5.)
 upper[10]=Vector2(hand+19.,tip)
 upper[11]=Vector2(hand+26.,tip)
 if wounded:
  upper[6]=Vector2(hand+8.,280)
  upper[7]=Vector2(270,280)
  upper[8]=Vector2(hand+10.,292)
  upper[9]=Vector2(270,292)
  upper[10]=Vector2(hand+12.,309)
  upper[11]=Vector2(270,309)
 for i:int in upper.size():
  upper_points[i]=upper[i]-PIVOT
 # El torso contrapesa la zancada alrededor de la cadera.
 var tilt:float=-.022*sin(TAU*phase)
 var center:Vector2=HIP-PIVOT
 torso=Transform2D(tilt,center-center.rotated(tilt)+Vector2(0,2.5*cos(2.*TAU*(phase-.1))))
 var inverse:Transform2D=torso.inverse()
 var hip:=Vector2((HURT_HIP_X[index] if wounded else HIP_X[index])-143,0.)
 for leg:int in 2:
  var t:float=fposmod(phase+.5*leg,1.)
  var contact:Vector2=foot(t,distance)
  var angle:float=-.17+.32*(461.-contact.y)/LIFT-tilt
  var ankle:Vector2=inverse*(contact-PIVOT)+PIVOT
  # Intersección de los arcos de muslo y tibia con la rodilla hacia delante.
  var reach:Vector2=ankle-(HIP+hip)
  var axis:Vector2=reach.normalized()
  var along:float=(reach.length_squared()+THIGH_LENGTH*THIGH_LENGTH-SHIN_LENGTH*SHIN_LENGTH)/(2.*reach.length())
  var knee:Vector2=HIP+hip+axis*along+axis.orthogonal()*sqrt(maxf(0.,THIGH_LENGTH*THIGH_LENGTH-along*along))
  var thigh_angle:float=(KNEE-HIP).angle_to(knee-HIP-hip)
  var shin_angle:float=(ANKLE-KNEE).angle_to(ankle-knee)
  var extension:Vector2=axis.orthogonal()*maxf(0.,thigh_angle-shin_angle)
  for j:int in EDGE.size()*2:
   var i:int=leg*EDGE.size()*2+j
   var p:Vector2=grid[i]
   var thigh:Vector2=HIP+hip+(p-HIP).rotated(thigh_angle)
   var shin:Vector2=ankle+(p-ANKLE).rotated(shin_angle)
   var sole:Vector2=ankle+(p-ANKLE).rotated(angle)
   # Conservar la curva de la pelvis hasta el arranque del muslo.
   var outer:bool=j%2==0
   var point:Vector2=(p+hip).lerp(thigh,smoothstep(276. if outer else 260.,324.,p.y))
   if outer and p.y<325.:
    var curve:float=smoothstep(260.,280.,p.y)*smoothstep(325.,280.,p.y)
    point+=Vector2(1.5,3.)*curve
   point=point.lerp(shin,smoothstep(324.,374.,p.y))
   # Al extender la pierna se abre el pliegue interior de la rodilla.
   if outer:
    point-=(extension*10.+axis.orthogonal()*2.)*smoothstep(20.,0.,absf(p.y-346.))
   point+=(extension*4.+axis.orthogonal()*2.)*smoothstep(46.,0.,absf(p.y-395.))
   points[i]=point.lerp(sole,smoothstep(423.,460.,p.y))-PIVOT

func draw(canvas:Node2D,legs:Texture2D,sheet:Texture2D,src:Rect2,tag:Vector2,tint:Color,shadow:bool=false)->void:
 var scale:Vector2=Vector2.ONE/sheet.get_size()
 for i:int in grid.size():
  uv[i]=Vector2(-2. if shadow else 140.,0.)+grid[i]*scale
  if not shadow:
   colors[i]=tint*Color(.88,.77,.71) if i<EDGE.size()*2 else tint
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,points,colors,uv,PackedInt32Array(),PackedFloat32Array(),legs.get_rid())
 for i:int in upper.size():
  upper_uv[i]=tag+(src.position+upper[i])*scale
  if not shadow: upper_colors[i]=tint
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),upper_triangles,upper_points,upper_colors,upper_uv,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())

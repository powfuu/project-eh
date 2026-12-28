extends RefCounted

const Body=preload("res://scripts/mfu_proportions.gd")
const Hair=preload("res://scripts/mfu_hair.gd")
# Muñeca y rodilla delanteras en las celdas de 512 px, a escala 3/8.
const SIT:Array[Vector4]=[
 Vector4(116,98,118,132),Vector4(124,97,125,132),Vector4(137,96,129,132),Vector4(151,91,130,132),
 Vector4(155,94,135,132),Vector4(156,98,137,132),Vector4(153,104,134,130),Vector4(146,109,130,129),
 Vector4(137,114,118,132),Vector4(127,118,108,133),Vector4(118,121,101,135),Vector4(110,123,93,136),
 Vector4(104,125,91,137),Vector4(101,126,88,138),Vector4(99,127,87,139),Vector4(99,127,87,139)
]
const RISE:Array[Vector4]=[
 Vector4(99,127,87,139),Vector4(100,127,87,139),Vector4(104,126,88,138),Vector4(112,123,92,137),
 Vector4(126,122,98,136),Vector4(140,119,108,135),Vector4(151,117,121,133),Vector4(162,113,133,131),
 Vector4(168,108,140,133),Vector4(164,105,141,136),Vector4(153,105,138,135),Vector4(136,102,131,133),
 Vector4(123,100,126,132),Vector4(115,98,121,132),Vector4(114,98,119,132),Vector4(116,98,118,132)
]

var grid:=PackedVector2Array()
var triangles:=PackedInt32Array()
var points:=PackedVector2Array()
var source:=PackedVector2Array()
var target:=PackedVector2Array()
var weight:float
var head_turn:float
var seated_weight:float

func _init()->void:
 var columns:Array=range(0,128,16)+range(128,304,4)+range(304,513,16)
 # Una sola malla mantiene el contacto entre el antebrazo y la rodilla.
 var rows:Array=range(0,304,16)+range(304,448,4)+range(448,513,16)
 for y:int in rows:
  for x:int in columns:
   var n:int=grid.size()
   grid.append(Vector2(x,y))
   if x>0 and y>0:
    var above:int=n-columns.size()
    triangles.append_array(PackedInt32Array([above-1,above,n-1,n-1,above,n]))
 points.resize(grid.size())

func _joints(pose:int,frame:int)->PackedVector2Array:
 var k:int=mini(frame,15)
 var hip:Vector4=Body.REST_HIPS[k] if pose==7 else Body.STAND_HIPS[k]
 var limb:Vector4=SIT[k] if pose==7 else RISE[k]
 var head:Vector3=Hair.HEAD[pose][frame]
 return PackedVector2Array([Vector2(head.x,head.y),Vector2(hip.x,hip.y+27.),
  Vector2(limb.x,limb.y)*(8./3.),Vector2(limb.z,limb.w)*(8./3.)])

func offset(p:Vector2)->Vector2:
 # Mantener rígido el rostro y dejar los apoyos en el suelo.
 var crown:Vector2=p-source[0]
 var rigid:Vector2=target[0]-source[0]
 var total:float=0.
 var shift:=Vector2.ZERO
 for i:int in source.size():
  var d:float=1.+p.distance_squared_to(source[i])/2304.
  var influence:float=1./(d*d)
  shift+=(target[i]-source[i])*influence
  total+=influence
 var face:Vector2=rigid*weight+crown.rotated(head_turn)-crown
 var motion:=face.lerp(shift*(weight/total),smoothstep(42.,105.,crown.length()))*(1.-smoothstep(389.,480.,p.y))
 if seated_weight>0. and p.x>124. and p.x<304. and p.y>308. and p.y<464.:
  # Dar grosor por arriba sin hundir el codo en el pecho.
  var arm:float=smoothstep(136.,172.,p.x)*(1.-smoothstep(211.,263.,p.x))
  var elbow:float=1.-smoothstep(0.,53.,absf(p.x-193.))
  var lift:float=1.-smoothstep(338.,360.,p.y)
  var flex:float=4.*elbow-5.5*lift
  motion.y+=seated_weight*arm*flex*smoothstep(308.,332.,p.y)*(1.-smoothstep(360.,386.,p.y))
  # Seguir el borde de la tibia sin arrastrar la rótula, la pantorrilla ni el pie.
  if p.y>372. and p.y<444.:
   var t:float=(p.y-372.)/72.
   var edge:float=lerpf(240.,301.,t)
   var band:float=1.-smoothstep(6.,24.,absf(p.x-edge))
   motion.x+=seated_weight*band*16.*t*(1.-t)
 return motion

func sample(pose:int,index:int,neighbor:int,amount:float,pivot:Vector2)->void:
 source=_joints(pose,index)
 target=_joints(pose,neighbor)
 weight=amount
 var frame:float=lerpf(index,neighbor,amount)
 seated_weight=smoothstep(13.,15.,frame) if pose==7 else 1.-smoothstep(0.,2.,frame)
 head_turn=deg_to_rad(Hair.HEAD[pose][neighbor].z-Hair.HEAD[pose][index].z)*amount
 for i:int in grid.size():
  points[i]=grid[i]-pivot+offset(grid[i])

func draw(canvas:Node2D,sheet:Texture2D,src:Rect2,tag:Vector2,colors:PackedColorArray)->void:
 var uv:=Transform2D(0.,Vector2.ONE/sheet.get_size(),0.,tag+src.position/sheet.get_size())
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,points,colors,uv*grid,PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())

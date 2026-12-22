extends RefCounted

const Layer=preload("res://scripts/rival_mesh.gd")

# Pivotes y contornos en píxeles de la celda de 310 × 367 del diablo.
# Ambas manos forman parte del mismo mango. El codo se resuelve después
# de mover la hoja para que ningún extremo pueda soltar la empuñadura.
class Arm:
 var upper:Layer.Part
 var lower:Layer.Part
 var grip:Vector2
 var length:float
 var reach:float
 var folded:float

 func _init(arm:Layer.Part,bracer:Layer.Part,hand:Vector2)->void:
  upper=arm
  lower=bracer
  grip=hand
  length=upper.pivot.distance_to(lower.pivot)
  reach=length+lower.pivot.distance_to(grip)-.003
  folded=absf(length-lower.pivot.distance_to(grip))+.012

 func fit(shoulder:Vector2,center:Vector2,offset:Vector2)->Vector2:
  var target:Vector2=shoulder-offset
  var distance:float=center.distance_to(target)
  # Frenar también al cerrar el codo. Al plegarse por completo, un
  # milímetro de desplazamiento podría invertir la dirección del brazo.
  var span:float=distance
  if distance>reach-.019:
   span=reach-.019+.019*tanh((distance-reach+.019)/.019)
  elif distance<folded+.023:
   span=folded+.023+.023*tanh((distance-folded-.023)/.023)
  return target+target.direction_to(center)*span

 func bend(mesh:Layer,shoulder:Vector2,hand:Vector2)->void:
  var axis:Vector2=hand-shoulder
  var span:float=maxf(.001,axis.length())
  var forearm:Vector2=grip-lower.pivot
  var cosine:float=(length*length+span*span-forearm.length_squared())/(2.*length*span)
  var elbow:Vector2=shoulder+axis.rotated(acos(clampf(cosine,-1.,1.)))*(length/span)
  mesh.pin(upper,shoulder,(lower.pivot-upper.pivot).angle_to(elbow-shoulder))
  mesh.pin(lower,elbow,forearm.angle_to(hand-elbow))

var front:Arm
var back:Arm
var plate:Layer.Part
var shaft:Layer.Part
var foreground:int
var belt:Layer.Part

static func point(mesh:Layer,x:float,y:float)->Vector2:
 return mesh.origin+Vector2(x,y)*mesh.size/mesh.cell.size

static func piece(mesh:Layer,coords:Array)->Layer.Part:
 var row:Array=[]
 for i:int in range(0,coords.size(),2):
  row.append(100.*coords[i]/mesh.cell.size.x)
  row.append(100.*coords[i+1]/mesh.cell.size.y)
 return mesh.part(row)

func build(mesh:Layer,raised:Rect2)->void:
 back=Arm.new(
  piece(mesh,[161,126, 137,114,169,102,181,137,172,159,182,174,166,193,142,182,137,152]),
  piece(mesh,[157,171, 146,150,166,150,186,175,207,206,207,224,175,236,141,199,139,177]),
  point(mesh,191,226))
 # En la postura elevada el faldón y el cinturón quedan libres del mango.
 var original:Rect2=mesh.cell
 var scale:Vector2=mesh.size/original.size
 mesh.cell=raised
 mesh.size=raised.size*scale
 mesh.origin-=Vector2(36,56)*scale
 belt=piece(mesh,[135,222, 113,180,158,177,200,215,181,233,200,242,183,259,178,307,168,325,162,315,144,357,134,349,135,326,105,347,130,304,137,266,118,260,84,269,72,284,39,295,49,280,26,275,78,239,101,220])
 mesh.origin+=Vector2(36,56)*scale
 mesh.cell=original
 mesh.size=original.size*scale
 foreground=mesh.indices.size()
 front=Arm.new(
  piece(mesh,[71,113, 24,134,40,113,48,93,76,88,103,114,97,135,80,148,66,153,65,165,48,177,29,180,15,170,14,145]),
  piece(mesh,[44,155, 16,143,34,132,55,139,72,151,78,180,90,211,85,235,54,232,42,207,23,200,11,166]),
  point(mesh,79,229))
 plate=piece(mesh,[77,96, 20,98,41,71,41,53,95,36,134,62,138,111,113,118,97,115,91,100,77,93,55,96,39,112])
 shaft=piece(mesh,[135,228, 0,212,29,212,36,222,55,222,61,213,76,205,88,205,100,219,171,218,180,211,198,206,210,212,222,219,231,207,221,186,197,176,197,154,310,149,310,300,178,300,185,253,211,245,219,232,211,232,205,245,180,248,169,237,103,239,96,247,64,249,55,240,32,241,26,252,0,254])

func pose(mesh:Layer,skin:PackedVector2Array,stroke:Vector4,angles:Vector4,tuck:float)->void:
 var near:Vector2=mesh.anchor(skin,front.upper.pivot)
 var far:Vector2=mesh.anchor(skin,back.upper.pivot)
 var slope:float=(back.upper.pivot-front.upper.pivot).angle_to(far-near)
 var origin:Vector2=(near+far)*.5
 var resting:Vector2=shaft.pose*shaft.pivot
 var lever:Vector2=resting-origin
 var direction:float=stroke.dot(Vector4(-2.87,-1.54,-.07,.63))-deg_to_rad(angles.y)
 var rotation:float=shaft.pose.get_rotation()+stroke.dot(Vector4(-.61,.02,-.18,.31))-deg_to_rad(angles.z)
 var center:Vector2=origin+lever.rotated(direction)*(1.-.14*stroke.x)
 # El extremo inferior del filo nunca debe atravesar la línea de apoyo.
 # Al cruzar de perfil el mango se orienta hacia el espectador y
 # deja espacio entre el puño del fondo y su propio hombro.
 var view:Transform2D=Transform2D.IDENTITY
 if tuck>0.: view=Layer.shaft_view(back.grip-front.grip,.35*tuck)
 var tip:Vector2=view*(point(mesh,256,290)-shaft.pivot)
 center.y=minf(center.y,-tip.rotated(rotation).y)
 var first:Vector2=(view*(front.grip-shaft.pivot)).rotated(rotation)
 var second:Vector2=(view*(back.grip-shaft.pivot)).rotated(rotation)
 for i:int in range(3):
  center=front.fit(near,center,first)
  center=back.fit(far,center,second)
 mesh.pin_shaft(shaft,center,rotation,view)
 back.bend(mesh,far,center+second)
 front.bend(mesh,near,center+first)
 mesh.pin(plate,mesh.anchor(skin,plate.pivot),slope+.19*front.upper.pose.get_rotation())
 mesh.pin(belt,mesh.anchor(skin,belt.pivot),belt.pose.get_rotation()+.49*slope)

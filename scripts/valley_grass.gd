extends RefCounted

# Nervaduras de ValleCalzada.png, de la raíz a la punta (x, y, semiancho).
# Cada hoja conserva su propia pincelada y gira por delante del terreno intacto.
const BLADES: Array[Array] = [
 [Vector3(462,799,4),Vector3(456,771,6),Vector3(446,746,7),Vector3(431,728,5),Vector3(412,715,3),Vector3(385,701,0)],
 [Vector3(462,774,3),Vector3(465,750,5),Vector3(465,730,5),Vector3(463,715,4),Vector3(462,701,2),Vector3(457,692,0)],
 [Vector3(450,810,3),Vector3(445,795,4),Vector3(433,778,5),Vector3(418,767,4),Vector3(401,762,2),Vector3(378,758,0)],
 [Vector3(471,781,4),Vector3(480,761,6),Vector3(485,748,4),Vector3(490,737,3),Vector3(493,726,2),Vector3(493,719,0)],
 [Vector3(941,713,3),Vector3(951,699,3),Vector3(957,689,2.4),Vector3(963,678,2),Vector3(971,670,1.6),Vector3(980,663,0)],
 [Vector3(943,712,3),Vector3(955,705,3.8),Vector3(963,695,3),Vector3(971,686,2),Vector3(975,682,1.15),Vector3(981,679,0)],
 [Vector3(228,631,2),Vector3(229,622,2.4),Vector3(231,613,2),Vector3(234,604,1.4),Vector3(237,597,.85),Vector3(241,591,0)],
 [Vector3(1630,761,2),Vector3(1635,753,3.1),Vector3(1642,746,3.3),Vector3(1647,742,2.3),Vector3(1654,739,1.5),Vector3(1662,737,0)]
]

# Centro en el dibujo, altura de la mata a escala de juego e incidencia del sol.
const BANK: Array[Vector4] = [
 Vector4(24,667,53,.13), Vector4(68,638,32,.08), Vector4(92,762,63,.38),
 Vector4(131,724,46,.65), Vector4(160,700,54,.96), Vector4(186,690,33,.88),
 Vector4(204,670,47,.70), Vector4(246,639,29,.45), Vector4(302,661,39,.22),
 Vector4(348,624,28,.06), Vector4(390,678,37,.21), Vector4(429,651,43,.07),
 Vector4(472,760,70,.19), Vector4(511,764,47,.42), Vector4(538,729,43,.67),
 Vector4(570,742,64,.85), Vector4(611,718,56,.79), Vector4(655,674,51,.55),
 Vector4(701,638,36,.57), Vector4(746,685,36,.13), Vector4(800,644,38,.09),
 Vector4(845,746,39,.35), Vector4(892,763,64,.81), Vector4(928,720,54,.91),
 Vector4(972,702,49,.68), Vector4(1016,680,51,.4), Vector4(1069,657,36,.5),
 Vector4(1106,680,58,.68), Vector4(1147,643,35,.49), Vector4(1183,707,61,.19),
 Vector4(1238,646,40,.09), Vector4(1288,633,26,.17), Vector4(1334,676,42,.35),
 Vector4(1383,655,44,.38), Vector4(1434,735,67,.08), Vector4(1467,650,40,.09),
 Vector4(1513,681,48,.15), Vector4(1565,789,52,.52), Vector4(1611,763,48,.77),
 Vector4(1644,784,72,.99), Vector4(1684,772,55,.75), Vector4(1726,730,58,.37),
 Vector4(1743,636,32,.18), Vector4(1794,677,54,.09)
]
const METRE: float = 84.
const CYCLE: int = 74
var strips: Array[ArrayMesh] = []

# Se construye una vez para el ciclo completo de la calzada, incluidos los retornos.
func _init(road: Texture2D, tag: Vector2, phase: Callable) -> void:
 var rng: RandomNumberGenerator = RandomNumberGenerator.new()
 rng.seed = 7381
 var size: Vector2 = road.get_size()
 for i: int in CYCLE:
  var left: float = phase.call(i) * size.x
  var right: float = phase.call(i+1) * size.x
  var strip: Strip = Strip.new()
  for bank: Vector4 in BANK:
   var along: float = inverse_lerp(left,right,bank.x)
   if along < 0. or along >= 1.: continue
   var root: Vector2 = Vector2((i+along)*METRE,116.+(bank.y-size.y*.71)*.775)
   strip.clump(root,bank.z,bank.w,rng,tag,size)
  # Hierba corta del borde lejano, interrumpida por claros de musgo.
  for j: int in rng.randi_range(2,4):
   var at: float = rng.randf()
   var x: float = lerpf(left,right,at)
   var sun: bool = (x>265. and x<410.) or (x>640. and x<800.) or (x>1490. and x<1660.)
   var root: Vector2 = Vector2((i+at)*METRE,rng.randf_range(-86.,-72.))
   var height: float = rng.randf_range(13.,29.) if sun else rng.randf_range(9.,19.)
   strip.clump(root,height,.86 if sun else .46,rng,tag,size)
  strips.append(strip.mesh())

func draw(stage: Node2D, road: Texture2D, start: float, length: float) -> void:
 var middle: int = floori(stage.game.cam.x-start)
 var first: int = maxi(0,middle-13)
 var end: int = mini(int(length),middle+14)
 if end <= first: return
 var a: Vector2 = stage.pos(start+first,0.)
 for i: int in range(first,end):
  var b: Vector2 = stage.pos(start+i+1.,0.)
  var step: Vector2 = b-a
  var index: int = i % strips.size()
  var transform: Transform2D = Transform2D(step/METRE,Vector2.DOWN,a-step*index)
  var cover: float = smoothstep(0.,2.,i+.5)*smoothstep(0.,5.,length-i-.5)
  stage.draw_mesh(strips[index],road,transform,Color(Color.WHITE,cover))
  a = b

class Strip:
 var points: PackedVector2Array
 var uv: PackedVector2Array
 var shades: PackedColorArray
 var indices: PackedInt32Array

 func clump(root: Vector2, height: float, sun: float, rng: RandomNumberGenerator, tag: Vector2, size: Vector2) -> void:
  var lean: float = rng.randf_range(-.47,.56)
  var count: int = rng.randi_range(4,9)
  for blade: int in count:
   var lit: bool = rng.randf() < sun*.74
   var shape: Array = BLADES[rng.randi_range(4,BLADES.size()-1) if lit else rng.randi_range(0,3)]
   var spread: float = rng.randf_range(-1.,1.)
   var origin: Vector2 = root+Vector2(spread*.22,rng.randf_range(-.11,.12))*height
   var reach: float = height*rng.randf_range(.62,1.15)*(1.-absf(spread)*.28)
   var axis: float = lean+spread*.68
   var light: float = rng.randf_range(.82,1.)*(.55+.45*sun if lit else 1.)
   leaf(shape,origin,reach,axis,light,rng.randf_range(.76,1.25),tag,size)

 func leaf(shape: Array, root: Vector2, reach: float, angle: float, light: float, breadth: float, tag: Vector2, size: Vector2) -> void:
  var base: Vector2 = Vector2(shape[0].x,shape[0].y)
  var axis: Vector2 = Vector2(shape[-1].x,shape[-1].y)-base
  var turn: float = axis.angle_to(Vector2.UP)+angle
  var scale: float = reach/axis.length()
  for j: int in shape.size():
   var stroke: Vector3 = shape[j]
   var center: Vector2 = Vector2(stroke.x,stroke.y)
   var tangent: Vector3 = shape[mini(j+1,shape.size()-1)]-shape[maxi(j-1,0)]
   var normal: Vector2 = Vector2(-tangent.y,tangent.x).normalized()
   var width: float = minf(stroke.z*scale*breadth,reach*.079)
   var across: Vector2 = normal.rotated(turn)
   var arm: Vector2 = (center-base).rotated(turn)*scale
   # Un píxel de cobertura en los bordes, sin halo en las puntas.
   for k: int in 4:
    var side: float = -1. if k<2 else 1.
    var rim: bool = k==0 or k==3
    var radius: float = width+.55 if rim else maxf(.01,width-.45)
    var delta: Vector2 = arm+across*side*radius
    var alpha: float = 0. if rim else smoothstep(0.,1.5,j)*minf(1.,width*2.)
    points.append(root+delta)
    uv.append(tag+(center+normal*side*stroke.z*.76)/size)
    # El pliegue captura luz en un canto y se pierde junto a la raíz.
    var fold: float = 1.+side*.13*sin(PI*j/5.)
    shades.append(Color(.5+delta.x/200.,.5-delta.y/200.,light*(.54+.095*j)*fold,alpha))
    if j>0 and k>0:
     var index: int = points.size()-1
     indices.append(index-5)
     indices.append(index-4)
     indices.append(index-1)
     indices.append(index-1)
     indices.append(index-4)
     indices.append(index)

 func mesh() -> ArrayMesh:
  var data: Array = []
  data.resize(Mesh.ARRAY_MAX)
  data[Mesh.ARRAY_VERTEX] = points
  data[Mesh.ARRAY_TEX_UV] = uv
  data[Mesh.ARRAY_COLOR] = shades
  data[Mesh.ARRAY_INDEX] = indices
  var result: ArrayMesh = ArrayMesh.new()
  result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
  return result

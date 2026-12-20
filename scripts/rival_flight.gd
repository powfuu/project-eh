extends "res://scripts/rival_mesh.gd"

# Hombro y silueta del ala. La raíz queda debajo del cabello y la coraza.
const PROFILES:={
 23:[55,43, 0,34,35,24,56,30,58,43,53,53,44,63,38,77,28,89,13,99,0,100],
 5:[55,36, 0,0,62,0,62,9,51,10,49,19,51,28,60,35,54,37,48,41,38,53,28,55,26,60,0,65],
 19:[49,27, 0,0,54,0,54,11,48,19,49,26,42,33,37,44,32,51,29,69,23,78,21,96,0,96]}
const TALONS:={
 5:[[40,71, 16,100,21,86,30,79,33,70,42,66,47,71,44,78,36,82,44,100],
    [56,78, 46,100,46,87,52,79,53,75,60,76,60,82,63,92,59,96,55,100]],
 19:[[62,69, 54,100,58,87,58,72,62,65,67,68,67,82,75,96,75,100]]}
# Muñeca y dirección del pliegue hacia el hueco entre rémiges.
const FOLD:={5:Vector4(43,20,33,50),19:Vector4(36,24,30,55),23:Vector4(33,59,39,81)}
const BACK:={
 5:[62,0,62,9,51,10,49,19,49,28,51,32,49,37,44,41,38,53,28,55,26,60,0,65],
 19:[54,0,54,11,45,19,42,26,39,33,37,44,32,51,29,69,23,78,21,96,0,96]}
var cloak:=false
var pivot:Vector2
var wrist:Vector2
var split:int
var flex:float
var sweep:float
var count:int
var angle:float
var knees:=PackedVector2Array()
var ends:=PackedInt32Array()
var ink:=PackedColorArray()

func _init(id:int,src:Rect2,foot:Vector2,height:float,tex:Texture2D,cols:int,rows:int)->void:
 super(src,foot,height,tex,cols,rows)
 var row:Array=PROFILES[id]
 pivot=local(Vector2(row[0],row[1]))
 cloak=id==23
 sweep=.19 if cloak else (.69 if id==5 else .50)
 var path:=PackedVector2Array()
 for i:int in range(2,row.size(),2): path.append(Vector2(row[i],row[i+1]))
 var fold:Vector4=FOLD[id]
 var center:=Vector2(fold.x,fold.y)
 wrist=local(center)
 var edge:Vector2=(Vector2(fold.z,fold.w)-center).normalized()
 for layer:int in range(1 if cloak else 2):
  # Solape en la base de las plumas. Cada sección conserva su dibujo
  # al cerrarse, incluso cuando la mano invierte el sentido de la batida.
  section(path,center,edge,1.)
  if layer==0: split=points.size()
  section(path,center,edge,-1.)
  if layer==0: count=points.size()
 if not cloak:
  var back:Array=BACK[id]
  path.clear()
  for i:int in range(0,back.size(),2): path.append(Vector2(back[i],back[i+1]))
 if path[-1].y<100.: path.append(Vector2(0,100))
 for leg:Array in TALONS.get(id,[]):
  knees.append(local(Vector2(leg[0],leg[1])))
  var boot:=PackedVector2Array()
  for i:int in range(2,leg.size(),2):
   var point:=Vector2(leg[i],leg[i+1])
   boot.append(point)
   # Las escamas y las rodilleras se superponen a la pata plegada.
   var seam:float=1.-smoothstep(3.,11.,point.y-leg[1])
   path.append(point+Vector2.DOWN*seam*5.)
  polygon(boot)
  ends.append(points.size())
 path.append_array(PackedVector2Array([Vector2(100,100),Vector2(100,0)]))
 if cloak: path.append(Vector2.ZERO)
 cut_body(path,Rect2(0,0,76,100))
 ink.resize(points.size())

func section(path:PackedVector2Array,center:Vector2,edge:Vector2,side:float)->void:
 var normal:Vector2=edge.orthogonal()*side
 var clip:=PackedVector2Array([center-edge*150.+normal*150.,center+edge*150.+normal*150.,
  center+edge*150.-normal*8.,center-normal*6.,center-edge*150.-normal*8.])
 for piece:PackedVector2Array in Geometry2D.intersect_polygons(path,clip): polygon(piece)

func update(skin:PackedVector2Array,stroke:float,lag:float,weight:float)->void:
 active=true
 follow(skin)
 var root:Vector2=anchor(skin,pivot)
 var base:float=(anchor(skin,pivot+Vector2(.08,0))-root).angle()
 angle=base+sweep*(.53*weight+.47*stroke if cloak else stroke)
 flex=(lag-stroke)*(.21 if cloak else .38)
 for layer:int in range(1 if cloak else 2):
  var far:bool=not cloak and layer==0
  var turn:float=angle+(.16*weight+.081*lag if far else 0.)
  var hinge:Vector2=root+(wrist-pivot).rotated(turn)
  var fold:float=flex*(.82 if far else 1.)
  var offset:int=count*layer
  for i:int in range(offset,offset+split):
   posed[i]=root+(points[i]-pivot).rotated(turn)
  for i:int in range(offset+split,offset+count):
   posed[i]=hinge+(points[i]-wrist).rotated(turn+fold)
 var start:int=count if cloak else 2*count
 for i:int in range(knees.size()):
  var knee:Vector2=knees[i]
  var curl:float=(.42-.21*i)*weight-.135*lag
  var at:Vector2=anchor(skin,knee)
  for j:int in range(start,ends[i]): posed[j]=at+(points[j]-knee).rotated(curl+base)
  start=ends[i]

func palette(tint:Color)->PackedColorArray:
 ink.fill(tint)
 if not cloak:
  for i:int in range(count): ink[i]=tint.darkened(.41)
 return ink

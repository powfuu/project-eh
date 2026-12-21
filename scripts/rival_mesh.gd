extends RefCounted

# Malla del dibujo de reposo recortada una sola vez. Las piezas móviles
# y la silueta que las tapa comparten atlas, pivote y proyección de sombra.
var points:=PackedVector2Array()
var posed:=PackedVector2Array()
var uv:=PackedVector2Array()
var floor_uv:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()
var bindings:=PackedVector3Array()
var origin:Vector2
var size:Vector2
var cell:Rect2
var texture_size:Vector2
var grid_size:Vector2i
var body_start:int
var clipped_start:int
var active:=false

# Apéndice rígido del atlas, con el pivote expresado en % de su celda.
# Se puede enlazar a la pose de otra pieza sin deformar la ilustración.
class Part:
 var pivot:Vector2
 var start:int
 var end:int
 var pose:=Transform2D.IDENTITY

func part(row:Array)->Part:
 var limb:=Part.new()
 limb.pivot=local(Vector2(row[0],row[1]))
 limb.start=points.size()
 var path:=PackedVector2Array()
 for i:int in range(2,row.size(),2): path.append(Vector2(row[i],row[i+1]))
 polygon(path)
 limb.end=points.size()
 return limb

func pin(limb:Part,at:Vector2,turn:float)->void:
 limb.pose=Transform2D(turn,at-limb.pivot.rotated(turn))
 for i:int in range(limb.start,limb.end): posed[i]=limb.pose*points[i]

func local(p:Vector2)->Vector2:
 return origin+p*size*.01

func vertex(p:Vector2)->void:
 var st:Vector2=(cell.position+p*cell.size*.01)/texture_size
 points.append(local(p))
 uv.append(st+Vector2(6,0))
 floor_uv.append(st-Vector2(2,0))
 colors.append(Color(0,p.x*.01,p.y*.01,0))

func polygon(path:PackedVector2Array)->void:
 var start:int=points.size()
 for i:int in Geometry2D.triangulate_polygon(path): indices.append(start+i)
 for p:Vector2 in path: vertex(p)

func _init(src:Rect2,pivot:Vector2,height:float,tex:Texture2D,cols:int,rows:int)->void:
 origin=-pivot/height
 size=src.size/height
 cell=src
 texture_size=tex.get_size()
 grid_size=Vector2i(cols,rows)

func cut_body(hem:PackedVector2Array,region:Rect2)->void:
 var cols:int=grid_size.x
 var rows:int=grid_size.y
 body_start=points.size()
 # Cortar una sola vez. Las caras conservan la misma interpolación UV
 # de la malla original a ambos lados de los límites de la rodillera.
 var grid:=Vector2(100./cols,100./rows)
 for j:int in range(rows+1):
  for i:int in range(cols+1): vertex(Vector2(i,j)*grid)
 clipped_start=points.size()
 for j:int in range(rows):
  for i:int in range(cols):
   var a:=Vector2(i,j)*grid
   var b:=a+grid
   var quad:=PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)])
   var pieces:Array[PackedVector2Array]=[]
   var whole:bool=not region.intersects(Rect2(a,grid),true)
   if not whole: pieces=Geometry2D.intersect_polygons(quad,hem)
   if pieces.size()==1 and pieces[0].size()==4:
    whole=true
    for v:Vector2 in pieces[0]:
     if minf(absf(v.x-a.x),absf(v.x-b.x))>.001 or minf(absf(v.y-a.y),absf(v.y-b.y))>.001: whole=false
   if whole:
    var k:int=body_start+j*(cols+1)+i
    indices.append_array(PackedInt32Array([k,k+1,k+cols+2,k,k+cols+2,k+cols+1]))
    continue
   for piece:PackedVector2Array in pieces: polygon(piece)
   while bindings.size()<points.size()-clipped_start:
    var p:Vector2=(points[clipped_start+bindings.size()]-origin)/size*Vector2(cols,rows)-Vector2(i,j)
    bindings.append(Vector3(j*(cols+1)+i,p.x,p.y))
 posed=points.duplicate()

func follow(skin:PackedVector2Array)->void:
 var columns:int=grid_size.x
 for i:int in range(skin.size()): posed[body_start+i]=skin[i]
 for i:int in range(bindings.size()):
  var link:Vector3=bindings[i]
  var k:int=int(link.x)
  var p:Vector2=skin[k]+(skin[k+columns+2]-skin[k])*minf(link.y,link.z)
  p+=(skin[k+1]-skin[k])*maxf(0.,link.y-link.z)+(skin[k+columns+1]-skin[k])*maxf(0.,link.z-link.y)
  posed[clipped_start+i]=p

func anchor(skin:PackedVector2Array,point:Vector2)->Vector2:
 var columns:int=grid_size.x
 var f:Vector2=((point-origin)/size*Vector2(grid_size)).clamp(Vector2.ZERO,Vector2(grid_size)-.001*Vector2.ONE)
 var k:int=int(f.x)+int(f.y)*(columns+1)
 return skin[k].lerp(skin[k+1],fmod(f.x,1.)).lerp(skin[k+columns+1].lerp(skin[k+columns+2],fmod(f.x,1.)),fmod(f.y,1.))

extends RefCounted

# Lote de ceniza. Cada grano es un cuadrilátero con textura suavizada: el
# renderizador de compatibilidad no aplica MSAA a los polígonos 2D.
enum Shape {MOTE,FLAKE,HALO}

const CELL:=64
const SHAPES:=3
const CAPACITY:=4096

static var atlas:Texture2D
static var quads:=PackedInt32Array()

var vertices:=PackedVector2Array()
var colors:=PackedColorArray()
var uv:=PackedVector2Array()
var count:int=0

func _init()->void:
 if atlas==null: atlas=paint()
 if quads.is_empty():
  for i:int in range(CAPACITY):
   var j:int=i*4
   quads.append_array(PackedInt32Array([j,j+1,j+2,j,j+2,j+3]))
 vertices.resize(CAPACITY*4)
 colors.resize(CAPACITY*4)
 uv.resize(CAPACITY*4)

static func paint()->Texture2D:
 var image:=Image.create(CELL*SHAPES,CELL,false,Image.FORMAT_RGBA8)
 for y:int in range(CELL):
  for x:int in range(CELL):
   var p:=(Vector2(x,y)+Vector2(.5,.5))/(CELL*.5)-Vector2.ONE
   var r:float=p.length()
   var rim:float=1.-smoothstep(.72,.94,r)
   image.set_pixel(x,y,Color(1.,1.,1.,maxf(1.-smoothstep(.34,.62,r),.30*rim*rim)))
   # Lasca afilada en los dos extremos, a lo largo del eje X.
   var width:float=.78*(1.-p.x*p.x/.86)
   var flake:float=smoothstep(0.,.14,width-absf(p.y))
   image.set_pixel(x+CELL,y,Color(1.,1.,1.,flake))
   var halo:float=maxf(0.,exp(-4.6*r*r)-.0101)*(1.-smoothstep(.8,.98,r))
   image.set_pixel(x+CELL*2,y,Color(1.,1.,1.,halo))
 image.generate_mipmaps()
 return ImageTexture.create_from_image(image)

# axis es la mitad del largo y breadth la mitad del ancho, en píxeles del lienzo.
func add(p:Vector2,axis:Vector2,breadth:float,tint:Color,shape:Shape=Shape.MOTE)->void:
 if count>=CAPACITY or tint.a<.004: return
 var side:Vector2=axis.orthogonal().normalized()*breadth
 var j:int=count*4
 vertices[j]=p-axis-side
 vertices[j+1]=p+axis-side
 vertices[j+2]=p+axis+side
 vertices[j+3]=p-axis+side
 var left:float=float(shape)/SHAPES
 var right:float=float(shape+1)/SHAPES
 uv[j]=Vector2(left,0.)
 uv[j+1]=Vector2(right,0.)
 uv[j+2]=Vector2(right,1.)
 uv[j+3]=Vector2(left,1.)
 colors[j]=tint
 colors[j+1]=tint
 colors[j+2]=tint
 colors[j+3]=tint
 count+=1

func dot(p:Vector2,radius:float,tint:Color)->void:
 add(p,Vector2(radius,0.),radius,tint)

func halo(p:Vector2,radius:float,tint:Color)->void:
 add(p,Vector2(radius,0.),radius,tint,Shape.HALO)

# Emite el lote con la transformación activa del lienzo.
func flush(canvas:CanvasItem)->void:
 if count==0: return
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),quads.slice(0,count*6),
  vertices.slice(0,count*4),colors.slice(0,count*4),uv.slice(0,count*4),
  PackedInt32Array(),PackedFloat32Array(),atlas.get_rid())
 count=0

# Cada punto nace en el borde encendido de la silueta y se dispersa con el aire.
func cinders(points:PackedVector4Array,origin:Vector2,extent:Vector2,front:float,u:float,fire:Color,light:Color)->void:
 var fade:float=1.-smoothstep(.97,1.178,front)
 for i:int in points.size():
  var grain:Vector4=points[i]
  var elapsed:float=front-(grain.z+.65*(2.*grain.y-1.))
  if elapsed<0. or elapsed>.56: continue
  var base:Vector2=origin+Vector2(grain.x,grain.y)*extent
  var heat:float=(1.-smoothstep(.0,.11,elapsed))*fade
  if heat>.01: halo(base,u*(.065+.14*grain.w),Color(fire,.33*heat))
  for j:int in range(5):
   var seed:float=fposmod(grain.w+j*.618034,1.)
   var life:float=(elapsed-.013*j)/(.19+.31*seed)
   if life<=0. or life>=1.: continue
   var phase:float=i*2.4+j*4.2
   var drift:float=.38*sin(phase)+.23*sin(phase+life*6.)+.41*life
   var at:Vector2=base+Vector2(drift,-.52-1.55*seed)*life*u
   var alpha:float=fade*smoothstep(0.,.04,life)*(1.-smoothstep(.21,1.,life))
   var radius:float=u*(.006+.012*seed)
   var tint:Color=light.lerp(fire,smoothstep(.04,.74,life))
   if j==0: halo(at,radius*6.,Color(fire,alpha*.48))
   add(at,Vector2(drift,-1.)*radius*1.6,radius*.7,Color(tint,alpha),Shape.FLAKE)

func stone_chips(points:PackedVector4Array,origin:Vector2,extent:Vector2,t:float,u:float,ink:Color)->void:
 if t<=.08 or t>=1.: return
 var stride:int=maxi(1,points.size()/36)
 for i:int in range(0,points.size(),stride):
  var sample_point:Vector4=points[i]
  var uv_pos:Vector2=Vector2(sample_point.x,sample_point.y)
  var offset:Vector2=uv_pos-Vector2(.5,.46)
  var age:float=(t-.08-offset.length()*.77)/.46
  if age<=0. or age>=1.: continue
  var axis:Vector2=offset.normalized()
  var at:Vector2=origin+uv_pos*extent+(axis*.32+Vector2.DOWN*.23*age)*age*u
  var edge:Vector2=Vector2.from_angle(i+age*3.)*u*(.016+.023*sample_point.w)
  var alpha:float=sin(PI*age)*(1.-smoothstep(.88,1.,t))
  halo(at,u*.082,Color(ink,alpha*.36))
  add(at,edge,edge.length()*.61,Color(Color("d3d4d7").lerp(ink,age),alpha),Shape.FLAKE)

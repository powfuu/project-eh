extends RefCounted

const Atlas=preload("res://scripts/creator_front.gd")
const CUTS:=[8,9,1,0,3,2,6,5,3,5,0,7,3,7,3,0,1,6,5,2,3,5,1,6]
const AREA:=Rect2(-82.8,-81.2,165.6,211.6)
static var cache:Dictionary[int,Image]={}
static var source:Image

# El atlas incluye cara y pelo. Recortar por la primera transición a piel
# desde la coronilla para conservar el flequillo sobre la frente de MFU.
static func image(style:int,scale:float)->Image:
 var cut:int=4 if style in [9,18] else CUTS[style]
 if not cache.has(cut):
  if not source: source=Atlas.ATLAS.get_image()
  var eye:=Vector2i(Atlas.EYES[cut])
  var bounds:Vector4=Atlas.CELLS[cut]
  var layer:=Image.create_empty(360,460,false,Image.FORMAT_RGBA8)
  for x:int in range(int(bounds.x),int(bounds.z)):
   var dx:int=absi(x-eye.x)
   var opened:bool=false
   for y:int in range(int(bounds.y),int(bounds.w)):
    var dy:int=y-eye.y
    if dy < -220 or dy>=240: continue
    if (cut==5 and y>=760 and x<970) or (cut==6 and y>=1108 and x>125 and x<255) or (cut==9 and y<1130 and dx>70): continue
    var c:Color=source.get_pixel(x,y)
    if c.a<.01: continue
    var skin:bool=c.r-c.b>.085 and c.r>.35
    if skin and dy> -140: opened=true
    if skin or (opened and dx<68 and dy<96.-maxf(0.,dx-18.)*1.45): continue
    # La punta central termina por debajo del eje de los ojos.
    if dx<19 and dy>13.-dx*1.35: continue
    if dx>=19 and dx<66 and dy> -18.+absf(dx-42.)*.52 and dy<45.-absf(dx-42.): continue
    if dx>=66 and dx<84 and dy> -15 and dy<42 and c.r>c.g+.04: continue
    if dx>=19 and dy> -19 and dy<96:
     var temple:float=65.+9.*smoothstep(-19.,20.,dy)
     var cheek:float=temple-maxf(0.,dy-20.)*.52
     if cut in [1,7,9]: cheek+=10.*smoothstep(3.,29.,dy)
     c.a*=smoothstep(cheek-1.,cheek+1.,dx)
     if c.a==0.: continue
    if dy>=96 and dx<32: continue
    var v:float=clampf(c.g*1.35-.015,0.,1.)
    layer.set_pixel(x-eye.x+180,dy+220,Color(v,v,v,c.a))
  layer.fix_alpha_edges()
  cache[cut]=layer
 var result:Image=cache[cut].duplicate()
 if style in [7,13,16,17,18,19,22,23]: result.flip_x()
 if style in [10,13,21,23]:
  # Las ondas nacen detrás de las sienes y dejan libre el rostro.
  var waves:Image=image(6,3.)
  if style==23: waves.flip_x()
  for x:int in 360:
   var dx:int=absi(x-180)
   for y:int in 460:
    var strand:Color=waves.get_pixel(x,y)
    if strand.a==0.: continue
    var jaw:float=80.-52.*smoothstep(231.,313.,y)
    strand.a*=smoothstep(jaw-1.,jaw+1.,dx)*smoothstep(153.,156.,y-absf(dx-100.)*.8)
    if style==21 and x>180: strand.a=0.

    waves.set_pixel(x,y,strand)
  if style==10:
   var tips:Image=waves.get_region(Rect2i(0,225,360,235))
   tips.resize(360,144,Image.INTERPOLATE_CUBIC)
   waves.fill_rect(Rect2i(0,225,360,235),Color.TRANSPARENT)
   waves.blit_rect(tips,Rect2i(0,0,360,144),Vector2i(0,225))
  waves.blend_rect(result,Rect2i(0,0,360,460),Vector2i.ZERO)
  result=waves
 if style in [9,18]:
  var hair:Texture2D=preload("res://scripts/mfu_hair.gd").texture(style)
  # Conservar el lazo y la punta. La raíz queda bajo el recogido.
  var back:Image=hair.get_image().get_region(Rect2i(134,40,52,141))
  back.convert(Image.FORMAT_RGBA8)
  back.fix_alpha_edges()
  back.resize(112,304,Image.INTERPOLATE_CUBIC)
  var rear:=Image.create_empty(360,460,false,Image.FORMAT_RGBA8)
  for y:int in 304:
   var offset:int=roundi(62.-42.*smoothstep(0.,108.,y))
   for x:int in 112:
    var strand:Color=back.get_pixel(x,y)
    var edge:float=82.-.44*maxf(0.,y-66.)
    if y<115: strand.a*=1.-smoothstep(edge,edge+2.,x)
    rear.set_pixel(offset+x,144+y,strand)
  if style==9: rear.flip_x()
  rear.blend_rect(result,Rect2i(0,0,360,460),Vector2i.ZERO)
  result=rear
 if scale>=2. and style in [8,12,15,20,21]:
  var extension:Image=result.get_region(Rect2i(0,245,360,215))
  extension.resize(360,245 if style==8 else 305,Image.INTERPOLATE_CUBIC)
  var full:=Image.create_empty(360,245+extension.get_height(),false,Image.FORMAT_RGBA8)
  full.blit_rect(result,Rect2i(0,0,360,245),Vector2i.ZERO)
  full.blit_rect(extension,Rect2i(Vector2i.ZERO,extension.get_size()),Vector2i(0,245))
  result=full
 if scale<2.: result.resize(roundi(AREA.size.x*scale),roundi(AREA.size.y*scale),Image.INTERPOLATE_LANCZOS)
 return result

extends SceneTree

const SOURCE := "res://art/MFU/KATANA/"
const OUTPUT := "res://art/MFU/KatanaV13/"

func _initialize() -> void:
 DirAccess.make_dir_recursive_absolute(OUTPUT)
 for folder:String in ["EnParado-V10","Especiales","EnCarrera","Vaina-V11","Movimiento","Secuencia"]:
  var base:String=SOURCE+folder+"/"
  var file:String="MFU-Katana.json"
  if folder=="Movimiento": file="MFU-Movimiento.json"
  if folder=="Secuencia": file="MFU-Secuencia.json"
  var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(base+file))
  var sheets:Array=data if data is Array else data.get("sheets",data.get("pages",[]))
  for entry:Dictionary in sheets:
   if not pack(base,entry,folder=="Movimiento"):
    quit(1)
    return
 quit()

# Centro de la primera zona circular de piel, incluso con la hoja por encima.
func skull(img:Image) -> Vector2:
 for y:int in range(10,img.get_height()-10,2):
  for x:int in range(10,img.get_width()-10,2):
   var c:Color=img.get_pixel(x,y)
   if c.a<.9 or c.r<.88 or c.g<.72: continue
   var valid:bool=true
   for d:Vector2i in [Vector2i(0,-10),Vector2i(-9,0),Vector2i(9,0),Vector2i(0,9),Vector2i(-7,-7),Vector2i(7,-7)]:
    c=img.get_pixel(x+d.x,y+d.y)
    if c.a<.8 or c.r<.7 or c.g<.48:
     valid=false
     break
   if valid:
    var end:int=x
    while end<img.get_width()-1 and img.get_pixel(end,y).r>.72 and img.get_pixel(end,y).a>.8: end+=1
    return Vector2(x+clampf((end-x-12)*.5,0.,4.),y+2)
 return Vector2.ZERO

func pack(base:String,entry:Dictionary,movement:bool) -> bool:
 var name:String=entry.file.get_basename().trim_prefix("MFU-")
 var image:Image=Image.load_from_file(base+entry.file)
 if image==null: return false
 image.shrink_x2()
 image.shrink_x2()
 var cols:int=entry.columns
 var cell:Vector2i=image.get_size()/Vector2i(cols,entry.rows)
 var frames:Array[Image]=[]
 var rects:=PackedVector4Array()
 var offsets:=PackedVector2Array()
 var heads:=PackedVector2Array()
 var pos:=Vector2i(2,2)
 var bottom:int=0
 var width:int=0
 for i:int in int(entry.frames):
  var frame:Image=image.get_region(Rect2i(Vector2i(i%cols,floori(float(i)/cols))*cell,cell))
  var bounds:Rect2i=frame.get_used_rect()
  if not bounds.has_area(): return false
  frame=frame.get_region(bounds)
  if pos.x+bounds.size.x>2046: pos=Vector2i(2,bottom+4)
  rects.append(Vector4(pos.x,pos.y,bounds.size.x,bounds.size.y))
  frames.append(frame)
  var pivot:=Vector2(entry.get("anchor_x",656),entry.get("anchor_y",1424))*.25
  if movement: pivot=Vector2(32,0)
  if entry.has("displacement_x"):
   pivot+=Vector2(entry.displacement_x[i],entry.displacement_y[i])*.25
  offsets.append(Vector2(bounds.position)-pivot)
  if not movement:
   var head:Vector2=skull(frame)
   if head==Vector2.ZERO: print("Missing head ",name,i)
   heads.append(head+offsets[i])
  bottom=maxi(bottom,pos.y+bounds.size.y)
  pos.x+=bounds.size.x+4
  width=maxi(width,pos.x)
 var atlas:=Image.create_empty(width,bottom+2,false,Image.FORMAT_RGBA8)
 for i:int in frames.size():
  atlas.blit_rect(frames[i],Rect2i(Vector2i.ZERO,frames[i].get_size()),Vector2i(rects[i].x,rects[i].y))
 atlas.fix_alpha_edges()
 var texture:=ImageTexture.create_from_image(atlas)
 texture.set_meta("rects",rects)
 texture.set_meta("offsets",offsets)
 texture.set_meta("heads",heads)
 texture.set_meta("impact",PackedInt32Array(entry.get("impact_frames",[])))
 print(name," ",atlas.get_size())
 return ResourceSaver.save(texture,OUTPUT+name+".res",ResourceSaver.FLAG_COMPRESS)==OK

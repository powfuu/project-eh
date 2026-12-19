extends RefCounted

# Remove only the pale exterior connected to the margins of each tile.
# Keep enclosed highlights on the sword, eyes and armour.
static func prepare(source:Texture2D)->ImageTexture:
 var img:=source.get_image()
 img.clear_mipmaps()
 img.convert(Image.FORMAT_RGBA8)
 var data:=img.get_data()
 var width:=img.get_width()
 var queue:=PackedInt32Array()
 for i:int in range(6):
  var x0: int=i%3*512
  var y0: int=i/3*512
  for j:int in range(512):
   for edge:int in [0,1,510,511]:
    queue.append((y0+j)*width+x0+edge)
    queue.append((y0+edge)*width+x0+j)
 var cursor:=0
 while cursor<queue.size():
  var pixel:int=queue[cursor]
  cursor+=1
  var k:=pixel*4
  if data[k+3]==0: continue
  if mini(data[k],mini(data[k+1],data[k+2]))<213: continue
  data[k+3]=0
  if pixel>=width: queue.append(pixel-width)
  if pixel<width*1023: queue.append(pixel+width)
  if pixel%width>0: queue.append(pixel-1)
  if pixel%width<width-1: queue.append(pixel+1)
 img.set_data(width,1024,false,Image.FORMAT_RGBA8,data)
 img.fix_alpha_edges()
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)

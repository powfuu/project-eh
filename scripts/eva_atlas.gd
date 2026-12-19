extends RefCounted

# Remove only the pale exterior connected to the margins of each tile.
# Keep enclosed highlights on the sword, eyes and armour.
static func prepare(source:Texture2D,columns:int=3)->ImageTexture:
 var img:=source.get_image()
 img.clear_mipmaps()
 img.convert(Image.FORMAT_RGBA8)
 var data:=img.get_data()
 var width:=img.get_width()
 var queue:=PackedInt32Array()
 for row:int in range(2):
  for j:int in range(width):
   queue.append(row*512*width+j)
   queue.append((row*512+511)*width+j)
  if columns==3:
   for j:int in range(512):
    for edge:int in [0,1,510,511]:
     for col:int in range(3):
      queue.append((row*512+j)*width+col*512+edge)
      queue.append((row*512+edge)*width+col*512+j)
 var cursor:=0
 while cursor<queue.size():
  var pixel:int=queue[cursor]
  cursor+=1
  var k:=pixel*4
  if data[k+3]==0: continue
  if mini(data[k],mini(data[k+1],data[k+2]))<(195 if columns==4 else 213): continue
  data[k+3]=0
  if pixel>=width: queue.append(pixel-width)
  if pixel<width*1023: queue.append(pixel+width)
  if pixel%width>0: queue.append(pixel-1)
  if pixel%width<width-1: queue.append(pixel+1)
 # Remove the white matte at the outer edge without flooding blade highlights.
 var cleaned:PackedByteArray=data.duplicate()
 var offsets:PackedInt32Array=PackedInt32Array([-4,4,-width*4,width*4])
 for k:int in range(width*4,data.size()-width*4,4):
  if data[k+3]==0: continue
  for delta:int in offsets:
   if data[k+delta+3]!=0: continue
   var inward:int=k-delta
   if data[inward+3]>0:
    for channel:int in range(3):
     cleaned[k+channel]=mini(data[k+channel],data[inward+channel])
   cleaned[k+3]=roundi(data[k+3]*smoothstep(205.0,246.0,float(data[k+3])))
   break
 img.set_data(width,1024,false,Image.FORMAT_RGBA8,cleaned)
 img.fix_alpha_edges()
 return ImageTexture.create_from_image(img)

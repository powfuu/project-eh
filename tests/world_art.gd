extends SceneTree

const Art = preload("res://scripts/landscape.gd")
const Atlas = preload("res://scripts/territories.gd")
const Ink = preload("res://scripts/tinta.gdshader")

func _initialize() -> void:
 run.call_deferred()

func check_map() -> bool:
 var last:float = Art.road_phase(-2)
 for index:int in range(-1,14030):
  var u:float = Art.road_phase(index)
  assert(u>=0. and u<=1. and is_equal_approx(u,Art.road_phase(index+74)))
  var spacing:float = absf(u-last)
  assert(spacing>=1./21.-.00001 and spacing<=1./16.+.00001)
  last=u
 for index:int in [0,16,37,56,74]:
  assert(Art.road_phase(index) in [0.,1.])
 for area:int in Atlas.TERRAIN:
  var zone:Array=Atlas.zone(area)
  assert(zone[4]>=0 and zone[4]<4)
  assert(zone[5]>=-1 and zone[5]<6)
  for sector:int in 3:
   var view:int=Atlas.view(area,sector)
   assert(view>=0 and view<Art.VIEWS.size()*2)
   assert(Art.VIEWS[view/2].get_width()>0)
 for tag:Vector2 in [Art.TREE_TAG,Art.PROP_TAG]:
  assert(tag.x==Art.STONE_TAG.x and tag.y>Art.STONE_TAG.y+1.)
 assert(Art.TREE_TAG.y>Art.PROP_TAG.y+1.)
 for cell:Rect2 in Art.CUT:
  assert(Rect2(Vector2.ZERO,Art.SITES.get_size()).encloses(cell))
 return true

class Samples extends Node2D:
 var ramp:ImageTexture
 func _draw() -> void:
  var src:=Rect2(0,0,256,32)
  for row:int in 3:
   var tag:Vector2=[Art.STONE_TAG,Art.PROP_TAG,Art.TREE_TAG][row]
   draw_texture_rect_region(ramp,Rect2(0,row*32,256,32),Rect2(tag*ramp.get_size(),src.size),Color.WHITE,false,false)
  for i:int in 2:
   var tag:Vector2=Art.TREE_TAG if i else Art.PROP_TAG
   draw_texture_rect_region(ramp,Rect2(0,352+i*32,256,32),Rect2(tag*ramp.get_size(),src.size),Color.WHITE,false,false)
  for i:int in 2:
   var tag:Vector2=Art.ROAD_TAG if i else Vector2(0,-2)
   draw_texture_rect_region(ramp,Rect2(0,416+i*32,256,32),Rect2(tag*ramp.get_size(),src.size),Color.WHITE,false,false)
  var person:=Rect2(0,0,512,512)
  Art.outdoor(self,Art.PEOPLE,Rect2(0,96,128,128),person,Color.WHITE)
  person.position+=Art.STONE_TAG*Art.PEOPLE.get_size()
  draw_texture_rect_region(Art.PEOPLE,Rect2(128,96,128,128),person,Color.WHITE,false,false)
  for i:int in 2:
   Art.outdoor(self,Art.SITES,Rect2(i*128,224,128,128),Art.CUT[5],Color.WHITE,10 if i else 2)

func check_pixels(image:Image) -> bool:
 # Guía del bestiario: dos cortes de luz, tinta fría y material diferenciado.
 for row:int in [48,80]:
  var shadow:Color=image.get_pixel(40,row)
  var middle:Color=image.get_pixel(85,row)
  var light:Color=image.get_pixel(170,row)
  assert(shadow.b>shadow.r and middle.g>shadow.g and light.g>middle.g)
  var cut:float=image.get_pixel(74,row).g-image.get_pixel(59,row).g
  var flat:float=image.get_pixel(110,row).g-image.get_pixel(95,row).g
  assert(cut>2.*flat and cut>.08)
  var second:float=image.get_pixel(153,row).g-image.get_pixel(130,row).g
  assert(second>.14)
 for row:int in [432,464]:
  var transition:float=image.get_pixel(74,row).g-image.get_pixel(59,row).g
  var base:float=image.get_pixel(110,row).g-image.get_pixel(95,row).g
  assert(transition>base*1.5 and transition>.07)
  assert(image.get_pixel(170,row).a>.99)
 var leaf:Color=image.get_pixel(80,388)
 var stone:Color=image.get_pixel(80,356)
 assert(leaf.g>leaf.r and leaf!=stone)
 var visible:int=0
 var cloth:int=0
 for y:int in 128:
  for x:int in 128:
   var actor:Color=image.get_pixel(x,96+y)
   assert(actor==image.get_pixel(x+128,96+y))
   if actor.a>.9: visible+=1
   var warm:Color=image.get_pixel(x,224+y)
   var cold:Color=image.get_pixel(x+128,224+y)
   assert(warm.a==cold.a)
   if cold.b>warm.b+.03 and warm.r>cold.r+.03: cloth+=1
 assert(visible>500 and cloth>100)
 return true

func run() -> void:
 if not check_map():
  quit(1)
  return
 print("PASS 55 áreas, calzada y atlas")
 if DisplayServer.get_name()=="headless":
  quit()
  return
 var target:=SubViewport.new()
 target.size=Vector2i(256,480)
 target.transparent_bg=true
 target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(target)
 var sample:=Samples.new()
 var ink:=ShaderMaterial.new()
 ink.shader=Ink
 sample.material=ink
 var strip:=Image.create(256,32,false,Image.FORMAT_RGBA8)
 for x:int in 256:
  var v:float=x/255.
  strip.fill_rect(Rect2i(x,0,1,32),Color(v,v,v))
  strip.fill_rect(Rect2i(x,0,1,8),Color(v*.45,v,v*.55))
 sample.ramp=ImageTexture.create_from_image(strip)
 target.add_child(sample)
 await RenderingServer.frame_post_draw
 var passed:bool=check_pixels(target.get_texture().get_image())
 paused=true
 target.size=Vector2i(320,512)
 sample.queue_redraw()
 await RenderingServer.frame_post_draw
 var resized:Image=target.get_texture().get_image()
 paused=false
 passed=check_pixels(resized) and resized.get_size()==target.size and passed
 target.queue_free()
 await process_frame
 if passed: print("PASS sombreado, separación de materiales y aislamiento del viajero")
 quit(0 if passed else 1)

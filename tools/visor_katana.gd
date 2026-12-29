extends SceneTree

# Reproduce el montaje V13 y, después, la hoja continua del combo en espejo.
const PAGES:Array[Texture2D]=[
 preload("res://art/MFU/KatanaV13/Secuencia-01.res"),
 preload("res://art/MFU/KatanaV13/Secuencia-02.res"),
 preload("res://art/MFU/KatanaV13/Secuencia-03.res"),
 preload("res://art/MFU/KatanaV13/Combo.res")
]

class Reel extends Node2D:
 var elapsed:float=0.
 var frame:int=0

 func _process(delta:float)->void:
  elapsed+=delta
  var next:int=floori(elapsed*30.)%231
  if frame!=next:
   frame=next
   queue_redraw()

 func _draw()->void:
  var page:int=0 if frame<62 else (1 if frame<122 else (2 if frame<170 else 3))
  var i:int=frame-[0,62,122,170][page]
  var sheet:Texture2D=PAGES[page]
  var region:Vector4=sheet.get_meta("rects")[i]
  var offset:Vector2=sheet.get_meta("offsets")[i]
  var size:=Vector2(region.z,region.w)
  var center:Vector2=get_viewport_rect().size*.5
  draw_set_transform(center+Vector2(0,225),0.,Vector2(-2 if page==3 else 2,2))
  draw_texture_rect_region(sheet,Rect2(offset,size),Rect2(region.x,region.y,region.z,region.w))

func _initialize()->void:
 RenderingServer.set_default_clear_color(Color("32303b"))
 var reel:=Reel.new()
 reel.name="KatanaV13"
 root.add_child(reel)

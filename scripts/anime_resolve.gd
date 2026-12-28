extends Sprite2D

var target:SubViewport
var active:bool=false
var slow_time:float=0.
var warmup:float=.8
var limited:bool=false

func _ready()->void:
 top_level=true
 centered=false
 visible=false
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var resolve:ShaderMaterial=ShaderMaterial.new()
 resolve.shader=preload("res://scripts/resolve_anime.gdshader")
 material=resolve
 target=SubViewport.new()
 target.name="WorldSamples"
 target.world_2d=World2D.new()
 target.disable_3d=true
 target.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(target)
 texture=target.get_texture()
 get_viewport().size_changed.connect(_resize)
 _resize()

func _resize()->void:
 var viewport:Window=get_window()
 var pixels:Vector2i=viewport.size
 if pixels.x<=0 or pixels.y<=0: return
 target.size=Vector2i(mini(pixels.x,3840),mini(pixels.y,2160))*2
 var stretch:Transform2D=viewport.get_final_transform()
 target.global_canvas_transform=stretch.scaled(Vector2(2.,2.))
 transform=stretch.affine_inverse()*Transform2D.IDENTITY.scaled(Vector2(.5,.5))
 limited=pixels.x>3840 or pixels.y>2160
 warmup=.8
 slow_time=0.

func present(delta:float,playing:bool)->void:
 if active and not limited:
  if warmup>0.: warmup-=delta
  else:
   slow_time=maxf(0.,slow_time+(delta if delta>.018 else -delta*2.))
   limited=slow_time>1.5
 var enabled:bool=playing and not limited
 if enabled==active: return
 active=enabled
 visible=active
 target.render_target_update_mode=SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
 var stage:Node2D=get_parent() as Node2D
 # Mantener el árbol de entrada y las coordenadas del ratón en la ventana.
 RenderingServer.canvas_item_set_parent(stage.get_canvas_item(),target.world_2d.canvas if active else stage.get_canvas())

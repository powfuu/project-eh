extends RefCounted

const Motion=preload("res://scripts/ui_motion.gd")
const TITLE_PT:=29
const GOLD:=Color("e8d99d")
const STAMINA_GOLD:=Color("dbbf90")
const SILVER:=Color("b5b5b7")
const WHITE:=Color("f2f2f2")
const SHADOW:=Color(0,0,0,0.38)
var stroke:=GradientTexture1D.new()

var halo:=GradientTexture2D.new()
var escape_key:=StyleBoxFlat.new()

static func configure_text(window:Window)->void:
 var update:Callable=_update_text_sampling.bind(window)
 if not window.size_changed.is_connected(update):
  window.size_changed.connect(update)
 update.call()

static func _update_text_sampling(window:Window)->void:
 # Agrupar escalas para reutilizar los atlas de glifos al redimensionar.
 var scale:float=window.get_final_transform().get_scale().x
 var sampling:float=clampf(snappedf(scale*2.0,0.5),1.5,4.0)
 if window.oversampling_override!=sampling:
  window.oversampling_override=sampling

func _init()->void:
 var gradient:=Gradient.new()
 gradient.offsets=PackedFloat32Array([0.0,0.5,1.0])
 gradient.colors=PackedColorArray([Color(1,1,1,0),Color.WHITE,Color(1,1,1,0)])
 stroke.gradient=gradient
 var light:=Gradient.new()
 light.offsets=PackedFloat32Array([0.0,0.42,1.0])
 light.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.42),Color(1,1,1,0)])
 halo.gradient=light
 halo.width=256
 halo.height=96
 halo.fill=GradientTexture2D.FILL_RADIAL
 halo.fill_from=Vector2(0.5,0.5)
 halo.fill_to=Vector2(1.0,0.5)

func draw(canvas:CanvasItem,font:Font,motion:Motion,row:Rect2,label:String,selected:bool,pt:int,disabled:bool=false)->void:
 var amount:float=motion.weight(row.position,selected)
 var ink:Color=Color("777579") if disabled else SILVER.lerp(WHITE,amount)
 var width:float=minf(row.size.x,420.0)
 var gap:float=roundf(pt*0.9)
 var measured:float=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
 while pt>16 and measured>width-2.0*gap-12.0:
  pt-=1
  measured=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
 var center:Vector2=row.get_center()
 center.y-=2.0*amount
 draw_selection(canvas,center,row.get_center().y,width,measured,pt,amount)
 var at:=Vector2(row.position.x,center.y+roundf(pt*0.28))
 canvas.draw_string(font,at+Vector2.DOWN,label,HORIZONTAL_ALIGNMENT_CENTER,row.size.x,pt,SHADOW)
 canvas.draw_string(font,at,label,HORIZONTAL_ALIGNMENT_CENTER,row.size.x,pt,ink)

func draw_selection(canvas:CanvasItem,center:Vector2,baseline_y:float,width:float,measured:float,pt:int,amount:float)->void:
 var gap:float=roundf(pt*0.9)
 if amount>0.0:
  var offset:float=minf(width*0.5-5.0,measured*0.5+gap+9.0*(1.0-amount))
  var radius:float=pt/6.0
  for direction:int in [-1,1]:
   var c:=center+Vector2(direction*offset,0)
   var dx:=Vector2(radius*0.6,0)
   var dy:=Vector2(0,radius)
   canvas.draw_colored_polygon(PackedVector2Array([c-dy,c+dx,c+dy,c-dx]),Color(GOLD,amount))
  var span:float=width*lerpf(0.45,1.0,amount)
  var line:=Rect2(center.x-span*0.5,baseline_y+roundf(pt*0.93),span,1)
  canvas.draw_texture_rect(stroke,line,false,Color(GOLD,0.82*amount))

func draw_keycap(canvas:CanvasItem,center:Vector2,side:float)->void:
 var plate:=Rect2(center-Vector2.ONE*side*0.5,Vector2.ONE*side)
 if escape_key.border_width_bottom!=2:
  escape_key.bg_color=Color("090709ed")
  escape_key.border_color=Color("857b68")
  escape_key.set_border_width_all(1)
  escape_key.corner_detail=1
  escape_key.border_width_bottom=2
 if escape_key.corner_radius_top_left!=0:
  escape_key.set_corner_radius_all(0)
 canvas.draw_style_box(escape_key,plate)
 var edge:=Rect2(plate.position+Vector2(3,0),Vector2(plate.size.x-6,1))
 canvas.draw_texture_rect(stroke,edge,false,Color(GOLD,0.86))
 var face:=plate.grow(-2.0)
 draw_warmth(canvas,face.get_center(),face.size,0.10)
 edge.position.y=plate.end.y-3.0
 canvas.draw_texture_rect(stroke,edge,false,Color(STAMINA_GOLD,0.48))

func draw_back_hint(canvas:CanvasItem,font:Font,r:Rect2,label:String,pad_key:String)->void:
 var c:=r.position+Vector2(26,28)
 var ink:=Color("b5b5b7")
 if pad_key.is_empty():
  draw_keycap(canvas,c,34.0)
  canvas.draw_string(ThemeDB.fallback_font,c+Vector2(-17,5),TranslationServer.translate("Esc"),HORIZONTAL_ALIGNMENT_CENTER,34,14,WHITE)
 else:
  canvas.draw_circle(c,17,Color("090709a0"),true,-1,true)
  canvas.draw_arc(c,17,0,TAU,48,Color("857b68"),1,true)
  canvas.draw_string(ThemeDB.fallback_font,c+Vector2(-16,6),pad_key,HORIZONTAL_ALIGNMENT_CENTER,32,16,ink)
 canvas.draw_string(font,r.position+Vector2(55,35),label,HORIZONTAL_ALIGNMENT_LEFT,r.size.x-55,20,ink)

# El texto se transforma como una sola línea para conservar ligaduras y acentos.
func draw_title_text(canvas:CanvasItem,font:Font,center:Vector2,label:String,limit:float,ink:Color,amount:float,reveal:float,pt:int=TITLE_PT,prompt:bool=false)->void:
 var width:float=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
 var scale:float=minf(0.875+amount*0.125,(limit-70.0)/maxf(1.0,width))
 var stretch:=Vector2(scale*(1.0+0.12*(1.0-reveal)),scale)
 canvas.draw_set_transform(center,0,Vector2.ONE*scale if prompt else stretch)
 var baseline:=Vector2(-width*0.5,roundf(pt*0.28))
 if not prompt:
  canvas.draw_string(font,baseline+Vector2.DOWN*2,label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,Color(SHADOW,SHADOW.a*ink.a))
 canvas.draw_string(font,baseline,label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,ink)
 canvas.draw_set_transform(Vector2.ZERO)

func draw_warmth(canvas:CanvasItem,center:Vector2,extent:Vector2,alpha:float)->void:
 var tint:=STAMINA_GOLD
 canvas.draw_texture_rect(halo,Rect2(center-extent*0.5,extent),false,Color(tint,alpha))

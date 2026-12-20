extends Sprite2D

const Game=preload("res://scripts/game.gd")

const Lineage=preload("res://scripts/female_lineage.gd")
var tail:=Node2D.new()
var relief:=Sprite2D.new()
var relief_key:Array=[]

const PREVIEW_HEIGHT:float=600.0

const ATLAS:=preload("res://art/RostrosFrontales.png")
const EYES:=[Vector2(197,215),Vector2(544,215),Vector2(886,216),Vector2(190,562),Vector2(541,562),Vector2(894,562),Vector2(199,901),Vector2(549,913),Vector2(893,915),Vector2(191,1303),Vector2(544,1302)]
const CELLS:=[Vector4(10,9,355,332),Vector4(390,8,684,331),Vector4(732,0,1074,330),Vector4(40,375,338,721),Vector4(408,347,670,700),Vector4(748,345,1070,791),Vector4(12,725,361,1130),Vector4(384,720,699,1035),Vector4(783,757,1008,1025),Vector4(60,1121,320,1422),Vector4(410,1040,669,1425)]
var ink:=ShaderMaterial.new()
var last:Array=[]
var zoomed:=false
var fitted:=false
var direction:int=0
var profile:=Sprite2D.new()
var profile_ink:=ShaderMaterial.new()
# Paired temple anchors in portrait pixels, relative to the midpoint of the eyes.
const TEMPLES:=[Vector2(70,-89),Vector2(65,-83),Vector2(68,-85),Vector2(67,-88),
 Vector2(63,-83),Vector2(65,-84),Vector2(70,-91),Vector2(66,-82),
 Vector2(57,-76),Vector2(59,-80),Vector2(59,-77)]
var horns:Array[Sprite2D]=[Sprite2D.new(),Sprite2D.new()]

func _ready()->void:
 name="RetratoFrontal"
 texture=preload("res://art/TunicaFrontal.png")
 centered=false
 region_enabled=true
 ink.shader=preload("res://scripts/creator_front.gdshader")
 ink.set_shader_parameter("heads",ATLAS)
 material=ink
 profile.name="Perfil"
 profile.centered=false
 profile_ink.shader=preload("res://scripts/profile_join.gdshader")
 profile_ink.set_shader_parameter("undyed",preload("res://art/PerfilesAnime.png"))
 profile.material=profile_ink
 add_child(profile)
 relief.name="Linaje"
 relief.centered=false
 relief.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 add_child(relief)
 tail.name="Cola"
 tail.show_behind_parent=true
 tail.draw.connect(draw_tail)
 add_child(tail)
 for i:int in range(2):
  horns[i].name="Cuerno%d"%i
  add_child(horns[i])
 hide()

# Nonnegative values retain the original palette IDs. Negative values encode RGB24.
static func hair_color(palette:Array,index:int)->Color:
 if index<0: return Color.hex(((-index-1)<<8)|255)
 return Color(palette[index if index<palette.size() else 1])

func dye(hex:String,enabled:bool)->Color:
 return Color(Color(hex),float(enabled))

var profile_rect:Rect2

func draw_tail()->void:
 if not last.is_empty(): Lineage.tail(tail,Game.complexion(last),Color.WHITE)

func set_profile(layer:Array)->void:
 profile.texture=layer[0]
 profile_rect=layer[1]

static func figure_shape(a:Array)->Vector4:
 return Vector4([.04,0.,.07,.14][a[1]]+Lineage.BUILD[a[26]],(a[14]-61)*.002,(a[15]-37)*.002,(a[16]-58)*.002)

static func limbs_shape(a:Array)->Vector3:
 var muscle:float=Lineage.MUSCLE[a[26]]
 return Vector3((a[17]-50)*.005+muscle,(a[18]-52)*.0015+muscle*.35,(a[19]-37)*.002+muscle*.38)

func present(a:Array,zoom:bool,palette:Array,side:int=0,base_view:bool=false)->void:
 if not visible: show()
 if a==last and zoomed==zoom and direction==side and fitted==base_view: return
 fitted=base_view
 var garb:int=4 if base_view else a[Game.CLOTHING]
 var use_base:bool=fitted or garb<4
 ink.set_shader_parameter("fitted",use_base)
 direction=side
 profile.visible=side!=0
 texture=preload("res://art/TunicaLateral.png") if side!=0 else preload("res://art/TunicaFrontal.png")
 if use_base: texture=preload("res://art/BaseSaten.png")
 ink.set_shader_parameter("lateral_view",side!=0)
 last=a.duplicate()
 ink.set_shader_parameter("garb",garb)
 if garb<4: ink.set_shader_parameter("travel",preload("res://scripts/travel_clothes.gd").sheet(garb))
 zoomed=zoom
 var cut:int=a[4]
 var unit:float=.77 if zoom else (PREVIEW_HEIGHT*a[13]/175.0)/3120.
 var frame:=Rect2(730,10,810,990) if zoom else Rect2(560,10,1110,3300)
 var ratio:=texture.get_size()/Vector2(2222,3333)
 region_rect=Rect2(frame.position*ratio,frame.size*ratio)
 scale=Vector2.ONE*unit/ratio
 position=Vector2(350-(1145-frame.position.x)*unit,622-710*unit) if zoom else Vector2(350-585*unit,738-3290*unit)
 var eye_anchor:=Vector2(1145,466)
 ink.set_shader_parameter("eye_anchor",eye_anchor)
 var eye:Vector2=eye_anchor-frame.position
 if side!=0:
  # Match the frontal atlas scale (1.4) after the profile's .76 resampling.
  var density:float=1.4/.76
  var anchor:=eye_anchor+Vector2(109,2)
  var start:=anchor+(profile_rect.position-Vector2(464,174))*density
  profile.position=(start-frame.position)*ratio
  profile.scale=ratio*density*.5
  profile_ink.set_shader_parameter("portrait_rect",Vector4(start.x,start.y,profile_rect.size.x*density,profile_rect.size.y*density))
  profile_ink.set_shader_parameter("profile_eye",Vector2(preload("res://scripts/anime_profile.gd").EYES[cut]))
  profile_ink.set_shader_parameter("anchor",anchor)
  profile_ink.set_shader_parameter("fitted",use_base)
  if side<0:
   scale.x=-scale.x
   position.x=700.-position.x
 ink.set_shader_parameter("mark_right",a[35]==1)
 ink.set_shader_parameter("pigment",Color(hair_color(palette[23],a[23]),a[24]*.01 if a[9] else 0.))
 for i:int in range(2):
  var horn:=horns[i]
  horn.visible=side==0 and a[31]!=0 and not (a[26]==Lineage.DEMON and a[31]==1)
  var temple:Vector2=TEMPLES[cut]*1.4
  var sign_x:float=-1. if i==0 else 1.
  horn.position=(eye+Vector2(sign_x*temple.x,temple.y))*ratio
  horn.centered=false
  horn.offset=Vector2(-224 if i==0 else -88,-280)
  horn.scale=ratio*.81
  horn.flip_h=i==1
 tail.visible=a[26]==Lineage.DEMON and not zoom and not ink.get_shader_parameter("dialogue_view")
 if tail.visible:
  tail.position=(Vector2(1130,1620)-frame.position)*ratio
  tail.scale=ratio*1.72
  tail.queue_redraw()
 relief.visible=side==0 and (a[26]!=0 or a[30]!=0)
 if relief.visible:
  var key:=[cut,a[20],a[21],a.slice(26,32)]
  if key!=relief_key:
   var layer:=Lineage.render(a,false,2.)
   layer.fix_alpha_edges()
   layer.generate_mipmaps()
   relief.texture=ImageTexture.create_from_image(layer)
   relief_key=key
  relief.position=(eye-Lineage.ORIGIN*1.4)*ratio
  relief.scale=ratio*.7
 ink.set_shader_parameter("lineage",a[26])
 ink.set_shader_parameter("bones",Lineage.shape(a))
 ink.set_shader_parameter("close_view",zoom)
 ink.set_shader_parameter("eye_origin",EYES[cut])
 ink.set_shader_parameter("bounds",CELLS[cut])
 ink.set_shader_parameter("haircut",cut)
 ink.set_shader_parameter("hair",Color(hair_color(palette[5],a[5]),float(a[5]!=1)))
 ink.set_shader_parameter("iris",Color(hair_color(palette[7],a[7]),float(a[7]!=7)))
 ink.set_shader_parameter("brow",Color(hair_color(palette[5],a[12]),float(a[12]!=1)))
 ink.set_shader_parameter("complexion",Vector3(a[27]/255.,a[28]/209.,a[29]/171.))
 ink.set_shader_parameter("figure",figure_shape(a))
 ink.set_shader_parameter("limbs",limbs_shape(a))
 ink.set_shader_parameter("features",Vector2([0.,-.19,.18][a[6]],(a[21]-50)*.22))
 var roots:bool=a[34]==1
 ink.set_shader_parameter("roots",roots)
 var custom:bool=roots or a[33]<palette[5].size()
 ink.set_shader_parameter("streak",Color(hair_color(palette[5],a[33]),a[25]*.01) if custom else Color.TRANSPARENT)
 ink.set_shader_parameter("detail",Vector3(0. if custom else (a[25]-15)*.01,[0.,-.17,.22,0.][a[8]],.35 if a[8]==3 else 0.))

extends Sprite2D

const Game=preload("res://scripts/game.gd")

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
 profile.show_behind_parent=true
 add_child(profile)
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

func set_profile(layer:Array)->void:
 profile.texture=layer[0]
 profile_rect=layer[1]

static func figure_shape(a:Array)->Vector4:
 return Vector4([.04,0.,.07,.14][a[1]],(a[14]-61)*.002,(a[15]-37)*.002,(a[16]-58)*.002)

static func limbs_shape(a:Array)->Vector3:
 return Vector3((a[17]-50)*.005,(a[18]-52)*.0015,(a[19]-37)*.002)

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
  profile.position=(eye+Vector2(122,-28)+(profile_rect.position-Vector2(464,174))*1.84)*ratio
  profile.scale=ratio*.92
  if side<0:
   scale.x=-scale.x
   position.x=700.-position.x
 ink.set_shader_parameter("mark_right",a[35]==1)
 ink.set_shader_parameter("pigment",Color(hair_color(palette[23],a[23]),a[24]*.01 if a[9] else 0.))
 for i:int in range(2):
  var horn:=horns[i]
  horn.visible=side==0 and a[31]!=0
  var temple:Vector2=TEMPLES[cut]*1.4
  var sign_x:float=-1. if i==0 else 1.
  horn.position=(eye+Vector2(sign_x*temple.x,temple.y))*ratio
  horn.centered=false
  horn.offset=Vector2(-224 if i==0 else -88,-280)
  horn.scale=ratio*.81
  horn.flip_h=i==1
 # Upper rim displacement and taper in portrait atlas pixels.
 var ear:Vector3=[Vector3.ZERO,Vector3(32,23,1.4),Vector3(28,9,.78),
  Vector3(24,33,1.55),Vector3(49,31,1.7),Vector3(14,11,.85)][a[30]]
 ink.set_shader_parameter("ear_shape",ear)
 ink.set_shader_parameter("ear_reference",EYES[8])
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
 ink.set_shader_parameter("features",Vector4((a[22]-50)*.005,[0.,-.19,.18][a[6]],(a[20]-50)*.003,(a[21]-50)*.22))
 var roots:bool=a[34]==1
 ink.set_shader_parameter("roots",roots)
 var custom:bool=roots or a[33]<palette[5].size()
 ink.set_shader_parameter("streak",Color(hair_color(palette[5],a[33]),a[25]*.01) if custom else Color.TRANSPARENT)
 ink.set_shader_parameter("detail",Vector3(0. if custom else (a[25]-15)*.01,[0.,-.17,.22,0.][a[8]],.35 if a[8]==3 else 0.))

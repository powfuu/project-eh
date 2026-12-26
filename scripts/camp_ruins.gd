extends RefCounted

const STONE:Texture2D=preload("res://art/EOD-ALMA-Fogata.webp")
const WEATHERING:Shader=preload("res://scripts/camp_ruins.gdshader")
# Perfil izquierdo, derecho, altura de la fractura del brazo y vegetación.
const FORMS:Array[Vector4]=[
 Vector4(0,0,0,.24),Vector4(0,0,209,.07),Vector4(3,0,0,.13),
 Vector4(0,3,0,.48),Vector4(3,3,0,.06),Vector4(1,1,0,.93),
 Vector4(0,2,271,.32),Vector4(4,3,211,.25),Vector4(2,0,0,.68),
 Vector4(1,3,224,.13),Vector4(0,0,0,1.),Vector4(4,0,268,.85),
 Vector4(3,2,0,.98),Vector4(2,1,245,.17),Vector4(4,4,208,.64)]
# Altura de la primera superficie que queda tras perder cada ala.
const LEFT:Array[Array]=[
 [Vector2(0,0),Vector2(239,0)],
 [Vector2(0,205),Vector2(76,186),Vector2(108,150),Vector2(147,171),Vector2(184,103),Vector2(198,107),Vector2(201,72),Vector2(239,50)],
 [Vector2(0,357),Vector2(67,328),Vector2(81,272),Vector2(134,294),Vector2(178,181),Vector2(197,159),Vector2(201,72),Vector2(239,50)],
 [Vector2(0,507),Vector2(51,468),Vector2(83,416),Vector2(88,344),Vector2(117,330),Vector2(149,331),Vector2(189,297),Vector2(198,267),Vector2(202,194),Vector2(239,50)],
 [Vector2(0,506),Vector2(61,472),Vector2(100,449),Vector2(139,428),Vector2(170,381),Vector2(204,327),Vector2(239,50)]]
const RIGHT:Array[Array]=[
 [Vector2(299,0),Vector2(540,0)],
 [Vector2(299,0),Vector2(348,164),Vector2(370,135),Vector2(411,191),Vector2(446,174),Vector2(540,268)],
 [Vector2(299,0),Vector2(326,179),Vector2(360,209),Vector2(402,234),Vector2(431,288),Vector2(449,271),Vector2(471,397),Vector2(540,469)],
 [Vector2(299,0),Vector2(321,175),Vector2(342,189),Vector2(388,234),Vector2(406,244),Vector2(421,358),Vector2(449,446),Vector2(540,499)],
 [Vector2(299,0),Vector2(307,173),Vector2(335,213),Vector2(359,250),Vector2(382,265),Vector2(406,374),Vector2(453,463),Vector2(540,503)]]

var textures:Dictionary[int,Texture2D]={}
var profiles:Dictionary[int,PackedFloat32Array]={}

func texture(stage:Node2D,index:int)->Texture2D:
 if textures.has(index): return textures[index]
 var form:Vector4=FORMS[index]
 var line:=PackedVector2Array(LEFT[int(form.x)]+RIGHT[int(form.y)])
 var width:int=STONE.get_width()
 var heights:=Image.create(width,1,false,Image.FORMAT_RF)
 var surface:=PackedFloat32Array()
 var segment:int=1
 for i:int in width:
  var x:float=(i+.5)*540./width
  while line[segment].x<x: segment+=1
  var a:Vector2=line[segment-1]
  var b:Vector2=line[segment]
  var y:float=lerpf(a.y,b.y,inverse_lerp(a.x,b.x,x))
  if form.x>=3. and x>=199. and x<239.:
   y=lerpf(92.,54.,sqrt(clampf((x-199.)/38.,0.,1.)))
  if x>238. and x<300.: y=0.
  if y>0. and (x<193. or x>337.) and not (form.x==3. and x>84. and x<193.):
   y+=.56*absf(fposmod(x+index*7.,29.)-14.5)+.38*absf(fposmod(x,51.)-25.5)-9.
  surface.append(y*width/540.)
  heights.set_pixel(i,0,Color(y,0,0))
 profiles[index]=surface
 # Solo se compone una vez. La luz y las precipitaciones siguen en el pase de piedra.
 var view:=SubViewport.new()
 view.name="CampRuin%d"%index
 view.size=Vector2i(864,864)
 view.transparent_bg=true
 view.disable_3d=true
 view.render_target_update_mode=SubViewport.UPDATE_ONCE
 var relief:=Sprite2D.new()
 relief.name="Relief"
 relief.centered=false
 relief.texture=STONE
 relief.scale=Vector2(view.size)/STONE.get_size()
 var ink:=ShaderMaterial.new()
 ink.shader=WEATHERING
 ink.set_shader_parameter("profile",ImageTexture.create_from_image(heights))
 ink.set_shader_parameter("noise_field",stage.atmosphere.noise)
 ink.set_shader_parameter("form",form)
 ink.set_shader_parameter("variant",float(index))
 relief.material=ink
 view.add_child(relief)
 stage.add_child(view)
 textures[index]=view.get_texture()
 return textures[index]

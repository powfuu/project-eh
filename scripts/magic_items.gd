extends RefCounted

const ART=preload("res://art/conceptos/Magia_Reliquias.png")
const Forge=preload("res://scripts/ember_forge.gd")
# Libro, orbe, relicario de sangre, cetro lunar, báculo y vara de hueso.
const REGIONS:=[Rect2(10,65,444,454),Rect2(464,25,342,501),Rect2(857,9,382,518),
 Rect2(137,547,212,677),Rect2(523,533,235,691),Rect2(899,540,274,684)]
const FOCUS:=[Vector2(.51,.32),Vector2(.49,.54),Vector2(.49,.65),
 Vector2(.48,.11),Vector2(.47,.14),Vector2(.49,.2)]
const GLOW:=[Color("76ebff"),Color("c479ff"),Color("ff3144")]

static func origin(arm:int)->int:
 match arm:
  6: return 0
  10: return 1
  11: return 2
 return -1

static func draw(c:Node2D,item:int,box:Rect2,clock:float,tint:=Color.WHITE)->void:
 var src:Rect2=REGIONS[item]
 var fit:=box.size.abs()/src.size
 var size:=src.size*minf(fit.x,fit.y)
 var dst:=Rect2(box.get_center()-size*.5,size)
 var phase:=fposmod(clock*.89+.23*item,1.)
 if c.material!=null or c.use_parent_material:
  var tag:=Vector2(132.,2.*floorf(phase*Forge.PHASES))
  var a:=tag+src.position/ART.get_size()
  var b:=tag+src.end/ART.get_size()
  var quad:=PackedVector2Array([dst.position,Vector2(dst.end.x,dst.position.y),dst.end,Vector2(dst.position.x,dst.end.y)])
  c.draw_polygon(quad,PackedColorArray([tint]),PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),ART)
 else:
  c.draw_texture_rect_region(ART,dst,src,tint)
 var center:Vector2=dst.position+size*FOCUS[item]
 var h:=size.y*(.23 if item>=3 else .51)
 var ink:Color=GLOW[item%3]*tint
 # Volver por los dibujos interiores mantiene la llama anclada al foco.
 var flame:float=.58-.31*cos(TAU*phase)
 Forge.play(c,Forge.Spell.SPIRIT,center-Vector2(0,h*.32),Vector2(.79,1.)*h,flame,.78*tint.a,1.,ink)

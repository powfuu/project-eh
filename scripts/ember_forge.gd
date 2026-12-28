extends RefCounted

# Dos secuencias de ocho dibujos por hoja. El surco ocupa la hoja entera.
enum Spell { COMET, ICE, SPIRIT, SURF }
const RUBY:=Color("ff303f")
# U=128 reserva la tinta de hechizos. V codifica el gesto y 128 fases.
const CEL_U:=128.
const PHASES:=128
const FROST=preload("res://art/conceptos/Magia_Hielo.png")
const SOUL=preload("res://art/conceptos/Magia_Alma.png")
const SHEETS:=[FROST,FROST,SOUL,SOUL]
const FIRST:=[0,8,0,8]

static func play(c:Node2D,spell:int,center:Vector2,size:Vector2,phase:float,alpha:float,dir:float=1.,ink:Color=Color.WHITE,angle:float=0.)->void:
 if alpha<.01 or size.x<.5 or size.y<.5: return
 var tex:Texture2D=SHEETS[spell]
 var painted:bool=c.material!=null or c.use_parent_material
 var tick:int=roundi(clampf(phase,0.,1.)*(PHASES-1))
 var pos:float=tick*7./(PHASES-1)
 var idx:=floori(pos)
 var blend:float=0. if painted else smoothstep(.2,.8,pos-idx)
 var x:=Vector2.from_angle(angle)*size.x*.5*dir
 var y:=Vector2.from_angle(angle+PI*.5)*size.y*.5
 var tag:=Vector2(CEL_U,2.*(PHASES*spell+tick)) if painted else Vector2.ZERO
 var quad:=PackedVector2Array([center-x-y,center+x-y,center+x+y,center-x+y])
 for j:int in range(2):
  var weight:=blend if j else 1.-blend
  if weight<.005: continue
  var frame:int=FIRST[spell]+idx+j
  var extent:=tex.get_size()*.25
  var source:=Rect2(Vector2(frame%4,frame>>2)*extent,extent).grow(-1.5)
  var a:=tag+source.position/tex.get_size()
  var b:=tag+source.end/tex.get_size()
  var uv:=PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)])
  c.draw_polygon(quad,PackedColorArray([Color(ink,alpha*sqrt(weight))]),uv,tex)

# La punta está al 93 % del ancho y al 77 % del alto. Reflejar en X
# mantiene la cresta hacia arriba también al disparar hacia la izquierda.
static func comet(c:Node2D,tip:Vector2,axis:Vector2,size:Vector2,t:float,alpha:float,ink:Color)->void:
 var dir:float=-1. if axis.x<0. else 1.
 var angle:float=(axis*dir).angle()
 var center:=tip-Vector2(dir*size.x*.43,size.y*.27).rotated(angle)
 play(c,Spell.COMET,center,size,t,alpha,dir,ink,angle)

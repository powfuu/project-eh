extends RefCounted

const Land = preload("res://scripts/landscape.gd")
const Motion = preload("res://scripts/world_motion.gd")
const Weather = preload("res://scripts/world_weather.gd")
const SANCTUARY: Texture2D = preload(Land.SHRINE_PATH)
const BROKEN_CART: Texture2D = preload("res://art/mundo/CarroRotoPoniente.png")
enum { FLOWERS, THORNS, COLUMNS, MEMORIAL, STANDARD, LAMP, CHAPEL, BELFRY, CART, OAK, SNAG }

# Metros desde el comienzo de cada camino, pieza y altura en metros.
# El oeste comparte las coordenadas del Refugio.
const WEST: Array[Vector3] = [
 Vector3(-82,THORNS,.44), Vector3(-74,CART,1.65), Vector3(-73.6,FLOWERS,.41),
 Vector3(-64,LAMP,1.14), Vector3(-53,BELFRY,3.42), Vector3(-52.12,THORNS,.42),
 Vector3(-38.5,STANDARD,2.18), Vector3(-31,FLOWERS,.39), Vector3(-26,THORNS,.4)
]
const VALLEY: Array[Vector3] = [
 # Acueducto. El santuario ocupa el claro entre el cerezo y el primer alma.
 Vector3(16,FLOWERS,.39), Vector3(35.5,CHAPEL,2.14), Vector3(36.16,FLOWERS,.43),
 Vector3(54,THORNS,.45), Vector3(79,LAMP,1.18),
 Vector3(98.02,FLOWERS,.37),
 # Prado del vigía. El estandarte queda a un lado de la copa.
 Vector3(115,THORNS,.42), Vector3(134,STANDARD,2.16), Vector3(134.55,THORNS,.38),
 Vector3(174,FLOWERS,.43), Vector3(189,LAMP,1.09), Vector3(214,THORNS,.51),
 # Puente del Alba. Dejar libre el tablero y señalar el acceso con luz.
 Vector3(222,FLOWERS,.34), Vector3(237,LAMP,1.26), Vector3(268,THORNS,.42),
 Vector3(288,MEMORIAL,1.72), Vector3(288.73,FLOWERS,.41)
]
const LINDE: Array[Vector3] = [
 # Túmulo verde
 Vector3(17,THORNS,.95), Vector3(28,MEMORIAL,3.6), Vector3(29.5,FLOWERS,.85),
 Vector3(43,LAMP,1.7), Vector3(65,STANDARD,3.25), Vector3(77,THORNS,.82),
 Vector3(97,COLUMNS,4.6), Vector3(109,FLOWERS,.74),
 # Coto de lobos
 Vector3(146,THORNS,1.16), Vector3(167,LAMP,1.45), Vector3(181,FLOWERS,.78),
 Vector3(190,STANDARD,2.6), Vector3(217,THORNS,.77),
 Vector3(232,COLUMNS,3.1), Vector3(247,FLOWERS,.66), Vector3(264,LAMP,1.14),
 # Roble partido
 Vector3(282,MEMORIAL,2.64), Vector3(283.5,THORNS,.88), Vector3(298,FLOWERS,.83),
 Vector3(312,STANDARD,2.78), Vector3(337,THORNS,.85), Vector3(361,COLUMNS,4.35),
 Vector3(378,LAMP,1.55), Vector3(389,FLOWERS,.92)
]
# Espacios entre grupos para que se vean el bosque pintado y las bifurcaciones.
const LINDE_TREES: Array[Vector3] = [
 Vector3(15,OAK,7.8), Vector3(40,SNAG,4.4), Vector3(48,OAK,6.1),
 Vector3(74,OAK,9.3), Vector3(104,SNAG,6.2), Vector3(129,OAK,8.2),
 Vector3(145,SNAG,4.7), Vector3(176,OAK,7.8), Vector3(184,OAK,4.1),
 Vector3(214,SNAG,7.2), Vector3(238,OAK,8.6), Vector3(267,SNAG,5.6),
 Vector3(290,OAK,5.2), Vector3(306,SNAG,9.1), Vector3(333,OAK,8.2),
 Vector3(345,SNAG,4.1), Vector3(375,OAK,9.4), Vector3(392,SNAG,6.2)
]

# Filtrar solo las piezas pequeñas. Los atlas compartidos conservan su importación.
static var details: Dictionary[int, Texture2D] = {}

static func _static_init() -> void:
 if DisplayServer.get_name()=="headless": return
 var relics: Image = Land.RELICS.get_image()
 _detail(FLOWERS,relics,Land.PROPS[0])
 _detail(THORNS,relics,Land.PROPS[1])
 _detail(STANDARD,relics,Land.PROPS[4])
 _detail(CHAPEL,SANCTUARY.get_image(),Land.SHRINE_CELLS[3])
 _detail(CART,BROKEN_CART.get_image(),Rect2(10,44,732,396))
 _detail(MEMORIAL,Land.RUINS.get_image(),Rect2(514,2,508,508))

static func _detail(kind: int, atlas: Image, region: Rect2) -> void:
 if not atlas or atlas.is_empty(): return
 if atlas.is_compressed() and atlas.decompress()!=OK: return
 var piece: Image = atlas.get_region(Rect2i(region))
 if piece.generate_mipmaps()==OK:
  details[kind]=ImageTexture.create_from_image(piece)

static func lantern(s: Node2D, foot: Vector2, height: float, tone: Color) -> void:
 var dark: float = 1.-smoothstep(.2,.82,tone.get_luminance())
 Land.valley_object(s,0,foot,height,tone.darkened(.42-.15*dark))
 var core := foot-Vector2(0,height*.635)
 s.shine(core,height*.096,Color(Land.SUN,.035+.55*dark))
 if dark>.01:
  s.shine(core,height*.39,Color(Land.SUN,.145*dark))

static func draw(s: Node2D, items: Array[Vector3], shift: float, tone: Color, sites: Array[Dictionary], valley: bool = false) -> void:
 var cam: float = s.game.cam.x-shift
 for item: Vector3 in items:
  if item.x>cam+16.: break
  if item.x<cam-16.: continue
  var x: float = shift+item.x
  var clear := true
  for site: Dictionary in sites:
   if absf(site.x-x)<3.6:
    clear=false
    break
  if not clear: continue
  var h: float = item.z*s.u
  var depth: float = .93 if item.z<1. else .69
  if valley:
   # El borde de hierba tapa el pie de la piedra y deja delante las matas.
   depth=.76 if item.y==FLOWERS or item.y==THORNS else .9
  _piece(s,int(item.y),s.pos(x,depth),h,tone,x,valley)

static func _piece(s: Node2D, kind: int, base: Vector2, h: float, tone: Color, phase: float, valley: bool) -> void:
 var art: Texture2D = Land.RELICS
 var src: Rect2
 match kind:
  LAMP:
   lantern(s,base,h,tone)
   return
  CHAPEL:
   art=SANCTUARY
   src=Land.SHRINE_CELLS[3]
  COLUMNS,MEMORIAL:
   art=Land.RUINS
   src=Rect2(2 if kind==COLUMNS else 514,2,508,508)
  BELFRY:
   art=Land.SITES
   src=Land.CUT[0]
  CART:
   art=BROKEN_CART
   src=Rect2(10,44,732,396)
  STANDARD: src=Land.PROPS[4]
  _: src=Land.PROPS[kind]
 var extent:=Vector2(h*src.size.aspect(),h)
 var dst:=Rect2(base-extent*Vector2(.5,1.),extent)
 var tint:=tone*Color("aaa89e")
 if valley:
  tint=tone*Color("c4bdab")
  if details.has(kind):
   art=details[kind]
   src.position=Vector2.ZERO
 var radius:=Vector2(extent.x*.57,minf(11.,h*.15))
 s.draw_texture_rect(s.glow,Rect2(base-radius,radius*2.),false,Color("100e11bd"))
 # Etiqueta de material del Valle. Las coordenadas de la pieza permanecen fijas.
 src.position.y+=8.*art.get_height()
 if kind==FLOWERS:
  var gust: float = tanh(s.breeze()+.28*sin(s.clock*2.+phase))
  s.draw_set_transform(base,.052*gust*Motion.give(s,Weather.Body.LEAF))
  Land.outdoor(s,art,Rect2(dst.position-base,extent),src,tint)
  s.draw_set_transform(Vector2.ZERO)
 elif kind==STANDARD:
  _standard(s,art,dst,src,tint,phase)
 else:
  Land.outdoor(s,art,dst,src,tint)
  if kind==BELFRY:
   _bell(s,dst,tint)

# El bronce gira desde la clave de la ojiva, junto con su cadena.
static func _bell(s: Node2D, arch: Rect2, tone: Color) -> void:
 var pivot:=arch.position+arch.size*Vector2(.519,.433)
 var swing:float=.105*tanh(Motion.give(s,Weather.Body.METAL)*(s.breeze()+.36*sin(s.clock*2.35)))
 var h:=arch.size.y*.213
 var src:Rect2=Motion.SPRITES[2]
 var w:=h*src.size.aspect()
 s.draw_set_transform(pivot,swing)
 s.draw_line(Vector2.ZERO,Vector2(0,h*.36),Color("86744e")*tone,h*.055,true)
 Motion.ornament(s,Rect2(-w*.5,h*.31,w,h),src,tone)
 s.draw_set_transform(Vector2.ZERO)

# La cinta izquierda cuelga del nudo. La vara y las armas conservan el apoyo.
const FLAG_PARTS: Array[Rect2] = [
 Rect2(0,0,433,150), Rect2(180,150,253,196), Rect2(0,346,433,249), Rect2(0,150,180,196)
]
static func _standard(s: Node2D, art: Texture2D, dst: Rect2, src: Rect2, tint: Color, phase: float) -> void:
 var ratio:=dst.size.y/src.size.y
 var pivot:=dst.position+Vector2(174,151)*ratio
 for i:int in FLAG_PARTS.size():
  var part:=FLAG_PARTS[i]
  var at:=dst.position+part.position*ratio
  if i==3:
   var swing:float=.105*tanh(Motion.give(s,Weather.Body.CLOTH)*(s.breeze()+.28*sin(s.clock*2.+phase)))
   s.draw_set_transform(pivot,swing)
   at-=pivot
  Land.outdoor(s,art,Rect2(at,part.size*ratio),Rect2(src.position+part.position,part.size),tint)
 s.draw_set_transform(Vector2.ZERO)

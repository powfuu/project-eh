extends RefCounted

const Atlas=preload("res://scripts/territories.gd")
const Realm=preload("res://scripts/realm.gd")
const Art=preload("res://scripts/landscape.gd")
const ORIGINAL_PLATE := "res://art/mundo/AtlasEchoesOfDawn.png"
static var plate: Texture2D = load(Atlas.ECLIPSE_PATH if Atlas.eclipse else ORIGINAL_PLATE)
const CITADEL := 24
const DOMAINS := {
 3:"Tierra profanada", 6:"Ciudad ocupada", 7:"Bosque encantado", 8:"Ruinas anegadas",
 9:"Paso de montaña", 10:"Bosque nevado", 11:"Glaciar", 12:"Aldea de montaña",
 13:"Desierto", 14:"Cañón", 18:"Puerto asediado", 19:"Costa devastada",
 20:"Reino sumergido", 21:"Bosque de arces", 23:"Frente volcánico",
 CITADEL:"Trono imperial", 28:"Caverna de hielo", 29:"Prisión imperial",
 31:"Forja imperial", 33:"Gruta inundada", 35:"Santuario imperial", 36:"Mina"
}
const GOLD:=Color("f6dda0")
const ROAD_GOLD:=Color("ab762e")
const ICE:=Color("98ebed")
const PALE:=Color("d4cfc5")
const RED:=Color("f18d77")
const INK:=Color("08080b")
const LINE:=Color("eae1cf58")

func color(p:Dictionary,r:Realm)->Color:
 match p.kind:
  "lost_soul": return GOLD
  "vault": return RED
  "stairs": return Color("cda4ff")
  "npc": return Color("c6e19c")
  "grave": return GOLD
  "fire": return ICE if p.key in r.stones else Color("afabb8")
 return PALE

# La escala es lineal en metros. Las marcas se desplazan con el terreno.
const HUB:=Vector2(800,50)
const RANGE_PX:=184.0
const FLAME:=preload("res://art/LlamaAlma.svg")
const PEARL:=Color("fff6df")

func edge_alpha(dx:float)->float:
 return 1.0-smoothstep(RANGE_PX-20.0,RANGE_PX,absf(dx))

func draw_axis(s:Node2D,unit:float)->void:
 var g:Node=s.game
 var c:Node2D=s.canvas
 var facing:float=s.ui.slide(&"compass_turn",Rect2(g.side,0,0,0),0.17).position.x
 var pulse:float=0.5+0.5*sin(s.clock*2.35)
 c.draw_texture_rect(s.glow,Rect2(HUB-Vector2(304,40),Vector2(608,80)),false,Color(INK,0.42))
 for sign_x:int in [-1,1]:
  var weight:float=(1.0+sign_x*facing)*0.5
  var left:float=HUB.x-196 if sign_x<0 else HUB.x+17
  var light:=Color(PALE.lerp(GOLD,weight),0.40+0.28*weight)
  var dim:=Color(light,0.025)
  var hairline:float=maxf(1.0,1.0/s.get_screen_transform().get_scale().x)
  s.wash(Rect2(left,HUB.y+0.5-hairline*0.5,179,hairline),dim if sign_x<0 else light,light if sign_x<0 else dim,false)
  if weight>0.0:
   var trail:=HUB+Vector2(sign_x*(41.0+12.0*pulse),0)
   c.draw_texture_rect(s.glow,Rect2(trail-Vector2(39,5),Vector2(78,10)),false,Color(GOLD,weight*(0.42+0.48*pulse)))
  var end:=HUB+Vector2(sign_x*206,0)
  s.shine(end,25,Color(INK,0.57))
  s.heading(s.tr("O") if sign_x<0 else s.tr("E"),end+Vector2(-13,5),15,Color.WHITE,26,1)
 var step:float=5.0 if g.tile==0 else 10.0
 var reach:float=RANGE_PX/unit
 var limits:Vector2=g.atlas.bounds()
 for i:int in range(ceili(maxf(limits.x,g.x-reach)/step),floori(minf(limits.y,g.x+reach)/step)+1):
  var dx:float=(i*step-g.x)*unit
  var opacity:float=edge_alpha(dx)*smoothstep(17,38,absf(dx))
  var at:=HUB+Vector2(dx,0.5)
  c.draw_line(at,at+Vector2.DOWN*3.5,Color(PEARL,0.48*opacity),1.0,true)
 # Aguja de dos facetas. Al girar se pliega sobre su eje sin dar una vuelta completa.
 s.shine(HUB,21,Color(INK,0.72))
 s.shine(HUB,18+3*pulse,Color(Color.WHITE,0.21+0.10*pulse))
 var dir:=Vector2.RIGHT*facing*(1.0+0.32*pulse)
 var tip:=HUB+dir*11
 var tail:=HUB-dir*8
 var notch:=HUB-dir*3
 if absf(facing)>0.025:
  c.draw_colored_polygon(PackedVector2Array([tail+Vector2.UP*6,tip,notch]),Color.WHITE)
  c.draw_colored_polygon(PackedVector2Array([tail+Vector2.DOWN*6,tip,notch]),Color.WHITE)
 else:
  s.diamond(HUB,5,Color.WHITE)

func draw_site(s:Node2D,dx:float,kind:String,tint:Color)->void:
 var alpha:float=edge_alpha(dx)
 if alpha<=0.0: return
 var at:=HUB+Vector2(dx,-14)
 var pulse:float=0.5+0.5*sin(s.clock*2.6)
 s.shine(at,14,Color(INK,0.72*alpha))
 if kind=="fire":
  var height:float=14+1.5*pulse
  s.shine(at,17,Color(tint,alpha*(0.25+0.23*pulse)))
  s.canvas.draw_texture_rect(FLAME,Rect2(at-Vector2(5,height-6),Vector2(10,height)),false,Color(tint,alpha))
 elif kind=="lost_soul":
  s.shine(at,10,Color(tint,alpha*(0.3+0.3*pulse)))
  s.diamond(at,3.4,Color(tint,alpha*0.84))
 elif kind=="npc":
  s.canvas.draw_circle(at+Vector2.UP*2.5,1.9,Color(tint,alpha),true,-1,true)
  s.canvas.draw_arc(at+Vector2.DOWN*4,3.5,PI+0.18,TAU-0.18,12,Color(tint,alpha),1.6,true)
 else:
  s.diamond(at,5.5,Color(tint,alpha))

static var _threat_border:=PackedVector2Array([Vector2(-7,-5),Vector2(0,-2),Vector2(7,-5),Vector2(0,6)])
static var _threat_left:=PackedVector2Array([Vector2(-5,-3),Vector2(0,-0.75),Vector2(0,4.5)])
static var _threat_right:=PackedVector2Array([Vector2(5,-3),Vector2(0,-0.75),Vector2(0,4.5)])

func draw_threat(s:Node2D,enemy:Dictionary,dx:float)->void:
 var alpha:float=edge_alpha(dx)
 if enemy.hp<=0 or alpha<=0.0: return
 var close:float=1.0-smoothstep(1.5,9.0,absf(enemy.x-s.game.x))
 var locked:bool=is_same(enemy,s.game.focus_enemy)
 var at:=HUB+Vector2(dx,12)
 var pulse:float=0.5+0.5*sin(s.clock*5.0)
 var size:float=0.85+0.15*close+(0.18 if locked else 0.0)
 s.shine(at,14,Color(INK,0.62*alpha))
 s.shine(at,13+5*close,Color(RED,alpha*close*(0.24+0.32*pulse)))
 var tint:Color=RED.lerp(PEARL,0.5 if locked else 0.0)
 var c:Node2D=s.canvas
 c.draw_set_transform(at,0.0,Vector2.ONE*size)
 c.draw_colored_polygon(_threat_border,Color(INK,alpha))
 c.draw_colored_polygon(_threat_left,Color(tint,alpha))
 c.draw_colored_polygon(_threat_right,Color(tint.darkened(0.25),alpha))
 c.draw_set_transform(Vector2.ZERO)

func next_area(g:Node)->String:
 var r:Realm=g.realm
 var side:int=g.side
 if g.tile==0:
  var sections:Array=g.Atlas.SECTIONS
  for i:int in sections.size():
   if g.x<sections[i][1] or i==sections.size()-1:
    var adjacent:int=i+side
    if adjacent>=0 and adjacent<sections.size(): return sections[adjacent][2]
    if adjacent<0: return Atlas.zone(2)[0]
    break
 else:
  var adjacent:int=r.sector(g.x)+side
  var names:String=r.data[7]
  if adjacent>=0 and adjacent<names.get_slice_count("|"):
   return names.get_slice("|",adjacent)
 var region:int=r.east if side>0 else r.west
 if region<0: return ""
 return r.world[region].data[0] if region<r.world.size() else Atlas.zone(region)[0]

func compass(s:Node2D)->void:
 var g:Node=s.game
 var r:Realm=g.realm
 var refuge:bool=g.tile==0
 var unit:float=RANGE_PX/(16.0 if refuge else 42.0)
 draw_axis(s,unit)
 if refuge:
  draw_site(s,(g.CAMP_X-g.x)*unit,"fire",GOLD)
  for i:int in g.PEOPLE.size():
   if g.resident_visible(i): draw_site(s,(g.PEOPLE[i]-g.x)*unit,"npc",PEARL)
  for section:Array in g.Atlas.SECTIONS:
   var dx:float=(section[0]-g.x)*unit
   if absf(dx)<RANGE_PX:
    s.diamond(HUB+Vector2(dx,0),3.7,Color(PALE,edge_alpha(dx)*smoothstep(14,26,absf(dx))*0.72))
 for p:Dictionary in r.points:
  var dx:float=(p.x-g.x)*unit
  if p.kind!="grave" and absf(dx)<RANGE_PX and r.active(p):
   draw_site(s,dx,p.kind,color(p,r))
 for e:Dictionary in g.foes:
  draw_threat(s,e,(e.x-g.x)*unit)
 var side:int=g.side
 var label_x:float=HUB.x+side*132.0
 var area:String=next_area(g)
 var target:float=r.marker(g.x)
 var guided:bool=is_finite(target) and (target-g.x)*side>=0
 if not guided and not area.is_empty(): area=s.tr(area)
 if guided:
  area="%s   ·   %.0f m"%[s.tr(Atlas.zone(r.next_exit)[0]),absf(target-g.x)]
  var at:=HUB+Vector2(side*(225+1.5*sin(s.clock*3.0)),0)
  s.canvas.draw_polyline(PackedVector2Array([at+Vector2(0,-5),at+Vector2(side*6,0),at+Vector2(0,5)]),GOLD,1.5,true)
 if not area.is_empty():
  s.canvas.draw_texture_rect(s.glow,Rect2(label_x-178,61,356,46),false,Color(INK,0.48))
  s.middle(area,Vector2(label_x,89),17 if guided else 18,GOLD if guided else PEARL,true)
 if g.atlas.pins.has(g.atlas.region):
  var dx:float=g.atlas.pins[g.atlas.region]-g.x
  var pin:=HUB+Vector2(clampf(dx*unit,-RANGE_PX,RANGE_PX),-30)
  var pulse:float=0.5+0.5*sin(s.clock*3.0)
  s.shine(pin,16,Color(INK,0.8))
  s.shine(pin,14+5*pulse,Color(GOLD,0.35+0.25*pulse))
  s.diamond(pin,6.5,GOLD)
  if absf(dx)>g.Atlas.ARRIVAL_RADIUS:
   s.middle("%.1f m"%absf(dx) if refuge else "%.0f m"%absf(dx),Vector2(HUB.x,111 if not area.is_empty() else 89),16,GOLD,true)

 if not r.grave.is_empty() and not r.world.is_empty():
  # El guardado conserva la posición local de la caída, incluso en otra región.
  var distance:float=r.world[r.grave.id].origin+r.grave.x-g.x
  var offset:float=clampf(distance*unit,-RANGE_PX,RANGE_PX)
  var grave_at:Vector2=HUB+Vector2(offset,-32.)
  if g.atlas.pins.has(g.atlas.region):
   var pin_x:float=clampf((g.atlas.pins[g.atlas.region]-g.x)*unit,-RANGE_PX,RANGE_PX)
   if absf(pin_x-offset)<16.: grave_at.x+=18. if offset<=0. else -18.
  s.grave_marker(grave_at,1.)
  if absf(distance*unit)>RANGE_PX:
   var arrow:Vector2=grave_at+Vector2.RIGHT*signf(distance)*16.
   for dy:int in [-4,4]:
    s.canvas.draw_line(arrow+Vector2(-5.*signf(distance),dy),arrow,GOLD,1.7,true)

func draw(s:Node2D)->void:
 prepare_bust(s)
 var g:Node=s.game
 var r:Realm=g.realm
 var offset:Vector2=g.atlas_offset()
 var mouse:Vector2=s.get_viewport().get_mouse_position()-offset
 if not r.mouse_active: mouse=Vector2(-900,-900)
 s.canvas.draw_set_transform(offset)
 s.box(Rect2(-offset,Vector2(1600,900)+offset*2),INK)
 if r.global_view: world(s,r,mouse)
 else: local(s,r,mouse)
 header(s,mouse)
 footer(s)
 s.canvas.draw_set_transform(Vector2.ZERO)

# El atlas comparte pestañas, teclas y transiciones con la mochila.
var _pad_id:int=-2
var _sony:bool=false

func button(s:Node2D,key:String,pad:String,sony:String)->String:
 if not s.game.using_pad: return key
 if _pad_id!=s.hud_device:
  _pad_id=s.hud_device
  _sony=s.hud_binding(&"equipment_confirm")=="×"
 return sony if _sony else pad

# Siluetas de la cartografía, en la misma retícula de 32 unidades que WheelIcons.
const WHEEL:Texture2D=preload("res://art/WheelIcons.svg")
const SIGNS:={
 "citadel":"M1 30V13L6 17L9 5L13 16L16 1L19 16L23 5L26 17L31 13V30H20V25Q20 21 16 19Q12 21 12 25V30Z M5 21V26H7V21Z M25 21V26H27V21Z",
 "road":"M3 9L7 5H15V2H17V5H28V13H17V16H25L30 20L25 24H17V30H15V24H4V16H15V13H7Z M9 8V10H25V8Z M7 19V21H23V19Z",
 "vault":"M2 28H5V16Q5 8 16 2Q27 8 27 16V28H30V30H20V17Q20 13 16 10Q12 13 12 17V30H2Z M8 24H9V16Q9 11 15 7Q8 10 8 16Z M23 24H24V16Q24 10 17 7Q23 11 23 16Z",
 "town":"M1 29V11L5 5L9 11V17H12V9L16 1L20 9V17H23V11L27 5L31 11V29H19V24Q19 21 16 20Q13 21 13 24V29Z M4 13V18H6V13Z M15 10V15H17V10Z M26 13V18H28V13Z",
 "peak":"M0 26L10 10L14 15L21 4L32 26H27L21 12L13 26H9L12 20L10 17L5 26Z M17 26L21 18L24 26Z",
 "stairs":"M2 26H8V20H14V14H20V8H30V11H23V17H17V23H11V29H2Z M4 4L12 12V6H14V16H4V14H10L2 6Z",
 "grave":"M18 0C11 6 22 10 22 17C22 25 10 25 10 17C10 11 14 10 13 7Q15 9 14 12C18 8 11 6 18 0Z M16 12Q16.6 16.4 20 17Q16.6 17.6 16 22Q15.4 17.6 12 17Q15.4 16.4 16 12Z M10 5C-3 13 3 28 14 29L16 32L18 29C29 28 35 13 22 5C32 15 25 26 16 26C7 26 0 15 10 5Z",
 "soul":"M16 0Q18 14 29 16Q18 18 16 32Q14 18 3 16Q14 14 16 0Z",
 "pin":"M16 0L25 12L16 32L7 12Z M16 6L11 12L16 19L21 12Z"
}
var signs:Dictionary[String,Texture2D]={}

func build_signs()->void:
 for kind:String in SIGNS:
  var svg:String='<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 32 32"><path fill="white" fill-rule="evenodd" d="%s"/></svg>'%SIGNS[kind]
  var image:=Image.new()
  if image.load_svg_from_string(svg)==OK:
   image.generate_mipmaps()
   signs[kind]=ImageTexture.create_from_image(image)

func icon(s:Node2D,kind:String,at:Vector2,size:float,tint:Color,outline:bool=true)->void:
 var sheet:Texture2D=signs.get(kind,WHEEL)
 var src:=Rect2(0,0,128,128)
 match kind:
  "home": src.position.x=384
  "npc": src.position.x=128
  "fire": src.position=Vector2(640,128)
 var rect:=Rect2(at-Vector2.ONE*size*.5,Vector2.ONE*size)
 if outline: s.canvas.draw_texture_rect_region(sheet,rect.grow(1.7),src,Color(INK,.94))
 s.canvas.draw_texture_rect_region(sheet,rect,src,tint)

var bust_texture:Texture2D
var bust_look:Array=[]
var bust_uv:=PackedVector2Array()
var bust_shapes:Dictionary[int,PackedVector2Array]={}
var bust_colors:=PackedColorArray([Color.WHITE])

func prepare_bust(s:Node2D)->void:
 var hero:int=s.game.hero
 var source:Rect2=s.FACE[hero]
 bust_texture=s.EVA_ICON if hero==1 else s.cast_art
 if s.game.playing_beta():
  bust_texture=s.current_mfu_portrait()
  source=Rect2(Vector2.ZERO,bust_texture.get_size())
 elif s.game.is_mfu():
  var look:Array=s.appearance()
  if bust_look!=look:
   var image:Image=s.initial_portrait(look,1)
   image.fix_alpha_edges()
   image.generate_mipmaps()
   custom_bust=ImageTexture.create_from_image(image)
   bust_look=look.duplicate()
  bust_texture=custom_bust
  source=Rect2(Vector2.ZERO,bust_texture.get_size())
 else:
  source.position.x-=source.size.x*.25
  source.size*=1.5
 if bust_source==source and bust_sheet==bust_texture.get_size(): return
 bust_source=source
 bust_sheet=bust_texture.get_size()
 bust_uv.resize(48)
 for i:int in 48:
  bust_uv[i]=(source.get_center()+Vector2.from_angle(i*TAU/48.)*source.size*.5)/bust_sheet

var custom_bust:Texture2D
var bust_source:Rect2
var bust_sheet:Vector2

var pin_edge:=PackedVector2Array([Vector2(-9,9),Vector2(0,22),Vector2(9,9)])
var pin_tip:=PackedVector2Array([Vector2(-7,10),Vector2(0,19),Vector2(7,10)])

func player_marker(s:Node2D,at:Vector2,radius:int,pin:bool=false)->void:
 var c:Node2D=s.canvas
 if not bust_shapes.has(radius):
  var points:=PackedVector2Array()
  for i:int in 48: points.append(Vector2.from_angle(i*TAU/48.)*radius)
  bust_shapes[radius]=points
 var offset:Vector2=s.game.atlas_offset()
 var r:Realm=s.game.realm
 var zoomed:bool=r.global_view and pin
 var scale_factor:float=r.zoom_level if zoomed else 1.
 if zoomed: offset+=r.map_shift
 c.draw_set_transform(offset+at*scale_factor-Vector2(0,22 if pin else 0))
 if pin:
  c.draw_colored_polygon(pin_edge,INK)
  c.draw_colored_polygon(pin_tip,GOLD)
 c.draw_circle(Vector2.ZERO,radius+(2. if pin else 2.6),INK,true,-1.,true)
 c.draw_circle(Vector2.ZERO,radius+(1. if pin else 1.4),GOLD,true,-1.,true)
 c.draw_circle(Vector2.ZERO,radius,Color("282328"),true,-1.,true)
 c.draw_polygon(bust_shapes[radius],bust_colors,bust_uv,bust_texture)
 c.draw_set_transform(offset,0.,Vector2.ONE*scale_factor)
func header(s:Node2D,mouse:Vector2)->void:
 var world_view:bool=s.game.realm.global_view
 var margin:Vector2=s.game.atlas_offset()
 s.wash(Rect2(-margin,Vector2(1600.+2.*margin.x,110.+margin.y)),Color("050507da"),Color("05050700"))
 s.rule(Vector2(800,79),1560.,s.STROKE)
 s.key_hint(Vector2(72,47),button(s,"Tab","Y","△"),"",18,true)
 for i:int in 2:
  var rect:=Rect2(110+i*150,18,150,51)
  var active:bool=world_view==(i==1)
  s.ui_tile(rect,active,rect.has_point(mouse),&"atlas_tab")
  s.tab_label(tr("Zona") if i==0 else tr("Mundo"),rect,20,s.IVORY if active or rect.has_point(mouse) else s.SILVER)
 if world_view:
  var filtered:bool=s.game.realm.travel_filter
  s.ui_tile(Realm.FILTER,filtered,Realm.FILTER.has_point(mouse))
  s.key_hint(Vector2(1033,48),button(s,"F","LS","L3"),tr("Visitadas") if filtered else tr("Todas"),17,true)
  s.txt(tr("%d hogueras   ·   %d guardianes")%[s.game.realm.stones.size(),s.game.realm.cleared.size()],Vector2(1155,48),18,s.IVORY,2,377,true)
 else:
  s.txt(tr(s.game.CLIMATES[s.climate()]),Vector2(1115,48),18,s.IVORY,2,305,true)
  s.diamond(Vector2(1445,42),3.5,GOLD)
  s.txt("× %.1f"%s.game.atlas.zoom,Vector2(1464,48),17,GOLD,2,68)

func footer(s:Node2D)->void:
 var r:Realm=s.game.realm
 var pad:bool=s.game.using_pad
 s.rule(Vector2(800,834),1550.,s.STROKE)
 var x:float=1530.
 x-=s.key_hint(Vector2(x,871),button(s,"Esc","B","○"),tr("Cerrar"),18)+42.
 if r.global_view:
  if r.selected!=0:
   s.key_hint(Vector2(x,871),button(s,"Z / X","LB / RB","L1 / R1"),tr("Hoguera"),18)
  node(s,Vector2(76,865),0,PEARL,false)
  s.txt(tr("Refugio"),Vector2(98,871),17,PALE,0,-1,true)
  node(s,Vector2(220,865),Atlas.TOWNS[0],PEARL,false)
  s.txt(tr("Población"),Vector2(242,871),17,PALE,0,-1,true)
  node(s,Vector2(390,865),Atlas.FIRST_VAULT,PEARL,false)
  s.txt(tr("Mazmorra"),Vector2(412,871),17,PALE,0,-1,true)
  return
 var a:RefCounted=s.game.atlas
 var marked:bool=a.pins.has(a.region)
 if marked:
  x-=s.key_hint(Vector2(x,871),tr("Clic der.") if r.mouse_active else button(s,"R","X","□"),tr("Borrar"),18)+42.
 x-=s.key_hint(Vector2(x,871),tr("Clic") if r.mouse_active else button(s,"E","A","×"),tr("Marcar"),18)+42.
 if not r.mouse_active:
  s.key_hint(Vector2(x,871),"← →" if pad else "A / D",tr("Lugar"),18)
 if marked:
  icon(s,"pin",Vector2(76,865),22.,GOLD)
  s.txt(tr("Destino a %.1f m")%absf(a.pins[a.region]-s.game.x),Vector2(100,871),18,GOLD,0,-1,true)
 else:
  player_marker(s,Vector2(76,865),14)
  s.txt(s.game.hero_name(s.game.hero),Vector2(100,871),18,s.IVORY,0,280,true)

func local_title(s:Node2D,title:String,length:float)->void:
 s.heading(tr(title),Vector2(94,187),46,PEARL,1300)
 s.canvas.draw_line(Vector2(96,215),Vector2(148,215),GOLD,1.3,true)
 s.diamond(Vector2(151,215),3.7,GOLD)
 s.txt(tr("%d m")%length,Vector2(170,221),18,GOLD)

const Motion=preload("res://scripts/world_motion.gd")
const MAP_RECT:=Realm.WORLD_RECT
var last_focus:Vector2=Vector2.INF
var from_focus:Vector2
var focus_since:float=0.
var cursor:Vector2

func follow(to:Vector2,time:float)->Vector2:
 if not last_focus.is_finite(): cursor=to
 if last_focus!=to:
  from_focus=cursor
  last_focus=to
  focus_since=time
 cursor=from_focus.lerp(to,1.-pow(1.-clampf((time-focus_since)/.165,0.,1.),3.))
 return cursor

func highlight(s:Node2D,at:Vector2,radius:float)->void:
 var gap:float=radius if s.game.realm.global_view else radius+1.6*sin(s.clock*3.)
 s.shine(at,radius*2.35,Color(GOLD,.3))
 for side:int in [-1,1]:
  var tip:=at+Vector2(side*gap,0)
  var wing:=Vector2(-side*6,7)
  var chevron:=PackedVector2Array([tip+wing,tip,tip+Vector2(wing.x,-wing.y)])
  s.canvas.draw_polyline(chevron,INK,4.,true)
  s.canvas.draw_polyline(chevron,GOLD,1.7,true)

func node(s:Node2D,at:Vector2,id:int,tint:Color,focus:bool)->void:
 var kind:String="home" if id==0 else "town" if id in Atlas.TOWNS else "vault" if Atlas.vault(id) else "peak"
 if Atlas.eclipse and id==CITADEL:
  kind="citadel"
  if tint!=GOLD and not id in s.game.realm.visited: tint=RED
 s.shine(at,35. if focus else 26.,Color(INK,.38))
 icon(s,kind,at,36. if focus else 25.,tint,false)


# La misma máscara que ash_window en tinta. Se recorta el bosque una sola vez.
var windows:Texture2D
var wax:Sprite2D

func prepare_windows(vista:Image,key:Image,wall:Image)->void:
 for img:Image in [vista,key,wall]:
  if img.is_compressed(): img.decompress()
  img.clear_mipmaps()
 var width:=wall.get_width()
 var height:=wall.get_height()
 vista.convert(Image.FORMAT_RGBA8)
 vista.resize(width,roundi(width/vista.get_size().aspect()),Image.INTERPOLATE_LANCZOS)
 vista.crop(width,height)
 for y:int in height:
  for x:int in width:
   var mask:=key.get_pixel(x,y)
   var alpha:=smoothstep(.03,.94,mask.g-maxf(mask.r,mask.b))
   if alpha>0. and x<455 and y<248:
    alpha*=smoothstep(.31,.52,wall.get_pixel(x,y).g)
   vista.set_pixel(x,y,Color(vista.get_pixel(x,y),alpha))
 vista.generate_mipmaps()

func refuge(s:Node2D,frame:Rect2,source:Rect2,offset:Vector2)->void:
 var scale_by:=frame.size/source.size
 var origin:=frame.position-source.position*scale_by
 var still:bool=s.game.realm.global_view
 var t:float=0. if still else s.clock
 if not s.chapel.gallery:
  var light:Color=Color("c4c6ca") if still else Color.WHITE.lerp(s.daylight,.6)*Color("c4c6ca")
  if windows: s.canvas.draw_texture_rect_region(windows,frame,source,light,false,false)
  var bell:Sprite2D=s.chapel.bell
  var ribbon:Sprite2D=s.chapel.ribbon
  var wind:float=0. if still else s.breeze()
  var give:Vector4=Vector4.ZERO if still else s.WorldWeather.all_bodies(s.climate(),s.weather_strength)
  var angle:=.085+.033*give.w*(sin(t*1.52)+.22*sin(t*2.31+.7))-.055*wind
  var sway:float=-angle+give.z*(.078*sin(t*1.52-.8)+.04*sin(t*2.7))-.32*wind*minf(1.,give.z)
  var wall:=Transform2D(0.,scale_by,0.,offset+origin)
  var bronze:=wall*Transform2D(angle,bell.scale,0.,bell.position)
  s.canvas.draw_set_transform_matrix(bronze)
  s.canvas.draw_texture_rect_region(bell.texture,Rect2(bell.offset,bell.region_rect.size),bell.region_rect,light*bell.self_modulate)
  s.canvas.draw_set_transform_matrix(bronze*Transform2D(sway,ribbon.scale,0.,ribbon.position))
  s.canvas.draw_texture_rect_region(ribbon.texture,Rect2(ribbon.offset,ribbon.region_rect.size),ribbon.region_rect,light*ribbon.self_modulate)
  if wax and source.intersects(Rect2(1460,464,124,96)):
   s.canvas.draw_set_transform_matrix(wall*wax.transform)
   s.canvas.draw_texture(wax.texture,Vector2.ZERO,light)
   s.canvas.draw_set_transform_matrix(wall)
   for flame:Sprite2D in s.chapel.flames:
    var at:=flame.position
    var intensity:=1.+.09*sin(t*5.2+at.x)+.05*sin(t*12.+at.x)
    s.shine(at,56.*intensity,Color("ff863854"))
    s.shine(at,16.*intensity,Color("ffb45c91"))
    s.canvas.draw_texture_rect(flame.texture,Rect2(at+flame.offset*intensity,flame.texture.get_size()*intensity),false)
  s.canvas.draw_set_transform(offset)
  return
 if still: return
 scale_by*=s.refuge_plate().get_size()/Vector2(1600,900)
 for i:int in 32:
  var star:=origin+Vector2(posmod(i*239,1560)+20.,46.+posmod(i*71,161))*scale_by
  if frame.has_point(star):
   Motion.sparkle(s,star,(2.3+1.9*sin(t*2.+i))*minf(1.,scale_by.x),Color.WHITE)
 var forge:=origin+(Vector2(1448,485))*scale_by
 var shrine:=origin+(Vector2(1060,419))*scale_by
 var chimney:=origin+(Vector2(1450,236))*scale_by
 if forge.x<1850 and forge.x> -250:
  s.shine(forge,112.*scale_by.x,Color("ff8638",.54+.15*sin(t*7.)))
  Motion.flame(s,forge,23.*scale_by.y,2.)
  Motion.sparks(s,forge,3.,GOLD,55.*scale_by.y)
  for i:int in 8:
   var age:=fposmod(t*.29+i*.125,1.)
   var pos:=chimney+Vector2(92.*age+12.*sin(t*2.+i*.72),-147.*age)*scale_by
   Motion.cloud(s,pos,(34.+105.*age)*scale_by.x,Color(PALE,.24*(1.-age)))
 if shrine.x<1740 and shrine.x> -140:
  for i:int in 3: Motion.flame(s,shrine+Vector2((i-1)*10,0)*scale_by,15.*scale_by.y,i*2.)
 var anchor:=origin+Vector2(326,299)*scale_by
 if anchor.x>=-100.*scale_by.x and anchor.x<1600.+100.*scale_by.x:
  s.canvas.draw_set_transform(anchor,0.,scale_by)
  # The articulated bell sets its own transform, so restore the menu afterwards.
  Motion.suspended(s,Vector2.ZERO,2,114.,-PI*.5,Color("b1aac7"),anchor,scale_by)
  s.canvas.draw_set_transform(offset)

func preview(s:Node2D,selected:int)->void:
 var rect:=Rect2(1134,0,466,448)
 var view:=Atlas.view(selected,1)
 var tex:Texture2D=Art.VIEWS[view/2] if selected else s.refuge_plate()
 if selected==1: tex=Art.Valley.VISTAS[1]
 var src:=tex.get_size()*Vector2(1.,.5 if selected>1 else 1.)
 var width:=minf(src.x,(src.y-12.)*rect.size.aspect())
 var offset:=0. if not selected and not s.chapel.gallery else (src.x-width)*.5
 var source:=Rect2(offset,src.y*(view%2)+6,width,src.y-12)
 s.canvas.draw_texture_rect_region(tex,rect,source,Color(Color.WHITE,.84))
 if not selected: refuge(s,rect,source,s.game.atlas_offset())
 s.wash(Rect2(1134,0,140,448),INK,Color(INK,0),false)
 s.wash(Rect2(1134,0,466,170),INK,Color(INK,0))
 s.wash(Rect2(1134,145,466,304),Color(INK,0),INK)

# Both directions share the same curve, including the highlighted connection.
var roads:Dictionary[Vector2i,PackedVector2Array]={}
var highway_widths:PackedFloat32Array=PackedFloat32Array()

# Desvíos respecto al eje de la calzada para no atravesar otros marcadores.
const DETOURS: Dictionary[Vector2i,Vector2] = {
 Vector2i(1,5):Vector2(58,56), Vector2i(1,6):Vector2(-44,-42),
 Vector2i(2,7):Vector2(-34,-31), Vector2i(3,4):Vector2(58,56),
 Vector2i(3,5):Vector2(-64,-68), Vector2i(7,8):Vector2(38,46),
 Vector2i(8,33):Vector2(-22,-24), Vector2i(14,15):Vector2(48,45),
 Vector2i(14,31):Vector2(-64,-64),
 Vector2i(16,30):Vector2(-18,-20), Vector2i(22,23):Vector2(51,52)
}

# Grabados locales bajo las rutas. El centro queda libre para el marcador.
const RELIEF := [
 "arches","grove","grove","ruins","arches","town","town","grove","water","ridge",
 "pine","ridge","town","sand","ridge","town","arches","water","town","water",
 "water","grove","town","rift","rift"
]
const ENGRAVINGS := {
 "grove":'<path fill="#f3e7c7" d="M2 10 Q-1 6 3 5 Q4 0 8 3 Q12 2 12 6 Q16 10 11 12 L5 12Z"/><path d="M7 16V8 M4 8L7 11L10 7"/>',
 "pine":'<path fill="#e1dfcb" d="M7 1L2 9H4L1 14H13L10 9H12Z M7 14V17"/>',
 "ridge":'<path d="M0 13L7 2L14 13 M4 7L7 9L10 7 M7 2L9 12"/>',
 "water":'<path d="M0 7Q4 4 8 7T16 7 M3 11Q7 8 11 11T19 11"/>',
 "sand":'<path d="M0 11Q7 2 16 9Q9 7 6 12"/>',
 "town":'<path d="M1 4H6V10H1Z M9 2H13V7H9Z M9 10H15V14H9Z"/>',
 "arches":'<path d="M0 14V4H16V14 M2 14V10A3 3 0 0 1 8 10V14 M8 10A3 3 0 0 1 14 10V14"/>',
 "ruins":'<path d="M1 14H14 M3 14V4H6V14 M10 14V9L13 7V14"/>',
 "rift":'<path d="M2 16L8 9L5 7L13 0 M8 9L13 8L15 5"/>'
}
var relief_marks:Dictionary[String,Texture2D]={}

func build_relief()->void:
 for kind:String in ENGRAVINGS:
  var ink:String="554330"
  match kind:
   "grove","pine": ink="414b30"
   "water","ridge": ink="385869"
   "rift": ink="83382b"
  var svg:String='<svg xmlns="http://www.w3.org/2000/svg" width="60" height="54" viewBox="-1 0 21 18"><g fill="none" stroke="#%s" stroke-width="1.25" stroke-linejoin="round">%s</g></svg>'%[ink,ENGRAVINGS[kind]]
  var stamp:=Image.new()
  if stamp.load_svg_from_string(svg)==OK:
   relief_marks[kind]=ImageTexture.create_from_image(stamp)

const VALLEY_GROVE := [Vector2(35,0),Vector2(48,-6),Vector2(60,-10),Vector2(72,-5),
 Vector2(44,9),Vector2(56,4),Vector2(68,8),Vector2(58,15)]
const OUTCROPS := [Vector2(-47,-16),Vector2(-34,-21),Vector2(-39,-9),
 Vector2(26,-15),Vector2(39,-20),Vector2(51,-14),Vector2(34,-7),Vector2(46,-4)]

func draw_relief(canvas:CanvasItem,r:Realm)->void:
 for id:int in Atlas.FIRST_INN:
  if not r.visited.has(id): continue
  var kind:String=RELIEF[id] if id<RELIEF.size() else "ridge"
  var mark:Texture2D=relief_marks.get(kind)
  if not mark: continue
  var center:=Realm.map_pos(id)
  var forest:bool=kind=="grove" or kind=="pine"
  for i:int in (OUTCROPS.size() if forest else 2):
   var delta:Vector2=OUTCROPS[i if forest else i*3]
   if id==1: delta=VALLEY_GROVE[i]
   elif id%2==0: delta.x=-delta.x
   var size:=Vector2(16,14)*(1.12 if i%3==1 else .89)
   canvas.draw_texture_rect(mark,Rect2(center+delta-size*.5,size),false,Color(1,1,1,.74))

func _init()->void:
 if Atlas.eclipse: build_relief()
 build_signs()
 var total:float=0.
 for id:int in Atlas.TERRAIN:
  if id!=0: total+=Atlas.zone(id)[2]
 for id:int in Atlas.TERRAIN:
  highway_widths.append(26. if id==0 else 1040.*Atlas.zone(id)[2]/total)
 for id:int in Atlas.FIRST_INN:
  for link:int in Atlas.neighbors(id):
   if link<=id or link>=Atlas.FIRST_INN: continue
   var a:Vector2=Realm.map_pos(id)
   var b:Vector2=Realm.map_pos(link)
   var normal:Vector2=(b-a).orthogonal().normalized()
   var offset:Vector2=Vector2(1.,-.35)*minf(24.,a.distance_to(b)*.14)
   if Atlas.eclipse: offset=DETOURS.get(Vector2i(id,link),offset)
   var first:Vector2=a.lerp(b,.32)+normal*offset.x
   var last:Vector2=a.lerp(b,.68)+normal*offset.y
   var path:PackedVector2Array=PackedVector2Array()
   for j:int in 33:
    path.append(a.bezier_interpolate(first,last,b,j/32.))
   roads[Vector2i(id,link)]=path
   path=path.duplicate()
   path.reverse()
   roads[Vector2i(link,id)]=path

func highway(s:Node2D,r:Realm,roads_only:bool=false)->void:
 var cursor_x:float=51.
 var player_x:float=-1.
 var c:Node2D=s.canvas
 for index:int in Atlas.TERRAIN.size():
  var id:int=Atlas.TERRAIN[index]
  var visited:bool=id in r.visited
  var width:float=highway_widths[index]
  var active:bool=r.selected==id
  if r.travel_filter and not visited and id!=r.id and not active:
   cursor_x+=width
   continue
  if index>0 and (roads_only or r.zoom_level==1.):
   var prev:int=Atlas.TERRAIN[index-1]
   if roads.has(Vector2i(prev,id)) and (not r.travel_filter or (visited and prev in r.visited)) and r.selected!=prev and not active:
    var path:PackedVector2Array=roads[Vector2i(prev,id)]
    c.draw_polyline(path,Color(ROAD_GOLD,.68 if visited and prev in r.visited else .4),1./r.zoom_level,true)
  if roads_only: continue
  var center:Vector2=Vector2(cursor_x+width*.5,801)
  var ink:Color=GOLD if active else PALE if visited else Color("807a71")
  var height:=8. if active else 5. if id in Atlas.TOWNS else 2.5
  c.draw_line(center-Vector2(0,height),center+Vector2(0,height),Color(ink,1. if active or visited else .52),1.6,true)
  if active:
   s.shine(center,25.,Color(GOLD,.55))
   s.diamond(center-Vector2(0,14),4.,GOLD)
  if r.id==id:
   var bounds:Vector2=r.limits_for_district()
   player_x=cursor_x+width*inverse_lerp(bounds.x,bounds.y,s.game.x)
  cursor_x+=width
 if player_x>=0.:
  player_marker(s,Vector2(player_x,801),10)

func travel_point(source:Vector2,target:Vector2,path:PackedVector2Array,t:float)->Vector2:
 if source==target: return source
 if path.size()>1:
  var index:float=t*(path.size()-1)
  var segment:int=mini(int(index),path.size()-2)
  return path[segment].lerp(path[segment+1],index-segment)
 var control:Vector2=source.lerp(target,.5)
 control.y+=105. if control.y<235. else -105.
 return source.lerp(control,t).lerp(control.lerp(target,t),t)

func travel_trace(s:Node2D,current:int,selected:int,phase:float)->void:
 var source:Vector2=Realm.map_pos(current)
 var target:Vector2=Realm.map_pos(selected)
 var path:PackedVector2Array=roads.get(Vector2i(current,selected),PackedVector2Array())
 var progress:float=smoothstep(0.,.78,phase)
 for i:int in 26:
  var t:float=maxf(0.,progress-i*.013)
  var at:Vector2=travel_point(source,target,path,t)
  var weight:float=(1.-i/26.)*(1.-smoothstep(.72,1.,phase))
  s.shine(at,12.*weight,Color(GOLD,.44*weight))
  s.diamond(at,3.*weight,PEARL)
  if i==0: Motion.sparkle(s,at,11.*weight,PEARL)
 var pulse:float=smoothstep(.48,.92,phase)
 s.shine(target,95.*pulse,Color(GOLD,.85*pulse))
 s.shine(Vector2(1214,Realm.row(s.game.realm.waypoint).get_center().y),60.*pulse,Color(GOLD,.6*pulse))
 for i:int in 12:
  var ray:Vector2=Vector2.from_angle(i*TAU/12.+pulse*.45)
  s.diamond(target+ray*(18.+50.*pulse),4.*sin(PI*pulse),PEARL)
 player_marker(s,travel_point(source,target,path,progress),13,true)

func world_frame(s:Node2D,r:Realm)->void:
 s.wash(Rect2(34,93,1100,54 if Atlas.eclipse else 145),INK,Color(INK,0))
 var south:float=114. if Atlas.eclipse else 189.
 var east:float=76. if Atlas.eclipse else 156.
 s.wash(Rect2(34,833.-south,1100,south),Color(INK,0),INK)
 s.wash(Rect2(34,93,74 if Atlas.eclipse else 115,740),INK,Color(INK,0),false)
 s.wash(Rect2(1134.-east,93,east,740),Color(INK,0),INK,false)
 s.rule(Vector2(584,801),1090.,LINE)
 highway(s,r)

func caption_clear(r:Realm,center:Vector2,width:float)->bool:
 for side:int in range(-1,2):
  var sample_at:=center+Vector2(side*width*.5,0.)
  var visible_d:=INF
  var hidden_d:=INF
  for i:int in Atlas.FIRST_INN:
   var d:=sample_at.distance_to(Realm.map_pos(i))
   if i in r.visited and not r.pending_clouds.has(i): visible_d=minf(visible_d,d)
   else: hidden_d=minf(hidden_d,d)
  if hidden_d-visible_d<28.: return false
 return true

func world(s:Node2D,r:Realm,mouse:Vector2)->void:
 var selected:=r.selected
 var region:=Atlas.zone(selected)
 var offset:Vector2=s.game.atlas_offset()
 var pointer:=r.world_point(mouse)
 s.canvas.draw_set_transform(offset+r.map_shift,0.,Vector2.ONE*r.zoom_level)
 s.canvas.draw_texture_rect(plate,MAP_RECT,false,Color("ffe7c6") if Atlas.eclipse else Color("c4c0c6"))
 if Atlas.eclipse: draw_relief(s.canvas,r)
 if r.zoom_level==1.: world_frame(s,r)
 else: highway(s,r,true)
 var current:=Atlas.parent(r.id)
 var hover:=-1
 var next:Array[int]=Atlas.neighbors(selected)
 for link:int in next:
  if link>=Atlas.FIRST_INN or not r.region_visible(link): continue
  var path:PackedVector2Array=roads[Vector2i(selected,link)]
  var seal:=Atlas.seal(selected,link)
  var blocked:=seal!=0 and not seal in r.cleared
  if blocked:
   s.canvas.draw_polyline(path,Color("0c0b16c4"),4.,true)
   for j:int in range(0,32,2):
    s.canvas.draw_line(path[j],path[j+1],RED,2.,true)
  else:
   s.canvas.draw_polyline(path,ROAD_GOLD,1.45/r.zoom_level,true)
 for i:int in Atlas.FIRST_INN:
  var at:=Realm.map_pos(i)
  if not r.region_visible(i): continue
  if at.distance_to(pointer)<23: hover=i
  var tint:=Color("204f54") if i in r.visited else Color("776454")
  if i!=current or s.game.atlas_flight>0.:
   node(s,at,i,GOLD if i==selected else tint,i in [selected,hover])
  if not r.grave.is_empty() and Atlas.parent(r.grave.id)==i:
   s.grave_marker(at+Vector2(0,24),1.1)
  if i==r.goal: s.diamond(at+Vector2(18,0),7.,GOLD)
 var target:=Realm.map_pos(selected)
 if current==selected:
  s.shine(target,19.*2.35/r.zoom_level,Color(GOLD,.3))
 else:
  highlight(s,target,30.)
 if s.game.atlas_flight<=0.:
  player_marker(s,Realm.map_pos(current),13,true)
 if s.game.atlas_flight>0.:
  travel_trace(s,current,selected,s.game.atlas_flight)
 elif Atlas.eclipse and hover in [-1,selected]:
  if selected==0:
   if caption_clear(r,Vector2(278,497),176.): s.atlas_caption(tr(Realm.LocalMap.FOREST.name),Vector2(278,497),17,PEARL)
   if r.region_visible(1) and caption_clear(r,Vector2(396,343),190.): s.atlas_caption(tr(Atlas.zone(1)[0]),Vector2(396,343),17,PEARL)
  if r.region_visible(CITADEL) and caption_clear(r,Vector2(918,156),180.):
   s.atlas_caption(tr("Imperio del Eclipse"),Vector2(918,156),18,GOLD)
 elif hover>=0 and hover!=selected:
  var label:=Realm.map_pos(hover)
  label.y+=-46 if label.y>168 else 48
  var title:=tr(Atlas.zone(hover)[0])
  var w:float=s.serif.get_string_size(title,0,-1,18).x+32.
  label.x=clampf(label.x,45.+w*.5,1120.-w*.5)
  if caption_clear(r,label,w):
   s.veil(Rect2(label-Vector2(w*.5,16),Vector2(w,32)),.9,14.)
   s.middle(title,label+Vector2(0,6),18,GOLD,true)
 if r.zoom_level>1.:
  s.canvas.draw_set_transform(offset)
  s.box(Rect2(-offset,Vector2(1600+offset.x*2.,93+offset.y)),INK)
  s.box(Rect2(-offset.x,833,1600+offset.x*2.,67+offset.y),INK)
  s.box(Rect2(-offset.x,93,34+offset.x,740),INK)
  s.box(Rect2(1134,93,466+offset.x,740),INK)
  world_frame(s,r)
 preview(s,selected)
 var category:String=tr("Mazmorra") if Atlas.vault(selected) else tr("Población") if selected in Atlas.TOWNS else tr("Región") if selected else tr("Santuario")
 if Atlas.eclipse and DOMAINS.has(selected): category=tr(DOMAINS[selected])
 s.heading(category,Vector2(1164,272),16,GOLD,386)
 s.rule(Vector2(1464,274),138.,Color(GOLD,.6))
 s.heading(tr(region[0]),Vector2(1164,318),33,s.IVORY,389)
 var subtitle:String=tr("Explorado") if selected in r.visited else tr("Por descubrir")
 if selected in r.cleared: subtitle=tr("Guardián vencido")
 if not r.grave.is_empty() and Atlas.parent(r.grave.id)==selected: subtitle=tr("%d almas perdidas")%r.grave.amount
 s.txt(subtitle,Vector2(1164,355),17,PALE,0,268,true)
 s.txt(tr("%d m")%region[2],Vector2(1454,355),16,GOLD,2,78)
 s.rule(Vector2(1359,382),368.,LINE)
 s.heading(tr("Hogueras"),Vector2(1164,429),19,s.IVORY,236)
 var names:PackedStringArray=region[7].split("|")
 s.txt("%02d   /   %02d"%[r.waypoint+1,names.size()],Vector2(1430,428),15,GOLD,2,102)
 for i:int in names.size():
  var slot:=Realm.row(i)
  var lit:=("%d/%d"%[selected,i]) in r.stones
  var active:=i==r.waypoint
  var tint:Color=s.UI_ACCENT if lit else s.SILVER
  var hot:=slot.has_point(mouse)
  var row_y:=slot.get_center().y
  if active or hot:
   s.wash(slot,Color(GOLD,.14 if active else .06),Color(GOLD,0.),false)
  s.rule(Vector2(1359,row_y+30),390.,s.STROKE)
  var at:=Vector2(1214,row_y)
  if active: s.shine(at,34.,Color(GOLD,.32))
  icon(s,"fire",at,25. if active else 19.,GOLD if active else tint if lit else s.SILVER)
  s.txt(tr(names[i]),Vector2(1245,row_y+7),21 if active else 19,GOLD if active else PALE,0,287,true)
 var chosen:Rect2=s.ui.slide(&"atlas_waypoint",Realm.row(r.waypoint),.16)
 var arrow:=Vector2(1174,chosen.get_center().y)
 s.canvas.draw_polyline(PackedVector2Array([arrow+Vector2(-6,-7),arrow,arrow+Vector2(-6,7)]),GOLD,2.,true)
 var available:=("%d/%d"%[selected,r.waypoint]) in r.stones
 s.rule(Vector2(1359,674),368.,LINE)
 s.ui_tile(Realm.TRAVEL,available,Realm.TRAVEL.has_point(mouse))
 if r.map_notice or not available:
  s.middle(tr(r.map_notice) if r.map_notice else tr("Hoguera sin encender"),Vector2(1359,710),18,PALE,true)
 else:
  s.key_hint(Vector2(1359,709),button(s,"E","A","×"),tr("Viajar"),20,true)
 var here:bool=selected==r.id and r.goal==-1
 if here:
  player_marker(s,Vector2(1290,765),13)
  s.middle(tr("Estás aquí"),Vector2(1368,772),18,PALE,true)
 else:
  s.ui_tile(Realm.ROUTE,false,Realm.ROUTE.has_point(mouse))
  var erase:bool=r.goal!=-1 and selected in [r.id,r.goal]
  s.key_hint(Vector2(1359,772),button(s,"R","X","□"),tr("Borrar ruta") if erase else tr("Trazar ruta"),18,true)

const AXIS_Y:=478.
const SITE_NAMES:={"road":"Paso","fire":"Hoguera","vault":"Mazmorra","stairs":"Escalera","npc":"Habitante","lost_soul":"Alma","grave":"Tu alma"}

func scale_axis(s:Node2D)->void:
 var a:RefCounted=s.game.atlas
 var plan:Rect2=a.PLAN
 var left:=Vector2(plan.position.x,AXIS_Y)
 var right:=Vector2(plan.end.x,AXIS_Y)
 var c:Node2D=s.canvas
 c.draw_line(left,right,Color(PEARL,.83),1.25,true)
 var unit:float=a.scale_px()
 var step:=1.
 for interval:float in [0.1,0.2,0.5,1.,2.,5.,10.,20.,50.]:
  step=interval
  if unit*step>=11.: break
 var start:float=a.bounds().x
 var first:=ceili((a.world_x(left.x)-start)/step)
 var last:=floori((a.world_x(right.x)-start)/step)
 var player:float=a.screen_x(s.game.x)
 for i:int in range(first,last+1):
  var x:float=a.screen_x(start+i*step)
  var major:bool=i%10==0
  var h:=13. if major else 8. if i%5==0 else 4.
  var at:=Vector2(x,AXIS_Y+5.)
  c.draw_line(at,at+Vector2.DOWN*h,Color(PEARL,.76 if major else .32),1.,true)
  if major:
   s.middle(str(roundi(i*step)),at+Vector2(0,35),14,PALE)
 for side:int in [-1,1]:
  var edge:=left if side<0 else right
  s.heading(tr("O") if side<0 else tr("E"),edge+Vector2(side*59-18,8),23,PEARL,36,1)
  s.rule(edge+Vector2(side*18,0),44.,GOLD)
 if player>=left.x and player<=right.x:
  c.draw_texture_rect(s.glow,Rect2(player-112,AXIS_Y-19,224,38),false,Color(GOLD,.48))
  player_marker(s,Vector2(player,AXIS_Y),13,true)
 else:
  s.focus_mark(Vector2(800+signf(player-800.)*690,AXIS_Y),int(signf(player-800.)))

func local(s:Node2D,r:Realm,mouse:Vector2)->void:
 var g:Node=s.game
 var a:RefCounted=g.atlas
 var area:int=r.sector(g.x)
 var view:=Atlas.view(r.id,area)
 var tex:Texture2D=Art.Valley.VISTAS[area] if r.id==1 else Art.VIEWS[view/2]
 var src:=tex.get_size()*Vector2(1.,1. if r.id==1 else .5)
 var margin:Vector2=g.atlas_offset()
 var frame:=Rect2(-margin,Vector2(1600,900)+margin*2.)
 var width:float=minf(src.x,(src.y-12.)*frame.size.aspect())
 var x:float=(src.x-width)*inverse_lerp(a.bounds().x,a.bounds().y,a.center_x)
 s.canvas.draw_texture_rect_region(tex,frame,Rect2(x,src.y*(view%2)+6,width,src.y-12),Color("e0dce1"))
 if view<24 and view!=19:
  Motion.flock(s,Vector2(fposmod(s.clock*54.+484.,1680.),202.+23.*sin(s.clock)),s.clock,10.,Color("16142abb"),6)
 s.wash(Rect2(-margin,Vector2(frame.size.x,300.+margin.y)),Color("08080bef"),Color("08080b18"))
 s.wash(Rect2(-margin,Vector2(1050.+margin.x,frame.size.y)),Color("07070bd8"),Color("07070b00"),false)
 s.wash(Rect2(frame.position.x,260,frame.size.x,200),Color("07080d00"),Color("07080ddc"))
 s.wash(Rect2(frame.position.x,460,frame.size.x,frame.end.y-460.),Color("07080ddc"),INK)
 s.menu_embers(.72,false,true)
 for i:int in 40:
  var age:=fposmod(s.clock*(.047+i%4*.012)+i*.712,1.)
  Motion.sparkle(s,Vector2(45+posmod(i*719,1500)+22.*sin(age*4.+i),455.-age*390.),sin(PI*age)*2.8,GOLD)
 local_title(s,r.data[0],r.data[2])
 scale_axis(s)
 var plan:Rect2=a.PLAN
 if r.farm.y>0.:
  var west:float=maxf(plan.position.x,a.screen_x(r.farm.x))
  var east:float=minf(plan.end.x,a.screen_x(r.farm.y))
  if east>west:
   s.rule(Vector2((west+east)*.5,AXIS_Y-3.),east-west,RED)
   if east-west>50.: s.middle(tr("Coto"),Vector2((west+east)*.5,AXIS_Y-18.),15,RED,true)
 var last_above:float=-INF
 var last_low:float=-INF
 var last_below:float=-INF
 var focus:=Vector2.INF
 var selected:Dictionary={}
 var kinds:Dictionary={}
 a.targets.clear()
 for p:Dictionary in r.points:
  if not r.active(p): continue
  var kind:String=p.kind
  kinds[kind]=true
  var px:float=a.screen_x(p.x)
  if px<plan.position.x-1. or px>plan.end.x+1.: continue
  var fire:=kind=="fire"
  var below:bool=kind in ["vault","stairs","npc","grave"] or kind=="road" and (p.x-r.origin<4. or r.origin+r.data[2]-p.x<4.)
  if not fire and px-last_above<42.: below=true
  # Reservar la línea superior a las hogueras cuando coinciden varios hitos.
  if kind=="lost_soul" and Atlas.vault(r.id) and px>a.screen_x(r.origin+r.data[2]-8.)-42.: below=true
  var dy:=78. if below else -53. if fire else -43.
  if below and px-last_below<42.:
   if px-last_low>=42.:
    dy=120.
    last_low=px
   else:
    dy=-43.
    last_above=px
  elif below: last_below=px
  else: last_above=px
  var at:=Vector2(px,AXIS_Y+dy)
  a.targets[at]=p.x
  var active:bool=mouse.distance_to(at)<a.HIT_RADIUS or is_finite(r.point_x) and is_equal_approx(p.x,r.point_x)
  var lit:bool=fire and p.key in r.stones
  var ink:=GOLD if active or lit else PEARL
  var size:=34. if fire else 21. if kind=="lost_soul" else 26.
  if active:
   selected=p
   focus=at
  var foot:=Vector2(px,AXIS_Y)
  if absf(px-a.screen_x(g.x))>21.:
   s.diamond(foot,5.,INK)
   s.diamond(foot,3.8,ink)
  if lit or active: s.shine(at,40.,Color(GOLD,.37))
  if kind=="grave": s.grave_marker(at,1.42)
  else: icon(s,"soul" if kind=="lost_soul" else kind,at,size,ink)
  if fire:
   var baseline:=Vector2(clampf(px,185.,1415.),382.)
   s.atlas_caption(tr(p.label),baseline,21,GOLD if lit else PALE)
 if focus.is_finite(): highlight(s,follow(focus,s.clock),26.)
 else: last_focus=Vector2.INF
 for e:Dictionary in r.world[r.id].foes:
  var px:float=a.screen_x(e.x)
  if e.hp>0 and px>=plan.position.x and px<=plan.end.x:
   s.diamond(Vector2(px,AXIS_Y-12.),5.,RED)
 for at:float in [a.pins.get(a.region,INF),r.marker(g.x)]:
  if not is_finite(at): continue
  var px:float=a.screen_x(at)
  if px>=plan.position.x and px<=plan.end.x:
   icon(s,"pin",Vector2(px,AXIS_Y-19.),24.,GOLD)
 var name_text:String=tr(r.data[7].get_slice("|",area))
 var info:=tr("Posición actual")
 if not selected.is_empty():
  name_text=tr("%d almas")%r.grave.amount if selected.kind=="grave" else tr(selected.label)
  info=tr("%s   ·   %s   ·   %.1f m")%[tr(SITE_NAMES[selected.kind]),tr(selected.action),absf(selected.x-g.x)]
 elif a.on_plate(mouse):
  info=tr("Distancia   ·   %.1f m")%absf(a.world_x(mouse.x)-g.x)
  s.diamond(Vector2(mouse.x,AXIS_Y),6.,GOLD)
 s.middle(info,Vector2(800,646),18,GOLD,true)
 s.heading(name_text,Vector2(200,698),33,PEARL,1200,1)
 var legend_x:float=800.-91.*kinds.size()+29.
 for kind:String in SITE_NAMES:
  if not kinds.has(kind): continue
  if kind=="grave": s.grave_marker(Vector2(legend_x,783),.76)
  else: icon(s,"soul" if kind=="lost_soul" else kind,Vector2(legend_x,783),19.,PALE)
  s.txt(tr(SITE_NAMES[kind]),Vector2(legend_x+21,789),17,PALE,0,152,true)
  legend_x+=182.

extends "res://scripts/landscape.gd"

# El umbral se pinta entre el camino y los hitos, antes de los faroles y del jugador.
var jamb: Texture2D
var arch: ArrayMesh
# Profundidad y último canto de cada hilada, en el lienzo de la capilla.
const COURSES: Array[Vector2] = [
 Vector2(0,34), Vector2(28,55), Vector2(42,40), Vector2(46,156),
 Vector2(54,168), Vector2(66,160), Vector2(72,144), Vector2(79,152), Vector2(86,148), Vector2(93,92), Vector2(110,84),
 Vector2(116,98), Vector2(126,91), Vector2(132,76), Vector2(147,72),
 Vector2(155,57), Vector2(160,88), Vector2(164,104),
 Vector2(175,99), Vector2(189,81), Vector2(192,65), Vector2(203,59), Vector2(210,36), Vector2(222,0),
 Vector2(239,-8), Vector2(253,-36), Vector2(265,-33), Vector2(300,-61),
 Vector2(344,-90)
]

# La misma malla une las hiladas y conserva la proyección de paving() al mover la cámara.
const WIDTH := 7
const COVER: Array[float] = [0.,1.,1.,1.,.96,.68,0.]
const LIGHT: Array[float] = [1.,1.,1.,1.,1.08,.64,.84]
var points: PackedVector2Array = PackedVector2Array()
var texcoords: PackedVector2Array = PackedVector2Array()
var colors: PackedColorArray = PackedColorArray()
var indices: PackedInt32Array = PackedInt32Array()

func _init() -> void:
 super()
 refresh_jamb()
 var count: int = COURSES.size()*WIDTH
 points.resize(count)
 texcoords.resize(count)
 colors.resize(count)
 for i: int in count-WIDTH:
  if i%WIDTH==WIDTH-1: continue
  indices.append_array(PackedInt32Array([i,i+1,i+WIDTH,i+1,i+WIDTH+1,i+WIDTH]))

func refresh_jamb() -> void:
 if ResourceLoader.exists(WorldWeather.JAMB_PATH, "Texture2D"):
  jamb = load(WorldWeather.JAMB_PATH) as Texture2D
  arch = _arch_mesh()

func _arch_mesh() -> ArrayMesh:
 # El saliente crece hacia el camino. Bajo la ménsula se recupera el ancho
 # original antes de llegar al zócalo, sin desplazar el apoyo ni las raíces.
 var vertices := PackedVector2Array()
 var uv := PackedVector2Array()
 var faces := PackedInt32Array()
 var size: Vector2 = jamb.get_size()
 for y: float in [0.,370.,720.,size.y]:
  for x: float in [0.,510.,size.x]:
   var reach: float = maxf(0.,x-510.)*.32 if y<=370. else 0.
   var drop: float = 68. if y==370. else 0.
   vertices.append(Vector2(x+reach,y+drop))
   uv.append(PROP_TAG+Vector2(x,y)/size)
 for i: int in [0,1,3,4,6,7]:
  faces.append_array(PackedInt32Array([i,i+1,i+3,i+1,i+4,i+3]))
 var data: Array = []
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX] = vertices
 data[Mesh.ARRAY_TEX_UV] = uv
 data[Mesh.ARRAY_INDEX] = faces
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
 return mesh

# La luz de los faroles se dibuja después del material de la piedra.
func _sheltered(s: Node2D, tone: Color) -> Color:
 var direct: float = clampf(tone.get_luminance(),0.,1.)
 var shade: float = lerpf(.06,.19,direct)*(1.-s.atmosphere.flash*s.atmosphere.exposure)
 return tone.darkened(shade)

const Paths = preload("res://scripts/woodland_paths.gd")

func landmark(s: Node2D, p: Dictionary, tone: Color) -> void:
 if not shrine or p.area!=1 or p.kind not in ["road","vault"]:
  super.landmark(s,p,tone)
  return
 var realm: RefCounted = s.game.realm
 var foot: Vector2 = s.pos(p.x,0.)
 var base := foot-Vector2(0,8)
 var unit: float = s.u
 var shade := _sheltered(s,tone)
 if realm.id==p.area and is_equal_approx(p.x,realm.route_x):
  Motion.sparks(s,foot-Vector2(0,unit*.28),p.x,SUN,unit*1.9)
  s.shine(foot-Vector2(0,unit*.35),unit*(1.3+.12*cos(s.clock*2.7+p.x)),Color(SUN,.32))
 if p.kind=="vault":
  # La reja distingue los accesos subterráneos de los caminos abiertos.
  site(s,2,base,4.8*unit,shade,p.area)
  s.shine(base-Vector2(0,3.3)*unit,unit*.8,Color("ff564245"))
 elif p.value in [4,5,6] and valley_sign:
  var extent:=Vector2(2.67*unit*valley_sign.get_size().aspect(),2.67*unit)
  var dst:=Rect2(base-extent*Vector2(.5,1.),extent)
  outdoor(s,valley_sign,dst,Rect2(Vector2.ZERO,valley_sign.get_size()),shade.darkened(.14))
  if s.dusk>0.: s.shine(dst.position+extent*Vector2(.745,.24),.4*unit,Color(SUN,.23*s.dusk))
 else:
  valley_object(s,2,base,6.2*unit,shade)
  for side:int in [-1,1]:
   Paths.lantern(s,s.pos(p.x+side*2.52,0.)-Vector2(0,6),1.32*unit,shade)
 var start: float = maxf(realm.world_entry,p.get("lit_at",realm.world_entry))
 soul_entry(s,foot,3.4*unit,realm.soul_clock-start)

func scenery(s: Node2D, id: int, tone: Color, shift: float, sites: Array[Dictionary]) -> void:
 if id==1 and shrine:
  Paths.draw(s,Paths.VALLEY,shift,_sheltered(s,tone),sites,true)
 elif id==2:
  Paths.draw(s,Paths.LINDE,shift,tone,sites)
 else:
  super.scenery(s,id,tone,shift,sites)

func distant_landmarks(s: Node2D, area: int, district: RefCounted, tone: Color, level: float) -> void:
 # El horizonte de Linde ya incluye el claustro. Evitar el hielo y el torii aleatorios.
 if area!=2:
  super.distant_landmarks(s,area,district,tone,level)

# Robles en el borde de la vaguada, entre el claustro y los árboles del camino.
const DISTANT_OAKS: Array[Vector2] = [
 Vector2(26.,4.1), Vector2(63.,5.3), Vector2(98.,3.8), Vector2(142.,4.5),
 Vector2(167.,3.6), Vector2(209.,4.2), Vector2(246.,5.3), Vector2(284.,3.9),
 Vector2(322.,4.7), Vector2(358.,3.6), Vector2(381.,4.3)
]

func distant_oaks(s: Node2D, distance: float, tone: Color, level: float) -> void:
 for oak: Vector2 in DISTANT_OAKS:
  var dx: float = (oak.x-distance)*.34*s.u
  var h: float = oak.y*s.u
  if absf(dx)>800.+h*.5: continue
  var foot := Vector2(800.+dx,level-22.)
  # V=16 separa la bruma de los robles del tinte de las ramas cercanas.
  var src := Rect2((TREE_TAG+Vector2(0.,12.))*TREES.get_size(),Vector2(512.,512.))
  RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),
   Rect2(foot-Vector2(.5,1.)*h,Vector2.ONE*h),TREES.get_rid(),src,tone*Color("b1c2cc"),false,false)

func vegetation(s: Node2D, id: int, shift: float, tone: Color, level: float) -> void:
 if id!=2:
  super.vegetation(s,id,shift,tone,level)
  return
 distant_oaks(s,s.game.cam.x-shift,tone,level)
 linde_trees(s,shift,tone)

func linde_trees(s: Node2D, shift: float, tone: Color) -> void:
 for tree:Vector3 in Paths.LINDE_TREES:
  var x:float=shift+tree.x
  var rate:float=.62 if tree.y==Paths.SNAG else .84
  var dx:float=(x-s.game.cam.x)*rate
  if absf(dx)>18.: continue
  var foot:Vector2=s.pos(x,.08)
  foot.x=800.+dx*s.u
  var h:float=tree.z*s.u
  var src:=Rect2(512 if tree.y==Paths.SNAG else 0,0,512,512)
  outdoor(s,TREES,Rect2(foot-Vector2(.5,1.)*h,Vector2.ONE*h),src,tone*Color("aaa9ae"))

func trail(s: Node2D, tone: Color) -> void:
 super.trail(s,tone)
 var threshold: float = s.game.realm.THRESHOLD
 if absf(s.game.cam.x-threshold)>16.0 or s.chapel.gallery: return
 var foot: Vector2 = s.pos(threshold,0.)
 var pier: float = s.chapel.position.x+s.chapel.EAST_PILLAR*s.chapel.scale.x
 if jamb:
  # Conservar el paralaje del muro y dejar espacio para el primer poste de madera.
  pier = minf(pier-196.,foot.x-188.)
  var edge: float = clampf(pier,0.,1600.)
  s.chapel_bounds.size.x = edge
  s.chapel_bounds.visible = edge>0.
  s.stage_ink.set_shader_parameter(&"chapel_edge",edge)
  s.stage_ink.set_shader_parameter(&"land_edge",edge)
 var start: float = minf(pier-55.,foot.x-112.)
 if start<1680. and foot.x> -250.:
  _apron(s,foot,start)
 if not jamb or pier< -350. or pier>1800.: return
 var base := Vector2(pier,foot.y-32.)
 var scale_px: float = .45
 var placement := Transform2D(0.,Vector2.ONE*scale_px,0.,base-Vector2(424.,1506.)*scale_px)
 s.draw_texture_rect(s.glow,Rect2(base-Vector2(175,19),Vector2(415,43)),false,Color("100e11dc"))
 s.draw_mesh(arch,jamb,placement,s.chapel.modulate.lerp(tone,.45))

func _apron(s: Node2D, foot: Vector2, start: float, west: bool = false) -> void:
 var tint: Color = s.chapel.modulate
 var index: int = 0
 for row: Vector2 in COURSES:
  var depth: float = row.x
  var edge: float = 800.+(foot.x+row.y-800.)*(1.+(depth-51.)*.00155)
  var left: float = minf(start,edge-58.)
  for col: int in WIDTH:
   var x: float
   match col:
    0: x = left-75.
    1: x = left
    2: x = edge-49.
    3: x = edge-16.
    4: x = edge-4.
    5: x = edge+2.
    _: x = edge+27.
   if west: x = 1600.-x
   points[index] = Vector2(x,foot.y-51.+depth)
   texcoords[index] = Vector2(x/1672.,(728.+depth*213./344.)/941.)
   colors[index] = Color(tint*LIGHT[col],COVER[col])
   index+=1
 RenderingServer.canvas_item_add_triangle_array(s.get_canvas_item(),indices,points,colors,texcoords,
   PackedInt32Array(),PackedFloat32Array(),s.chapel.floor_source.get_rid())

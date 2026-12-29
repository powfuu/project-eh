extends "res://scripts/refuge_passage.gd"

const Map = preload("res://scripts/world_map.gd")
const FAR_CHERRIES: Array[Vector3] = [
 Vector3(-76.,3.4,BROAD), Vector3(-33.,2.8,SAPLING)
]
const CLEARING_WOOD: Array[Vector3] = [
 Vector3(-70.,Paths.OAK,5.6), Vector3(-42.,Paths.SNAG,6.1)
]
# Posición en metros, altura y recorte de la arboleda.
const TREELINE: Array[Vector3] = [
 Vector3(-79,8.4,1), Vector3(-62,9.3,3), Vector3(-29,8.6,1)
]
const NO_SITES: Array[Dictionary] = []

const CANOPY := Rect2(3,112,2166,499)
const FULL_CANOPY := Rect2(3,82,2166,638)
var canopy_region:Rect2=CANOPY
const BLOSSOMS: Array[Vector2] = [
 Vector2(123,221), Vector2(422,218), Vector2(656,291), Vector2(866,298),
 Vector2(1403,314), Vector2(1617,242), Vector2(1808,294), Vector2(2022,224)
]
var forest_art: Texture2D
# Perfil de la corteza de PonienteFlor en coordenadas de la lámina a media escala.
const BARK := [
 Vector2(247,301),Vector2(289,283),Vector2(325,276),Vector2(353,258),
 Vector2(378,253),Vector2(393,244),Vector2(443,235),Vector2(484,220),
 Vector2(516,172),Vector2(537,119),Vector2(534,105),Vector2(523,101),
 Vector2(500,113),Vector2(467,95),Vector2(421,91),Vector2(386,67),
 Vector2(351,53),Vector2(312,61),Vector2(351,34),Vector2(392,42),
 Vector2(425,72),Vector2(461,78),Vector2(451,63),Vector2(497,83),
 Vector2(516,66),Vector2(512,48),Vector2(548,59),Vector2(579,93),
 Vector2(606,60),Vector2(610,41),Vector2(682,41),Vector2(671,79),
 Vector2(707,68),Vector2(748,45),Vector2(789,41),Vector2(779,52),
 Vector2(810,57),Vector2(850,41),Vector2(871,41),Vector2(810,80),
 Vector2(762,86),Vector2(735,94),Vector2(717,119),Vector2(681,134),
 Vector2(657,160),Vector2(635,215),Vector2(644,243),Vector2(669,261),
 Vector2(719,275),Vector2(751,288),Vector2(807,303),Vector2(738,301),
 Vector2(699,296),Vector2(718,309),Vector2(639,305),Vector2(607,310),
 Vector2(549,305),Vector2(475,310),Vector2(412,306),Vector2(343,309),
 Vector2(365,294),Vector2(325,299)]
var bark_mesh: ArrayMesh
var bark_pose: Transform2D

func _build_bark()->void:
 var points:=PackedVector2Array(BARK)
 var uv:=PackedVector2Array()
 for point:Vector2 in points:
  uv.append(point*2./forest_art.get_size()-Vector2(0,6))
 var arrays:Array=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_INDEX]=Geometry2D.triangulate_polygon(points)
 bark_mesh=ArrayMesh.new()
 bark_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
var west_view: Polygon2D
var west_clip: Control

func mount_view(woodland:Parallax2D)->void:
 if not west_clip:
  west_clip=Control.new()
  west_clip.name="WestWindows"
  west_clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
  west_clip.clip_contents=true
  woodland.add_sibling(west_clip)
 if not west_view:
  west_view=Polygon2D.new()
  west_view.name="PonienteWindows"
  west_clip.add_child(west_view)
 elif west_view.get_parent()!=west_clip:
  west_view.reparent(west_clip,false)
 west_view.hide()
 if not forest_art: return
 var size:Vector2=canopy_region.size
 var vertices:=PackedVector2Array([Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)])
 west_view.polygons=[]
 west_view.vertex_colors=PackedColorArray()
 west_view.polygon=vertices
 for i:int in vertices.size(): vertices[i]+=canopy_region.position
 west_view.uv=vertices
 west_view.texture=forest_art
 west_view.scale=Vector2.ONE*750./size.y
const WEST_PORTAL: Texture2D = preload("res://art/mundo/refugio_ceniza/PortadaRota.png")

func refresh_jamb() -> void:
 super.refresh_jamb()
 if ResourceLoader.exists(WorldWeather.PONIENTE_FLOR_PATH,"Texture2D"):
  forest_art=load(WorldWeather.PONIENTE_FLOR_PATH) as Texture2D
  canopy_region=FULL_CANOPY
  _build_bark()
 elif ResourceLoader.exists(WorldWeather.PONIENTE_PATH,"Texture2D"):
  forest_art=load(WorldWeather.PONIENTE_PATH) as Texture2D
  canopy_region=CANOPY

func _canopy(s:Node2D, distance:float, floor_y:float, tone:Color, edge:float, reveal:float) -> void:
 # El claro mira al Refugio. Las ojivas aparecen al acercarse a Linde.
 var ratio:float=750./canopy_region.size.y
 var width:float=1600.-edge
 var entry:float=910./s.u
 # Al salir la costura por la izquierda, conservar la velocidad del umbral
 # y pasar al recorrido del fondo sin saltos de posición ni de velocidad.
 var span:float=80.-entry
 var run:float=maxf(distance-entry,0.)
 var ramp:float=4.
 var speed:float=(canopy_region.size.x-width/ratio-.5*ramp*s.u/ratio)/(span-.5*ramp)
 var blend:float=minf(run,ramp)
 var left:float=run*speed+(s.u/ratio-speed)*blend*(1.-.5*blend/ramp)
 # Reservar más recorrido para el tronco al cruzar el claro. Los dos
 # extremos conservan el encuadre y la velocidad de las zonas vecinas.
 var camera_x:float=distance+Map.FOREST_GATE
 var near_scroll:float=2.*smoothstep(-52.,-38.,camera_x)-smoothstep(-76.,-52.,camera_x)-smoothstep(-38.,-23.,camera_x)
 left+=78.*near_scroll/ratio
 # La encina entra por el borde de pantalla antes de alcanzar la ventana.
 # Pasar gradualmente al paralaje del arbolado cercano, sin mover el pilar.
 var approach:float=maxf(distance+Map.FOREST_GATE-(Map.WEST_EDGE-8.),0.)
 var easing:float=minf(approach,5.)
 var travel:float=approach-easing+easing*easing/10.
 left+=travel*(.5*s.u/ratio-speed)
 width=minf(width,(canopy_region.size.x-left)*ratio)
 var top:float=minf(-1.,floor_y-694.)
 var band:float=-6. if edge<= -110. else -4.
 var src:=Rect2(canopy_region.position.x+left,canopy_region.position.y+band*forest_art.get_height(),width/ratio,canopy_region.size.y)
 var profile:int=Valley.Profiles.VALLEY+1
 if edge<= -110.:
  s.stage_ink.set_shader_parameter(&"west_profile",profile)
  s.stage_ink.set_shader_parameter(&"land_scroll",left*ratio-edge)
 else:
  s.stage_ink.set_shader_parameter(&"east_profile",profile)
  s.stage_ink.set_shader_parameter(&"land_edge",-200.)
 RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),Rect2(edge,top,width,750),forest_art.get_rid(),src,tone,false,false)
 var origin:=Vector2(edge-left*ratio,top)-canopy_region.position*ratio
 bark_pose=Transform2D(0.,Vector2.ONE*ratio*2.,0.,origin)
 if west_clip and s.chapel_bounds.visible and s.game.tile==0:
  # El primer pilar de la fachada ocupa las columnas 0 a 108 de Capilla.
  var pillar:float=s.chapel.scroll_offset.x+54.*s.chapel.scale.x
  west_clip.size=Vector2(clampf(pillar,0.,1600.),900.)
  west_view.position=Vector2(edge-left*ratio,top)
  west_view.modulate=tone
  west_view.visible=pillar>0.
 var wind:float=Motion.give(s,WorldWeather.Body.LEAF)
 var drift:float=tanh(s.breeze()*wind)
 for i:int in BLOSSOMS.size():
  var tip:Vector2=origin+BLOSSOMS[i]*ratio
  if tip.x<edge or tip.x< -170. or tip.x>1700.: continue
  for j:int in 4:
   var seed:float=i*4.137+j*2.39
   var age:float=fposmod(s.clock*(.17+.025*sin(seed))+seed,1.)
   var phase:float=s.clock*2.5+seed
   var fall:=Vector2(42.*cos(seed)+age*(48.+80.*drift)+22.*sin(phase),age*245.+9.*cos(phase))
   var alpha:float=sin(PI*age)*.86*reveal*minf(1.,wind)
   Motion.falling_leaf(s,tip+fall,3.8+1.6*sin(seed),phase,Color(tone*Color("ffe0d9"),alpha))

# El portal tiene dos coordenadas en el atlas y un único encuadre al cruzarlo.
func draw(s:Node2D)->void:
 var r:RefCounted=s.game.realm
 if r.id==2 and r.returning_west and s.game.cam.x>r.linde_gate-16.:
  draw_west(s,r.linde_gate-Map.FOREST_GATE)
 else:
  super.draw(s)

func draw_west(s:Node2D, offset:float=0.)->void:
 var r:RefCounted=s.game.realm
 var x:float=s.game.cam.x-offset
 var distance:float=x-Map.FOREST_GATE
 var forest:float=smoothstep(1.,23.,distance)
 var foot:Vector2=s.pos(Map.WEST_EDGE+offset,0.)
 # El eje de la columna queda 48 px a la izquierda del corte del fondo.
 var pier:float=foot.x+48.
 var light:Color=s.daylight*Color.WHITE.lerp(s.WEATHER_LIGHT[s.climate()],s.weather_strength*.55)
 var tone:Color=light*Color.WHITE.lerp(Color("99aecf"),s.dusk)
 tone=tone.lerp(Color.WHITE,s.atmosphere.flash*.45)
 var reveal:float=smoothstep(-10.,10.,Map.WEST_EDGE-x)
 var scroll:float=(r.linde_gate+distance-r.THRESHOLD)*15.
 var depth:float=s.game.cam.y-s.game.camera_height()
 var floor_y:float=643.+depth*60.
 s.stage_ink.set_shader_parameter(&"land_scroll",scroll)
 s.stage_ink.set_shader_parameter(&"land_edge",pier)
 s.stage_ink.set_shader_parameter(&"refuge_edge",pier<1680.)
 s.stage_ink.set_shader_parameter(&"valley_stone",Color(tone,reveal*forest))
 s.stage_ink.set_shader_parameter(&"valley_finish",WorldWeather.VALLEY_EXPOSURE[s.climate()].y)
 var edge:float=clampf(800.-distance*s.u,-110.,1600.) if forest_art else 1600.
 if edge> -110.:
  panorama(s,Atlas.view(2,0),scroll,minf(-1.,floor_y-660.),tone)
 if edge<1600.:
  _canopy(s,distance,floor_y,tone,edge,reveal)
 # La bruma termina bajo la jamba, antes de las losas interiores.
 var outside:float=clampf(pier,0.,1600.)
 if outside>0.:
  s.wash(Rect2(0,0,outside,360),Color(Color("040813"),.51-.32*forest),Color("05051300"))
  s.wash(Rect2(0,floor_y-310,outside,400),Color(MIST,0),Color(MIST,.66-.44*forest))
 # La luz queda detrás de las ramas cercanas y se apaga en ambos umbrales.
 var clearing:float=forest*reveal
 if clearing>0.:
  var distance_light:Color=tone*Color("afbed1")
  s.wash(Rect2(0,0,outside,floor_y),Color(distance_light,.035*clearing),Color(distance_light,.22*clearing))
  cherry_edge(s,FAR_CHERRIES,offset,.08,Color(tone*Color("d4d2cb"),clearing))
  var light_x:float=800.+(-36.-x)*s.u*.22
  var haze:Color=tone*Color("ffebc1")
  s.draw_texture_rect(s.glow,Rect2(light_x-740.,floor_y-610.,1480.,890.),false,Color(haze,.34*clearing*(1.-s.dusk)))
 Motion.nature(s,1,floor_y,reveal)
 if distance<36.: distant_oaks(s,r.linde_gate+distance-r.world[2].origin,tone,floor_y,r.linde_gate)
 if distance<23.:
  var origin:float=Map.FOREST_GATE+offset+r.world[2].origin-r.linde_gate
  var depth_tint:=Color(tone,1.-smoothstep(-2.,14.,distance))
  linde_trees(s,origin,tone,r.linde_gate-r.world[2].origin)
  Paths.draw(s,Paths.LINDE,origin,depth_tint,NO_SITES)
 for tree:Vector3 in CLEARING_WOOD:
  var rate:float=.42 if tree.y==Paths.OAK else .085
  var planted:float=tree.x+offset
  var root:Vector2=tree_root(s,lerpf(s.game.cam.x,planted,rate),planted,1. if tree.y==Paths.SNAG else 0.,true)
  var wood_tint:Color=tone*Color("b8b2aa")
  if tree.y==Paths.SNAG:
   root.x+=260.
   wood_tint.a*=clearing
   if clearing<=0.: continue
  var h:float=tree.z*s.u
  if absf(root.x-800.)>800.+h*(.95 if wood_sheet else .5): continue
  if wood_sheet:
   var species:int=0 if tree.y==Paths.OAK else 1
   wood_parts[species].draw(s,wood_sheet,WOOD_CELLS[species],root,h,wood_tint,tree.x,Motion.give(s,WorldWeather.Body.BRANCH))
   continue
  var src:=Rect2(512 if tree.y==Paths.SNAG else 0,0,512,512)
  src.position+=(PROP_TAG+Vector2(0.,16.))*TREES.get_size()
  RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),
   oak_rect(root,h,tree.x),TREES.get_rid(),src,Color(tone*Color("ae8974"),wood_tint.a),false,false)
 if clearing>0.:
  var mist:Color=tone*Color("c4c6c7")
  s.wash(Rect2(0,floor_y-245.,outside,270.),Color(mist,0.),Color(mist,.25*clearing))
 # La bruma y el arbolado intermedio pasan detrás de la raíz, los cerezos próximos delante.
 if bark_mesh and canopy_region==FULL_CANOPY and edge<=-110. and clearing>0.:
  var relief:float=clearing*smoothstep(0.,6.,distance-910./s.u)
  s.draw_mesh(bark_mesh,forest_art,bark_pose,Color(tone,relief))
 # Prolongar el cerezo de la ventana occidental al otro lado de la jamba.
 # Mismo paralaje, altura y fase que en ChapelCherries, incluso fuera de la capilla.
 if slim_cherry and pier>0.:
  var travel:float=800.-s.center.x+offset*s.u
  var trunk:Vector2=Vector2(-194.-travel*.55,696.-(450.+s.game.camera_height()*s.u-foot.y)*.36)
  if trunk.x<2200. and trunk.x<pier+600.:
   slim_cherry.draw(s,grove_art,GROVE_CELLS[3],trunk,738.,tone*Color("cac2b5"),2.,Motion.give(s,WorldWeather.Body.BRANCH))
 for tree:Vector3 in TREELINE:
  var rate:float=.84
  var root:Vector2=tree_root(s,lerpf(s.game.cam.x,tree.x+offset,rate),tree.x+offset,rate)
  if absf(root.x-800.)<800.+tree.y*s.u*.94:
   var branches: ValleyBranches = slim_cherry if tree.z==3 else wide_cherry
   if branches:
    branches.draw(s,grove_art,GROVE_CELLS[int(tree.z)],root,tree.y*s.u,tone*Color("cdc5ba"),tree.x,Motion.give(s,WorldWeather.Body.BRANCH))
   else:
    valley_object(s,int(tree.z),root,tree.y*s.u,tone)
 _ground(s,offset,tone)
 if forest<1.:
  s.wash(Rect2(0,680,1600,220),Color("03050b00"),Color(Color("03050b"),.92*(1.-forest)))
 if pier> -400. and foot.x<1900.:
  # La hilada que pisa el personaje sobresale 163 px en la malla reflejada.
  _apron(s,Vector2(1600.-foot.x-163.,foot.y),1600.-foot.x-224.,true)
  if jamb:
   var base:=Vector2(pier,foot.y-32.)
   var scale_px:=Vector2(-.45,.45)
   var placement:=Transform2D(0.,scale_px,0.,base-Vector2(424.,1506.)*scale_px)
   s.draw_texture_rect(s.glow,Rect2(base-Vector2(240,19),Vector2(415,43)),false,Color("100e11dc"))
   s.draw_mesh(arch,WEST_PORTAL,placement,s.chapel.modulate.lerp(tone,.45)*Color("c9c6c5"))
 if absf(Map.FOREST_GATE-x)<16.:
  valley_object(s,2,s.pos(Map.FOREST_GATE+offset,0.)-Vector2(0,30),5.7*s.u,tone)
 Paths.draw(s,Paths.WEST,offset,_sheltered(s,tone),NO_SITES,true)

func _ground(s:Node2D, offset:float, tone:Color)->void:
 var r:RefCounted=s.game.realm
 var tint:Color=tone*Color("e4dfe2")
 s.stage_ink.set_shader_parameter(&"road_floor_tint",tint)
 var west:float=Map.FOREST_GATE+offset
 var cam:float=s.game.cam.x-west
 var phase:float=r.linde_gate-r.THRESHOLD
 # La piedra de Linde se introduce bajo la hierba por el mismo borde que en el Valle.
 var index:=floori(cam+phase)
 for i:int in range(index-14,mini(index+15,ceili(phase+20.))):
  var at:float=i-phase
  var a:Vector2=s.pos(west+at,0.)
  var b:Vector2=s.pos(west+at+1.,0.)
  b.x+=.35
  pavement(s,a,b,road_phase(i),road_phase(i+1),r.world[2].data[4],
   Color(tint,1.-smoothstep(18.,19.,at)),Color(tint,1.-smoothstep(18.,19.,at+1.)))
 var start:float=west+10.
 var length:float=Map.WEST_EDGE+offset-start
 index=floori(s.game.cam.x-start)
 for i:int in range(maxi(0,index-14),mini(int(length)+2,index+15)):
  var a:Vector2=s.pos(start+i,0.)
  var b:Vector2=s.pos(start+i+1.,0.)
  b.x+=.35
  var left:float=smoothstep(0.,8.,i)
  var right:float=smoothstep(0.,8.,i+1.) if i<length+1. else 0.
  pavement(s,a,b,road_phase(i),road_phase(i+1),-1,Color(tint,left),Color(tint,right))
 grass.draw(s,Valley.ROAD,start,length)

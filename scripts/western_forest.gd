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
const WEST_PORTAL: Texture2D = preload("res://art/mundo/refugio_ceniza/PortadaRota.png")

func refresh_jamb() -> void:
 super.refresh_jamb()
 if ResourceLoader.exists(WorldWeather.PONIENTE_FLOR_PATH,"Texture2D"):
  forest_art=load(WorldWeather.PONIENTE_FLOR_PATH) as Texture2D
  canopy_region=FULL_CANOPY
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
 var run:float=clampf(distance-entry,0.,span)
 var ramp:float=4.
 var speed:float=(canopy_region.size.x-width/ratio-.5*ramp*s.u/ratio)/(span-.5*ramp)
 var blend:float=minf(run,ramp)
 var left:float=run*speed+(s.u/ratio-speed)*blend*(1.-.5*blend/ramp)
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
 var pier:float=foot.x+174.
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
  cherry_edge(s,FAR_CHERRIES,offset,.21,Color(tone*Color("d4d2cb"),clearing))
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
  var rate:float=.42 if tree.y==Paths.OAK else .5
  var planted:float=tree.x+offset
  var root:Vector2=tree_root(s,lerpf(s.game.cam.x,planted,rate),planted,1. if tree.y==Paths.SNAG else 0.,true)
  var h:float=tree.z*s.u
  if absf(root.x-800.)>800.+h*(.95 if wood_sheet else .5): continue
  if wood_sheet:
   var species:int=0 if tree.y==Paths.OAK else 1
   wood_parts[species].draw(s,wood_sheet,WOOD_CELLS[species],root,h,tone*Color("b8b2aa"),tree.x,Motion.give(s,WorldWeather.Body.BRANCH))
   continue
  var src:=Rect2(512 if tree.y==Paths.SNAG else 0,0,512,512)
  src.position+=(PROP_TAG+Vector2(0.,16.))*TREES.get_size()
  RenderingServer.canvas_item_add_texture_rect_region(s.get_canvas_item(),
   oak_rect(root,h,tree.x),TREES.get_rid(),src,tone*Color("ae8974"),false,false)
 if clearing>0.:
  var mist:Color=tone*Color("c4c6c7")
  s.wash(Rect2(0,floor_y-245.,outside,270.),Color(mist,0.),Color(mist,.25*clearing))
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
  _apron(s,Vector2(1600.-foot.x,foot.y),1600.-pier-55.,true)
  if jamb:
   var base:=Vector2(pier,foot.y-32.)
   var scale_px:=Vector2(-.45,.45)
   var placement:=Transform2D(0.,scale_px,0.,base-Vector2(424.,1506.)*scale_px)
   s.draw_texture_rect(s.glow,Rect2(base-Vector2(240,19),Vector2(415,43)),false,Color("100e11dc"))
   s.draw_mesh(arch,WEST_PORTAL,placement,s.chapel.modulate.lerp(tone,.45))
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

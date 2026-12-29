extends RefCounted

const Valley=preload("res://scripts/bell_valley.gd")
const Motion=preload("res://scripts/world_motion.gd")
const WorldWeather=preload("res://scripts/world_weather.gd")
const Atlas=preload("res://scripts/territories.gd")
const TREES=preload("res://art/mundo/Arboles.png")
const SHRINE_PATH: String = "res://art/mundo/ValleSantuario.png"
const GROVE_PATH: String = WorldWeather.GROVE_PATH
const GROVE_CELLS: Array[Rect2] = [
 Rect2(150,30,325,608), Rect2(488,0,766,630),
 Rect2(15,650,602,596), Rect2(620,632,634,617)
]
const SHRINE_CELLS: Array[Rect2] = [
 Rect2(176,8,274,612), Rect2(551,0,703,632),
 Rect2(10,660,610,584), Rect2(729,646,417,596)
]
static var grove_art: Texture2D = load(GROVE_PATH) if ResourceLoader.exists(GROVE_PATH) else null
static var shrine: Texture2D = grove_art if grove_art else load(SHRINE_PATH)
static var torii: Texture2D = load(WorldWeather.TORII_PATH) if ResourceLoader.exists(WorldWeather.TORII_PATH) else null

static func valley_object(s:Node2D, cell:int, foot:Vector2, height:float, tint:Color)->void:
 if cell==2 and torii:
  var size:Vector2=torii.get_size()
  var scale_px:float=height/(size.y*.96)
  var rect:=Rect2(foot-size*Vector2(.5,.978)*scale_px,size*scale_px)
  var radius:=rect.size*Vector2(.205,.032)
  for side:int in [-1,1]:
   var anchor:=foot+Vector2(side*.33*rect.size.x,0.)
   s.draw_texture_rect(s.glow,Rect2(anchor-radius,radius*2.),false,Color("100c11ec"))
  outdoor(s,torii,rect,Rect2(Vector2.ZERO,size),tint)
  return
 var src:Rect2=GROVE_CELLS[cell] if grove_art else SHRINE_CELLS[cell]
 var extent:Vector2=src.size*(height/src.size.y)
 outdoor(s,shrine,Rect2(foot-extent*Vector2(.5,1.),extent),src,tint)
const GROUND=preload("res://art/mundo/Calzadas.png")
const ANGELS: Texture2D = preload("res://art/mundo/AngelesCaidos.png")
const FALLEN:Texture2D=preload("res://art/mundo/EstatuasDerrumbadas.png")
const GARGOYLES: Texture2D = preload("res://art/mundo/GargolasYRuinas.png")
const STATUE_HEIGHTS: Array[float] = [1.68,1.94,1.8,2.0,1.6,1.86,2.35,2.9,3.5]
const REFUGE_FRAMES: Array[int] = [0,6,3,7]
const STONE: Color = Color("b8bccb")
const CampRuins=preload("res://scripts/camp_ruins.gd")
const CAMP_VARIANTS:int=15
const SITES=preload("res://art/mundo/Hitos.png")
static var valley_sign:Texture2D=load(WorldWeather.SIGN_PATH) if ResourceLoader.exists(WorldWeather.SIGN_PATH) else null
const PEOPLE=preload("res://art/mundo/Viajeros.png")
const CUT:=[Rect2(0,0,573,497),Rect2(599,1,345,496),Rect2(970,0,566,495),Rect2(38,595,486,362),Rect2(571,505,366,501),Rect2(980,517,540,475)]
const VIEWS:=[
 preload("res://art/mundo/Horizonte0.png"),
 preload("res://art/mundo/Horizonte1.png"),
 preload("res://art/mundo/Horizonte2.png"),
 preload("res://art/mundo/Horizonte3.png"),
 preload("res://art/mundo/Horizonte4.png"),
 preload("res://art/mundo/Horizonte5.png"),
 preload("res://art/mundo/Horizonte6.png"),
 preload("res://art/mundo/Horizonte7.png"),
 preload("res://art/mundo/Horizonte8.png"),
 preload("res://art/mundo/Horizonte9.png"),
 preload("res://art/mundo/Horizonte10.png"),
 preload("res://art/mundo/Horizonte11.png"),
 preload("res://art/mundo/Horizonte12.png"),
 preload("res://art/mundo/Horizonte13.png"),
 preload("res://art/mundo/Horizonte14.png"),
 preload("res://art/mundo/Horizonte15.png"),
 preload("res://art/mundo/Horizonte16.png"),
 preload("res://art/mundo/Horizonte17.png"),
 preload("res://art/mundo/Horizonte18.png")
]
const RUINS=preload("res://art/mundo/Vestigios.png")
const RELICS=preload("res://art/mundo/Reliquias.png")
const PROPS:=[Rect2(5,89,502,323),Rect2(518,65,498,348),Rect2(1025,4,511,422),Rect2(120,438,283,584),Rect2(531,421,433,595),Rect2(1028,507,508,485)]
# Tall silhouette, small roadside detail, landmark spacing per district.
const DECOR:=[
 [],[0,6,26],[0,6,48],[1,7,12],[0,7,17],[10,6,24],[0,9,24],[0,8,26],[1,7,31],
 [2,10,26],[2,9,23],[2,8,14],[2,9,24],[3,10,37],[3,11,26],[3,9,27],[3,10,16],
 [4,7,39],[4,9,30],[4,10,16],[0,8,27],[5,6,21],[5,9,23],[10,11,26],[10,9,18]
]
const MIST:=Color("0a101d")
const SUN:=Color("ffe5a7")
const ICE:=Color("86f7ff")

static func panorama(s:Node2D,index:int,scroll:float,y:float,tone:Color,joining:bool=false,west:bool=false)->void:
 if index==0 and y<=0.:
  Valley.draw(s,y,tone,joining,west)
  return
 if y<=0.:
  s.stage_ink.set_shader_parameter(&"east_profile" if joining else &"west_profile",index if index<24 else 0)
 var sheet:Texture2D=VIEWS[index/2]
 var half:=sheet.get_height()*.5
 var src:=Rect2(0,half*(index%2)+6,sheet.get_width(),half-12.)
 var height:float=740. if y>0. else 694.
 var width:=maxf(1610.,src.size.x/src.size.y*height)
 var base:=floori(scroll/width)
 for i:int in range(base,base+2):
  var px:=i*width-scroll
  if px>=1600.: continue
  var dst:=Rect2(px,y,width+.6,height)
  var reverse:bool=posmod(i,2)==1
  if y>0.:
   if reverse: dst.size.x*=-1
   s.canvas.draw_texture_rect_region(sheet,dst,src,tone)
   continue
  var x0:float=1. if reverse else 0.
  var x1:float=1.-x0
  var band:float=6. if west else 4. if joining else 2.
  var y0:float=src.position.y/sheet.get_height()-band
  var y1:float=src.end.y/sheet.get_height()-band
  var corners:=PackedVector2Array([dst.position,Vector2(dst.end.x,y),dst.end,Vector2(px,dst.end.y)])
  var uv:=PackedVector2Array([Vector2(x0,y0),Vector2(x1,y0),Vector2(x1,y1),Vector2(x0,y1)])
  s.draw_colored_polygon(corners,tone,uv,sheet)

func view_at(r:RefCounted,area:int,x:float)->int:
 var district:RefCounted=r.world[area]
 var sector:int=clampi(floori(3.*(x-district.origin)/district.data[2]),0,2)
 return Atlas.view(area,sector)

func draw(s:Node2D)->void:
 var g:Node=s.game
 var r:RefCounted=g.realm
 if r.world.is_empty(): return
 var x:float=g.cam.x
 var area:int=maxi(1,r.area_at(x))
 var current:RefCounted=r.world[area]
 var entrance:float=x-r.THRESHOLD
 var entry:bool=entrance<17.
 var reveal:float=smoothstep(-17.,12.,entrance) if entry else 1.
 var depth:float=g.cam.y-g.camera_height()-g.camera_ground(x)
 var floor_y:float=643.+depth*60.
 var scroll:float=entrance*15.
 var top:float=minf(-1.,floor_y-660.)
 var edge:float=current.origin
 var left:int=current.west
 var right:int=area
 if x>current.origin+current.data[2]*.5:
  edge+=current.data[2]
  left=area
  right=current.east
 var joining:bool=left>0 and right>0 and absf(x-edge)<14.
 var weight:float=smoothstep(-12.,12.,x-edge)
 var indoor:float=float(area>=Atlas.FIRST_VAULT)
 if joining: indoor=lerpf(float(left>=Atlas.FIRST_VAULT),float(right>=Atlas.FIRST_VAULT),weight)
 # El jugador puede estar bajo techo mientras la cámara aún muestra cielo entre las siluetas.
 if indoor<1. and not s.world_sky.visible:
  s.world_sky.show()
  s.world_sky.update_light(s.clock,800.-s.center.x,s.daylight,s.dusk,s.climate(),s.weather_strength,s.atmosphere.flow,s.atmosphere.flash)
 var weather:Color=Color.WHITE.lerp(s.WEATHER_LIGHT[s.climate()],s.weather_strength*.55)
 var outdoor:Color=s.daylight*weather*Color.WHITE.lerp(Color("99aecf"),s.dusk)
 # Entrada y salida graduales, sin alterar la hora ni el clima de las zonas vecinas.
 var inside:float=smoothstep(0.,10.,minf(entrance,r.world[1].origin+r.world[1].data[2]-x))
 var exposure:Vector2=WorldWeather.VALLEY_EXPOSURE[s.climate()]
 s.atmosphere.exposure=lerpf(1.,exposure.x,inside)
 s.stage_ink.set_shader_parameter(&"valley_finish",exposure.y)
 # Luz indirecta del cielo en las sombras al caer el sol.
 outdoor+=Color(.090,.103,.106,0.)*(inside*s.dusk*s.dusk)
 var tone:Color=outdoor.lerp(Color.WHITE.lerp(s.daylight,.14),indoor)
 tone=tone.lerp(Color.WHITE,s.atmosphere.flash*.45*s.atmosphere.exposure)
 var view:int=view_at(r,area,x)
 s.stage_ink.set_shader_parameter(&"land_scroll",scroll)
 var mine_crossing:bool=joining and left==1 and Valley.mine_edge!=null
 s.stage_ink.set_shader_parameter(&"refuge_edge",entry or mine_crossing)
 if entry:
  # Cerrar el último arco sobre su pilar, donde la piedra oculta la unión.
  var pillar:float=clampf(s.chapel.position.x+s.chapel.EAST_PILLAR*s.chapel.scale.x,0.,1600.)
  s.chapel_bounds.size.x=pillar
  s.chapel_bounds.visible=pillar>0.
  s.stage_ink.set_shader_parameter(&"chapel_edge",pillar)
  s.stage_ink.set_shader_parameter(&"land_edge",pillar)
  panorama(s,0,scroll,top,tone,true)
 elif joining:
  panorama(s,view_at(r,left,x),scroll,top,tone,false,true)
  s.stage_ink.set_shader_parameter(&"land_edge",s.pos(edge,0.).x if mine_crossing else 800.+(edge-x)*100.)
  panorama(s,view_at(r,right,x),scroll,top,tone,true)
 elif Atlas.vault(area):
  var rooms:Array=Atlas.VAULTS[area-Atlas.FIRST_VAULT][3]
  var distance:float=(x-current.origin)*3./current.data[2]
  var boundary:int=clampi(roundi(distance),1,2)
  var delta:float=(distance-boundary)*current.data[2]/3.
  if absf(delta)<10.:
   s.stage_ink.set_shader_parameter(&"land_edge",800.-delta*100.)
   panorama(s,rooms[boundary-1],scroll,top,tone,false,true)
   panorama(s,rooms[boundary],scroll,top,tone,true)
  else:
   panorama(s,rooms[clampi(floori(distance),0,2)],scroll,top,tone)
 else:
  panorama(s,view,scroll,top,tone)
 var valley:float=reveal*(1.-smoothstep(-12.,12.,x-r.world[1].origin-r.world[1].data[2])) if area==1 or (joining and left==1) else 0.
 s.stage_ink.set_shader_parameter(&"valley_stone",Color(tone,valley))
 # La jamba cubre el final de la bruma, incluso con el paralaje del muro.
 var outer_edge:float=clampf(s.pos(r.THRESHOLD,0.).x-188.,0.,1600.) if entry else 0.
 if outer_edge<1600.:
  s.wash(Rect2(outer_edge,0,1600.-outer_edge,360),Color(Color("040813"),.51*reveal-.36*valley),Color("05051300"))
  s.wash(Rect2(outer_edge,floor_y-310,1600.-outer_edge,400),Color(MIST,0),Color(MIST,.66*reveal-.45*valley))
 if joining:
  Motion.nature(s,view_at(r,left,x),floor_y,1.-weight)
  Motion.nature(s,view_at(r,right,x),floor_y,weight)
 else: Motion.nature(s,view,floor_y,reveal)
 if valley>0.: Valley.air(s,floor_y,valley)
 if not entry: s.atmosphere.layer(s,false)
 var first:int=maxi(1,r.area_at(x-50.))
 var region:int=first
 while region>0:
  var district:RefCounted=r.world[region]
  if district.origin>x+50.: break
  if region!=1 or not shrine: distant_landmarks(s,region,district,tone,floor_y)
  vegetation(s,region,district.origin,tone,floor_y)
  if region!=1 or not shrine:
   Motion.fixtures(s,view_at(r,region,x),floor_y,tone,district.origin,district.data[2])
  if not Atlas.inn(region): scenery(s,region,tone,district.origin,district.points)
  region=district.east
 if entry and s.chapel.gallery: s.chapel.gallery.draw_gate(s,tone)
 if mine_crossing:
  var foot:Vector2=s.pos(edge,0.)
  var height:float=maxf(900.,foot.y+70.)
  var width:float=height*.48
  outdoor(s,Valley.mine_edge,Rect2(foot-Vector2(width*.48,height),Vector2(width,height)),Rect2(650,0,604,1254),tone)
 trail(s,tone)
 grass.draw(s,Valley.ROAD,r.world[1].origin,r.world[1].data[2])
 if not entry: s.draw_tracks()
 s.wash(Rect2(0,680,1600,220),Color("03050b00"),Color(Color("03050b"),.92*reveal-.52*valley))
 if entry and g.tile==1:
  refuge_shrine(s)
 region=first
 while region>0:
  var district:RefCounted=r.world[region]
  if district.origin>x+13.: break
  for site:Dictionary in district.points:
   if absf(site.x-x)>13.: continue
   if site.kind=="lost_soul":
    fallen_angel(s,site,s.pos(site.x,0.0),(site.area*5+site.value*4)%9)
   if r.active(site): landmark(s,site,tone)
  region=district.east
 if entry and s.chapel.gallery and s.climate()==s.Air.SNOW:
  # La nieve sobre las aristas del portal compite con la silueta del jugador.
  # Una capa de bruma entre el portal y los actores se disipa al dejar el umbral.
  var density:float=smoothstep(-12.,-4.,entrance)*(1.-smoothstep(4.,12.,entrance))
  var veil:=Color(MIST,.28*density*s.weather_strength*(1.-s.dusk))
  var height:float=s.pos(0.,0.).y-126.
  s.wash(Rect2(0,height-310.,1600,310.),Color(MIST,0.),veil)
  s.wash(Rect2(0,height,1600,190.),veil,Color(MIST,0.))

# Las tres siluetas se leen antes de alcanzar cada tercio del camino.
const LANDMARKS:=[.20,.50,.85]

func distant_landmarks(s:Node2D,area:int,district:RefCounted,tone:Color,level:float)->void:
 if Atlas.inn(area): return
 var width:float=district.data[2]
 var parent:int=Atlas.parent(area)
 if Atlas.vault(parent): parent=Atlas.VAULTS[parent-Atlas.FIRST_VAULT][1]
 var motif:int=DECOR[parent][0]
 if motif>=6: motif=parent%6
 for i:int in LANDMARKS.size():
  var at:float=district.origin+width*LANDMARKS[i]
  var dx:float=at-s.game.cam.x
  if absf(dx)>32.: continue
  var unit:int=motif if i==1 else (motif+area+i+1)%6
  var h:float=s.u*(8.4 if i==1 else 5.2)*(.72 if area>=Atlas.FIRST_VAULT else 1.)
  var foot:=Vector2(800.+dx*s.u*.59,level-48.)
  var src:=Rect2(512*(unit%3)+2,512*(unit/3),508,508)
  var shade:Color=tone*Color("787887")
  shade.a*=.68*(1.-smoothstep(24.,32.,absf(dx)))
  outdoor(s,RUINS,Rect2(foot-Vector2(h*.5,h),Vector2(h,h)),src,shade)

func vegetation(s:Node2D,id:int,shift:float,tone:Color,level:float)->void:
 if id>=Atlas.FIRST_VAULT: return
 var tree:int=Atlas.LAND[id][5]
 if tree<0: return
 if id==1:
  if shrine:
   grove(s,tree,tone,.58,17.28,5.6,level-32,id,shift)
  grove(s,tree,tone,.86 if shrine else .72,29.,8.7 if shrine else 5.2,level-12,id,shift)
  return
 var thick:bool=id in [2,7,10,21]
 grove(s,tree,tone,.49,9.3 if thick else 20.1,3.8,level-61,id,shift)
 grove(s,tree,tone,.84,13.3 if thick else 29.6,7.6 if thick else 5.85,level-27,id,shift)

func foreground(s:Node2D)->void:
 var r:RefCounted=s.game.realm
 if r.world.is_empty(): return
 var x:float=s.game.cam.x
 var left:int=maxi(1,r.area_at(x-12.))
 var right:int=maxi(1,r.area_at(x+12.))
 var reveal:float=smoothstep(-17.,12.,x-r.THRESHOLD)
 if left==right:
  Motion.foreground(s,view_at(r,left,x),reveal)
 else:
  var blend:float=smoothstep(-12.,12.,x-r.world[right].origin)
  Motion.foreground(s,view_at(r,left,x),1.-blend)
  Motion.foreground(s,view_at(r,right,x),blend)

# El paralaje solo mueve X. Los pies lejanos quedan bajo el borde opaco
# del camino, los cercanos siguen la cota de plantación con margen de raíz.
static func tree_root(s:Node2D, projected:float, planted:float, rate:float, forest:bool=false)->Vector2:
 var low:float=-.67 if forest else -.08
 var ground:float=low
 if rate>=.7:
  ground=minf(s.game.realm.elevation(planted)+.05,low+.37)
 return s.center+Vector2(projected,-ground)*s.u

func grove(s:Node2D,tree:int,tone:Color,rate:float,pitch:float,height:float,level:float,id:int,shift:float)->void:
 var x:float=(s.game.cam.x-shift)*rate
 var u:float=s.u
 var index:=floori(x/pitch)
 var stamp:float=s.clock
 var sway:float=WorldWeather.give(WorldWeather.Body.BRANCH,s.climate(),s.weather_strength)
 var cherry:bool=id==1 and shrine!=null
 var trees:Array[Vector2]=Valley.FAR_TREES if rate<.6 else Valley.NEAR_TREES
 for k:int in range(0 if cherry else index-2,trees.size() if cherry else index+4):
  var n:float=sin(k*82.71+rate*30+id)
  var at:float=trees[k].x*rate if cherry else k*pitch+n*pitch*.25+pitch*.27
  if at<0. or at>=Atlas.LAND[id][2]*rate: continue
  var px:float=800+(at-x)*u
  var size:float=trees[k].y*u if cherry else height*u*(1.+.26*n)
  var margin:float=size*.94 if id==1 else 480.
  if px< -margin or px>1600.+margin: continue
  var foot:float
  if cherry:
   var projected:float=s.game.cam.x+at-x
   # El paralaje cambia la X visible, nunca la cota de plantación.
   var root:Vector2=s.pos(shift+trees[k].x,.12)
   root.x=s.center.x+projected*u
   px=root.x
   foot=root.y
  else:
   var depth:float=s.game.realm.elevation(at/rate+shift)*rate
   foot=level-depth*u+s.game.realm.elevation(s.game.cam.x)*rate*u
  var sheet:Texture2D=shrine if cherry else TREES
  var wide:bool=(k==2 or k==6) if rate<.6 else (k==1 or k==4 or k==7)
  var region:Rect2=GROVE_CELLS[1 if wide else 3] if cherry and grove_art else SHRINE_CELLS[1]
  var cell:=Vector2(tree%3,tree/3)
  var tint:Color=tone*Color("939da9" if rate<.6 else "b4b1b8")
  if cherry and rate<.6:
   tint=tone*Color("b8b6baff")
  if cherry and grove_art:
   var branches: ValleyBranches = slim_cherry if region.position.y>0. else wide_cherry
   if rate>.6 and trees[k].x==60. and cascade_cherry:
    branches=cascade_cherry
    tint=tone*Color("d4c3ce")
   # La fase del viento pertenece al árbol, independientemente de su profundidad.
   branches.draw(s,sheet,region,Vector2(px,foot),size,tint,at if rate<.6 else trees[k].x,sway)
  else:
   var wind:float=(sin(stamp*1.6+at)+.32*sin(stamp*3.+n))*.012*sway+.02*s.breeze()*minf(1.,sway)
   # Root stays fixed. The crown bends farther than the lower branches.
   var last:=Vector2(px,foot)
   var half:=Vector2(size*.5*(region.size.aspect() if cherry else 1.),0.)
   var span:Vector2=region.size/sheet.get_size() if cherry else Vector2(1./3.,.5)
   var start:Vector2=region.position/sheet.get_size() if cherry else cell*span
   if cherry: start.y+=8.
   for step:int in range(1,9):
    var t:=step/8.
    var lag:float=.004*sway*(sin(stamp*1.6+at-t*.85)-sin(stamp*1.6+at))
    var next:=Vector2(px+(wind+lag)*size*t*t,foot-size*t)
    var uv:=TREE_TAG+start+Vector2(0,(1.-t)*span.y)
    var du:=Vector2(span.x,0)
    var dv:=Vector2(0,span.y/8.)
    s.draw_colored_polygon(PackedVector2Array([next-half,next+half,last+half,last-half]),tint,PackedVector2Array([uv,uv+du,uv+du+dv,uv+dv]),sheet)
    last=next
  if rate>.6 and tree in [0,1,4]:
   for leaf:int in 3:
    var phase:float=stamp*.23+at+leaf*.33
    var life:float=fposmod(phase,1.)
    var drift:float=sin(phase*8.)*.07+s.breeze()*.12
    var point:=Vector2(px+size*(drift*sway+.17*(leaf-1)),foot-size*.78*(1.-life))
    var color:Color=tint*Color("ffe2db" if cherry else "b49867" if tree!=4 else "8196ac")
    color.a*=sin(life*PI)
    Motion.falling_leaf(s,point,4.2,phase*9.,Motion.rime(s,color))

const ValleyGrass = preload("res://scripts/valley_grass.gd")
var grass: ValleyGrass = ValleyGrass.new(Valley.ROAD,ROAD_TAG+Vector2(0.,4.),road_phase)

# Longitudes alternas sin salto de UV en las juntas ni cambio de apoyo.
static func road_phase(index:int)->float:
 var cycle:int=posmod(index,ValleyGrass.CYCLE)
 if cycle<=16: return 1.-cycle/16.
 if cycle<=37: return (cycle-16)/21.
 if cycle<=56: return 1.-(cycle-37)/19.
 return (cycle-56)/18.

func trail(s:Node2D,tone:Color)->void:
 var r:RefCounted=s.game.realm
 var index:int=floori(s.game.cam.x-r.THRESHOLD)
 var tint:Color=tone*Color("e4dfe2")
 s.stage_ink.set_shader_parameter(&"road_floor_tint",tint)
 # Bajo la galería el valle debe ser opaco antes del pilar, incluso con
 # la diferencia de paralaje entre el muro y el plano de los pies.
 var first:int=-4 if s.chapel.gallery else -1
 for i:int in range(maxi(first,index-13),index+14):
  var x:float=r.THRESHOLD+i
  var a:Vector2=s.pos(x,0.)
  var b:Vector2=s.pos(x+1.,0.)
  b.x+=.35
  var west:int=maxi(1,r.area_at(x-4.))
  var east:int=maxi(1,r.area_at(x+4.))
  var left:int=-1 if west==1 else r.world[west].data[4]
  var right:int=-1 if east==1 else r.world[east].data[4]
  var boundary:float=r.world[east].origin-r.THRESHOLD
  var n:int=i

  var u0:float=road_phase(n)
  var u1:float=road_phase(n+1)
  var mix_a:float=smoothstep(-4.,4.,i-boundary) if left!=right else 0.
  var mix_b:float=smoothstep(-4.,4.,i+1.-boundary) if left!=right else 0.
  if i==first:
   pavement(s,a,b,u0,u1,left,Color(tint,0.),tint)
  elif left==-1 and mix_b>0. and mix_a<1.:
   pavement(s,a,b,u0,u1,left,tint,tint,Vector2(mix_a,mix_b))
  elif mix_a<1.: pavement(s,a,b,u0,u1,left,tint,tint)
  if mix_b>0.: pavement(s,a,b,u0,u1,right,Color(tint,mix_a),Color(tint,mix_b))

const VALLEY_LEVELS:=[-118.,-62.,116.,310.]
const VALLEY_BANDS:=[.001,.25,.71,.999]
const LEVELS:=[-79.,-31.,185.,465.]
const BANDS:=[.006,.046,.244,.006]

func pavement(s:Node2D,a:Vector2,b:Vector2,u0:float,u1:float,ground:int,ca:Color,cb:Color,join:Vector2=Vector2.ZERO)->void:
 var levels:Array=VALLEY_LEVELS if ground==-1 else LEVELS
 var texture:Texture2D=Valley.ROAD if ground==-1 else GROUND
 for row:int in 3:
  var top:=Vector2(0,levels[row])
  var bottom:=Vector2(0,levels[row+1]+.4)
  if ground==-1 and row==2:
   bottom.y=maxf(bottom.y,901.-minf(a.y,b.y))
  var v0:float=VALLEY_BANDS[row] if ground==-1 else ground*.25+BANDS[row]
  var v1:float=VALLEY_BANDS[row+1] if ground==-1 else ground*.25+BANDS[row+1]
  var vertices:=PackedVector2Array([a+top,b+top,b+bottom,a+bottom])
  if join!=Vector2.ZERO and row<2:
   # La hierba termina debajo del borde opaco de la piedra.
   var rise:float=(-31.-levels[row])
   vertices[0].y+=rise*join.x
   vertices[1].y+=rise*join.y
   if row==0:
    vertices[2].y+=31.*join.y
    vertices[3].y+=31.*join.x
  var fade:bool=row==0 and ground!=-1
  var colors:=PackedColorArray([Color(ca,0.) if fade else ca,Color(cb,0.) if fade else cb,cb,ca])
  if ground==-1:
   v0+=2.
   v1+=2.
  var uv:=PackedVector2Array([ROAD_TAG+Vector2(u0,v0),ROAD_TAG+Vector2(u1,v0),ROAD_TAG+Vector2(u1,v1),ROAD_TAG+Vector2(u0,v1)])
  s.draw_polygon(vertices,colors,uv,texture)

static func outdoor(canvas:Node2D,tex:Texture2D,dst:Rect2,src:Rect2,tint:Color,area:int=0)->void:
 # El shader elimina la etiqueta antes de muestrear el atlas.
 var tag:Vector2=STONE_TAG if tex==PEOPLE else PROP_TAG
 if tex==torii: tag.y+=12.
 elif tex==shrine or tex==valley_sign: tag.y+=8.
 if tex==SITES and src==CUT[5]:
  tag.y=8. if area in [9,10,11,12,21] else 6.
 src.position+=tag*tex.get_size()
 RenderingServer.canvas_item_add_texture_rect_region(canvas.get_canvas_item(),dst,tex.get_rid(),src,tint,false,false)

static func site(s:Node2D,i:int,p:Vector2,h:float,col:Color,area:int=0)->void:
 var src:Rect2=CUT[i]
 var w:=h*src.size.x/src.size.y
 var dst:=Rect2(p-Vector2(w*.5,h),Vector2(w,h))
 if s.canvas==s and s.material!=null:
  outdoor(s,SITES,dst,src,col,area)
 else:
  s.canvas.draw_texture_rect_region(SITES,dst,src,col)

# Cada velo tiene dos bordes transparentes y un hilo de luz central.
const SOUL_STEPS: int = 20
const SOUL_PEARL: Color = Color("fffbed")
const SOUL_MIST: Color = Color("a5bfd8")
var soul_vertices: PackedVector2Array = PackedVector2Array()
var soul_colors: PackedColorArray = PackedColorArray()
var soul_indices: PackedInt32Array = PackedInt32Array()

const ASH_DURATION: float = 1.55
var angel_dust: Array[PackedVector4Array] = []

const ValleyBranches = preload("res://scripts/valley_branches.gd")
var wide_cherry: ValleyBranches
var cascade_cherry: ValleyBranches
var slim_cherry: ValleyBranches

func _init()->void:
 if grove_art:
  wide_cherry = ValleyBranches.new(GROVE_CELLS[1],grove_art.get_size(),TREE_TAG)
  # V=20 identifica el cerezo junto a la segunda cascada.
  cascade_cherry = ValleyBranches.new(GROVE_CELLS[1],grove_art.get_size(),TREE_TAG+Vector2(0,8))
  slim_cherry = ValleyBranches.new(GROVE_CELLS[3],grove_art.get_size(),TREE_TAG)
 prepare_angel_dust()
 soul_vertices.resize((SOUL_STEPS+1)*3)
 soul_colors.resize(soul_vertices.size())
 for i: int in range(SOUL_STEPS):
  for edge: int in range(2):
   var k: int = i*3+edge
   soul_indices.append_array(PackedInt32Array([k,k+1,k+3,k+1,k+4,k+3]))

func soul_veil(s: Node2D, core: Vector2, height: float, width: float, t: float, ink: Color, tip:Color=Color.TRANSPARENT)->void:
 var clear: Color = Color(ink,0.0)
 for i: int in range(SOUL_STEPS+1):
  var v: float = float(i)/SOUL_STEPS
  var sway: float = sin(t-v*6.0)+0.38*sin(t*1.6-v*11.0)
  var center: Vector2 = core+Vector2(sway*v*height*0.23,-height*v)
  var half: Vector2 = Vector2.RIGHT*width*(1.0-v)*(0.76+0.24*cos(t-v*9.0))
  var k: int = i*3
  soul_vertices[k]=center-half
  soul_vertices[k+1]=center
  soul_vertices[k+2]=center+half
  var tone:Color=ink.lerp(tip,smoothstep(.04,.74,v)) if tip.a>0. else ink
  var rim:Color=Color(tone,0.) if tip.a>0. else clear
  soul_colors[k]=rim
  soul_colors[k+1]=Color(tone,ink.a*(1.0-v*v))
  soul_colors[k+2]=rim
 RenderingServer.canvas_item_add_triangle_array(s.canvas.get_canvas_item(),soul_indices,soul_vertices,soul_colors)

var statue_cells: Array[Rect2] = []
var statue_bases: Array[float] = []

func statue_base(atlas:Image,cell:Rect2i)->float:
 for y:int in range(cell.end.y-1,cell.position.y-1,-1):
  for x:int in range(cell.position.x,cell.end.x,3):
   if atlas.get_pixel(x,y).a>.5:
    return float(y+1-cell.position.y)/cell.size.y
 return 1.
const TREE_TAG:=Vector2(-4.,4.)
const PROP_TAG:=Vector2(-4.,2.)
const STONE_TAG:=Vector2(-4.,0.)
const ROAD_TAG:=Vector2(-12.,0.)
const STATUE_TAG:=Vector2(-6.,0.)
const RUBBLE_TAG:=Vector2(-8.,0.)
var statue_faces:Array[PackedVector2Array]=[]
var rain_hits:Array[PackedVector2Array]=[]
var rain_gaps:Array[PackedVector3Array]=[]
var rubble_hits:Array[PackedVector2Array]=[]
var rubble_bounds:Array[Rect2]=[]
var no_gaps:=PackedVector3Array()
var statue_uv: Array[PackedVector2Array] = []
var statue_quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
var shards: PackedVector2Array = PackedVector2Array()
var shard_uv: Array[PackedVector2Array] = []
var shard_indices: PackedInt32Array = PackedInt32Array()
var volume_uv: Array[PackedVector2Array] = []
var volume_points:=PackedVector2Array()
var volume_colors:=PackedColorArray()
var settled_points:Array[PackedVector2Array]=[]
var settled_colors:Array[PackedColorArray]=[]
var fallen_uv:Array[PackedVector2Array]=[]
var shard_vertices: PackedVector2Array = PackedVector2Array()
var shard_colors: PackedColorArray = PackedColorArray()

var block_starts: PackedInt32Array = PackedInt32Array()
var block_centers: PackedVector2Array = PackedVector2Array()
var supports: Array[PackedVector2Array] = []
var settled_faces: Array[PackedVector2Array] = []
var settled_cuts: Array[PackedVector2Array] = []
var solid_edges: PackedColorArray = PackedColorArray()
var cut_vertices: PackedVector2Array = PackedVector2Array()
var cut_colors: PackedColorArray = PackedColorArray()

# Intersección de las mediatrices para formar bloques convexos sin huecos.
func stone_block(origin: Vector2, seeds: PackedVector2Array)->PackedVector2Array:
 var cell: PackedVector2Array = PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 for other: Vector2 in seeds:
  if other==origin: continue
  var normal: Vector2 = other-origin
  var mid: Vector2 = (origin+other)*0.5
  var clipped: PackedVector2Array = PackedVector2Array()
  var prev: Vector2 = cell[-1]
  var d: float = normal.dot(prev-mid)
  for point: Vector2 in cell:
   var next: float = normal.dot(point-mid)
   if (d>0.0)!=(next>0.0): clipped.append(prev.lerp(point,d/(d-next)))
   if next<=0.0: clipped.append(point)
   prev=point
   d=next
  cell=clipped
 # Ambos bloques recorren la misma grieta en sentidos opuestos.
 var split:=PackedVector2Array()
 for i:int in cell.size():
  var a:Vector2=cell[i-1]
  var b:Vector2=cell[i]
  split.append(a)
  var edge:Vector2=b-a
  if edge.length()<0.065 or a.x==b.x or a.y==b.y: continue
  var kink:Vector2=edge.orthogonal().normalized()*minf(0.009,edge.length()*0.08)
  split.append(a.lerp(b,0.36)+kink)
  split.append(a.lerp(b,0.64)-kink)
 return split

func prepare_angel_dust()->void:
 var rng: RandomNumberGenerator = RandomNumberGenerator.new()
 rng.seed=9147

 var seeds: PackedVector2Array = PackedVector2Array([
  Vector2(0.10,0.89),Vector2(0.38,0.92),Vector2(0.65,0.91),Vector2(0.93,0.91),
  Vector2(0.28,0.66),Vector2(0.56,0.71),Vector2(0.86,0.67),
  Vector2(0.12,0.41),Vector2(0.31,0.38),Vector2(0.92,0.35),
  Vector2(0.16,0.12),Vector2(0.52,0.045),Vector2(0.88,0.08),
  Vector2(0.59,0.34)])
 for seed: Vector2 in seeds:
  var polygon: PackedVector2Array = stone_block(seed,seeds)
  var first: int = shards.size()
  block_starts.append(first)
  block_centers.append(seed)
  shards.append_array(polygon)
  # Por bloque, fondo, cantos y frente para que cada roca oculte las de detrás.
  var triangles:PackedInt32Array=Geometry2D.triangulate_polygon(polygon)
  for j:int in triangles: shard_indices.append(6*(first+j))
  for j:int in polygon.size():
   var k:int=6*(first+j)+1
   shard_indices.append_array(PackedInt32Array([k,k+1,k+2,k+2,k+1,k+3]))
  for j:int in triangles: shard_indices.append(6*(first+j)+5)
 block_starts.append(shards.size())
 volume_points.resize(6*shards.size())
 volume_colors.resize(6*shards.size())
 shard_vertices.resize(shards.size())
 cut_vertices.resize(shards.size())
 cut_colors.resize(shards.size())
 shard_colors.resize(shards.size())
 shard_colors.fill(STONE)
 solid_edges.resize(shards.size())
 solid_edges.fill(STONE.darkened(0.61))
 var atlas: Image = ANGELS.get_image()
 var debris:Image=FALLEN.get_image()
 if debris.is_compressed(): debris.decompress()
 if atlas.is_compressed(): atlas.decompress()
 for frame: int in STATUE_HEIGHTS.size():
  if frame==6:
   atlas=GARGOYLES.get_image()
   if atlas.is_compressed(): atlas.decompress()
  var origin: Vector2i = Vector2i(frame%3,1 if frame>=3 and frame<6 else 0)*512
  var cell: Rect2 = Rect2(atlas.get_region(Rect2i(origin,Vector2i(512,512))).get_used_rect())
  cell.position+=Vector2(origin)
  statue_cells.append(cell)
  statue_bases.append(statue_base(atlas,Rect2i(cell)))
  var fallen:=PackedVector2Array()
  var tile:Vector2=Vector2(frame%3,floori(frame/3.0))
  for corner:Vector2 in statue_quad:
   fallen.append(RUBBLE_TAG+(tile+Vector2(0.0,0.21)+corner*Vector2(1.0,0.69))/3.0)
  fallen_uv.append(fallen)
  trace_rain(atlas,Rect2i(cell))
  var face:=PackedVector2Array()
  var corners:=PackedVector2Array()
  for corner:Vector2 in statue_quad:
   corners.append(STATUE_TAG+(cell.position+corner*cell.size)/Vector2(atlas.get_size()))
   face.append((corner-Vector2(.5,1.))*cell.size*(STATUE_HEIGHTS[frame]/cell.size.y))
  statue_faces.append(face)
  statue_uv.append(corners)
  var coords: PackedVector2Array = PackedVector2Array()
  for vertex: Vector2 in shards:
   coords.append(RUBBLE_TAG+(cell.position+vertex*cell.size)/Vector2(atlas.get_size()))
  shard_uv.append(coords)
  var mapping:=PackedVector2Array()
  for i:int in block_centers.size():
   for j:int in range(block_starts[i],block_starts[i+1]):
    var next:int=j+1 if j+1<block_starts[i+1] else block_starts[i]
    var a:Vector2=coords[j]-Vector2(2,0)
    var b:Vector2=coords[next]-Vector2(2,0)
    mapping.append_array(PackedVector2Array([a,a,a,b,b,coords[j]]))
  volume_uv.append(mapping)
  prepare_supports(atlas,cell,frame)
  var rubble:=PackedVector2Array()
  move_blocks(frame,ASH_DURATION,rubble)
  var width:float=face[1].x*1.95
  for column:int in 64:
   var x:float=(column+0.5)/64.0
   for row:int in 96:
    var y:float=row/96.0
    var sample_uv:Vector2=(tile+Vector2(x,0.21+y*0.69))/3.0
    if debris.get_pixelv(Vector2i(sample_uv*Vector2(debris.get_size()))).a>0.5:
     rubble.append(Vector2(x-0.5,(y-0.98)*0.32)*width)
     break
  trace_rubble(rubble)
  settled_faces.append(shard_vertices.duplicate())
  settled_cuts.append(cut_vertices.duplicate())
  settled_points.append(volume_points.duplicate())
  settled_colors.append(volume_colors.duplicate())
  var grains: PackedVector4Array = PackedVector4Array()
  for i: int in range(360):
   var uv: Vector2 = Vector2(rng.randf(),rng.randf()).min(Vector2.ONE*0.999)
   if atlas.get_pixelv(Vector2i(cell.position+uv*cell.size)).a<0.52: continue
   grains.append(Vector4(uv.x,uv.y,0.06+0.38*uv.distance_to(Vector2(0.5,0.42)),rng.randf()))
  angel_dust.append(grains)

# Muestrear una vez la silueta opaca de cada polígono en su propia textura.
func prepare_supports(atlas: Image, cell: Rect2, frame: int)->void:
 var extent: Vector2 = cell.size*(STATUE_HEIGHTS[frame]/cell.size.y)
 for i: int in block_centers.size():
  var samples: PackedVector2Array = PackedVector2Array()
  var polygon: PackedVector2Array = shards.slice(block_starts[i],block_starts[i+1])
  var bounds: Rect2 = Rect2(polygon[0],Vector2.ZERO)
  for point: Vector2 in polygon: bounds=bounds.expand(point)
  for y: int in range(25):
   for x: int in range(25):
    var uv: Vector2 = bounds.position+bounds.size*Vector2(x+0.5,y+0.5)/25.0
    if not Geometry2D.is_point_in_polygon(uv,polygon): continue
    if atlas.get_pixelv(Vector2i(cell.position+uv*cell.size)).a<0.5: continue
    samples.append((uv-block_centers[i])*extent)
  supports.append(Geometry2D.convex_hull(samples) if samples.size()>2 else samples)

func move_blocks(frame: int, age: float, rubble:PackedVector2Array=PackedVector2Array())->void:
 var cell: Rect2 = statue_cells[frame]
 var extent: Vector2 = cell.size*(STATUE_HEIGHTS[frame]/cell.size.y)
 for i: int in block_centers.size():
  var uv: Vector2 = block_centers[i]
  var origin: Vector2 = (uv-Vector2(0.5,1.0))*extent
  var seed: float = sin(i*13.73+frame*1.72)
  var side: float = 2.0*uv.x-1.0
  var edge: float = absf(side)
  var crack: float = 0.015+0.23*uv.distance_to(Vector2(0.5,0.42))
  var opening: float = smoothstep(crack,crack+0.095,age)
  var delay: float = crack+0.1+0.12*(1.0-uv.y)+0.035*seed
  var t: float = maxf(0.0,age-delay)
  # Las alas se abren a los lados y la talla central descansa sobre el pedestal.
  var spread:float=extent.x*(side*0.095*(1.0-uv.y)+seed*0.044)
  var rotation:float=seed*(0.37+0.54*edge)+side*0.74
  var hull: PackedVector2Array = supports[frame*block_centers.size()+i]
  var axis: Vector2 = Vector2.DOWN.rotated(-rotation)
  var base: float = 0.0 if hull.is_empty() else -INF
  for p: Vector2 in hull: base=maxf(base,p.dot(axis))
  var pile:float=extent.y*0.135*(1.0-smoothstep(0.0,0.94,edge))*(1.0-uv.y)
  var drop: float = maxf(0.0,-origin.y-base-pile-0.022)
  var lift: float = 0.32+0.17*seed+0.52*edge
  var hit: float = (lift+sqrt(lift*lift+19.62*drop))/9.81
  var flight: float = minf(t,hit)
  var rebound: float = (9.81*hit-lift)*(0.105+0.025*seed)
  var bounce: float = clampf((t-hit)*4.905/rebound,0.0,1.0)
  var fall: float = flight*(4.905*flight-lift)-rebound*rebound/4.905*bounce*(1.0-bounce)
  var travel: float = smoothstep(0.0,maxf(0.48,hit+0.08),t)
  var angle: float = rotation*travel
  var center: Vector2 = origin+Vector2(spread*travel,fall)
  var depth: Vector2 = Vector2(0.032+0.021*seed,0.041-0.012*seed)*opening*extent.y*0.5
  var down: Vector2 = Vector2.DOWN.rotated(-angle)
  var bottom: float = 0.0 if hull.is_empty() else -INF
  for p: Vector2 in hull: bottom=maxf(bottom,p.dot(down))
  center.y=minf(center.y,-bottom-depth.y)
  var turn: Transform2D = Transform2D(angle,center)
  if age>=ASH_DURATION:
   for point:Vector2 in hull:
    rubble.append(turn*(point*0.955))
  var cut: Color = Color(solid_edges[0],opening)
  for j: int in range(block_starts[i],block_starts[i+1]):
   var local: Vector2 = (shards[j]-uv)*extent
   cut_vertices[j]=turn*local+depth
   cut_colors[j]=cut
   shard_vertices[j]=turn*(local*(1.0-0.045*opening))
  for j:int in range(block_starts[i],block_starts[i+1]):
   var next:int=j+1 if j+1<block_starts[i+1] else block_starts[i]
   var k:int=6*j
   var normal:Vector2=(shard_vertices[next]-shard_vertices[j]).orthogonal().normalized()
   var light:float=smoothstep(-0.8,0.65,normal.dot(Vector2(0.48,-0.877)))
   var rock:Color=Color(STONE*(0.27+0.30*light+0.04*seed),opening)
   volume_points[k]=cut_vertices[j]
   volume_points[k+1]=cut_vertices[j]
   volume_points[k+2]=shard_vertices[j]
   volume_points[k+3]=cut_vertices[next]
   volume_points[k+4]=shard_vertices[next]
   volume_points[k+5]=shard_vertices[j]
   volume_colors[k]=cut.darkened(0.46)
   volume_colors[k+1]=rock.darkened(0.43)
   volume_colors[k+2]=rock
   volume_colors[k+3]=volume_colors[k+1]
   volume_colors[k+4]=rock
   volume_colors[k+5]=STONE

# Guardar solo la piedra más alta de cada franja, en la dirección de la lluvia.
func trace_rubble(points:PackedVector2Array)->void:
 var bounds:=Rect2(points[0],Vector2.ZERO)
 for p:Vector2 in points: bounds=bounds.expand(p)
 var lanes:=PackedVector2Array()
 lanes.resize(48)
 lanes.fill(Vector2.INF)
 for p:Vector2 in points:
  var lane:int=clampi(floori(48.*(p.x-bounds.position.x-.12*p.y)/bounds.size.x),0,47)
  if p.y<lanes[lane].y: lanes[lane]=p
 var hits:=PackedVector2Array()
 for p:Vector2 in lanes:
  if p.is_finite(): hits.append(((p-bounds.position)/bounds.size).clamp(Vector2.ZERO,Vector2.ONE))
 rubble_bounds.append(bounds)
 rubble_hits.append(hits)

func fracture(s: Node2D, sheet: Texture2D, frame: int, ground: Vector2, age: float)->void:
 var moving: bool = age<ASH_DURATION
 if moving: move_blocks(frame,age)
 var points:PackedVector2Array=volume_points if moving else settled_points[frame]
 var colors:PackedColorArray=volume_colors if moving else settled_colors[frame]
 s.canvas.draw_set_transform(ground,0.0,Vector2.ONE*s.u)
 var pile_alpha:float=smoothstep(0.26,0.64,age)
 if pile_alpha>0.0:
  var base:=PackedVector2Array()
  var width:float=statue_faces[frame][1].x*1.95
  for corner:Vector2 in statue_quad:
   base.append((corner-Vector2(0.5,0.98))*Vector2(width,width*0.32))
  s.canvas.draw_colored_polygon(base,Color(STONE.darkened(0.22),pile_alpha),fallen_uv[frame],FALLEN)
 RenderingServer.canvas_item_add_triangle_array(s.canvas.get_canvas_item(),shard_indices,points,colors,volume_uv[frame],PackedInt32Array(),PackedFloat32Array(),sheet.get_rid())
 s.canvas.draw_set_transform(Vector2.ZERO)

func impact_pebbles(s: Node2D, ground: Vector2, width: float, pattern: int, elapsed: float)->void:
 if elapsed<0.0 or pattern==0: return
 for i: int in range(5+pattern%11):
  var seed: float = fposmod(i*0.618034+pattern*0.137,1.0)
  var t: float = elapsed-seed*0.045
  if t<0.0: continue
  var side: float = -1.0 if i%2==0 else 1.0
  var radius: float = (0.014+0.026*seed)*s.u
  var velocity: float = 0.9+1.35*fposmod(seed*3.71,1.0)
  var speed: float = 0.55+0.95*fposmod(seed*5.13,1.0)
  var travel: float = 0.0
  # Cada choque disipa velocidad vertical y frena el avance sobre la piedra.
  for bounce: int in range(3):
   var flight: float = velocity/5.0
   travel+=speed*minf(t,flight)
   if t<=flight: break
   t-=flight
   velocity*=0.32
   speed*=0.52
   if bounce==2: t=0.0
  var lift: float = t*(velocity-5.0*t)
  var x: float = side*(width*(0.26+seed*0.19)+travel*s.u)
  var foot: Vector2 = ground+Vector2(x,seed*0.035*s.u)
  var center: Vector2 = foot-Vector2(0,radius+lift*s.u)
  var axis: Vector2 = Vector2.from_angle(seed*TAU+travel*side*15.0)*radius
  s.canvas.draw_line(foot-Vector2.RIGHT*radius,foot+Vector2.RIGHT*radius,Color("14101c",0.6),radius*0.62,true)
  s.canvas.draw_line(center-axis,center+axis,Color("494454"),radius*1.52,true)
  var bevel: Vector2 = center+Vector2.UP*radius*0.42
  s.canvas.draw_line(bevel-axis*0.82,bevel+axis*0.53,Color("a7a3ad"),radius*0.76,true)

# El polvo converge desde los bordes y deja libre el centro al materializarse.
func soul_entry(s: Node2D, foot: Vector2, height: float, age: float, width: float = 0.42)->void:
 var duration: float = s.game.realm.FORM_SECONDS
 if age<0.0 or age>=duration: return
 var phase: float = age/duration
 var strength: float = sin(PI*phase)
 var axis: Vector2 = foot+Vector2.UP*height*(0.15+0.77*phase)
 s.shine(axis,height*width,Color(SOUL_MIST,0.22*strength))
 for i: int in range(42):
  var lane: float = fposmod(i*0.618034,1.0)
  var t: float = (phase-0.31*lane)/0.69
  if t<=0.0 or t>=1.0: continue
  var angle: float = i*2.4+t*2.7
  var radius: float = height*width*(0.19+0.85*(1.0-t)*(1.0-t))
  var at: Vector2 = foot+Vector2(cos(angle)*radius,-height*(lane+0.19*t)+sin(angle)*radius*0.25)
  var fade: float = sin(PI*t)
  var ink: Color = Color(SOUL_PEARL,fade)
  var r: float = s.u*(0.011+0.014*lane)*fade
  s.ash_dust.add(at,Vector2(sin(angle),2.6)*r*.8,r*1.2,ink)
  if i%9==0: s.ash_dust.halo(at,8.*r,Color(ink,.7*fade))
 s.ash_dust.flush(s.canvas)

func assembly_phase(age: float, duration: float)->float:
 return ASH_DURATION*(1.0-smoothstep(0.0,duration,age))

# Muestreo único del contorno. Los rayos inclinados reciben lluvia y los
# huecos verticales delimitan la caída libre desde las alas y salientes.
func trace_rain(atlas:Image,cell:Rect2i,cut:PackedFloat32Array=PackedFloat32Array())->void:
 var hits:=PackedVector2Array()
 var gaps:=PackedVector3Array()
 var height:=float(cell.size.y)
 for i:int in 48:
  var x:=int((i+.5)*cell.size.x/48.)
  var found:=false
  var edge:int=-1
  var longest:=Vector3.ZERO
  for y:int in cell.size.y:
   var ray:=x+roundi((y-height*.5)*.12)
   if not found and ray>=0 and ray<cell.size.x and (cut.is_empty() or y>=cut[ray]) and atlas.get_pixelv(cell.position+Vector2i(ray,y)).a>.55:
    hits.append(Vector2((ray+.5)/cell.size.x,(y+.5)/height))
    found=true
   if (cut.is_empty() or y>=cut[x]) and atlas.get_pixelv(cell.position+Vector2i(x,y)).a>.45:
    if edge>=0 and y-edge>longest.z:
     longest=Vector3((x+.5)/cell.size.x,edge,y-edge)
    edge=y+1
  if edge>=0 and height-edge>longest.z:
   longest=Vector3((x+.5)/cell.size.x,edge,height-edge)
  if longest.z>height*.07:
   gaps.append(Vector3(longest.x,longest.y/height,longest.z/height))
 rain_hits.append(hits)
 rain_gaps.append(gaps)

var camp_contacts:Dictionary[int,int]={}
var ruins:=CampRuins.new()

func camp_statue(s:Node2D,rect:Rect2,variant:int,key:int)->void:
 var relief:Texture2D=ruins.texture(s,variant)
 s.draw_camp_shadow(relief,rect)
 var tag:=Vector2(-14.,0.)
 var corners:=PackedVector2Array()
 var uv:=PackedVector2Array()
 for corner:Vector2 in statue_quad:
  corners.append((corner-Vector2(.5,1.))*s.CAMP_SCALE)
  uv.append(tag+corner)
 s.draw_set_transform(rect.position+rect.size*Vector2(.5,1.),0.,Vector2.ONE*s.u)
 s.draw_colored_polygon(corners,STONE,uv,relief)
 s.draw_set_transform(Vector2.ZERO)
 if s.atmosphere.mode not in [s.atmosphere.RAIN,s.atmosphere.SNOW]: return
 if not camp_contacts.has(variant):
  var atlas:Image=CampRuins.STONE.get_image()
  if atlas.is_compressed(): atlas.decompress()
  camp_contacts[variant]=rain_hits.size()
  trace_rain(atlas,Rect2i(Vector2i.ZERO,atlas.get_size()),ruins.profiles[variant])
 var index:int=camp_contacts[variant]
 s.atmosphere.stone_precipitation(s,rect,rain_hits[index],rain_gaps[index],key)

func fallen_angel(s: Node2D, site: Dictionary, ground: Vector2, frame: int)->void:
 var realm: RefCounted = s.game.realm
 var size: float = STATUE_HEIGHTS[frame]*s.u
 var src: Rect2 = statue_cells[frame]
 var extent: Vector2 = src.size*(size/src.size.y)
 var dst: Rect2 = Rect2(ground-extent*Vector2(0.5,1.0),extent)
 var shadow: Vector2 = Vector2(size*0.57,size*0.085)
 var sheet: Texture2D = GARGOYLES if frame>=6 else ANGELS
 var age: float = realm.soul_clock-site.released_at-s.game.SoulFlight.BREAK if site.has("released_at") else ASH_DURATION
 var intact: bool = realm.active(site)
 var base_ratio:float=statue_bases[frame]-.012
 var contact:Vector2=ground-Vector2.UP*size*(base_ratio-1.) if intact else ground
 s.canvas.draw_texture_rect(s.glow,Rect2(contact-shadow,shadow*2.0),false,Color("080613d9"))
 if intact:
  var forming: float = realm.assembly_age(site)
  if forming<realm.FORM_SECONDS:
   fracture(s,sheet,frame,ground,assembly_phase(forming,realm.FORM_SECONDS))
  else:
   s.draw_camp_shadow(sheet,dst,src,base_ratio)
   s.canvas.draw_set_transform(ground,0.,Vector2.ONE*s.u)
   s.canvas.draw_colored_polygon(statue_faces[frame],STONE,statue_uv[frame],sheet)
   s.canvas.draw_set_transform(Vector2.ZERO)
   s.atmosphere.stone_precipitation(s.canvas,dst,rain_hits[frame],rain_gaps[frame],roundi(site.x*100.))
  soul_entry(s,ground,size,minf(forming,realm.soul_clock-realm.world_entry),0.66)
 else:
  var interrupted: float = site.get("assembly_at_pickup",realm.FORM_SECONDS)
  var fracture_age:float=maxf(0.,age)+assembly_phase(interrupted,realm.FORM_SECONDS)
  fracture(s,sheet,frame,ground,fracture_age)
  if fracture_age>=ASH_DURATION:
   var bounds:Rect2=rubble_bounds[frame]
   var pile:=Rect2(ground+bounds.position*s.u,bounds.size*s.u)
   s.atmosphere.stone_precipitation(s.canvas,pile,rubble_hits[frame],no_gaps,roundi(site.x*100.))
 if realm.stone_scatter.has(site.key):
  var batches: PackedInt32Array = realm.stone_scatter[site.key]
  for i: int in batches.size():
   var fresh: bool = i==batches.size()-1 and site.get("scatter_now",false)
   impact_pebbles(s,ground,size,batches[i],age-0.42 if fresh else ASH_DURATION)
 if intact or age<0. or age>=ASH_DURATION: return
 for i: int in range(14):
  var lane: float = fposmod(i*0.618034+frame*0.17,1.0)
  var phase: float = (age-0.36-0.42*lane)/0.76
  if phase<=0.0 or phase>=1.0: continue
  var side: float = -1.0 if i%2==0 else 1.0
  var drift: float = phase*(2.0-phase)
  var center: Vector2 = ground+s.u*Vector2(side*(0.05+lane*0.31+drift*0.53),-0.055-phase*(0.13+0.22*lane))
  var cloud: Vector2 = s.u*Vector2(0.39,0.22)*(0.24+drift)
  var dust: Color = Color("ada198",0.42*smoothstep(0.0,0.13,phase)*(1.0-phase))
  s.canvas.draw_texture_rect(s.glow,Rect2(center-cloud,cloud*2.0),false,dust)
 var core: Vector2 = ground+Vector2.UP*s.game.STATUE_SOUL_HEIGHT*s.u
 var flash: float = smoothstep(0.0,0.09,age)*(1.0-smoothstep(0.1,0.5,age))
 Motion.sparkle(s,core,s.u*0.14*flash,Color(Color.WHITE,flash))
 for grain: Vector4 in angel_dust[frame]:
  var t: float = (age-grain.z)/(0.42+0.2*grain.w)
  if t<=0.0 or t>=1.0: continue
  var fade: float = (1.0-smoothstep(0.25,1.0,t))*(1.0-smoothstep(0.98,ASH_DURATION,age))
  var uv: Vector2 = Vector2(grain.x,grain.y)
  var drift: Vector2 = (uv-Vector2(0.5,0.42))*(0.6*t*(2.0-t))
  drift.x+=0.12*t*sin(6.0*t+TAU*grain.w)
  drift.y-=t*t*(0.34+0.48*grain.w)
  var pos: Vector2 = dst.position+(uv+drift)*extent
  var radius: float = s.u*(0.005+0.014*grain.w)*fade
  if grain.w>0.94:
   Motion.sparkle(s,pos,radius*1.6,Color(Color.WHITE,fade))
  else:
   var trail: Vector2 = Vector2(drift.x,-0.18-t).normalized()*radius*(1.3+2.4*t)
   var tint: Color = SOUL_MIST.lerp(SOUL_PEARL,grain.w)
   s.ash_dust.add(pos,trail*0.5+trail.normalized()*radius,radius*1.25,Color(tint,fade*(0.46+0.52*grain.w)))
 s.ash_dust.flush(s.canvas)

func refuge_shrine(s: Node2D)->void:
 var realm: RefCounted = s.game.realm
 # El último ángel sigue en el encuadre tras pasar al distrito del Valle.
 for point: Dictionary in realm.world[0].points:
  if point.kind!="lost_soul" or absf(point.x-s.game.cam.x)>14.0: continue
  var ground: Vector2 = s.pos(point.x,0.0)
  fallen_angel(s,point,ground,REFUGE_FRAMES[point.value-10])
  if realm.active(point): lost_soul(s,ground,point.x,realm.assembly_age(point))

func lost_soul(s: Node2D, ground: Vector2, seed_x: float, forming: float = INF, tint: Color = Color.TRANSPARENT, scale_factor: float = 1.0, tip:Color=Color.TRANSPARENT, core_offset:Vector2=Vector2.ZERO, player_grave:bool=false)->void:
 var realm: RefCounted = s.game.realm
 var reveal: float = smoothstep(0.0,0.42,minf(forming,realm.soul_clock-realm.world_entry))
 if tint.a>0.0: reveal=scale_factor
 if reveal<=0.0: return
 var u: float = s.u*reveal
 var t: float = s.clock+fposmod(seed_x,TAU)
 var pulse: float = 0.5+0.5*sin(t*2.7)
 var near: float = 1.0-smoothstep(1.68,3.8,absf(s.game.x-seed_x))
 var standard_drop:bool=tint.a>0.0 and tip.a==0.0
 var elevation:float=s.game.LOST_SOUL_HEIGHT if standard_drop else s.game.STATUE_SOUL_HEIGHT
 var bob:float=0.065 if standard_drop else 0.035
 var core: Vector2 = ground+core_offset+Vector2(0.035*sin(t*1.7),-elevation-bob*sin(t*2.1))*u
 var sun: Color = tint if tint.a>0.0 else SUN
 var mist: Color = tint if tint.a>0.0 else SOUL_MIST
 var pearl: Color = tint.lerp(Color.WHITE,0.42) if tint.a>0.0 else SOUL_PEARL
 if tip.a>0.: pearl=tip.lerp(SOUL_PEARL,.42)
 var pool: Vector2 = Vector2(0.75,0.135)*u
 s.canvas.draw_texture_rect(s.glow,Rect2(ground-pool,pool*2.0),false,Color(sun,0.35+0.16*pulse))
 s.shine(core,u*0.94,Color(mist,0.28+0.12*near))
 s.shine(core,u*(0.5+0.08*pulse),Color(sun,0.68))
 var height: float = u*(0.79+0.11*pulse+0.15*near)
 soul_veil(s,core,height,u*0.32,t*2.2,Color(mist,0.55),tip)
 soul_veil(s,core,height*0.92,u*0.13,t*2.2,Color(pearl,0.86),tip)
 soul_veil(s,core,height*0.67,u*0.09,t*2.7+PI,Color(sun,0.87),tip)
 for i: int in range(10):
  var age: float = fposmod(t*(0.33+0.04*(i%3))+i*0.618,1.0)
  var angle: float = i*2.4+t*2.1
  var mote: Vector2 = core+Vector2(cos(angle)*(0.18+age*0.26),0.34-age*1.32+0.07*sin(angle))*u
  var fade: float = sin(age*PI)
  var glow:Color=sun.lerp(tip,age) if tip.a>0. else sun
  s.shine(mote,u*0.075,Color(glow,fade*0.45))
  s.canvas.draw_circle(mote,u*0.015*fade,Color(pearl,fade),true,-1.0,true)
 if player_grave:
  for i:int in range(22):
   var age:float=fposmod(t*(.36+.035*(i%4))+i*.618,1.)
   var fade:float=sin(age*PI)
   var angle:float=i*2.4+t*1.65
   var mote:Vector2=core+Vector2(cos(angle)*(.15+.36*fade),.18-age*1.65+.08*sin(angle))*u
   var white:=Color(Color.WHITE,fade)
   if i%4==0:
    Motion.sparkle(s,mote,u*.039*fade,white)
   else:
    s.shine(mote,u*.105,Color(Color.WHITE,.55*fade))
    s.canvas.draw_circle(mote,u*.018*fade,white,true,-1.,true)
 s.shine(core,u*0.27,pearl)
 s.canvas.draw_circle(core,u*(0.087+0.013*pulse),pearl,true,-1.0,true)
 Motion.sparkle(s,core,u*(0.115+0.04*near),pearl)

func landmark(s:Node2D,p:Dictionary,tone:Color)->void:
 var pos:Vector2=s.pos(p.x,0)
 var time:float=s.clock
 var breath:=cos(time*2.7+p.x)
 var u:float=s.u
 var soft:=tone.lerp(Color.WHITE,.43)
 if p.kind in ["stairs","road","vault"] and p.area==s.game.realm.id and is_equal_approx(p.x,s.game.realm.route_x):
  Motion.sparks(s,pos-Vector2(0,u*.28),p.x,SUN,u*1.9)
  s.shine(pos-Vector2(0,u*.35),u*(1.3+.12*breath),Color(SUN,.32))
 var base:=pos-Vector2(0,8)
 if p.kind!="grave" and not (shrine and torii and p.area==1 and p.kind in ["stairs","road","vault"]):
  s.draw_texture_rect(s.glow,Rect2(base-Vector2(128,18),Vector2(256,36)),false,Color("060511df"))
 match p.kind:
  "stairs":
   if shrine and p.area==1: valley_object(s,2,base,5.6*u,tone)
   else: site(s,0,base,3.8*u,soft)
   s.shine(base-Vector2(0,135.),120.+breath*14.,Color("b89bff7d"))
  "vault","road":
   var gate:bool=p.kind=="vault"
   var arch:bool=p.value==0 or p.value>=Atlas.FIRST_INN or p.area>=Atlas.FIRST_INN
   var lamp:=base+Vector2(0,-3.3)*u if gate or arch else base+Vector2(.71,-1.55)*u
   if shrine and p.area==1:
    valley_object(s,2,base,6.2*u,tone)
   elif valley_sign and p.value==1 and not gate and not arch:
    var extent:=Vector2(2.67*u*valley_sign.get_size().aspect(),2.67*u)
    var dst:=Rect2(base-extent*Vector2(.5,1.),extent)
    outdoor(s,valley_sign,dst,Rect2(Vector2.ZERO,valley_sign.get_size()),soft)
    lamp=dst.position+extent*Vector2(.745,.24)
   else:
    site(s,2 if gate else 0 if arch else 4,base,(4.8 if gate or arch else 2.67)*u,soft)
   if shrine and p.area==1:
    for side:int in [-1,1]:
     var support:Vector2=s.pos(p.x+side*2.52,0.)-Vector2(0,6.)
     valley_object(s,0,support,1.32*u,tone)
     s.shine(support-Vector2(0,.84*u),u*(.87+.05*breath),Color(SUN,.32+.24*s.dusk))
   else:
    s.shine(lamp,88.+breath*8.,Color(Color("ff5642") if gate else SUN,.53))
    if gate or arch:
     for side:int in [-1,1]:
      var side_light:=base+Vector2(side*1.76,-1.34)*u
      Motion.flame(s,side_light,32.,time+side,s.breeze())
      s.box(Rect2(side_light-Vector2(12.,0.),Vector2(24,7)),Color("2a1c24"))
    else: Motion.sparks(s,lamp,p.x,SUN,60.)
  "fire":
   s.draw_campfire(p.x,posmod((p.area-1)*3+p.value+1,CAMP_VARIANTS))
  "lost_soul":
   lost_soul(s,pos,p.x)
  "grave":
   lost_soul(s,pos,p.x,INF,SUN,1.0,SOUL_PEARL,Vector2.ZERO,true)
  "npc":
   var job:int=p.value
   if job in [0,2,3] and p.area<Atlas.FIRST_INN:
    var stall:=base+Vector2(108,-19)
    site(s,5,stall,3.7*u,tone,p.area)
    var lantern:=stall+Vector2(1.48,-2.62)*u
    Motion.suspended(s,lantern,0,49.,p.x,tone)
    Motion.sparkle(s,stall+Vector2(-.5,-1.62)*u,4.+breath*3.,ICE)
   var h:float=(2.51+.014*breath)*u
   var source:=Rect2(512*(job%3),512*(job/3),512,512)
   outdoor(s,PEOPLE,Rect2(pos-Vector2(h*.5,h),Vector2.ONE*h),source,soft)
   if s.atmosphere.mode==s.Air.SNOW:
    s.atmosphere.actor_precipitation(pos-Vector2.DOWN*h*.97,h,roundi(p.x*100.))

 if p.kind!="lost_soul":
  var realm: RefCounted = s.game.realm
  var start: float = maxf(realm.world_entry,p.get("lit_at",realm.world_entry))
  var height: float = 1.2 if p.kind=="grave" else 2.5 if p.kind=="npc" else 3.4
  soul_entry(s,pos,height*u,realm.soul_clock-start)

func scenery(s:Node2D,id:int,tone:Color,shift:float,sites:Array[Dictionary])->void:
 var r:RefCounted=s.game.realm
 var decor:Array
 if Atlas.vault(id) or id>=Atlas.FIRST_DEPTH:
  var chamber:int=view_at(r,id,s.game.cam.x)
  decor={24:[1,9,18],25:[8,8,15],26:[10,11,19],27:[0,9,17],29:[10,9,24],30:[10,9,24],31:[7,8,14],37:[3,9,24]}[chamber]
 else:
  decor=DECOR[id]
 # En el Valle solo los accesos reales llevan pórtico.
 for layer:int in range(1 if id==1 and shrine else 0,2):
  var pitch:float=decor[2] if layer==0 else 7.6
  var unit:int=decor[layer]
  var index:=floori((s.game.cam.x-shift)/pitch)
  for step:int in range(index-2,index+3):
   var seed_value:=sin(step*389.432+id*57.64+layer*3.41)
   var x:=pitch*(step+.48+.31*seed_value)
   if absf(x+shift-s.game.cam.x)>13.: continue
   if x<0. or x>=r.world[id].data[2]: continue
   var hidden:=false
   for point:Dictionary in sites:
    if absf(point.x-x-shift)<(3.1 if layer==0 else 1.65):
     hidden=true
     break
   if hidden: continue
   var base:Vector2=s.pos(x+shift,.62 if not layer else .38)
   if id==1 and shrine:
    if layer==1 and step%2==0:
     var lamp_height:float=s.u*(1.56+.18*seed_value)
     valley_object(s,0,base,lamp_height,tone)
     s.shine(base-Vector2(0,lamp_height*.63),64.,Color(SUN,.35+.06*sin(s.clock*3.+x)))
    continue
   var h:float=[4.1,2.85,3.2,4.6,3.7,4.5,.57,.99,1.3,1.86,3.18,1.3][unit]
   h*=s.u*(1.+.19*seed_value)
   var src:Rect2=PROPS[unit-6] if unit>=6 else Rect2(512*(unit%3)+2,512*(unit/3),508,508)
   var w:=h*src.size.x/src.size.y
   var tint:=tone*Color("b1aab2" if layer==0 else "cac9c1")
   if unit==8 and layer==0: h*=2.6; w*=2.6
   var rect:=Rect2(base-Vector2(w*.5,h),Vector2(w,h))
   if unit==6 or unit==10:
    src.position+=PROP_TAG*RELICS.get_size()
    Motion.ripple(s,RELICS,src,rect,tint,x,unit==10)
   else: outdoor(s,RELICS if unit>=6 else RUINS,rect,src,tint)
   if unit==9: Motion.flame(s,base-Vector2(0,h*.76),h*.35,x,s.breeze())
   if unit==8 or unit==11: Motion.sparks(s,base-Vector2(0,h*.5),x,ICE if unit==8 else SUN,h)
   if unit in [8,9,11]:
    var flicker:float=sin(s.clock*6.+x)*.055+sin(s.clock*11.)*.05
    s.shine(base-Vector2(0,h*(.78 if unit==9 else .43)),116.,Color(ICE if unit==8 else Color("ff8140"),.41+flicker))

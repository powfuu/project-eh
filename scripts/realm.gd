extends RefCounted

const SaveSlot=preload("res://scripts/save_slot.gd")

const Atlas=preload("res://scripts/territories.gd")
const REFUGE_SOULS: Array[float] = [-5.62, 6.7, 10.65, 14.7]
const SOUL_RESPAWN: float = 20.0
const FORM_SECONDS: float = 0.9
var soul_clock: float = 0.0
var world_entry: float = 0.0
var hero_entry: float = 0.0
var stone_scatter: Dictionary = {}
var stone_rng: RandomNumberGenerator = RandomNumberGenerator.new()
const GATE:=-1.53
const CAMP_X:float=1.875
const CAMP_HEIGHT:float=4.0
const CAMP_WOOD:=Vector2(.23,.924)
const CAMP_SCALE:float=CAMP_HEIGHT*1254./1237.
const WOOD_OFFSET:float=(CAMP_WOOD.x-.5)*CAMP_SCALE
const SEAT_DISTANCE:float=1.85
const CAMP_LEFT_REACH:float=SEAT_DISTANCE-WOOD_OFFSET+.1
const LocalMap=preload("res://scripts/world_map.gd")
const THRESHOLD:float=LocalMap.REFUGE.limits.y
const SERVICES:=["Armería","Tabernera","Alquimia","Caravana","Exploradora","Centinela"]
const PEOPLE:=[
 ["Orso","Vera","Lys","Samir","Sena","Darel"],
 ["Goran","Ariadna","Mirta","Nadir","Alba","Silas"],
 ["Rurik","Hilda","Astrid","Yusef","Yrsa","Einar"],
 ["Azad","Amira","Nisa","Farid","Safira","Tarik"],
 ["Bren","Cora","Ona","Jalil","Mar","Félix"],
 ["Ren","Kaede","Aoi","Issa","Yuki","Dai"]
]
var merchant_title:="Armería"
var map_notice:=""
var id:=0
var data:Array=Atlas.zone(0)
var points:Array[Dictionary]=[]
var visited:Dictionary={0:true}
var pending_clouds:Dictionary[int,bool]={}
var stones:Dictionary={}
var spoils:Dictionary={}
var refuge_respawns: Dictionary[String, float] = {}
var cleared:Dictionary={}
var home:="0/0"
var global_view:=false
var selected:=0
var waypoint:=0
var arrival:=0.
var service:=0
const RECOVERY_NOTICE:float=3.35
var grave:Dictionary={}
var farm:=Vector2.ZERO
var goal:=-1
var next_exit:=-1
var fallen:Dictionary={}
var west:int=-1
var east:int=-1
var origin:float=0.

class District:
 var data:Array
 var points:Array[Dictionary]
 var foes:Array[Dictionary]
 var west:int
 var east:int
 var origin:float
 var farm:Vector2
 var merchant:String

var world:Array[District]=[]
var linde_gate:float=INF
var returning_west:bool=false

func _find_linde_gate()->void:
 linde_gate=INF
 for site:Dictionary in world[2].points:
  if site.kind=="road" and site.value==0:
   linde_gate=site.x
   break

const CELL:float=8.
var limits:Vector2=Vector2(LocalMap.FOREST_EDGE,THRESHOLD)
var population:Array[Dictionary]=[]
var cells:Dictionary[int,Array]={}
var active_cell:int=-999

func prepare(g:Node)->void:
 if not world.is_empty(): return
 var practice:Array[Dictionary]=g.foes.duplicate()
 var cursor:float=limits.x
 world.resize(Atlas.LAST+1)
 for index:int in Atlas.TERRAIN.size():
  var region:int=Atlas.TERRAIN[index]
  var district:=District.new()
  points=district.points
  merchant_title="Armería"
  build(region)
  district.data=data
  district.merchant=merchant_title
  district.west=Atlas.TERRAIN[index-1] if index>0 else -1
  district.east=Atlas.TERRAIN[index+1] if index<Atlas.LAST else -1
  district.origin=cursor if region else 0.
  origin=district.origin
  for site:Dictionary in points: site.x+=origin
  if farm.y>0.: farm+=Vector2.ONE*origin
  district.farm=farm
  world[region]=district
  cursor+=data[2]
  if region==0: district.foes=practice
  else: populate(g)
 limits.y=cursor
 _find_linde_gate()
 bind_district(g,0)
 index_population(g)

func refresh_west(g:Node)->void:
 if world.is_empty(): return
 if limits.x==LocalMap.FOREST_EDGE:
  _find_linde_gate()
  return
 limits.x=LocalMap.FOREST_EDGE
 world[0].data=Atlas.zone(0)
 if id==0: data=world[0].data
 # Añadir solo los dos accesos sin reiniciar visitas, botín ni encuentros.
 var layout:=new()
 for area:int in [0,2]:
  layout.build(area)
  for site:Dictionary in layout.points:
   if site.kind=="road" and site.value==2-area:
    site.x+=world[area].origin
    world[area].points.append(site)
    break
 _find_linde_gate()
 guide(g.x)

func refresh_encounters(g:Node)->void:
 if not Atlas.PRACTICE_ONLY or world.is_empty() or population.size()<=1: return
 for region:int in range(1,world.size()):
  world[region].foes.clear()
  for site:Dictionary in world[region].points:
   if site.action=="Atajo sellado": site.action="Cruzar"
 g.focus_enemy={}
 g.duel.target={}
 index_population(g)
 guide(g.x)

# Spatial cells refer to the same actors in every overlapping patrol range.
func index_population(g:Node)->void:
 population.clear()
 cells.clear()
 for district:District in world:
  for enemy:Dictionary in district.foes:
   population.append(enemy)
   if not enemy.has("arena"): continue
   for cell:int in range(floori((enemy.arena.x-22.)/CELL),floori((enemy.arena.y+22.)/CELL)+1):
    if not cells.has(cell): cells[cell]=[]
    cells[cell].append(enemy)
 active_cell=-999
 update_window(g)

func update_window(g:Node)->void:
 var in_refuge:bool=g.x<THRESHOLD
 var cell:int=int(in_refuge) if Atlas.PRACTICE_ONLY else floori(g.x/CELL)
 if active_cell==cell: return
 active_cell=cell
 for enemy:Dictionary in g.foes:
  if enemy.hp<=0 and enemy.has("tag"): enemy.sleep_time=g.elapsed
 g.foes.clear()
 if in_refuge: g.foes.append_array(world[0].foes)
 if cells.has(cell): g.foes.append_array(cells[cell])
 for enemy:Dictionary in g.foes:
  if enemy.has("sleep_time"):
   enemy.fade-=maxf(0.,g.elapsed-enemy.sleep_time)
   enemy.erase("sleep_time")

func bind_district(g:Node,region:int)->void:
 var district:District=world[region]
 id=region
 if id!=2: returning_west=false
 data=district.data
 points=district.points
 farm=district.farm
 merchant_title=district.merchant
 west=district.west
 east=district.east
 origin=district.origin
 g.tile=id
 g.atlas.region="refugio" if id==0 else "land_%d"%id
 g.atlas.extent=Vector2(origin,origin+data[2])

func rest_world(g:Node)->void:
 fallen.clear()
 prepare(g)
 var current:int=id
 for region:int in range(1,world.size()):
  if region not in visited and region!=current: continue
  bind_district(g,region)
  populate(g)
 bind_district(g,current)
 index_population(g)
 g.focus_enemy={}

func _init()->void:
 for key:String in destinations(true):
  stones[key]=true

func state()->Dictionary:
 var remaining: Dictionary = {}
 for key: String in refuge_respawns:
  if refuge_respawns[key]>soul_clock:
   remaining[key]=refuge_respawns[key]-soul_clock
 return {"visited":visited,"stones":stones,"spoils":spoils,"refuge_respawns":remaining,"stone_scatter":stone_scatter,"cleared":cleared,"home":home,"grave":grave}

func read(cfg:ConfigFile)->void:
 pending_clouds.clear()
 world.clear()
 var save:Variant=cfg.get_value(SaveSlot.SECTION,"realm",{})
 if not save is Dictionary: return
 refuge_respawns.clear()
 stone_scatter={}
 # Las antiguas ruinas permanentes no tenían tiempo pendiente.
 if save.get("refuge_respawns") is Dictionary:
  for key: Variant in save.refuge_respawns:
   var seconds: Variant = save.refuge_respawns[key]
   if key is String and (seconds is float or seconds is int) and seconds>0.0:
    refuge_respawns[key]=soul_clock+minf(seconds,SOUL_RESPAWN)
 for key:String in ["visited","spoils","cleared","grave","stone_scatter"]:
  if save.get(key) is Dictionary: set(key,save[key])
 if save.get("stones") is Dictionary:
  stones.merge(save.stones)
 visited[0]=true
 var point:String=str(save.get("home","0/0"))
 home=point if point in stones and point in destinations() else "0/0"
 if not grave.is_empty():
  if not grave.has_all(["id","x","amount"]) or not grave.id is int or grave.id<1 or grave.id>Atlas.LAST or not grave.amount is int or grave.amount<=0 or not (grave.x is float or grave.x is int):
   grave.clear()

func destinations(include_unlit:bool=false)->Array[String]:
 var result:Array[String]=["0/0"]
 for region:int in range(1,Atlas.FIRST_INN):
  for i:int in 3:
   var key:="%d/%d"%[region,i]
   if include_unlit or key in stones: result.append(key)
 return result

func point(at:float,kind:String,label:String,action:String,value:int=0)->void:
 points.append({"area":id,"x":at,"kind":kind,"label":label,"action":action,"value":value,"key":"%d/%d"%[id,value]})

func lost_soul(at: float, slot: int)->void:
 # Conservar el índice de botín de cada zona para las partidas existentes.
 point(at,"lost_soul",tr("Alma perdida"),tr("Recoger"),slot)

func npc(at:float,job:int)->void:
 var settlement:=Atlas.TOWNS.find(Atlas.parent(id))
 var names:Array=PEOPLE[settlement if settlement>=0 else id%PEOPLE.size()]
 point(at,"npc",names[job]+"  ·  "+SERVICES[job],"Hablar",job)
 if job==0: merchant_title="Armería de "+names[job]

func build(region:int)->void:
 id=region
 data=Atlas.zone(id)
 var order:int=Atlas.HIGHWAY.find(id)
 west=Atlas.HIGHWAY[order-1] if order>0 else -1
 east=Atlas.HIGHWAY[order+1] if order>=0 and order+1<Atlas.HIGHWAY.size() else -1
 origin=0.
 points.clear()
 farm=Vector2.ZERO
 if id==0:
  point(GATE,"road",Atlas.zone(1)[0],"Salir al valle",1)
  point(LocalMap.FOREST_GATE,"road",tr(Atlas.zone(2)[0]),tr("Entrar"),2)
  for i: int in REFUGE_SOULS.size():
   lost_soul(REFUGE_SOULS[i],10+i)
  return
 var width:float=data[2]
 var links:=Atlas.neighbors(id)
 if west>=0:
  links.erase(west)
  links.push_front(west)
 if east>=0:
  links.erase(east)
  links.insert(1,east)
 var names:PackedStringArray=data[7].split("|")
 if id>=Atlas.FIRST_DEPTH:
  point(1.5,"stairs","Subir al oeste","Ascender",0)
  point(width-1.5,"stairs","Subir al este","Ascender",1)
  lost_soul(width*.48,4)
  if grave.get("id",-1)==id: point(grave.x,"grave","%d almas"%grave.amount,"Recuperar")
  return
 if Atlas.inn(id):
  point(2.,"road",Atlas.zone(links[0])[0],"Salir",links[0])
  npc(9,1)
  npc(16,4)
  npc(24,3 if id%2 else 5)
  return
 var positions:=[1.5,width-1.5,width*.206,width*.79,width*.38,width*.62,width*.71]
 for i:int in links.size():
  var to:=links[i]
  if to>=Atlas.FIRST_DEPTH:
   var layer:Array=Atlas.DEPTHS[to-Atlas.FIRST_DEPTH]
   for stair:int in 2:
    point(width*layer[4+stair],"stairs",layer[0],"Descender",stair)
   continue
  var door:=Atlas.seal(id,to)
  var locked:bool=door!=0 and not cleared.has(door)
  var kind:="vault" if Atlas.vault(to) or door else "road"
  point(positions[i],kind,Atlas.zone(to)[0],"Atajo sellado" if locked else "Entrar" if kind=="vault" or to>=Atlas.FIRST_INN else "Viajar",to)
 var fires:=[8.,width*.5,width-8.]
 for i:int in 3:
  var key:="%d/%d"%[id,i]
  point(fires[i],"fire",names[i],"Descansar" if key in stones else "Encender",i)
 if id in Atlas.TOWNS:
  for i:int in 5: npc(width*[.106,.29,.45,.55,.89][i],[5,0,2,3,4][i])
  lost_soul(width*.67,0)
 else:
  if not Atlas.vault(id):
   farm=Vector2(width*.53,width*.6)
   npc(width*.5-5.,4 if id%2 else 3)
  for i:int in 3:
   lost_soul(width*[.135,.338,.86][i],i)
  if Atlas.vault(id): lost_soul(width-13.,3)
 if grave.get("id",-1)==id: point(grave.x,"grave","%d almas"%grave.amount,"Recuperar")
 points.sort_custom(func(a:Dictionary,b:Dictionary)->bool: return a.x<b.x)

func assembly_age(site: Dictionary)->float:
 if site.area!=0 or not refuge_respawns.has(site.key): return FORM_SECONDS
 return soul_clock-refuge_respawns[site.key]

func active(p:Dictionary)->bool:
 if p.area==0 and p.kind=="lost_soul": return soul_clock>=refuge_respawns.get(p.key,0.0)
 return not (p.kind=="lost_soul" and p.key in spoils) and not (p.kind=="grave" and grave.is_empty())

func nearest(x:float)->Dictionary:
 var result:Dictionary={}
 var distance: float = INF
 for p:Dictionary in points:
  var dx:=absf(p.x-x)
  var reach: float = 1.68 if id else 1.05
  if p.kind=="fire" and x<p.x: reach=CAMP_LEFT_REACH
  if not id and p.kind=="road" and x>=CAMP_X-CAMP_LEFT_REACH: continue
  if p.kind=="lost_soul": reach=1.95 if id else 1.35
  if dx<reach and dx<distance and active(p):
   result=p
   distance=dx
 return result

# A front crosses the province over the course of the day. Weather previews
# stay independent of these forecasts and are never saved as local weather.
func climate(phase:int,x:float)->int:
 if id>=Atlas.FIRST_VAULT: return 0
 match id:
  1,2,4,5,6: return [2,2,0,2,1][phase]
  3,8,17,18,19: return [data[3],1,3,2,1][phase]
  9,10,11,12: return [data[3],4,6 if id==11 else 2,4,6][phase]
  13,14,15,16:
   if id==15: return 2
   return [data[3],3,5,3,7][phase]
  21,22: return [2,2,2,1,7][phase]
  23,24: return 3 if phase==1 and sector(x)==0 else 5
 return data[3]

func sector(x:float)->int:
 if id==0 or id>=Atlas.FIRST_INN: return 0
 return clampi(floori(3.*(x-origin)/data[2]),0,2)

func area_at(x:float)->int:
 var area:int=id
 if world.is_empty(): return area
 while area>0 and x<world[area].origin: area=world[area].west
 while world[area].east>=0 and x>=world[world[area].east].origin: area=world[area].east
 return area

func elevation(x:float)->float:
 # El último tramo reproduce la pendiente del otro lado del pórtico.
 if x<LocalMap.FOREST_GATE+22. and is_finite(linde_gate):
  var distance:float=x-LocalMap.FOREST_GATE
  return elevation(linde_gate+distance)*(1.-smoothstep(14.,22.,distance)) if distance> -40. else 0.
 var area:int=area_at(x)
 if area==0 or area in Atlas.TOWNS or Atlas.inn(area): return 0.
 var district:District=world[area]
 x-=district.origin
 var amp:float=1.45 if area in [9,11,14,21,23] else .48
 if area>=Atlas.FIRST_VAULT: amp=.24
 elif area in [2,7,10]: amp=.78
 elif area in [3,4]: amp=.36
 var edge:float=smoothstep(0.,14.,minf(x,district.data[2]-x))
 return edge*(amp*sin(x*.097+area)+.19*sin(x*.213))

func pack(g:Node,unit:int,at:float,arena:Vector2,repeatable:=false,boss:=false)->void:
 var tag:="%d:%d"%[id,roundi((at-origin)*10)]
 if tag in fallen or (boss and id in cleared): return
 g.add_creature(unit,id,at,arena)
 var foe:Dictionary=g.foes.pop_back()
 world[id].foes.append(foe)
 foe.tag=tag
 foe.farm=repeatable
 foe.warden=boss
 foe.side=-1
 if boss:
  foe.max=roundi(foe.max*1.65)
  foe.hp=foe.max
  foe.lag=float(foe.max)

func populate(g:Node)->void:
 world[id].foes.clear()
 if Atlas.PRACTICE_ONLY: return
 var roster:Array=data[6]
 if roster.is_empty(): return
 var width:float=data[2]
 var vault:=Atlas.vault(id)
 # Each patrol is leashed to its stretch of trail between safe landmarks.
 var left:float=origin
 var index:=0
 for p:Dictionary in points:
  if p.kind not in ["road","fire","npc","vault","stairs"]: continue
  var right:float=p.x-4.
  if vault and right>origin+width*.8: right=origin+width-55.
  var count:=floori((right-left)/17.)
  if count>0:
   var span:float=(right-left)/count
   for j:int in count:
    var start:=left+j*span
    var at:=start+span*(.42+.16*sin(index+id))
    var hunting:bool=not vault and at>=farm.x-4 and at<=farm.y+4
    var arena:=Vector2(start,start+span)
    pack(g,roster[index%roster.size()],at,arena,hunting)
    if hunting: pack(g,roster[0],at+3.4,arena,true)
    index+=1
  left=p.x+4.
 if vault:
  pack(g,Atlas.VAULTS[id-Atlas.FIRST_VAULT][4],origin+width-34.,Vector2(origin+width-53,origin+width-17),false,true)

func limits_for_district()->Vector2:
 return Vector2(limits.x,THRESHOLD) if id==0 else Vector2(origin,origin+data[2])

func refuge_map(g:Node)->void:
 var key:String="poniente" if g.x<LocalMap.WEST_EDGE else "refugio"
 if g.atlas.region!=key:
  g.atlas.region=key
  g.atlas.zoom=1.
  g.atlas.arrival_time=0.
  g.atlas.open(g.x)

func locate(g:Node)->void:
 if world.is_empty(): return
 # Dos coordenadas del mismo paso. Conservar velocidad, altura, cámara y estado.
 if is_finite(linde_gate):
  var shift:float=0.
  if id==0 and g.x<=LocalMap.FOREST_GATE-.45:
   shift=linde_gate-LocalMap.FOREST_GATE
   returning_west=true
  elif id==2 and returning_west and g.x>=linde_gate+.45:
   shift=LocalMap.FOREST_GATE-linde_gate
  if shift!=0.:
   g.x+=shift
   g.cam.x+=shift
   g.focus_enemy={}
   g.duel.target={}
 update_window(g)
 var region:int=area_at(g.x)
 if region==id:
  if not id: refuge_map(g)
  return
 if id==0: g.resident_facing.clear()
 bind_district(g,region)
 if not id: refuge_map(g)
 g.atlas.arrival_time=0.
 if goal==id: goal=-1
 guide(g.x)
 if not visited.has(id):
  visited[id]=true
  pending_clouds[Atlas.parent(id)]=true

func travel(g:Node,region:int,anchor:int=-1,rest:=false,stair:int=-1)->void:
 returning_west=false
 g.resident_facing.clear()
 var previous:=id
 var framing:Vector2=g.cam-Vector2(g.x,g.camera_ground(g.x))
 var shortcut:bool=not rest and anchor<0
 prepare(g)
 if rest:
  g.spawn()
  rest_world(g)
 else:
  g.focus_enemy={}
  g.duel.target={}
  g.panel=""
  g.souls=g.earned_souls()
  g.soul_flights.clear()
  g.impacts.clear()
  g.fx.clear()
 bind_district(g,region)
 g.atlas.zoom=1.
 g.atlas.arrival_time=0.
 if id==0:
  g.x=LocalMap.FOREST_GATE if previous==2 and shortcut else GATE
  refuge_map(g)
  g.cam=Vector2(g.x+.9,g.camera_height())
 else:
  g.x=origin+8.
  for p:Dictionary in points:
   if (stair>=0 and p.kind=="stairs" and p.value==stair) or (anchor>=0 and p.kind=="fire" and p.value==anchor) or (anchor<0 and p.kind in ["road","vault"] and p.value==previous):
    g.x=p.x
    break
  if not shortcut: g.side=-1 if g.x>origin+data[2]*.75 else 1
  g.cam=Vector2(g.x+g.side*.9,g.camera_height()+g.camera_ground(g.x))
 if shortcut:
  if absf(framing.x)<4.: g.cam=Vector2(g.x,g.camera_ground(g.x))+framing
 update_window(g)
 finish_trip(g,shortcut)

func finish_trip(g:Node,shortcut:bool=false)->void:
 if goal==id: goal=-1
 guide(g.x)
 g.timers.notice=0.
 global_view=false
 world_entry=soul_clock
 hero_entry=soul_clock
 arrival=3. if shortcut else 3.4
 if not visited.has(id):
  visited[id]=true
  pending_clouds[Atlas.parent(id)]=true

func warp(g:Node,key:String)->void:
 if not stones.has(key): return
 home=key
 travel(g,int(key.get_slice("/",0)),int(key.get_slice("/",1)),true)

func defeated(g:Node,e:Dictionary)->void:
 if not e.has("tag"): return
 if not e.farm: fallen[e.tag]=true
 if e.warden:
  cleared[id]=true
  guide(g.x)
  for district:District in world:
   for p:Dictionary in district.points:
    if p.kind=="vault" and p.value==id and p.action=="Atajo sellado": p.action="Cruzar"
  for p:Dictionary in points:
   if p.action=="Atajo sellado": p.action="Cruzar"
  g.notify("Guardián vencido   ·   Atajo abierto")

func advance(g:Node,dt:float)->bool:
 soul_clock+=dt
 arrival=maxf(0.,arrival-dt)
 if not id: return false
 if g.life<=0:
  var loss:=floori(g.earned_souls()*.25)
  if loss>0:
   if not grave.is_empty() and not world.is_empty():
    var old:Array[Dictionary]=world[grave.id].points
    for i:int in range(old.size()-1,-1,-1):
     if old[i].kind=="grave": old.remove_at(i)
   grave={"id":id,"x":g.x-origin,"amount":loss}
   point(g.x,"grave","%d almas"%loss,"Recuperar")
   g.souls=g.earned_souls()-loss
   g.soul_flights.clear()
  warp(g,home)
  g.notify("Has caído   ·   %d almas en el camino"%loss)
  return true
 return false

func interact(g:Node)->bool:
 var p:=nearest(g.x)
 if p.is_empty(): return id!=0
 match p.kind:
  "stairs":
   var to:=Atlas.parent(id) if id>=Atlas.FIRST_DEPTH else Atlas.FIRST_DEPTH+id-Atlas.FIRST_VAULT
   travel(g,to,-1,false,p.value)
  "road","vault":
   var seal:=Atlas.seal(id,p.value)
   if seal and not cleared.has(seal):
    g.notify("Derrota al guardián de "+Atlas.zone(seal)[0])
   else:
    travel(g,p.value)
  "fire":
   if not stones.has(p.key): p["lit_at"]=soul_clock
   stones[p.key]=true
   p.action="Descansar"
   g.sit_at_camp(p.key,p.x)
  "lost_soul":
   if g.charge_held or g.statue_flight()!=null: return true
   if p.value==3 and not Atlas.PRACTICE_ONLY and not id in cleared:
    g.notify(tr("El guardián conserva el sello"))
    return true
   var reward:int=400+id*10 if p.value==3 else 30+id*3+20*p.value
   if id==0:
    reward=30
    p["assembly_at_pickup"]=assembly_age(p)
    refuge_respawns[p.key]=soul_clock+SOUL_RESPAWN
   else:
    spoils[p.key]=true
   p["released_at"]=soul_clock
   # Limitar la acumulación en el refugio, donde las almas reaparecen.
   p["scatter_now"]=stone_rng.randf()<0.68
   if p.scatter_now:
    var batches: PackedInt32Array = stone_scatter.get(p.key,PackedInt32Array())
    if batches.size()>=2: batches.remove_at(0)
    batches.append(stone_rng.randi_range(1,65535))
    stone_scatter[p.key]=batches
   g.collect_lost_soul(p.x,reward)
  "grave":
   g.recover_souls(grave.amount,p.x)
   grave.clear()
   points.erase(p)
   g.timers.soul_recovered=RECOVERY_NOTICE
  "npc":
   service=p.value
   match service:
    0: g.shop(0)
    1: g.menu("visit","La posada","Una cama caliente y provisiones para el camino.",["Descansar  ·  15 almas","Esperar","Salir"])
    2: g.menu("visit","Alquimia","%d almas   ·   Hasta cinco frascos."%g.souls,["Frasco  ·  20 almas","Tónico de vida  ·  12","Salir"])
    3: g.menu("visit","Caravana","%d almas   ·   Viaje al Refugio con todas tus almas."%g.souls,["Volver al Refugio  ·  25","Ración de energía  ·  5","Salir"])
    4,5: g.menu("visit",p.label,"Puedo señalarte el camino.",[tr("Marcar un alma perdida"),"Marcar la siguiente salida","Salir"])
 return true

func visit(g:Node,n:int)->void:
 g.panel=""
 if n==2: return
 if service>=4:
  var best:=INF
  for p:Dictionary in points:
   var delta:=absf(p.x-g.x)
   if delta>=best or not active(p): continue
   if (n==0 and p.kind=="lost_soul") or (n==1 and p.kind in ["road","vault"]):
    best=delta
    g.atlas.pins[g.atlas.region]=p.x
  g.notify(tr("Ruta marcada") if best<INF else (tr("Aquí ya no quedan almas perdidas") if n==0 else tr("No hay salidas cercanas")))
  return
 if service==1 and n==1:
  g.open_day_menu()
  return
 if (service==2 and ((n==0 and g.drinks>=5) or (n==1 and g.life==g.max_life))) or (service==3 and n==1 and g.energy>=g.effect(4)):
  g.notify("Ya estás al máximo")
  return
 var price:int=[[15,0],[20,12],[25,5]][service-1][n]
 if not g.pay(price):
  g.notify("Necesitas %d almas"%price)
  return
 if service==1:
  rest_world(g)
  g.life=g.max_life
  g.energy=g.effect(4)
  g.refill_stamina()
  g.refill_drinks()
 elif service==2:
  if n==0: g.drinks+=1
  else: g.life=g.max_life
 elif n==0: warp(g,"0/0")
 else: g.energy=g.effect(4)
 g.combat_sound.emit(&"heal",1.)

var point_x:float=INF
var mouse_active:bool=false
var travel_filter:bool=false
var repeat_at:int=0

func open_map(g:Node,world:bool)->void:
 zoom_level=1.
 map_shift=Vector2.ZERO
 dragging_world=false
 zoom_axis=-1
 if not id: refuge_map(g)
 travel_filter=true
 point_x=INF
 global_view=world
 mouse_active=false
 select_region(Atlas.parent(id))
 g.atlas.open(g.x)
 g.panel="map"
 g.boxes.clear()

func first_fire(zone:int)->int:
 for i:int in 3:
  if ("%d/%d"%[zone,i]) in stones: return i
 return -1

func select_region(to:int)->void:
 map_notice=""
 selected=to
 if zoom_level>1.: pan_world(WORLD_RECT.get_center()-map_pos(to)*zoom_level)
 waypoint=maxi(0,first_fire(to))

# Score screen distance and lateral error, ignoring destinations behind the key.
func neighbor(from:int,axis:Vector2)->int:
 var origin:=map_pos(from)
 var best:=INF
 var result:=from
 for i:int in Atlas.FIRST_INN:
  if not region_visible(i): continue
  var offset:=map_pos(i)-origin
  var distance:=offset.length()
  if offset.dot(axis)<=distance*.44: continue
  var score:=distance+absf(axis.cross(offset))*1.35
  if score<best:
   best=score
   result=i
 return result

func region_visible(region:int)->bool:
 return not travel_filter or region in visited or region==Atlas.parent(id)

func toggle_filter()->void:
 travel_filter=not travel_filter
 if not region_visible(selected):
  var closest:=INF
  var to:=0
  for i:int in Atlas.FIRST_INN:
   var d:=map_pos(selected).distance_squared_to(map_pos(i))
   if d<closest and region_visible(i):
    closest=d
    to=i
  select_region(to)

func local_sites(g:Node)->Array[float]:
 var locations:Array[float]=[]
 if not id and g.x<LocalMap.WEST_EDGE:
  locations.assign([LocalMap.FOREST_GATE,-53.5,LocalMap.WEST_EDGE])
 elif not id:
  locations.assign([g.MERCHANT,g.CAMP_X,GATE])
  for i:int in g.PEOPLE.size():
   if i!=g.hero or i==0: locations.append(g.PEOPLE[i])
 else:
  for p:Dictionary in points:
   if active(p): locations.append(p.x)
 locations.sort()
 return locations

func step_site(g:Node,step:int)->void:
 var locations:=local_sites(g)
 if locations.is_empty(): return
 if step<0: locations.reverse()
 var current:float=point_x if is_finite(point_x) else g.x
 point_x=locations[0]
 for at:float in locations:
  if (at-current)*step>.01:
   point_x=at
   break
 g.atlas.pan(point_x)

func local_input(g:Node,key:int)->bool:
 var a:RefCounted=g.atlas
 match key:
  KEY_A,KEY_LEFT: step_site(g,-1)
  KEY_D,KEY_RIGHT: step_site(g,1)
  KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_EQUAL,KEY_PLUS,KEY_MINUS,KEY_KP_ADD,KEY_KP_SUBTRACT:
   var zoom_in:bool=key in [KEY_UP,KEY_W,KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]
   a.magnify(1.35 if zoom_in else 1./1.35,800.)
   if is_finite(point_x): a.pan(point_x)
  KEY_SPACE:
   point_x=INF
   a.pan(g.x)
  KEY_E,KEY_ENTER,KEY_KP_ENTER:
   a.arrival_time=0.
   a.pins[a.region]=point_x if is_finite(point_x) else a.center_x
  KEY_R,KEY_DELETE,KEY_BACKSPACE: a.clear_pin()
  _: return false
 return true

const WORLD_RECT:=Rect2(34,93,1100,740)
var zoom_level:float=1.
var map_shift:=Vector2.ZERO
var dragging_world:bool=false
var zoom_axis:int=-1

func pan_world(shift:Vector2)->void:
 map_shift=shift.clamp(WORLD_RECT.end*(1.-zoom_level),WORLD_RECT.position*(1.-zoom_level))

func world_point(at:Vector2)->Vector2:
 return (at-map_shift)/zoom_level if WORLD_RECT.has_point(at) else Vector2(-900,-900)

func zoom_input(event:InputEvent)->bool:
 var focus:=map_pos(selected)
 var anchor:=focus*zoom_level+map_shift
 if not WORLD_RECT.has_point(anchor): anchor=WORLD_RECT.get_center()
 var step:int=0
 if event is InputEventMouseButton:
  if event.button_index==MOUSE_BUTTON_MIDDLE:
   dragging_world=event.pressed and WORLD_RECT.has_point(event.position)
   return true
  if not event.pressed or not WORLD_RECT.has_point(event.position): return false
  anchor=event.position
  if event.button_index==MOUSE_BUTTON_WHEEL_UP: step=1
  elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: step=-1
 elif event is InputEventMouseMotion and dragging_world:
  dragging_world=bool(event.button_mask&MOUSE_BUTTON_MASK_MIDDLE)
  if dragging_world: pan_world(map_shift+event.relative)
  return true
 elif event is InputEventJoypadMotion and event.axis==zoom_axis:
  if event.axis_value<.3: zoom_axis=-1
  return true
 elif event.is_action_pressed(&"atlas_in"): step=1
 elif event.is_action_pressed(&"atlas_out"): step=-1
 if step==0: return false
 if event is InputEventJoypadMotion: zoom_axis=event.axis
 var before:=world_point(anchor)
 zoom_level=clampf(zoom_level+step*.25,1.,3.)
 pan_world(anchor-before*zoom_level)
 return true

func map_input(g:Node,event:InputEvent)->bool:
 if global_view and zoom_input(event): return true
 var key:int=0
 if event is InputEventKey and event.pressed:
  key=event.keycode
  var now:=Time.get_ticks_msec()
  if event.echo and (now<repeat_at or key not in [KEY_A,KEY_D,KEY_S,KEY_W,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_Z,KEY_X]): return true
  repeat_at=now+105
  g.using_pad=false
 elif event is InputEventJoypadButton and event.pressed:
  g.using_pad=true
  key={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_Y:KEY_TAB,JOY_BUTTON_X:KEY_R,
   JOY_BUTTON_LEFT_SHOULDER:KEY_Z,JOY_BUTTON_RIGHT_SHOULDER:KEY_X,JOY_BUTTON_RIGHT_STICK:KEY_SPACE,JOY_BUTTON_LEFT_STICK:KEY_F,
   JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
   JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}.get(event.button_index,0)
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if key:
  mouse_active=false
  map_notice=""
  g.atlas.held=false
  g.atlas.dragged=false
 elif (event is InputEventMouseButton and event.pressed) or (event is InputEventMouseMotion and event.relative.length_squared()>1.):
  mouse_active=true
  point_x=INF
  g.using_pad=false
 if key==KEY_TAB or (click and Rect2(35,21,422,72).has_point(event.position)):
  var was_global:bool=global_view
  dragging_world=false
  zoom_axis=-1
  global_view=not global_view if key==KEY_TAB or event.position.x<110 else event.position.x>=259.
  if global_view and not was_global:
   travel_filter=true
   if not region_visible(selected): select_region(Atlas.parent(id))
  g.atlas.held=false
  g.atlas.dragged=false
  return true
 if key in [KEY_ESCAPE,KEY_M]:
  g.panel=""
  return true
 if not global_view: return local_input(g,key)
 if key==KEY_R or (click and ROUTE.has_point(event.position)):
  if goal==-1 and selected==id: return true
  goal=-1 if selected in [id,goal] else selected
  guide(g.x)
  g.panel=""
  g.notify("Ruta hacia "+Atlas.zone(goal)[0] if goal>=0 else "Ruta borrada")
 elif key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
  var axis:Vector2=Vector2.LEFT if key in [KEY_LEFT,KEY_A] else Vector2.RIGHT if key in [KEY_RIGHT,KEY_D] else Vector2.UP if key in [KEY_UP,KEY_W] else Vector2.DOWN
  var next:=neighbor(selected,axis)
  if next!=selected: select_region(next)
 elif key in [KEY_Z,KEY_X]:
  waypoint=posmod(waypoint+(1 if key==KEY_X else -1),1 if selected==0 else 3)
 elif key==KEY_F or (click and FILTER.has_point(event.position)): toggle_filter()
 elif key==KEY_SPACE:
  select_region(Atlas.parent(id))
 elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:
  fast_travel(g)
 elif click:
  map_notice=""
  for i:int in Atlas.FIRST_INN:
   if not region_visible(i): continue
   if map_pos(i).distance_to(world_point(event.position))<24.:
    select_region(i)
    return true
  for i:int in (1 if selected==0 else 3):
   if row(i).has_point(event.position):
    waypoint=i
    return true
  if TRAVEL.has_point(event.position): fast_travel(g)
 return true


# Los vértices guardan la coordenada mundial y la región de cada acceso.
class RouteGraph extends AStar2D:
 var coordinates:PackedFloat64Array=PackedFloat64Array([0.])

 func _estimate_cost(_a:int,_b:int)->float:
  return 0.

 func _compute_cost(start:int,end:int)->float:
  var a:Vector2=get_point_position(start)
  var b:Vector2=get_point_position(end)
  if b.y<0.: return 0.
  if a.y==b.y: return absf(a.x-b.x)
  return .001 if a.x==b.x else 6.

 func access(area:int,x:float,local:Array[int])->int:
  var key:int=get_point_count()
  coordinates.append(x)
  add_point(key,Vector2(x,area))
  for other:int in local: connect_points(key,other)
  local.append(key)
  return key

var route_x:float=INF

func guide(player_x:float=INF)->void:
 next_exit=-1
 route_x=INF
 if goal<0 or id==goal or goal>=world.size(): return
 var graph:=RouteGraph.new()
 var doors:Dictionary={}
 var previous:int=-1
 var start:int=-1
 graph.add_point(0,Vector2(0,-1))
 for area:int in Atlas.TERRAIN:
  var district:District=world[area]
  var local:Array[int]=[]
  if area==id:
   start=graph.access(area,player_x if is_finite(player_x) else origin,local)
  if previous>=0:
   graph.connect_points(previous,graph.access(area,district.origin,local))
  if district.east>=0:
   previous=graph.access(area,world[district.east].origin,local)
  for site:Dictionary in district.points:
   if site.kind not in ["stairs","road","vault"]: continue
   var dest:int=site.value
   var stair:int=-1
   if site.kind=="stairs":
    dest=Atlas.parent(area) if area>=Atlas.FIRST_DEPTH else Atlas.FIRST_DEPTH+area-Atlas.FIRST_VAULT
    stair=site.value
   var seal:int=Atlas.seal(area,dest)
   if seal and not cleared.has(seal): continue
   var key:=Vector3i(mini(area,dest),maxi(area,dest),stair)
   var point_id:int=graph.access(area,site.x,local)
   if doors.has(key): graph.connect_points(point_id,doors[key])
   else: doors[key]=point_id
  if area==goal:
   for end:int in local: graph.connect_points(end,0,false)
 var path:PackedInt64Array=graph.get_id_path(start,0)
 for index:int in range(1,path.size()):
  var region:int=int(graph.get_point_position(path[index]).y)
  if region!=id:
   next_exit=region
   route_x=graph.coordinates[path[index-1]]
   return

func marker(_x:float)->float:
 return route_x

const FILTER:=Rect2(922,21,222,58)
const ROUTE:=Rect2(1186,739,346,52)
const TRAVEL:=Rect2(1186,673,346,59)
static func row(i:int)->Rect2:
 return Rect2(1186,460+i*62,346,54)

static func map_pos(zone:int)->Vector2:
 return Vector2(34,93)+Atlas.zone(zone)[1]

func fast_travel(g:Node)->void:
 var key:="%d/%d"%[selected,waypoint]
 if not key in stones:
  map_notice="Enciéndela primero"
  return
 map_notice="Viaje bloqueado en combate"
 if g.life<=0 or not g.action_ready() or not g.focus_enemy.is_empty(): return
 for e:Dictionary in g.foes:
  if e.hp>0 and absf(e.x-g.x)<7 and g.in_combat_area(e): return
 g.start_map_travel(key)


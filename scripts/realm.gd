extends RefCounted

const Atlas=preload("res://scripts/territories.gd")
const GATE:=-1.53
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
var stones:Dictionary={"0/0":true}
var spoils:Dictionary={}
var cleared:Dictionary={}
var home:="0/0"
var global_view:=false
var selected:=0
var waypoint:=0
var arrival:=0.
var service:=0
var grave:Dictionary={}
var farm:=Vector2.ZERO
var goal:=-1
var next_exit:=-1
var fallen:Dictionary={}

func state()->Dictionary:
 return {"visited":visited,"stones":stones,"spoils":spoils,"cleared":cleared,"home":home,"grave":grave}

func read(cfg:ConfigFile)->void:
 var save:Variant=cfg.get_value("vigilia","realm",{})
 if not save is Dictionary: return
 for key:String in ["visited","stones","spoils","cleared","grave"]:
  if save.get(key) is Dictionary: set(key,save[key])
 stones["0/0"]=true
 visited[0]=true
 var point:String=str(save.get("home","0/0"))
 home=point if point in stones and point in destinations() else "0/0"
 if not grave.is_empty():
  if not grave.has_all(["id","x","amount"]) or not grave.id is int or grave.id<1 or grave.id>Atlas.LAST or not grave.amount is int or grave.amount<=0 or not (grave.x is float or grave.x is int):
   grave.clear()

func destinations()->Array[String]:
 var result:Array[String]=["0/0"]
 for region:int in range(1,Atlas.FIRST_INN):
  for i:int in 3:
   var key:="%d/%d"%[region,i]
   if key in stones: result.append(key)
 return result

func point(at:float,kind:String,label:String,action:String,value:int=0)->void:
 points.append({"x":at,"kind":kind,"label":label,"action":action,"value":value,"key":"%d/%d"%[id,value]})

func npc(at:float,job:int)->void:
 var settlement:=Atlas.TOWNS.find(Atlas.parent(id))
 var names:Array=PEOPLE[settlement if settlement>=0 else id%PEOPLE.size()]
 point(at,"npc",names[job]+"  ·  "+SERVICES[job],"Hablar",job)
 if job==0: merchant_title="Armería de "+names[job]

func build(region:int)->void:
 id=region
 data=Atlas.zone(id)
 points.clear()
 farm=Vector2.ZERO
 if id==0:
  point(GATE,"road",Atlas.zone(1)[0],"Salir al valle",1)
  return
 var width:float=data[2]
 var links:=Atlas.neighbors(id)
 var names:PackedStringArray=data[7].split("|")
 if id>=Atlas.FIRST_DEPTH:
  point(1.5,"stairs","Subir al oeste","Ascender",0)
  point(width-1.5,"stairs","Subir al este","Ascender",1)
  point(width*.48,"chest","Vasija de peregrino","Recoger",4)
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
  point(width*.67,"chest","Cofre de la villa","Abrir",0)
 else:
  if not Atlas.vault(id):
   farm=Vector2(width*.53,width*.6)
   npc(width*.5-5.,4 if id%2 else 3)
  for i:int in 3:
   point(width*[.135,.338,.86][i],"chest",["Alijo oculto","Arca del camino","Tesoro sellado"][i],"Abrir",i)
  if Atlas.vault(id): point(width-13.,"chest","Relicario","Abrir",3)
 if grave.get("id",-1)==id: point(grave.x,"grave","%d almas"%grave.amount,"Recuperar")
 points.sort_custom(func(a:Dictionary,b:Dictionary)->bool: return a.x<b.x)

func active(p:Dictionary)->bool:
 return not (p.kind=="chest" and p.key in spoils) and not (p.kind=="grave" and grave.is_empty())

func nearest(x:float)->Dictionary:
 var result:Dictionary={}
 var distance:=1.68 if id else 1.05
 for p:Dictionary in points:
  var dx:=absf(p.x-x)
  if dx<distance and active(p):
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
 return clampi(floori(3.*x/data[2]),0,2)

func elevation(x:float)->float:
 if id==0 or id in Atlas.TOWNS or Atlas.inn(id): return 0.
 var amp:=1.45 if id in [9,11,14,21,23] else .48
 return amp*sin(x*.097+id)+.19*sin(x*.213)

func pack(g:Node,unit:int,at:float,arena:Vector2,repeatable:=false,boss:=false)->void:
 var tag:="%d:%d"%[id,roundi(at*10)]
 if tag in fallen or (boss and id in cleared): return
 g.add_creature(unit,id,at,arena)
 var foe:Dictionary=g.foes.back()
 foe.tag=tag
 foe.farm=repeatable
 foe.warden=boss
 foe.side=-1
 if boss:
  foe.max=roundi(foe.max*1.65)
  foe.hp=foe.max
  foe.lag=float(foe.max)

func populate(g:Node)->void:
 g.foes.clear()
 var roster:Array=data[6]
 if roster.is_empty(): return
 var width:float=data[2]
 var vault:=Atlas.vault(id)
 # Each patrol is leashed to its stretch of trail between safe landmarks.
 var left:=0.
 var index:=0
 for p:Dictionary in points:
  if p.kind not in ["road","fire","npc","vault","stairs"]: continue
  var right:float=p.x-4.
  if vault and right>width*.8: right=width-55.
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
  pack(g,Atlas.VAULTS[id-Atlas.FIRST_VAULT][4],width-34.,Vector2(width-53,width-17),false,true)

func travel(g:Node,region:int,anchor:int=-1,rest:=false,stair:int=-1)->void:
 var previous:=id
 var vitals:=[g.life,g.energy,g.stamina,g.drinks]
 g.spawn()
 build(region)
 g.tile=id
 g.atlas.region="refugio" if id==0 else "land_%d"%id
 g.atlas.extent=Vector2(0,data[2])
 g.atlas.zoom=1.
 g.atlas.arrival_time=0.
 if rest: fallen.clear()
 if id:
  populate(g)
  g.x=8.
  for p:Dictionary in points:
   if (stair>=0 and p.kind=="stairs" and p.value==stair) or (anchor>=0 and p.kind=="fire" and p.value==anchor) or (anchor<0 and p.kind in ["road","vault"] and p.value==previous):
    g.x=p.x
    break
  g.side=-1 if g.x>data[2]*.75 else 1
  g.cam=Vector2(g.x+g.side*.9,g.camera_height()+elevation(g.x))
 if not rest:
  g.life=vitals[0]
  g.energy=vitals[1]
  g.stamina=vitals[2]
  g.stamina_trail=g.stamina
  g.exhausted=g.stamina<=0.
  g.drinks=vitals[3]
 if goal==id: goal=-1
 guide()
 g.timers.notice=0.
 global_view=false
 arrival=3.4
 if not visited.has(id):
  visited[id]=true
  g.save_progress()

func warp(g:Node,key:String)->void:
 if not stones.has(key): return
 home=key
 travel(g,int(key.get_slice("/",0)),int(key.get_slice("/",1)),true)
 g.save_progress()

func defeated(g:Node,e:Dictionary)->void:
 if not e.has("tag"): return
 if not e.farm: fallen[e.tag]=true
 if e.warden:
  cleared[id]=true
  guide()
  for p:Dictionary in points:
   if p.action=="Atajo sellado": p.action="Cruzar"
  g.notify("Guardián vencido   ·   Atajo abierto")

func advance(g:Node,dt:float)->bool:
 arrival=maxf(0.,arrival-dt)
 if not id: return false
 if g.life<=0:
  var loss:=floori(g.earned_souls()*.25)
  if loss>0:
   grave={"id":id,"x":g.x,"amount":loss}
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
   stones[p.key]=true
   p.action="Descansar"
   home=p.key
   g.seated=true
   g.side=1 if g.x<p.x else -1
   g.settle()
   g.guarding=false
   g.camp_menu()
   g.save_progress()
  "chest":
   if p.value==3 and not id in cleared:
    g.notify("El guardián conserva el sello")
    return true
   var reward:int=400+id*10 if p.value==3 else 30+id*3+20*p.value
   spoils[p.key]=true
   g.souls+=reward
   g.combat_sound.emit(&"coin",1.)
   if p.value==4:
    g.drinks=5
    g.notify("Frascos al máximo   ·   +%d almas"%reward)
   else: g.notify("+%d almas"%reward)
   g.save_progress()
  "grave":
   g.souls+=grave.amount
   grave.clear()
   g.notify("Almas recuperadas")
   g.save_progress()
  "npc":
   service=p.value
   match service:
    0: g.shop(0)
    1: g.menu("visit","La posada","Una cama caliente y provisiones para el camino.",["Descansar  ·  15 almas","Esperar","Salir"])
    2: g.menu("visit","Alquimia","%d almas   ·   Hasta cinco frascos."%g.souls,["Frasco  ·  20 almas","Tónico de vida  ·  12","Salir"])
    3: g.menu("visit","Caravana","%d almas   ·   Viaje al Refugio con todas tus almas."%g.souls,["Volver al Refugio  ·  25","Ración de energía  ·  5","Salir"])
    4,5: g.menu("visit",p.label,"Puedo señalarte el camino.",["Marcar un cofre","Marcar la siguiente salida","Salir"])
 return true

func visit(g:Node,n:int)->void:
 g.panel=""
 if n==2: return
 if service>=4:
  var best:=INF
  for p:Dictionary in points:
   var delta:=absf(p.x-g.x)
   if delta>=best or not active(p): continue
   if (n==0 and p.kind=="chest") or (n==1 and p.kind in ["road","vault"]):
    best=delta
    g.atlas.pins[g.atlas.region]=p.x
  g.notify("Ruta marcada" if best<INF else "Aquí ya no quedan cofres")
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
  fallen.clear()
  g.life=g.max_life
  g.energy=g.effect(4)
  g.refill_stamina()
  g.drinks=maxi(3,g.drinks)
 elif service==2:
  if n==0: g.drinks+=1
  else: g.life=g.max_life
 elif n==0: warp(g,"0/0")
 else: g.energy=g.effect(4)
 g.combat_sound.emit(&"heal",1.)
 g.save_progress()

func open_map(g:Node,world:bool)->void:
 map_notice=""
 global_view=world
 selected=Atlas.parent(id)
 waypoint=0
 g.atlas.open(g.x)
 g.panel="map"
 g.boxes.clear()

func select_region(to:int)->void:
 map_notice=""
 selected=to
 waypoint=0

func map_input(g:Node,event:InputEvent)->bool:
 var key:int=event.keycode if event is InputEventKey and event.pressed and not event.echo else 0
 if event is InputEventJoypadButton and event.pressed:
  key={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_Y:KEY_TAB,JOY_BUTTON_X:KEY_R,
   JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
   JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}.get(event.button_index,0)
  if not global_view and key!=KEY_TAB:
   if key==KEY_ESCAPE: g.panel=""
   if key in [KEY_UP,KEY_DOWN]: g.atlas.magnify(1.35 if key==KEY_UP else 1./1.35,800.)
   if key in [KEY_LEFT,KEY_RIGHT]: g.atlas.pan(g.atlas.center_x+(-110. if key==KEY_LEFT else 110.)/g.atlas.scale_px())
   if key==KEY_E: g.atlas.pins[g.atlas.region]=g.atlas.center_x
   if key==KEY_R: g.atlas.clear_pin()
   return true
 if key or (event is InputEventMouseButton and event.pressed): map_notice=""
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if key==KEY_TAB or (click and Rect2(35,21,422,72).has_point(event.position)):
  open_map(g,not global_view if key==KEY_TAB or event.position.x<110 else event.position.x>=259.)
  return true
 if not global_view: return false
 if key==KEY_R or (click and ROUTE.has_point(event.position)):
  goal=-1 if selected in [id,goal] else selected
  guide()
  g.panel=""
  g.notify("Ruta hacia "+Atlas.zone(goal)[0] if goal>=0 else "Ruta borrada")
 elif key in [KEY_ESCAPE,KEY_M]:
  g.panel=""
 elif key in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
  select_region(posmod(selected+(-1 if key in [KEY_A,KEY_LEFT] else 1),Atlas.FIRST_INN))
 elif key in [KEY_UP,KEY_DOWN]:
  waypoint=posmod(waypoint+(1 if key==KEY_DOWN else -1),1 if selected==0 else 3)
 elif key in [KEY_ENTER,KEY_E]:
  fast_travel(g)
 elif click:
  for i:int in Atlas.FIRST_INN:
   if map_pos(i).distance_to(event.position)<24.:
    select_region(i)
    return true
  for i:int in (1 if selected==0 else 3):
   if row(i).has_point(event.position):
    waypoint=i
    return true
  if TRAVEL.has_point(event.position): fast_travel(g)
 return true

# Route only through open doors. The personal map pin remains independent.
func guide()->void:
 next_exit=-1
 if goal<0 or id==goal: return
 var queue:Array[int]=[goal]
 var seen:Dictionary={goal:true}
 while queue:
  var node:int=queue.pop_front()
  for other:int in Atlas.neighbors(node):
   if other in seen: continue
   var seal:=Atlas.seal(node,other)
   if seal and not seal in cleared: continue
   if other==id:
    next_exit=node
    return
   seen[other]=true
   queue.append(other)

func marker(x:float)->float:
 var best:=INF
 if next_exit<0: return best
 for p:Dictionary in points:
  if p.kind in ["road","vault"] and p.value==next_exit: return p.x
  if p.kind=="stairs" and id>=Atlas.FIRST_DEPTH and absf(p.x-x)<absf(best-x): best=p.x
 return best

const ROUTE:=Rect2(1186,739,346,52)
const TRAVEL:=Rect2(1186,673,346,59)
static func row(i:int)->Rect2:
 return Rect2(1186,460+i*62,346,54)

static func map_pos(zone:int)->Vector2:
 return Vector2(34,93)+Atlas.zone(zone)[1]

func fast_travel(g:Node)->void:
 var key:="%d/%d"%[selected,waypoint]
 if not key in stones: return
 map_notice="Viaje bloqueado en combate"
 if g.life<=0 or not g.action_ready() or not g.focus_enemy.is_empty(): return
 for e:Dictionary in g.foes:
  if e.hp>0 and absf(e.x-g.x)<7 and g.in_combat_area(e): return
 warp(g,key)


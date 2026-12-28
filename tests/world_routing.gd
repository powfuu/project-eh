extends SceneTree

const Landscape=preload("res://scripts/landscape.gd")
const Game=preload("res://scripts/game.gd")
const Atlas=Game.Realm.Atlas

func _initialize()->void:
 run.call_deferred()

func run()->void:
 var g:Game=preload("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.realm=Game.Realm.new()
 var r:Game.Realm=g.realm
 r.build(0)
 g.spawn()
 r.prepare(g)
 var start:int=Time.get_ticks_usec()
 for dest:int in Atlas.TERRAIN:
  r.goal=dest
  r.guide(g.x)
  assert(is_finite(r.marker(g.x))==(dest!=r.id))
 var elapsed:int=Time.get_ticks_usec()-start
 assert(check_landscape(r))
 var initial:Array=population(r)
 assert(initial.size()>=590)
 for dest:int in range(1,Atlas.LAST+1):
  assert(follow(g,dest))
  assert(follow(g,0))
 assert(initial==population(r))
 var previous:float=r.elevation(r.limits.x)
 for step:int in range(1,roundi((r.limits.y-r.limits.x)*10.)+1):
  var height:float=r.elevation(r.limits.x+step*.1)
  assert(is_finite(height) and absf(height-previous)<.04)
  previous=height
 r.goal=Atlas.LAST+1
 r.guide(g.x)
 assert(r.next_exit==-1 and is_inf(r.marker(g.x)))
 r.bind_district(g,1)
 r.goal=25
 for site:Dictionary in r.points:
  if site.kind=="vault" and site.value==25:
   r.guide(site.x)
   assert(r.marker(site.x)!=site.x)
   r.cleared[25]=true
   r.guide(site.x)
   assert(r.next_exit==25 and r.marker(site.x)==site.x)
 assert(r.cleared.has(25))
 for area:int in range(Atlas.FIRST_VAULT,Atlas.FIRST_INN):
  r.bind_district(g,area)
  r.goal=area+Atlas.FIRST_DEPTH-Atlas.FIRST_VAULT
  for site:Dictionary in r.points:
   if site.kind=="stairs":
    r.guide(site.x)
    assert(r.next_exit==r.goal and r.marker(site.x)==site.x)
 r.goal=-1
 r.guide()
 assert(r.next_exit==-1 and is_inf(r.marker(g.x)))
 g.queue_free()
 await process_frame
 await process_frame
 print("PASS Rutas · 55 destinos en ",elapsed," µs")
 quit()

func population(r:Game.Realm)->Array:
 var result:Array=[]
 for area:int in Atlas.TERRAIN:
  for foe:Dictionary in r.world[area].foes:
   result.append([area,Game.creature_id(foe),foe.x,foe.get("arena")])
 return result

func follow(g:Game,destination:int)->bool:
 var r:Game.Realm=g.realm
 r.goal=destination
 r.guide(g.x)
 var seen:Dictionary={}
 while r.id!=destination:
  var target:float=r.marker(g.x)
  assert(is_finite(target) and r.next_exit>=0)
  var key:=Vector2(r.id,target)
  assert(not seen.has(key))
  seen[key]=true
  var expected:int=r.next_exit
  g.x=target
  if expected==r.west and target==r.origin:
   g.x-=.01
   r.locate(g)
  elif expected==r.east and target==r.world[expected].origin:
   g.x+=.01
   r.locate(g)
  else:
   var access:Dictionary=r.nearest(target)
   assert(not access.is_empty() and access.kind in ["stairs","road","vault"])
   var seal:int=Atlas.seal(r.id,expected)
   assert(not seal or r.cleared.has(seal))
   r.interact(g)
  assert(r.id==expected and g.tile==expected)
 assert(r.goal==-1 and r.next_exit==-1)
 return true

func check_landscape(r:Game.Realm)->bool:
 var art:=Landscape.new()
 var landmarks:int=0
 var branches:int=0
 for area:int in range(1,Atlas.LAST+1):
  var district:Game.Realm.District=r.world[area]
  assert(absf(r.elevation(district.origin))<.001)
  var width:float=district.data[2]
  var last:float=0.
  for sector:int in 3:
   var offset:float=width*Landscape.LANDMARKS[sector]
   assert(last<offset and offset<width)
   last=offset
   var view:int=art.view_at(r,area,district.origin+offset)
   assert(view==Atlas.view(area,sector))
   assert(view>=0 and view<Landscape.VIEWS.size()*2)
   assert(Landscape.VIEWS[view/2].get_height()>12)
   if not Atlas.inn(area): landmarks+=1
  if area<Atlas.FIRST_VAULT:
   assert(Landscape.DECOR[area].size()==3)
   assert(district.data[5]>=-1 and district.data[5]<6)
   if Atlas.neighbors(area).size()>2: branches+=1
 assert(landmarks==144 and branches>0)
 assert(Landscape.RUINS.get_width()>=1534 and Landscape.RUINS.get_height()>=1020)
 return true

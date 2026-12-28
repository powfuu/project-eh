extends SceneTree

const Game=preload("res://scripts/game.gd")
const Atlas=Game.Realm.Atlas

func _initialize()->void:
 run.call_deferred()

func run()->void:
 var g:Game=preload("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.dev_max_life=false
 g.dev_max_potions=false
 g.set_physics_process(false)
 g.realm=Game.Realm.new()
 g.realm.build(0)
 g.spawn()
 var initial_memory:float=Performance.get_monitor(Performance.MEMORY_STATIC)
 var start:int=Time.get_ticks_usec()
 g.realm.prepare(g)
 var setup:int=Time.get_ticks_usec()-start
 var memory:float=Performance.get_monitor(Performance.MEMORY_STATIC)-initial_memory
 assert(g.realm.world.size()==Atlas.LAST+1)
 var patrol:Dictionary=g.realm.world[1].foes.front()
 var landmark:Dictionary=g.realm.world[1].points.front()
 patrol.hp-=1
 var wounded:int=patrol.hp
 g.life-=1
 g.drinks=1
 var health:int=g.life
 var r:Game.Realm=g.realm
 var distance:float=r.limits.y-r.limits.x
 var actors:Array[Dictionary]=g.foes
 var population:Array[Dictionary]=r.population
 assert(population.size()>500)
 var end:float=r.limits.x
 for id:int in Atlas.TERRAIN:
  var district:Game.Realm.District=r.world[id]
  if id!=0: assert(is_equal_approx(district.origin,end))
  end+=district.data[2]
  for site:Dictionary in district.points:
   assert(r.area_at(site.x)==id)
  for enemy:Dictionary in district.foes:
   assert(r.area_at(enemy.x)==id)
   assert(enemy in population)
 assert(is_equal_approx(r.limits.y,end))
 for direction:int in [1,-1]:
  g.auto_move=direction
  for step:int in range(1,Atlas.TERRAIN.size()):
   var index:int=step if direction>0 else Atlas.TERRAIN.size()-1-step
   var dest:int=Atlas.TERRAIN[index]
   var previous:int=g.tile
   var border:float=r.world[dest if direction>0 else previous].origin
   g.x=border-direction*.25
   g.cam.x=g.x
   g.pulse(g.x,1.,Color.WHITE)
   var effect:Dictionary=g.fx.back()
   var location:float=effect.p.x
   for tick:int in 90:
    var old_x:float=g.x
    var old_cam:float=g.cam.x
    g._physics_process(1./60.)
    assert(absf(g.x-old_x)<.2 and absf(g.cam.x-old_cam)<.2)
    if g.tile!=previous: break
   assert(g.tile==dest and r.id==dest)
   assert(g.fx.has(effect) and effect.p.x==location)
   assert(is_same(actors,g.foes) and is_same(population,r.population))
   assert(is_same(r.world[1].foes.front(),patrol) and patrol.hp==wounded)
   assert(is_same(r.world[1].points.front(),landmark))
   assert(r.arrival==0. and g.panel.is_empty())
   assert(g.life==health and g.drinks==1)
   assert(g.x>=g.atlas.bounds().x and g.x<=g.atlas.bounds().y)
   await process_frame
  if direction>0:
   r.open_map(g,true)
   await process_frame
   await process_frame
   r.global_view=false
   await process_frame
   await process_frame
   g.panel=""
 assert(g.tile==0 and r.visited.size()==Atlas.LAST+1)
 for area:int in Atlas.TERRAIN:
  var district:Game.Realm.District=r.world[area]
  g.x=district.origin+district.data[2]*.5 if area else 0.
  g.cam.x=g.x
  r.locate(g)
  assert(g.tile==area)
  for enemy:Dictionary in district.foes:
   if absf(enemy.x-g.x)<18.: assert(enemy in g.foes)
  await process_frame
 g.realm.travel(g,0)
 g.camp_menu()
 g.choose(0)
 await g.camp_rest.finished
 assert(g.realm.world[1].foes.front().hp==patrol.max)
 if "--traverse" in OS.get_cmdline_user_args(): traverse(g)
 print("Instancia · ",setup," µs · ",memory," bytes · proceso ",Performance.get_monitor(Performance.TIME_PROCESS)," s")
 g.queue_free()
 await process_frame
 print("PASS Calzada · ",distance," m")
 quit()

func traverse(g:Game)->void:
 # Isolate world geometry from combat. Keep the physics and camera code live.
 for enemy:Dictionary in g.realm.population:
  if not enemy.has("arena"): continue
  enemy.hp=0
  enemy.fade=0.
  enemy.farm=false
 g.panel=""
 g.seated=false
 g.auto_move=1
 g.x=g.realm.limits.x
 g.cam.x=g.x
 g.timers.clear()
 var count:int=1
 var ticks:int=0
 while g.x<g.realm.limits.y and ticks<160000:
  var before:float=g.x
  var previous:int=g.tile
  g._physics_process(1./30.)
  assert(g.x>=before and g.x-before<.4)
  if previous!=g.tile:
   assert(g.tile==Atlas.TERRAIN[count])
   count+=1
  ticks+=1
 assert(count==Atlas.TERRAIN.size() and g.x==g.realm.limits.y)
 print("PASS Recorrido continuo · ",ticks," pasos físicos")

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Map=Game.Atlas
const Charts=preload("res://scripts/realm_map.gd")

func _initialize()->void:
 run.call_deferred()

func run()->void:
 var g:Game=preload("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 var r:=g.realm
 r.bind_district(g,0)
 g.spawn()
 r.update_window(g)
 var charts:=Charts.new()
 assert(r.world[1].origin==18.5)
 assert(r.limits.x==Map.FOREST_EDGE)
 g.panel=""
 g.timers.clear()
 g.x=-7.
 g.cam.x=g.x
 g.auto_move=-1
 for tick:int in 3000:
  if g.free_distance(g.auto_move)<.08: g.dodge_roll()
  g._physics_process(1./60.)
  if g.x<=Map.FOREST_GATE: break
 assert(absf(g.x-Map.FOREST_GATE)<.2 and g.atlas.region=="poniente")
 assert(charts.next_area(g)==r.world[2].data[0])
 assert(r.nearest(g.x).value==2)
 g.interact()
 assert(g.tile==2 and r.nearest(g.x).value==0)
 g.interact()
 assert(g.tile==0 and g.x==Map.FOREST_GATE)
 g.auto_move=1
 for tick:int in 8000:
  if g.free_distance(g.auto_move)<.08: g.dodge_roll()
  g._physics_process(1./60.)
  if g.tile==1: break
 assert(g.tile==1,"Posición %s, vida %d, panel %s"%[g.x,g.life,g.panel])
 for at:float in [-53.,-9.,12.]:
  g.resume_state={"region":0,"offset":at}
  assert(g._resume_position() and g.x==at)
  assert(g.atlas.bounds().x<=at and g.atlas.bounds().y>=at)
  assert((g.atlas.region=="poniente")==(at<Map.WEST_EDGE))
 g.queue_free()
 await process_frame
 print("PASS Poniente · paso a pie, Linde, regreso, Valle y carga")
 quit()

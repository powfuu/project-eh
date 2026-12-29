extends SceneTree

const G=preload("res://scripts/game.gd")
const R=G.Realm
const A=R.Atlas

func _initialize()->void:
 run.call_deferred()

func check_routes()->void:
 var queue:Array[int]=[0]
 var visited:Dictionary={}
 while queue:
  var id:int=queue.pop_front()
  if visited.has(id): continue
  visited[id]=true
  for dest:int in A.neighbors(id):
   assert(id in A.neighbors(dest))
   if A.seal(id,dest)==0: queue.append(dest)
 assert(visited.size()==A.LAST+1)

func check_directions()->void:
 var r:=R.new()
 for region:int in A.FIRST_INN: r.visited[region]=true
 for start:int in A.FIRST_INN:
  var queue:Array[int]=[start]
  var seen:Dictionary={start:true}
  while queue:
   var current:int=queue.pop_front()
   for direction:Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
    var next:=r.neighbor(current,direction)
    if next in seen: continue
    assert(direction.dot(r.map_pos(next)-r.map_pos(current))>0)
    seen[next]=true
    queue.append(next)
  assert(seen.size()==A.FIRST_INN,"Regiones inaccesibles desde %d"%start)

func check_fire_discovery()->void:
 var cfg:ConfigFile=ConfigFile.new()
 var realm:R=R.new()
 assert(realm.stones.size()==109 and realm.stones.has("10/0"))
 realm.read(cfg)
 assert(realm.destinations().size()==109)
 cfg.set_value(G.SaveSlot.SECTION,"hero",0)
 realm.read(cfg)
 assert(realm.destinations().size()==109)
 assert(realm.home=="0/0" and realm.visited=={0:true} and realm.cleared.is_empty())
 cfg.set_value(G.SaveSlot.SECTION,"realm",{"stones":{"0/0":true,"1/1":true},"home":"1/1"})
 realm.read(cfg)
 assert(realm.destinations().size()==109 and realm.home=="1/1")

func key(g:G,button:Key)->void:
 var event:=InputEventKey.new()
 event.keycode=button
 event.pressed=true
 g._input(event)

func pad(g:G,button:JoyButton)->void:
 var event:=InputEventJoypadButton.new()
 event.button_index=button
 event.pressed=true
 g._input(event)

func check_refuge_map(g:G)->void:
 var r:=g.realm
 key(g,KEY_M)
 pad(g,JOY_BUTTON_DPAD_RIGHT)
 assert(g.using_pad and r.point_x in r.local_sites(g))
 pad(g,JOY_BUTTON_A)
 assert(g.atlas.pins["refugio"]==r.point_x)
 pad(g,JOY_BUTTON_X)
 assert(not g.atlas.pins.has("refugio"))
 pad(g,JOY_BUTTON_Y)
 assert(r.global_view and r.region_visible(10))
 pad(g,JOY_BUTTON_LEFT_STICK)
 assert(r.region_visible(10))
 pad(g,JOY_BUTTON_DPAD_UP)
 assert(r.selected==0)
 r.visited[1]=true
 r.pending_clouds[1]=true
 key(g,KEY_UP)
 assert(r.selected==0)
 r.pending_clouds.erase(1)
 pad(g,JOY_BUTTON_DPAD_UP)
 assert(r.global_view and r.selected==1)
 assert(r.focus_position()==r.map_pos(0))
 r.focus_time=.13
 assert(r.focus_position().is_equal_approx(r.map_pos(0).lerp(r.map_pos(1),.5)))
 pad(g,JOY_BUTTON_LEFT_SHOULDER)
 assert(r.waypoint==2)
 pad(g,JOY_BUTTON_RIGHT_SHOULDER)
 assert(r.waypoint==0)
 var event:=InputEventMouseButton.new()
 event.pressed=true
 event.button_index=MOUSE_BUTTON_LEFT
 event.position=r.map_pos(10)+g.atlas_offset()
 g._input(event)
 assert(r.selected==1 and r.mouse_active)
 r.visited.erase(1)
 key(g,KEY_SPACE)
 assert(r.selected==0 and not r.mouse_active)
 key(g,KEY_ESCAPE)
 assert(g.panel.is_empty())

func walk_to_camp(g:G)->void:
 g.interact()
 assert(not g.seated and g.panel.is_empty())
 for tick:int in 60:
  g._physics_process(1./60.)
  if g.seated: break
 assert(g.seated and g.panel=="camp" and g.side==-1)

func run()->void:
 check_routes()
 check_directions()
 check_fire_discovery()
 var g:G=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.dev_max_souls=false
 g.dev_max_life=false
 g.dev_max_potions=false
 g.set_physics_process(false)
 g.realm=R.new()
 var r:=g.realm
 r.build(0)
 var original_practice:int=g.practice_id
 g.practice_id=G.Tactics.ELDER_WOLF
 g.spawn()
 assert(g.remaining("notice")>0.)
 g.x=G.PRACTICE_WEST
 var boss_hud:=preload("res://scripts/boss_display.gd").new()
 g.foes[0].arrival=0.
 boss_hud.advance(g,1.)
 assert(boss_hud.opacity==1.)
 g.hurt(g.max_life)
 boss_hud.advance(g,1./60.)
 assert(boss_hud.target.is_empty() and boss_hud.opacity==0.)
 g.practice_id=original_practice
 for frame:int in range(120):
  g._physics_process(1./60.)
 assert(g.life==0 and g.death_time>=1.99)
 g._physics_process(G.DEATH_SECONDS)
 assert(g.life==0 and g.death_time==G.DEATH_WAIT)
 var confirm:=InputEventAction.new()
 confirm.action=&"ui_accept"
 confirm.pressed=true
 g._unhandled_input(confirm)
 g._physics_process(G.DEATH_SECONDS-G.DEATH_WAIT+.02)
 assert(g.life==g.max_life and g.tile==0 and g.death_time==0.)
 boss_hud.advance(g,1./60.)
 assert(boss_hud.opacity==0. and g.remaining("notice")==0.)
 check_refuge_map(g)
 g.souls=100
 g.interact()
 assert(g.tile==1 and g.x==r.origin+1.5)
 g.x=r.origin+8.
 walk_to_camp(g)
 assert(r.home=="1/0" and g.panel=="camp")
 g.choose(0)
 await g.camp_rest.finished
 g.choose(3)
 assert(not g.seated)
 g.x=r.origin+11.
 g.hurt(999)
 g._physics_process(.02)
 assert(g.life==0 and g.souls==100 and r.grave.is_empty())
 for frame:int in range(roundi(G.DEATH_SECONDS*60.)):
  g._physics_process(1./60.)
 assert(g.life==0 and r.grave.is_empty())
 var click:=InputEventMouseButton.new()
 click.position=G.DEATH_ROWS[0].get_center()
 click.pressed=true
 click.button_index=MOUSE_BUTTON_LEFT
 g._unhandled_input(click)
 g._physics_process(G.DEATH_SECONDS-G.DEATH_WAIT+.02)
 assert(g.x==r.origin+8. and g.life==g.max_life and g.souls==75)
 g.x=r.origin+11.
 g.interact()
 assert(g.souls==100 and r.grave.is_empty())
 key(g,KEY_M)
 key(g,KEY_D)
 assert(r.point_x>g.x)
 var location:=r.point_x
 key(g,KEY_W)
 assert(g.atlas.zoom>1.)
 key(g,KEY_E)
 assert(g.atlas.pins[g.atlas.region]==location)
 key(g,KEY_R)
 assert(not g.atlas.pins.has(g.atlas.region))
 key(g,KEY_TAB)
 assert(g.panel=="map" and r.global_view and r.region_visible(10))
 key(g,KEY_X)
 assert(r.waypoint==1)
 key(g,KEY_TAB)
 assert(r.point_x==location and g.atlas.zoom>1.)
 key(g,KEY_TAB)
 assert(r.waypoint==1)
 key(g,KEY_Z)
 assert(r.waypoint==0)
 key(g,KEY_F)
 assert(r.region_visible(10))
 r.select_region(12)
 key(g,KEY_F)
 assert(r.selected==1 and not r.can_select(12))
 key(g,KEY_SPACE)
 assert(r.selected==1)
 key(g,KEY_F)
 key(g,KEY_RIGHT)
 g.focus_enemy=r.world[0].foes.front()
 key(g,KEY_E)
 assert(g.panel=="map" and g.tile==1)
 g.focus_enemy={}
 key(g,KEY_SPACE)
 key(g,KEY_DOWN)
 assert(r.selected==0)
 key(g,KEY_E)
 assert(g.camp_rest and g.panel=="map" and g.tile==1)
 key(g,KEY_ESCAPE)
 assert(g.panel=="map")
 g.camp_rest.custom_step(.45)
 assert(g.atlas_flight>0. and g.tile==1)
 var transition:Node=g.get_node("Stage/AtlasTransition")
 transition._process(1.)
 g.camp_rest.custom_step(1.)
 transition._process(.18)
 assert(g.panel.is_empty() and g.pause_stage.atlas_retained and not g.camp_rest.is_running())
 assert(g.tile==1 and g.warp_light==0.)
 transition._process(.19)
 assert(not g.pause_stage.atlas_retained and g.camp_rest.is_running())
 g.camp_rest.custom_step(.6)
 assert(g.tile==1 and g.warp_light>0.)
 g.camp_rest.custom_step(.7)
 assert(g.tile==0 and g.get_node("MapTravel/Fade").modulate.a==1.)
 g.camp_rest.custom_step(2.)
 assert(not g.camp_rest and g.warp_light==0. and g.realm.arrival<=3.1)
 key(g,KEY_M)
 key(g,KEY_TAB)
 assert(r.region_visible(10))
 key(g,KEY_F)
 r.select_region(10)
 assert(not r.visited.has(10) and r.first_fire(10)==0)
 assert(r.selected==0)
 r.visited[10]=true
 r.select_region(10)
 key(g,KEY_E)
 g.camp_rest.custom_step(4.)
 assert(g.panel=="" and g.tile==10 and r.home=="10/0" and r.nearest(g.x).key=="10/0")
 r.warp(g,"0/0")
 # Follow the compass through real doors and borders.
 r.open_map(g,true)
 assert(r.region_visible(10))
 key(g,KEY_F)
 r.visited[25]=true
 r.select_region(25)
 key(g,KEY_R)
 assert(r.next_exit==1)
 var steps:int=0
 while r.goal!=-1 and steps<A.TERRAIN.size():
  var target:float=r.marker(g.x)
  assert(is_finite(target))
  var before_area:int=r.id
  g.x=target
  if target==r.origin or (r.east>=0 and target==r.world[r.east].origin):
   g.x+=.01 if r.next_exit==r.east else -.01
   r.locate(g)
  else:
   r.interact(g)
  assert(r.id!=before_area)
  steps+=1
 assert(g.tile==25 and r.goal==-1)
 var length:=0
 var lost_souls: int = 0
 var markets:=0
 var camps:=0
 for id:int in range(1,A.LAST+1):
  r.travel(g,id,0)
  assert(g.tile==id and g.atlas.bounds().y==r.origin+r.data[2])
  length+=int(r.data[2])
  var paths:=0
  assert(r.world[id].foes.is_empty() and g.foes.is_empty())
  for p:Dictionary in r.points:
   g.x=p.x
   assert(r.nearest(g.x)==p)
   match p.kind:
    "fire":
     walk_to_camp(g)
     g.choose(3)
     camps+=1
    "stairs": paths+=int(p.value==0)
    "road","vault":
     paths+=1
    "lost_soul":
     lost_souls+=1
     var balance: int = g.earned_souls()
     var flasks: int = g.drinks
     g.interact()
     var reward:int=400+id*10 if p.value==3 else 30+id*3+20*p.value
     assert(not r.active(p) and g.drinks==flasks)
     assert(g.earned_souls()==balance+reward)
     g.advance_soul_flights(2.0)
     assert(g.souls==balance+reward)
    "npc": markets+=1
  assert(paths==A.neighbors(id).size())
  if A.vault(id):
   assert(r.cleared.is_empty())
   g.x=r.origin+r.data[2]-1.5
   if g.statue_flight()!=null:
    g.interact()
    assert(g.tile==id)
    g.advance_soul_flights(G.SoulFlight.DURATION)
   g.interact()
   assert(g.tile==A.VAULTS[id-A.FIRST_VAULT][2])
  await process_frame
 r.travel(g,1,1)
 r.goal=25
 r.guide(g.x)
 assert(r.next_exit!=r.east and is_finite(r.marker(g.x)))
 assert(r.population.size()==1 and g.foes.is_empty())
 r.travel(g,5,0)
 g.drinks=3
 g.souls=100
 for p:Dictionary in r.points:
  if p.kind!="npc": continue
  g.x=p.x
  g.interact()
  if p.value==0:
   assert(g.panel=="shop")
   g.close_pause_panel()
  elif p.value==2:
   g.choose(0)
   assert(g.drinks==4 and g.souls==80)
  else: g.choose(2)
 for idx:int in range(A.FIRST_VAULT,A.FIRST_INN):
  r.travel(g,idx,0)
  for point:Dictionary in r.points:
   if point.kind=="stairs" and point.value==0:
    g.x=point.x
    g.interact()
    assert(g.tile==A.FIRST_DEPTH+idx-A.FIRST_VAULT and g.x==r.origin+1.5)
    g.x=r.origin+r.data[2]-1.5
    g.interact()
    assert(g.tile==idx and r.nearest(g.x).value==1)
    break
 assert(r.cleared.is_empty() and r.stones.size()==109)
 var config:=ConfigFile.new()
 config.set_value(G.SaveSlot.SECTION,"realm",r.state())
 var loaded:=ConfigFile.new()
 assert(loaded.parse(config.encode_to_text())==OK)
 var other:=R.new()
 other.read(loaded)
 assert(other.state()==r.state())
 assert(lost_souls==120 and other.spoils.size()==lost_souls)
 print("Mundo ",length," m, ",markets," NPC, ",lost_souls," almas perdidas, ",camps," hogueras")
 for id:int in range(A.LAST+1):
  r.travel(g,id)
  for dest:int in range(A.FIRST_INN):
   if id==dest: continue
   r.goal=dest
   r.guide(g.x)
   assert(is_finite(r.marker(g.x)))
  # Exercise the actual transition and return through every open road.
  for link:int in A.neighbors(id):
   if link>=A.FIRST_DEPTH or id>=A.FIRST_DEPTH: continue
   for p:Dictionary in r.points:
    if p.kind not in ["road","vault"] or p.value!=link: continue
    g.x=p.x
    g.interact()
    assert(g.tile==link)
    g.interact()
    assert(g.tile==id)
    break
 g.queue_free()
 await process_frame
 print("PASS Mundo")
 quit()

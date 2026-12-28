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
 pad(g,JOY_BUTTON_DPAD_UP)
 assert(r.global_view and r.selected==1)
 pad(g,JOY_BUTTON_LEFT_SHOULDER)
 assert(r.waypoint==2)
 pad(g,JOY_BUTTON_RIGHT_SHOULDER)
 assert(r.waypoint==0)
 var event:=InputEventMouseButton.new()
 event.pressed=true
 event.button_index=MOUSE_BUTTON_LEFT
 event.position=r.map_pos(10)+g.atlas_offset()
 g._input(event)
 assert(r.selected==10 and r.mouse_active)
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
 assert(g.panel=="map" and r.global_view)
 key(g,KEY_X)
 assert(r.waypoint==1)
 key(g,KEY_TAB)
 assert(r.point_x==location and g.atlas.zoom>1.)
 key(g,KEY_TAB)
 assert(r.waypoint==1)
 key(g,KEY_Z)
 assert(r.waypoint==0)
 r.select_region(12)
 key(g,KEY_F)
 assert(r.travel_filter and r.selected in r.visited)
 key(g,KEY_SPACE)
 assert(not r.travel_filter and r.selected==1)
 key(g,KEY_RIGHT)
 g.focus_enemy=g.foes.front()
 key(g,KEY_E)
 assert(g.panel=="map" and g.tile==1)
 g.focus_enemy={}
 key(g,KEY_SPACE)
 key(g,KEY_DOWN)
 assert(r.selected==0)
 key(g,KEY_E)
 assert(g.panel=="" and g.tile==0)
 key(g,KEY_M)
 key(g,KEY_TAB)
 r.select_region(10)
 assert(not r.visited.has(10) and r.first_fire(10)==0)
 key(g,KEY_E)
 assert(g.panel=="" and g.tile==10 and r.home=="10/0" and r.nearest(g.x).key=="10/0")
 r.warp(g,"0/0")
 # Follow the compass through real doors and borders.
 r.open_map(g,true)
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
 var types:Dictionary={}
 var count:=0
 var length:=0
 var lost_souls: int = 0
 var markets:=0
 var camps:=0
 var hunts:=0
 for id:int in range(1,A.LAST+1):
  r.travel(g,id,0)
  assert(g.tile==id and g.atlas.bounds().y==r.origin+r.data[2])
  length+=int(r.data[2])
  var paths:=0
  var hunter:Dictionary={}
  for foe:Dictionary in r.world[id].foes:
   var idx:=g.creature_id(foe)
   types[idx]=true
   count+=1
   assert(foe.arena.x<=foe.x and foe.x<=foe.arena.y)
   if foe.farm: hunter=foe
  if r.farm.y>0:
   if not hunter: print("Coto vacío ",id)
   else: hunts+=1
  if id in A.TOWNS or A.inn(id): assert(r.world[id].foes.is_empty())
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
     if A.seal(id,p.value):
      g.interact()
      assert(g.tile==id)
    "lost_soul":
     lost_souls+=1
     var balance: int = g.earned_souls()
     var flasks: int = g.drinks
     g.interact()
     if p.value==3:
      assert(r.active(p) and g.earned_souls()==balance)
      continue
     var reward: int = 30+id*3+20*p.value
     assert(not r.active(p) and g.drinks==flasks)
     assert(g.earned_souls()==balance+reward)
     g.advance_soul_flights(2.0)
     assert(g.souls==balance+reward)
    "npc": markets+=1
  assert(paths==A.neighbors(id).size())
  if A.vault(id):
   var boss:Dictionary=r.world[id].foes.back()
   assert(boss.warden and G.is_boss(boss))
   if id==A.FIRST_VAULT: assert(G.creature_id(boss)==G.Tactics.ELDER_WOLF)
   g.x=boss.x-2.
   boss.arrival=0.
   g.strike(boss,boss.max+1)
   assert(id in r.cleared)
   g.timers.clear()
   for sealed: Dictionary in r.points:
    if sealed.kind!="lost_soul" or sealed.value!=3: continue
    g.x=sealed.x
    var before: int = g.earned_souls()
    g.interact()
    assert(not r.active(sealed) and g.earned_souls()==before+400+id*10)
    g.interact()
    assert(g.earned_souls()==before+400+id*10)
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
 # Kills in a hunting area return after the cooldown. The others wait for rest.
 var prey:Dictionary={}
 for e:Dictionary in r.world[r.id].foes:
  if e.farm:
   prey=e
   break
 assert(not prey.is_empty())
 g.strike(prey,prey.max+1)
 g.update_enemy(prey,10.)
 assert(prey.hp==0)
 g.update_enemy(prey,25.)
 assert(prey.hp==prey.max)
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
 assert(r.cleared.size()==12 and r.stones.size()==109)
 var config:=ConfigFile.new()
 config.set_value(G.SaveSlot.SECTION,"realm",r.state())
 var loaded:=ConfigFile.new()
 assert(loaded.parse(config.encode_to_text())==OK)
 var other:=R.new()
 other.read(loaded)
 assert(other.state()==r.state())
 assert(lost_souls==120 and other.spoils.size()==lost_souls)
 print("Mundo ",length," m, ",count," enemigos, ",types.size()," tipos, ",markets," NPC, ",lost_souls, " almas perdidas, ",camps," hogueras, ",hunts," cotos")
 # El bestiario incluye criaturas sin encuentro asignado en el mundo.
 var roster:Dictionary={}
 for area:int in range(1,A.LAST+1):
  for unit:int in A.zone(area)[6]: roster[unit]=true
  if A.vault(area): roster[A.VAULTS[area-A.FIRST_VAULT][4]]=true
 assert(types==roster and count==590 and hunts==18)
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

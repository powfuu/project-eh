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

func key(g:G,button:Key)->void:
 var event:=InputEventKey.new()
 event.keycode=button
 event.pressed=true
 g._input(event)

func run()->void:
 check_routes()
 var g:G=load("res://scenes/Vigilia.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.realm=R.new()
 var r:=g.realm
 r.build(0)
 g.spawn()
 g.souls=100
 g.interact()
 assert(g.tile==1 and g.x==1.5)
 g.x=8.
 g.interact()
 assert(r.home=="1/0" and g.panel=="camp")
 g.choose(0)
 g.choose(3)
 assert(not g.seated)
 g.x=11.
 g.hurt(999)
 g._physics_process(.02)
 assert(g.x==8. and g.life==g.max_life and g.souls==75)
 g.x=11.
 g.interact()
 assert(g.souls==100 and r.grave.is_empty())
 key(g,KEY_M)
 key(g,KEY_TAB)
 assert(g.panel=="map" and r.global_view)
 key(g,KEY_RIGHT)
 key(g,KEY_E)
 assert(g.panel=="map" and g.tile==1)
 key(g,KEY_LEFT)
 key(g,KEY_LEFT)
 key(g,KEY_E)
 assert(g.panel=="" and g.tile==0)
 # Before defeating the guardian, a route must approach from the main entrance.
 r.open_map(g,true)
 r.select_region(25)
 key(g,KEY_R)
 assert(r.next_exit==1)
 g.interact()
 assert(r.next_exit==2 or r.next_exit==4)
 var steps:=0
 while r.goal!=-1 and steps<6:
  var target:=r.marker(g.x)
  assert(is_finite(target))
  g.x=target
  g.interact()
  steps+=1
 assert(g.tile==25 and r.goal==-1)
 var types:Dictionary={}
 var count:=0
 var length:=0
 var coffers:=0
 var markets:=0
 var camps:=0
 var hunts:=0
 for id:int in range(1,A.LAST+1):
  r.travel(g,id,0)
  assert(g.tile==id and g.atlas.bounds().y==r.data[2])
  length+=int(r.data[2])
  var paths:=0
  var hunter:Dictionary={}
  for foe:Dictionary in g.foes:
   var idx:=g.creature_id(foe)
   types[idx]=true
   count+=1
   assert(foe.arena.x<=foe.x and foe.x<=foe.arena.y)
   if foe.farm: hunter=foe
  if r.farm.y>0:
   if not hunter: print("Coto vacío ",id)
   else: hunts+=1
  if id in A.TOWNS or A.inn(id): assert(g.foes.is_empty())
  for p:Dictionary in r.points:
   g.x=p.x
   assert(r.nearest(g.x)==p)
   match p.kind:
    "fire":
     g.interact()
     assert(g.panel=="camp")
     g.choose(3)
     camps+=1
    "stairs": paths+=int(p.value==0)
    "road","vault":
     paths+=1
     if A.seal(id,p.value):
      g.interact()
      assert(g.tile==id)
    "chest":
     coffers+=1
     if p.value==3: continue
     g.interact()
     assert(not r.active(p))
    "npc": markets+=1
  assert(paths==A.neighbors(id).size())
  if A.vault(id):
   var boss:Dictionary=g.foes.back()
   assert(boss.warden)
   g.x=boss.x-2.
   boss.arrival=0.
   g.strike(boss,boss.max+1)
   assert(id in r.cleared)
   g.timers.clear()
   g.x=r.data[2]-1.5
   g.interact()
   assert(g.tile==A.VAULTS[id-A.FIRST_VAULT][2])
  await process_frame
 r.travel(g,1,1)
 r.goal=25
 r.guide()
 assert(r.next_exit==25)
 # Kills in a hunting area return after the cooldown. The others wait for rest.
 var prey:Dictionary={}
 for e:Dictionary in g.foes:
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
    assert(g.tile==A.FIRST_DEPTH+idx-A.FIRST_VAULT and g.x==1.5)
    g.x=r.data[2]-1.5
    g.interact()
    assert(g.tile==idx and r.nearest(g.x).value==1)
    break
 assert(r.cleared.size()==12 and r.stones.size()==109)
 var config:=ConfigFile.new()
 config.set_value("vigilia","realm",r.state())
 var loaded:=ConfigFile.new()
 assert(loaded.parse(config.encode_to_text())==OK)
 var other:=R.new()
 other.read(loaded)
 assert(other.state()==r.state())
 print("Mundo ",length," m, ",count," enemigos, ",types.size()," tipos, ",markets," NPC, ",coffers," cofres, ",camps," hogueras, ",hunts," cotos")
 for i:int in G.CREATURES.size():
  if not types.has(i): print("Ausente ",i)
 assert(types.size()==G.CREATURES.size() and hunts==18)
 for id:int in range(A.LAST+1):
  r.travel(g,id)
  for dest:int in range(A.FIRST_INN):
   if id==dest: continue
   r.goal=dest
   r.guide()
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

extends SceneTree

const Game = preload("res://scripts/game.gd")
const Landscape = preload("res://scripts/landscape.gd")
const SoulTurn = preload("res://scripts/soul_turn.gd")

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 verify_refuge_ladder()
 verify_mfu_drop()
 var turn: SoulTurn = SoulTurn.new()
 assert(turn.PICKUP.get_size()==Vector2(1667,943) and turn.GRASP_TIMES.size()==16)
 assert(turn.arm_uv.size()==turn.SEAM.size()*2)
 for i:int in turn.SEAM.size():
  assert(turn.arm_uv[2*i]==turn.body_uv[3+i])
  assert(((turn.arm_uv[2*i]-turn.TAG)*turn.PICKUP.get_size()).distance_to(turn.SEAM[i])<.001)
 assert(turn.turn_frame(0.)==0. and is_equal_approx(turn.turn_frame(1.),15.))
 assert(turn.GRASP_TIMES[9]==Game.SoulFlight.TAKE)
 for track:PackedVector4Array in [turn.pickup_poses,turn.pickup_accents]:
  for key:int in turn.FRAMES:
   var time:float=turn.GRASP_TIMES[key]
   var pose:Vector4=track[turn.FRAMES+key]
   assert(turn.sample_pickup(track,time).is_equal_approx(pose))
   if key>0 and key<turn.FRAMES-1:
    var before:Vector4=turn.sample_pickup(track,time-.0001)
    var after:Vector4=turn.sample_pickup(track,time+.0001)
    assert((pose-before).distance_to(after-pose)<.00001)
 for key:int in range(1,16):
  assert(turn.GRASP_TIMES[key]>turn.GRASP_TIMES[key-1])
  assert(turn.turn_frame(key/15.)>turn.turn_frame((key-1)/15.))
 assert(turn.pickup_poses[15].is_equal_approx(turn.pickup_poses[16]))
 assert(turn.pickup_poses[31].is_equal_approx(turn.pickup_poses[32]))
 assert(turn.pickup_poses.size()==48 and turn.pickup_accents.size()==48)
 assert(turn.pickup_poses[0]==Vector4.ZERO and turn.pickup_poses[-1]==Vector4.ZERO)
 for frame:int in range(1,48):
  assert(turn.pickup_poses[frame].distance_to(turn.pickup_poses[frame-1])<.45)
  assert(turn.pickup_accents[frame].is_finite())
 verify_statue_fracture()
 var game: Game = Game.new()
 game.test_mode = true
 game.spawn()
 game.hero=0
 game.female=true
 var start_side:int=game.side
 var start_souls:int=game.souls
 game.collect_lost_soul(game.x-1.,30)
 assert(game.side==start_side and game.soul_reach()==0.)
 game.auto_move=1
 game.perform_action(&"jump")
 assert(game.direction()==0 and not game.jump_pending and not game.action_ready())
 game.advance_soul_flights(Game.SoulFlight.TURN)
 assert(game.soul_reach()==0.)
 game.advance_soul_flights(.14)
 assert(game.soul_reach()==1.)
 game.female=false
 assert(game.soul_reach()==0.)
 game.female=true
 game.advance_soul_flights(.79)
 assert(game.souls==start_souls and game.earned_souls()==start_souls+30)
 game.advance_soul_flights(.04)
 assert(game.souls==start_souls+30 and game.statue_flight().elapsed<Game.SoulFlight.BREAK)
 assert(game.soul_reach()>0. and game.soul_reach()<1.)
 game.advance_soul_flights(.66)
 assert(game.direction()==0)
 game.advance_soul_flights(.01)
 assert(game.direction()==1 and game.side==start_side and game.statue_flight()==null)
 game.auto_move=0
 assert(game.soul_reach()==0.)
 for hz:int in [30,60,120]:
  var balance_before:int=game.souls
  var statue_side:int=-1 if hz==60 else 1
  game.side=-statue_side
  game.collect_lost_soul(game.x+statue_side,30)
  for tick:int in range(2*hz):
   assert(game.statue_flight()!=null)
   assert(game.statue_flight().direction==-statue_side)
   assert(game.statue_flight().original_side==-statue_side)
   game.advance_soul_flights(1./hz)
   assert(game.earned_souls()==balance_before+30)
   assert(game.souls==balance_before+(30 if tick+1>=roundi(Game.SoulFlight.TAKE*hz) else 0))
  assert(game.statue_flight()==null and game.side==-statue_side)
 game.side=start_side
 game.realm.prepare(game)
 assert(game.realm.nearest(game.x).kind == "road")
 assert(game.realm.nearest(Game.CAMP_X).is_empty())
 assert(game.realm.nearest(Game.MERCHANT).is_empty())
 for at: float in Game.PEOPLE:
  assert(game.realm.nearest(at).is_empty())
 game.realm.stone_rng.seed=735
 var scattered: int = 0
 var balance: int = game.souls
 for cycle: int in range(3):
  for index: int in range(4):
   game.x = Game.Realm.REFUGE_SOULS[index]
   var site: Dictionary = game.realm.nearest(game.x)
   assert(site.kind == "lost_soul" and site.value == 10+index)
   assert(game.realm.nearest(site.x-1.3)==site and game.realm.nearest(site.x+1.3)==site)
   assert(game.realm.nearest(site.x+1.4).is_empty())
   game.x-=1.3
   game.interact()
   if site.scatter_now: scattered+=1
   balance += 30
   assert(game.earned_souls() == balance)
   assert(not game.realm.active(site))
   assert(site.released_at==game.realm.soul_clock)
   assert(is_equal_approx(game.soul_flights.back().origin.x,site.x))
   assert(game.realm.nearest(game.x).is_empty())
   game.advance_soul_flights(Game.SoulFlight.DURATION)
  game.advance_soul_flights(19.75)
  game.realm.advance(game, 19.75)
  assert(game.souls == balance and game.realm.spoils.is_empty())
  assert(game.realm.nearest(game.x).is_empty())
  game.realm.advance(game, 0.25)
 assert(game.realm.nearest(game.x).kind == "lost_soul")
 game.interact()
 game.advance_soul_flights(7.0)
 game.realm.advance(game, 7.0)
 assert(scattered>0 and scattered<12)
 var cfg: ConfigFile = ConfigFile.new()
 cfg.set_value(Game.SaveSlot.SECTION,"realm",game.realm.state())
 var restored: Game.Realm = Game.Realm.new()
 restored.read(cfg)
 assert(restored.stone_scatter==game.realm.stone_scatter)
 restored.build(0)
 restored.advance(game,12.75)
 assert(restored.nearest(game.x).is_empty())
 assert(restored.nearest(Game.Realm.REFUGE_SOULS[0]).kind=="lost_soul")
 restored.advance(game,0.25)
 var returning: Dictionary = restored.nearest(game.x)
 assert(returning.kind=="lost_soul" and is_zero_approx(restored.assembly_age(returning)))
 restored.advance(game,0.35)
 assert(is_equal_approx(restored.assembly_age(returning),0.35))
 restored.interact(game)
 assert(not restored.active(returning) and is_equal_approx(returning.assembly_at_pickup,0.35))
 cfg.set_value(Game.SaveSlot.SECTION,"realm",{"spoils":{"1/0":true},"refuge_ruins":{"0/10":true}})
 restored.read(cfg)
 restored.build(0)
 assert(restored.nearest(Game.Realm.REFUGE_SOULS[0]).kind=="lost_soul")
 assert(restored.spoils.has("1/0"))
 game.free()
 quit()

func verify_refuge_ladder() -> void:
 var game:Game=Game.new()
 game.test_mode=true
 for hz:int in [30,60,120]:
  var dt:float=1.0/hz
  for side:int in [-1,1]:
   game.spawn()
   game.foes.clear()
   game.auto_move=0
   game.x=Game.LADDER_X
   game._physics_process(dt)
   assert(game.y==0.0 and game.near_ladder())
   game.perform_action(&"interact")
   assert(game.y==Game.PLATFORM_HEIGHT and game.grounded)
   game.perform_action(&"interact")
   assert(game.y==0.0 and game.grounded)
   game.perform_action(&"interact")
   game.perform_action(&"jump")
   game._physics_process(dt)
   assert(game.y>Game.PLATFORM_HEIGHT and not game.near_ladder())
   for tick:int in range(2*hz): game._physics_process(dt)
   assert(game.grounded and game.y==Game.PLATFORM_HEIGHT)
   game.auto_move=side
   for tick:int in range(hz):
    game._physics_process(dt)
    if not game.grounded: break
    assert(game.person()==0 and not game.near_fire())
   assert(not game.grounded and game.y>0.0)
   game.auto_move=0
   for tick:int in range(hz): game._physics_process(dt)
   assert(game.grounded and game.y==0.0)
 game.free()

func verify_mfu_drop() -> void:
 var game:Game=Game.new()
 game.test_mode=true
 game.hero=0
 game.female=true
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 game.profile={"look":look,"mfu_base":look.duplicate(),"label":"MFU"}
 for hz:int in [30,60,120]:
  var dt:float=1.0/hz
  game.spawn()
  game.x=Game.LADDER_X
  game.tap_down()
  game.tap_down()
  assert(game.remaining("platform_drop")==0.)
  game.interact()
  game.tap_down()
  for tick:int in hz: game._physics_process(dt)
  game.tap_down()
  assert(game.y==Game.PLATFORM_HEIGHT and game.remaining("platform_drop")==0.)
  game.tap_down()
  for tick:int in range(roundi(hz*.25)): game._physics_process(dt)
  assert(not game.grounded and game.y>0. and game.y<Game.PLATFORM_HEIGHT)
  for tick:int in hz: game._physics_process(dt)
  assert(game.grounded and game.y==0. and game.remaining("drop_recovery")==0.)
 game.free()

func verify_statue_fracture() -> void:
 var art: Landscape = Landscape.new()
 for frame: int in Landscape.STATUE_HEIGHTS.size():
  var cell: Rect2 = art.statue_cells[frame]
  assert(art.rubble_bounds[frame].has_area())
  assert(art.rubble_hits[frame].size()>=9)
  for hit:Vector2 in art.rubble_hits[frame]:
   assert(hit.is_finite() and hit==hit.clamp(Vector2.ZERO,Vector2.ONE))
   assert((art.rubble_bounds[frame].position+hit*art.rubble_bounds[frame].size).y<=0.)
  assert(not art.rain_hits[frame].is_empty() and not art.rain_gaps[frame].is_empty())
  for gap:Vector3 in art.rain_gaps[frame]:
   assert(gap.y>0. and gap.z>.07 and gap.y+gap.z<=1.00001)
  var extent: Vector2 = cell.size*(Landscape.STATUE_HEIGHTS[frame]/cell.size.y)
  for k:int in art.statue_quad.size():
   var expected:Vector2=(art.statue_quad[k]-Vector2(.5,1.))*extent
   assert(art.statue_faces[frame][k].is_equal_approx(expected))
  for uv:Vector2 in art.statue_uv[frame]:
   assert(uv.x>=Landscape.STATUE_TAG.x and uv.x<=Landscape.STATUE_TAG.x+1.)
  for uv:Vector2 in art.shard_uv[frame]:
   assert(uv.x>=Landscape.RUBBLE_TAG.x and uv.x<=Landscape.RUBBLE_TAG.x+1.)
  art.move_blocks(frame,art.assembly_phase(1.0,1.0))
  assert(art.volume_uv[frame].size()==art.volume_points.size())
  assert(art.shard_indices.size()==12*(art.shards.size()-art.block_centers.size()))
  for j: int in art.shards.size():
   var original: Vector2 = (art.shards[j]-Vector2(0.5,1.0))*extent
   assert(art.shard_vertices[j].distance_to(original)<0.00001)
   assert(is_zero_approx(art.cut_colors[j].a))
  var previous: PackedVector2Array = art.shard_vertices.duplicate()
  for tick: int in range(187):
   art.move_blocks(frame,tick/120.0)
   for j: int in art.shards.size():
    assert(art.shard_vertices[j].is_finite() and art.cut_vertices[j].is_finite())
    assert(art.shard_vertices[j].distance_to(previous[j])<0.125)
    assert(art.shard_colors[j]==Landscape.STONE)
    assert(art.volume_colors[6*j+5].a==1.0)
    assert(art.volume_uv[frame][6*j+5]==art.shard_uv[frame][j])
   # Comprobar el apoyo de la piedra visible sin incluir el margen transparente.
   for i: int in art.block_centers.size():
    var first: int = art.block_starts[i]
    var edge: Vector2 = (art.shards[first+1]-art.shards[first])*extent
    var angle: float = edge.angle_to(art.cut_vertices[first+1]-art.cut_vertices[first])
    var offset: Vector2 = (art.shards[first]-art.block_centers[i])*extent
    var center: Vector2 = art.cut_vertices[first]-offset.rotated(angle)
    for point: Vector2 in art.supports[frame*art.block_centers.size()+i]:
     assert(center.y+point.rotated(angle).y<=0.0001)
   previous=art.shard_vertices.duplicate()
  assert(art.shard_vertices==art.settled_faces[frame])
  assert(art.cut_vertices==art.settled_cuts[frame])
  assert(art.cut_colors==art.solid_edges)
  assert(art.volume_points==art.settled_points[frame])
  assert(art.volume_colors==art.settled_colors[frame])
  for j:int in art.shards.size():
   assert(art.volume_points[6*j+1].distance_to(art.volume_points[6*j+2])>0.0)
  art.move_blocks(frame,Landscape.ASH_DURATION+1.0)
  assert(art.shard_vertices==art.settled_faces[frame])

extends SceneTree

const Game = preload("res://scripts/game.gd")

func _init() -> void:
 var game: Game = Game.new()
 assert(Game.PRACTICE_WEST>game.atlas.bounds().x)
 assert(Game.PRACTICE_EAST-Game.PRACTICE_WEST>5.)
 game.atlas.open(Game.PRACTICE_WEST)
 assert(is_equal_approx(game.atlas.world_x(game.atlas.screen_x(Game.PRACTICE_WEST)),Game.PRACTICE_WEST))
 game.x = Game.PRACTICE_WEST+3.1
 game.timers.inv = 10.0
 for kind: int in range(Game.ENEMY.size()):
  game.add_minion(kind, 0, Game.PRACTICE_WEST)
  var foe: Dictionary = game.foes.back()
  foe.cool = 0.0
  game.update_enemy(foe, Game.ARRIVAL_SECONDS * 0.5)
  assert(foe.arrival > 0.0 and foe.clock == 0.0 and foe.x == Game.PRACTICE_WEST)
  game.update_enemy(foe, Game.ARRIVAL_SECONDS * 0.5)
  assert(foe.arrival == 0.0)
  game.update_enemy(foe, 1.0 / 60.0)
  if Game.creature_id(foe)==27: assert(foe.read.pivot_left>0.)
  assert((foe.clock > 0) == (kind in [3,13,14,17]))
  for frame: int in range(240):
   game.update_enemy(foe, 1.0 / 60.0)
   var bounds:=Game.pursuit_bounds(foe)
   assert(foe.x >= bounds.x and foe.x <= bounds.y)
  assert(foe.step >= 2)
  foe.stun = 0.5
  game.update_enemy(foe, 1.0 / 60.0)
  assert(foe.clock == 0.0 and foe.lift == 0.0)
 game.foes.clear()
 game.x=0.
 game.add_minion(0,game.tile,1.)
 game.add_minion(0,game.tile,-2.)
 game.select_target()
 assert(is_same(game.focus_enemy,game.foes[0]))
 game.foes[1].x=-.5
 game.target_lock(.1)
 assert(is_same(game.focus_enemy,game.foes[0]))
 game.select_target(true)
 assert(is_same(game.focus_enemy,game.foes[1]))
 game.foes[1].hp=0
 game.target_lock(.1)
 assert(game.focus_enemy.is_empty())
 game.foes[0].arrival=0.
 game.target_lock(.1)
 assert(game.focus_enemy.is_empty())
 game.foes[0].x=8.
 game.focus_enemy={}
 game.select_target()
 assert(is_same(game.focus_enemy,game.foes[0]))
 game.foes[0].x=Game.LOCK_RANGE+1.
 game.target_lock(.1)
 assert(game.focus_enemy.is_empty())
 game.foes.clear()
 game.add_minion(0,game.tile,-8.)
 game.select_target()
 for i:int in range(1,Game.ENEMY.size()+1):
  game.next_rival()
  assert(game.foes.size()==1 and is_same(game.focus_enemy,game.foes[0]))
  var expected:int=i%Game.ENEMY.size()
  assert(game.focus_enemy.kind==expected and game.focus_enemy.hp==Game.ENEMY_HP[expected])
 var previous:float=0.
 for kind:int in range(Game.ENEMY.size()):
  game.foes.clear()
  game.add_minion(kind,game.tile,-10.)
  var fallen:Dictionary=game.foes[0]
  game.strike(fallen,fallen.hp)
  var duration:float=fallen.fade-Game.RESPAWN_DELAY
  if kind in [Game.RANKS.size(),Game.Tactics.SENTINEL/3]: previous=0.
  assert(duration>previous and is_zero_approx(Game.ash_progress(fallen)))
  game.update_enemy(fallen,duration*.5)
  assert(is_equal_approx(Game.ash_progress(fallen),.5))
  game.update_enemy(fallen,duration*.5+.01)
  assert(fallen.hp==0 and Game.ash_progress(fallen)==1.)
  game.update_enemy(fallen,Game.RESPAWN_DELAY)
  assert(fallen.hp==fallen.max)
  previous=duration
 # Cada id conserva su forma y sus decisiones al instanciarlo en otra zona.
 assert(Game.CREATURES.size()==56 and Game.ENEMY.size()==19)
 assert(Game.practice_count(18)==2 and Game.GRADE[18]==5 and Game.GRADE[0]==0)
 assert(Game.DUNGEON_COMMON.size()==10)
 var names:Dictionary={}
 for id:int in range(Game.CREATURES.size()):
  var title:String=Game.CREATURES[id][0]
  assert(not title.is_empty() and not names.has(title))
  names[title]=true
  if id<24: continue
  game.foes.clear()
  var areas:Array=[0,1] if id in Game.DUNGEON_COMMON else [0]
  for area:int in areas:
   var bounds:=Vector2(2.,11.) if area==1 else Vector2.ZERO
   game.add_creature(id,area,7. if area==1 else -13.,bounds)
   var rival:Dictionary=game.foes.back()
   assert(Game.creature_id(rival)==id and rival.tile==area)
   assert(rival.move==Game.Tactics.PRIMARY[id])
   if area==1:
    assert(not is_same(game.foes[0].read,rival.read))
    game.tile=area
    game.x=5.5
    game.side=1
    game.duel.reach=2.
    rival.arrival=0.
    rival.cool=0.
    assert(is_same(game.aim_shot(),rival))
    for tick:int in range(120):
     game.update_enemy(rival,1./60.)
     assert(rival.x>=bounds.x and rival.x<=bounds.y)
    assert(rival.step>0 and game.foes[0].step==0)
  var breaks_ground:bool=false
  for move:int in [Game.Tactics.PRIMARY[id],Game.Tactics.SECONDARY[id]]+Game.Tactics.EXTRA[id]:
   var rival:Dictionary=game.foes[0]
   game.impacts.clear()
   rival.move=move
   game.impacts.release(rival,id)
   for trace:Game.ImpactField.Trace in game.impacts.traces:
    if trace.fractures: breaks_ground=true
  assert(breaks_ground,title)
 for id:int in Game.DUNGEON_COMMON: assert(id>=24 and id<54 and Game.DUNGEON_COMMON.count(id)==1)
 print("PASS 56 criaturas, 10 comunes en dos zonas y 32 repertorios con fractura de suelo")
 game.free()
 quit()

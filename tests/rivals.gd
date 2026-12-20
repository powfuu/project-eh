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
  assert((foe.clock > 0) == (kind == 3))
  for frame: int in range(240):
   game.update_enemy(foe, 1.0 / 60.0)
   assert(foe.x >= Game.PRACTICE_WEST and foe.x <= Game.PRACTICE_EAST)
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
 assert(is_same(game.focus_enemy,game.foes[0]))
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
 for i:int in range(1,9):
  game.next_rival()
  assert(game.foes.size()==1 and is_same(game.focus_enemy,game.foes[0]))
  assert(game.focus_enemy.kind==i%8 and game.focus_enemy.hp==Game.ENEMY_HP[i%8])
 var previous:float=0.
 for kind:int in range(Game.RANKS.size()):
  game.foes.clear()
  game.add_minion(kind,game.tile,-10.)
  var fallen:Dictionary=game.foes[0]
  game.strike(fallen,fallen.hp)
  var duration:float=fallen.fade-Game.RESPAWN_DELAY
  assert(duration>previous and is_zero_approx(Game.ash_progress(fallen)))
  game.update_enemy(fallen,duration*.5)
  assert(is_equal_approx(Game.ash_progress(fallen),.5))
  game.update_enemy(fallen,duration*.5+.01)
  assert(fallen.hp==0 and Game.ash_progress(fallen)==1.)
  game.update_enemy(fallen,Game.RESPAWN_DELAY)
  assert(fallen.hp==fallen.max)
  previous=duration
 game.free()
 quit()

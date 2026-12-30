extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics

func _init()->void:
 var game:=Game.new()
 game.test_mode=true
 var count:int=0
 var failed:int=0
 for id:int in range(Game.CREATURES.size()):
  if not T.impact_rhythm(id):
   push_error("Revisar el ritmo de combate del rival %d"%id)
   failed+=1
  for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
   if not T.direct_strike(id,move): continue
   for hz:int in [30,60,120]:
    for side:int in [-1,1]:
     for miss:bool in [false,true]:
      count+=1
      if not check(game,id,move,hz,side,miss):
       failed+=1
       push_error("Rival %d, ataque %d, %d Hz, lado %d, fuera de alcance %s"%[id,move,hz,side,miss])
 game.free()
 print("Ritmo del bestiario · %d casos, %d fallos"%[count,failed])
 quit(1 if failed else 0)

func check(g:Game,id:int,move:int,hz:int,side:int,miss:bool)->bool:
 g.foes.clear()
 g.timers.clear()
 g.fx.clear()
 g.life=g.max_life
 g.add_creature(id,g.tile,-13.,Vector2(-24.,-2.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.side=-side
 g.x=e.x+side*(T.reach(move,id)+.5 if miss else minf(2.,T.span(move,id)))
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 if id==T.JAILER:
  var overhead:bool=move in [T.Move.SLAM,T.Move.CRUSH]
  if not is_equal_approx(e.wind,.72 if overhead else .65): return false
  if not is_equal_approx(e.recovery,.43 if overhead else .39): return false
  if not is_equal_approx(e.active,.06) or not T.heavy_contact(id,move): return false
 elif id==T.SPINNER:
  var wind:float=.42 if move in [T.Move.REAP,T.Move.RISE] else .36
  if not is_equal_approx(e.wind,wind): return false
  if not is_equal_approx(e.active*6.,wind) or not is_equal_approx(e.recovery*2.,wind): return false
 elif id==T.CROSSBOW:
  if not is_equal_approx(e.active*6.,e.wind) or not is_equal_approx(e.recovery*2.,e.wind): return false
 elif id>6 and id<T.SENTINEL and (id<T.SOLDIER or id>T.GHOUL):
  if e.wind<.359 or e.wind>.721 or e.active<.049 or e.active>.061: return false
  if not is_equal_approx(e.recovery,e.wind*.56): return false
 elif e.active<.03 or e.active>.061 or e.recovery<.199 or e.recovery>.301: return false
 elif id==T.ELDER_WOLF:
  var expected:float=.57 if T.closing(move) else (.53 if move==T.Move.RISE else .43)
  var heavy:bool=move in [T.Move.POUNCE,T.Move.RUSH,T.Move.RISE]
  if T.heavy_contact(id,move)!=heavy or not is_equal_approx(e.wind,expected): return false
  if not is_equal_approx(e.active,.06 if heavy else .05): return false
 elif e.wind<.349 or (e.wind>.501 and not (id==T.HOMUNCULUS and move==T.Hunt.PIN)): return false
 var hits:int=0
 for tick:int in range(4*hz):
  var before:int=g.life
  g.update_enemy(e,1./hz)
  if before!=g.life:
   hits+=1
   if e.clock<Game.CLAW_START or e.clock>Game.CLAW_END: return false
   if not is_equal_approx(g.remaining("freeze"),.082 if T.heavy_contact(id,move) else .045): return false
   if g.fx.is_empty() or not g.fx.back().has("strike_ms") or g.fx.back().axis.x*side<=0.: return false
   if not is_equal_approx(g.fx.back().kick,4. if T.heavy_contact(id,move) else 2.5): return false
   if id==T.ELDER_WOLF:
    if move==T.Move.POUNCE and g.fx.back().axis.y<=0.: return false
    if move==T.Move.RISE and g.fx.back().axis.y>=0.: return false
   g.timers.inv=0.
  if e.clock==0.: return hits==int(not miss)
 return false

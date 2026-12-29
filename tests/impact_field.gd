extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Field=Game.ImpactField
const T=Game.Tactics
const M=T.Move
var game:=Game.new()

func start(id:int,move:int,side:int)->Dictionary:
 game.spawn()
 game.foes.clear()
 game.add_creature(id,game.tile,-14.,Vector2(-24.,-4.))
 var e:Dictionary=game.foes[0]
 e.side=side
 e.arrival=0.
 game.x=e.x+side*(3.74 if T.projectile(move) else 1.52)
 if id==T.HOMUNCULUS:
  var ranges:Dictionary={T.Hunt.BITE:1.52,T.Hunt.PIN:2.85,T.Hunt.RIFT:2.96,
   T.Hunt.SCISSORS:1.76,T.Hunt.HEART:2.31,T.Hunt.GAZE:4.52}
  game.x=e.x+side*ranges[move]
 game.side=-side
 T.begin(e,id,move,game.x,Game.creature_gap(e)+.22)
 return e

func attack(id:int,move:int,side:int,dt:float)->void:
 var e:=start(id,move,side)
 var field:=game.impacts
 for i:int in range(ceili(3./dt)):
  game.update_enemy(e,dt)
  if e.spent: break
  if e.clock<Game.CLAW_START: assert(field.traces.is_empty())
 assert(e.spent)
 var feedback:Dictionary=game.fx.back()
 assert(feedback.kind==Game.Feedback.HURT and feedback.text.is_empty())
 assert(feedback.heavy==T.heavy_contact(id,move))
 if T.impact_rhythm(id):
  assert(is_equal_approx(game.remaining("freeze"),.082 if feedback.heavy else .045))
 else: assert((game.remaining("freeze")>0.)==feedback.heavy)
 assert(feedback.axis.is_normalized())
 if id==T.HOMUNCULUS:
  check_hunt_floor(e,move,side)
  return
 if move==M.SLAM: assert(feedback.axis.y>.8)
 if move==M.QUAKE: assert(feedback.axis.y<-.8)
 var count:=2 if move==M.WAVE else 1
 assert(field.traces.size()==count)
 var hit:Field.Trace=field.traces.back()
 assert(hit.move==move and hit.source==id and hit.side==side)
 var reach:float=T.strike_shape(id,move).x
 var axe_floor:=id==T.ELDER_WOLF and move in [M.LOW,M.POUNCE]
 var guard_floor:=id==T.SENTINEL and move==M.POUNCE
 assert(hit.fractures==(axe_floor or guard_floor or T.marked(move) or T.charged(move) or move in [M.FROST,M.SLAM]))
 if axe_floor: assert(is_equal_approx(hit.x,e.x+side*(3.13*T.AXE_SCALE+T.AXE_EXTRA_REACH)))
 if T.marked(move): assert(hit.x==e.mark and is_equal_approx(hit.span,reach))
 if move in [M.SLAM,M.FROST]:
  assert(is_equal_approx(hit.x+side*hit.span,e.x+side*reach))
 if T.projectile(move): assert(is_equal_approx(hit.x,game.x-side*T.SHOT_RADIUS))
 var original:=hit.x
 e.x+=.12
 for i:int in range(ceili(.29/dt)): game.update_enemy(e,dt)
 assert(hit.x==original and field.traces.size()==count)

func check_hunt_floor(e:Dictionary,move:int,side:int)->void:
 var field:=game.impacts
 var inner:float
 match move:
  T.Hunt.PIN: inner=T.PIN_INNER
  T.Hunt.RIFT: inner=T.rift_front(0.)-T.RIFT_RADIUS
  T.Hunt.HEART: inner=T.HEART_SAFE
  _:
   assert(field.traces.is_empty())
   return
 var origin:float=e.x
 var directions:Array=[-1.,1.] if move==T.Hunt.HEART else [float(side)]
 e.x+=2.
 e.side=-side
 field.advance(10.)
 assert(field.traces.size()==directions.size())
 for trace:Field.Trace in field.traces:
  assert(trace.fractures and trace.restoration()==0. and trace.move==move)
  assert(trace.side in directions)
  directions.erase(trace.side)
  var center:float=(trace.x-origin)*trace.side
  assert(is_equal_approx(center-trace.span,inner))
  assert(is_equal_approx(center+trace.span,T.HUNT_SHAPE[move].x))
 assert(directions.is_empty())
 field.advance(6.)
 assert(field.traces.is_empty())

func impact_weight()->void:
 assert(T.heavy_contact(9,M.SWEEP) and not T.heavy_contact(9,M.FEINT))
 assert(T.heavy_contact(0,M.CRUSH) and not T.heavy_contact(0,M.CUT))
 assert(not T.heavy_contact(9,M.BOLT))
 var e:=start(9,M.SLAM,1)
 e.hp=100
 game.strong=true
 game.strike(e,2)
 var heavy:Dictionary=game.fx.back()
 assert(heavy.heavy and heavy.axis.x<0.)
 var peak:Vector2=Stage.impact_offset(game.fx)
 heavy.age=.04
 assert(Stage.impact_focus(game.fx)==0.)
 heavy.age=0.
 game.strong=false
 game.side=1
 game.combo=1
 game.strike(e,9)
 assert(not game.fx.back().heavy and game.fx.back().kick<heavy.kick)
 assert(Stage.impact_offset(game.fx)==peak and game.remaining("freeze")==.063)
 game.fx.back().age=.04
 assert(Stage.impact_focus(game.fx)==0.)
 for step:int in [2,3]:
  game.combo=step
  game.strike(e,2)
  game.fx.back().age=.04
  assert(Stage.impact_focus(game.fx)==0.)
 game.panel="pause"
 game._physics_process(.02)
 assert(heavy.age==0.)
 game.panel=""
 game._physics_process(.02)
 assert(heavy.age>0. and Stage.impact_offset(game.fx).length()<peak.length())
 for event:Dictionary in game.fx: event.age=.2
 assert(Stage.impact_offset(game.fx)==Vector2.ZERO)
 assert(Stage.impact_focus(game.fx)==0.)
 game.spawn()
 game.x=-13.
 game.hurt(0,Vector2.LEFT,true)
 assert(game.fx.is_empty() and game.remaining("freeze")==0.)

func _init()->void:
 game.test_mode=true
 impact_weight()
 var total:=0
 for hz:int in [30,60,120]:
  for side:int in [-1,1]:
   for id:int in range(Game.CREATURES.size()):
    var kit:Array=[T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]
    for move:int in kit:
     attack(id,move,side,1./hz)
     total+=1
 var e:=start(22,M.ERUPTION,1)
 Game.Duel.interrupt(e,.6)
 game.update_enemy(e,.02)
 var field:=game.impacts
 assert(field.traces.is_empty())
 # Un proyectil que pasa por debajo del salto se disipa al agotar su recorrido.
 e=start(19,M.BOLT,1)
 game.y=2.
 for i:int in range(220):
  game.update_enemy(e,1./120.)
  if e.clock>=Game.CLAW_END: break
 assert(not e.spent and field.traces.size()==1)
 assert(Stage.impact_offset(game.fx)==Vector2.ZERO)
 assert(is_equal_approx(field.traces[0].x,T.shot_x(e,1.)))
 for i:int in range(6): game.update_enemy(e,1./120.)
 assert(field.traces.size()==1)
 e=start(8,M.WAVE,-1)
 game.timers.parry=Game.PARRY_WINDOW-.03
 for i:int in range(210):
  game.update_enemy(e,1./120.)
  if e.spent: break
 assert(e.spent and field.traces.size()==3)
 assert(game.fx.back().kind==Game.Feedback.PARRY)
 assert(Stage.impact_offset(game.fx).x*game.side<0.)
 assert(Stage.impact_focus(game.fx)==0.)
 assert(field.traces[1].move==Field.PARRY)
 assert(is_equal_approx(field.traces.back().x,game.x+T.SHOT_RADIUS))
 var hit:Field.Trace=field.traces.back()
 game.panel="pause"
 game._physics_process(.02)
 assert(hit.age==0.)
 game.panel=""
 game._physics_process(.02)
 assert(hit.age==0.) # pausa de impacto
 field.advance(.6)
 assert(not field.traces.has(hit))
 for i:int in range(30): field.add(M.QUAKE,8,float(i),1.,2.,1.,true)
 assert(field.traces.size()==Field.LIMIT)
 field.advance(10.)
 assert(not field.traces.is_empty())
 var cold:Field.Trace=field.traces[0]
 assert(cold.restoration()==0.)
 field.add(M.QUAKE,8,-13.,1.,2.,1.,true)
 assert(field.closing.has(cold))
 field.advance(Field.FAST_MEND_TIME*.5)
 assert(is_equal_approx(cold.restoration(),.5))
 field.advance(Field.FAST_MEND_TIME*.5+.001)
 assert(field.closing.is_empty())
 var newer:Field.Trace=field.traces.back()
 field.advance(16.-newer.age-Field.MEND_TIME*.5)
 assert(is_equal_approx(newer.restoration(),.5))
 field.advance(Field.MEND_TIME*.5+.001)
 assert(field.traces.is_empty() and newer.restoration()==1.)
 game.strong=true
 game.strike(e,2)
 assert(field.traces.back().move==Field.STRIKE and field.traces.back().fractures)
 game.spawn()
 assert(field.traces.is_empty())
 print("PASS Huellas, colisiones y pausas en ",total," ataques")
 game.free()
 quit()

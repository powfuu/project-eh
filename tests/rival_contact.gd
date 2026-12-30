extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const IDS:=[T.THIEF,T.RODENT,T.WATCHMAN,T.SOLDIER,T.PORTER,T.LANCER,T.HOMUNCULUS,T.WOLF,5,6,T.SPINNER,27,T.JAILER,T.ACOLYTE,T.GRAVEDIGGER,T.SENTINEL,T.ELDER_WOLF]

func _init()->void:
 var game:=Game.new()
 for id:int in range(Game.CREATURES.size()):
  for side:float in [-1.,1.]: check_body(game,id,side)
 print("PASS Cabeza, disparo, altura y borde de 56 criaturas en ambos perfiles")
 for hz:int in [30,60,120]:
  check_last_step(game,hz)
  var checked:=0
  for id:int in IDS:
   for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
    if not T.can_deflect(id,move):
     assert(T.contact_margin(id,move)==0.)
     continue
    for side:float in [-1.,1.]:
     check(game,id,move,side,1./hz)
     checked+=1
  print("PASS Bordes físicos, altura, espalda, recogida y esquiva en ",checked," golpes a ",hz," Hz")
 # Comprobar zonas seguras propias del Homúnculo.
 assert(not T.hunt_zone(T.Hunt.HEART,T.HEART_SAFE-.01,0.,.5,.4))
 assert(not T.hunt_zone(T.Hunt.GAZE,T.GAZE_INNER-.01,0.,.5,.4))
 assert(not T.hunt_zone(T.Hunt.RIFT,T.rift_front(.5)+T.RIFT_RADIUS+.01,0.,.5,.4))
 assert(T.contact_margin(5,T.Move.CUT)==.08)
 for move:int in [T.Move.QUAKE,T.Move.BOLT,T.Move.WAVE,T.Move.SIGIL,T.Move.ERUPTION]:
  assert(T.contact_margin(5,move)==0.)
 game.free()
 quit()

func check(g:Game,id:int,move:int,side:float,dt:float)->void:
 g.foes.clear()
 g.add_creature(id,g.tile,-13.,Vector2(-20.,-6.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 g.life=g.max_life
 g.timers.clear()
 var margin:=T.contact_margin(id,move)
 assert(margin>0. and margin<=.18)
 var outer:=T.span(move,id)+margin
 var height:=T.strike_shape(id,move).y
 g.x=e.x+side*(outer-.005)
 g.y=0.
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.clock=Game.CLAW_START
 assert(not T.in_arc(e,e.x-side*.01,0.))
 assert(not T.in_arc(e,e.x+side*(outer+.005),0.))
 assert(not T.in_arc(e,g.x,height+.005))
 if id==T.HOMUNCULUS and move==T.Hunt.PIN:
  assert(not T.in_arc(e,e.x+side*(T.PIN_INNER-.01),0.))
 if id==T.HOMUNCULUS and move==T.Hunt.SCISSORS:
  assert(not T.in_arc(e,e.x+side*1.28,0.))
  assert(T.in_arc(e,e.x+side*1.28,.25))
 # En el ascendente, el interior del filo no desaparece de golpe.
 if id==T.WATCHMAN and move==T.Move.RISE:
  assert(T.in_arc(e,e.x+side*1.25,0.,.85))
  assert(not T.in_arc(e,g.x,0.,.85))
 # No golpear a quien entra tarde en el extremo de un arco ya recogido.
 if id==T.THIEF or (id in [T.SENTINEL,T.WATCHMAN] and move==T.Move.RISE):
  e.clock=Game.CLAW_END-.001
  g.resolve_enemy_contact(e,id,dt,g.x,-1.,0.,false)
  assert(not e.spent and g.life==g.max_life)
 e.clock=Game.CLAW_START+.8*dt/e.active*(Game.CLAW_END-Game.CLAW_START)
 g.resolve_enemy_contact(e,id,dt,g.x,-1.,.8*dt,false)
 assert(e.spent and g.life<g.max_life,"Sin contacto %d / %d"%[id,move])
 g.timers.clear()
 g.timers.dash=.1
 g.life=g.max_life
 e.spent=false
 g.resolve_enemy_contact(e,id,dt,g.x,-1.,.8*dt,false)
 assert(e.spent and e.evaded and g.life==g.max_life)

func check_body(g:Game,id:int,side:float)->void:
 g.foes.clear()
 g.add_creature(id,g.tile,-13.,Vector2(-23.,-3.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=-side
 g.side=side
 g.duel.begin(false,0,false,false,false,-1,true)
 var h:=Game.creature_height(e)
 g.y=h*.76
 var edge:=Game.body_extent(e,side,g.y-g.duel.aerial_drop(false))
 g.x=e.x-side*(g.duel.reach+edge-.02)
 assert(g.melee_connects(e))
 g.x-=side*.04
 assert(not g.melee_connects(e))
 g.x=e.x-side*(g.duel.reach+.15)
 g.y=h+.3
 assert(not g.melee_connects(e))
 g.y=0.
 var extent:=Game.body_extent(e,side,h*.52)
 g.x=e.x-side*(g.duel.reach+extent-.02)
 assert(is_same(g.aim_shot(),e))
 assert(absf(g.duel.endpoint.x-g.x)<=g.duel.reach)
 g.x-=side*.04
 assert(g.aim_shot().is_empty())
 if id==T.ELDER_WOLF:
  g.x=e.x-side*(g.duel.reach+1.75*1.20)
  assert(g.melee_connects(e))
  e.side=side
  assert(not g.melee_connects(e))
  e.side=-side
  g.x=e.x-side*(g.duel.reach+2.35*1.20)
  assert(not g.melee_connects(e))


func check_last_step(g:Game,hz:int)->void:
 # El fin del ataque cae justo a mitad del paso de física.
 for id:int in [T.WOLF,T.GHOUL]:
  var move:int=T.PRIMARY[id]
  for side:float in [-1.,1.]:
   for enters:bool in [true,false]:
    g.foes.clear()
    g.timers.clear()
    g.life=g.max_life
    g.add_creature(id,g.tile,-13.,Vector2(-24.,-2.))
    var e:Dictionary=g.foes[0]
    e.arrival=0.
    e.side=side
    e.read.side=side
    var edge:float=e.x+side*T.melee_limit(id,move,1.)
    g.x=edge-side*.02
    T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
    e.clock=Game.CLAW_END-(Game.CLAW_END-Game.CLAW_START)*.5/hz/e.active
    g.update_enemy(e,1./hz,-1.,edge+side*(.01 if enters else .04))
    assert((g.life<g.max_life)==enters,"Fin del golpe %d a %d Hz"%[id,hz])

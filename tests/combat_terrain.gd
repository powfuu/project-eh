extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const SITES:=[.01,.5,1.3,1.9,2.4,3.8]
var g:=Game.new()
var checks:int=0
var failures:int=0

func _init()->void:
 seed(714)
 g.test_mode=true
 g.select_starting_hero()
 g.realm.build(0)
 g.spawn()
 g.realm.prepare(g)
 for id:int in Game.CREATURES.size():
  for hz:int in [30,60,120]:
   for side:int in [-1,1]:
    pursuit(id,hz,side)
    if not T.impact_rhythm(id): continue
    for offset:float in SITES: wall(id,hz,side,offset)
    outside(id,hz,side)
 for side:int in [-1,1]:
  for hz:int in [30,60,120]:
   for uphill:bool in [false,true]: slope(side,hz,uphill)
 g.free()
 print("Patio y desniveles · %d comprobaciones, %d fallos"%[checks,failures])
 quit(int(failures>0))

func check(ok:bool,what:String)->void:
 checks+=1
 if ok: return
 failures+=1
 push_error(what)

func setup(id:int,side:int,offset:float)->Dictionary:
 g.practice_id=id
 g.spawn()
 var edge:float=Game.PRACTICE_EXIT if side>0 else Game.PRACTICE_ENTRANCE
 g.x=edge-side*offset
 g.realm.update_window(g)
 var e:Dictionary=g.foes[0]
 var bounds:Vector2=Game.pursuit_bounds(e)
 e.x=bounds.x if side>0 else bounds.y
 e.base=e.x
 e.arrival=0.
 e.side=side
 e.read.side=side
 e.cool=0.
 g.side=-side
 g.rival_mind(e,id).rng.seed=927+id
 return e

# Perder la fijación de cámara dentro del patio no debe cortar la persecución.
func pursuit(id:int,hz:int,side:int)->void:
 var e:=setup(id,side,5.)
 e.x=g.x-side*(Game.LOCK_RANGE+4.)
 e.base=e.x
 for tick:int in hz*5:
  g.update_enemy(e,1./hz)
  if absf(g.x-e.x)<Game.LOCK_RANGE: break
 check(absf(g.x-e.x)<Game.LOCK_RANGE,"Sin persecución larga, rival %d, %d Hz, lado %d"%[id,hz,side])

func wall(id:int,hz:int,side:int,offset:float)->void:
 var e:=setup(id,side,offset)
 for tick:int in hz*30:
  g._physics_process(1./hz)
  if e.step>1 or g.life<g.max_life: break
 check(e.step==1 and g.life<g.max_life,"Sin contacto al primer intento, rival %d, %d Hz, lado %d, margen %.2f"%[id,hz,side,offset])

func outside(id:int,hz:int,side:int)->void:
 var e:=setup(id,side,-.01)
 e.x=g.x-side*1.52
 var move:int=T.PRIMARY[id]
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.clock=Game.CLAW_START
 g.update_enemy(e,1./hz)
 check(g.life==g.max_life and not e.spent and not g.melee_connects(e) and g.aim_shot().is_empty(),"Golpe a través del umbral, rival %d, %d Hz, lado %d"%[id,hz,side])

# Buscar una pendiente de la geometría del juego, sin construir un suelo de prueba.
func slope(side:int,hz:int,uphill:bool)->void:
 const ZONE:=9
 g.spawn()
 g.realm.bind_district(g,ZONE)
 var origin:float=g.realm.origin
 var sign_y:=1. if uphill else -1.
 var at:float=origin+20.
 while at<origin+g.realm.data[2]-20.:
  if (g.realm.elevation(at+1.6*side)-g.realm.elevation(at))*sign_y>.14: break
  at+=.5
 var rise:float=g.realm.elevation(at+1.6*side)-g.realm.elevation(at)
 check(sign_y*rise>.14,"No se ha encontrado pendiente en la zona de prueba")
 var dt:float=1./hz
 for move:int in [T.Move.CUT,T.Move.BOLT,T.Move.WAVE,T.Move.SIGIL]:
  for safe:bool in [true,false]:
   g.foes.clear()
   g.fx.clear()
   g.life=g.max_life
   g.timers.clear()
   g.impacts.clear()
   var id:int=T.SOLDIER if move==T.Move.CUT else T.ACOLYTE
   g.add_creature(id,ZONE,at,Vector2(at-12.,at+12.))
   var e:Dictionary=g.foes[0]
   e.arrival=0.
   e.side=side
   e.read.side=side
   g.side=-side
   g.x=at+side*1.6
   g.y=0.
   check(is_same(g.aim_shot(),e),"Pérdida del blanco en pendiente")
   var target_y:float=g.realm.elevation(at)+Game.creature_height(e)*.52
   check(absf(g.realm.elevation(g.duel.endpoint.x)+g.duel.endpoint.y-target_y)<.0001,"El remate del disparo se separa de la silueta")
   g.y=1.65-rise-.01
   check(g.melee_connects(e),"Se perdió el borde del arma en pendiente")
   g.y+=.02
   check(not g.melee_connects(e),"El arma atraviesa el límite vertical en pendiente")
   T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
   e.clock=Game.CLAW_START
   e.lunge=0.
   var local:bool=move in [T.Move.WAVE,T.Move.SIGIL]
   g.y=T.strike_shape(id,move).y+(0. if local else -rise)+(.01 if safe else -.01)
   for tick:int in range(2*hz):
    g.update_enemy(e,dt)
    if tick==0 and local:
     var head:float=e.mark
     if move==T.Move.WAVE: head=T.shot_x(e,dt/e.active)
     check(absf(g.realm.elevation(head)-g.realm.elevation(e.x)-e.effect_floor)<.0001,"La marca se separa del suelo")
    if e.spent or e.clock>Game.CLAW_END: break
   check((g.life==g.max_life)==safe,"Altura de ataque %d, %d Hz, perfil %d, desnivel %.3f, seguro %s"%[move,hz,side,rise,safe])
   if not safe and move==T.Move.BOLT:
    var hit:Vector2=g.fx.back().contact
    check(absf(g.realm.elevation(hit.x)+hit.y-g.realm.elevation(e.origin)-T.shot_height(e))<.0001,"El impacto no sigue el plano del virote")

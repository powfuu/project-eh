extends SceneTree

const Game=preload("res://scripts/game.gd")
const Mind=Game.HomunculusMind
const T=Game.Tactics
const Lands=preload("res://scripts/territories.gd")

var g:Game=Game.new()
var checks:int=0
var failures:int=0

func check(ok:bool,what:String)->void:
 checks+=1
 if not ok:
  failures+=1
  push_error(what)

func setup(id:int,side:int)->Dictionary:
 g.foes.clear()
 g.timers.clear()
 g.fx.clear()
 g.life=g.max_life
 g.x=-13.
 g.side=-side
 g.add_creature(id,0,g.x-1.6*side,Vector2(-24.,-2.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 e.cool=0.
 return e

func _init()->void:
 g.test_mode=true
 g.select_starting_hero()
 g.realm.build(0)
 g.spawn()
 g.realm.prepare(g)
 for side:int in [-1,1]:
  for id:int in Game.CREATURES.size():
   var route:Vector3i=Mind.SERIES[id]
   var kit:Array=[T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]
   check(route.x in kit and route.y in kit and route.z in kit,"Repertorio %d"%id)
   for far:bool in [false,true]: branch(id,side,route,far)
   for hz:int in [30,60,120]:
    guard(id,side,hz)
  for room:Array in Lands.VAULTS: wounded_guard(room[4],side)
  for spell:int in T.Magic.Art.size():
   for far:bool in [false,true]: axe(spell,side,far)
  for hz:int in [30,60,120]:
   group(side,hz)
   charge(side,hz)
 g.free()
 print("Series, guardia y aperturas · %d comprobaciones, %d fallos"%[checks,failures])
 quit(int(failures>0))

func branch(id:int,side:int,route:Vector3i,far:bool)->void:
 var e:Dictionary=setup(id,side)
 var mind:Mind=g.rival_mind(e,id)
 e.step=8
 if id==T.WIDOW and not far: e.volley=2
 T.begin(e,id,route.x,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.spent=true
 var recovery:float=e.recovery
 mind.judge(e)
 var label:String="ID %d, lado %d, retirada %s"%[id,side,far]
 check(mind.branching and e.recovery==recovery,"Recogida "+label)
 var next:int=route.z if far else route.y
 var distance:float=T.reach(next,id)-.12 if far else Game.creature_gap(e)+.08
 if id==T.HOMUNCULUS and far: distance=Mind.trigger(T.Hunt.PIN)
 var brain:Game.RivalMind=mind as Game.RivalMind
 var move:int=mind.decide(e,distance,false) if brain==null else brain.select(e,distance,false,false,0.,false)
 check(move==next and not mind.branching,"Segunda acción %s, esperada %d, obtenida %d"%[label,next,move])
 mind.disrupt(e)
 check(not mind.linking and mind.chain==0,"Interrupción "+label)
 mind.judged=false
 e.read.crossed=true
 mind.judge(e)
 check(not mind.branching and not mind.linking,"Cruce "+label)

func wounded_guard(id:int,side:int)->void:
 var e:Dictionary=setup(id,side)
 e.warden=true
 e.hp=e.max/2
 var brain:Game.RivalMind=g.rival_mind(e,id) as Game.RivalMind
 brain.chain=1
 e.spent=true
 e.move=Mind.SERIES[id].y
 brain.judge(e)
 check(brain.linking,"Tercer ataque de bóveda %d"%id)
 brain.judged=false
 brain.judge(e)
 check(not brain.linking,"Cierre de serie de bóveda %d"%id)

func axe(spell:int,side:int,far:bool)->void:
 var e:Dictionary=setup(T.ELDER_WOLF,side)
 var brain:Game.RivalMind=g.rival_mind(e,T.ELDER_WOLF) as Game.RivalMind
 e.next_spell=spell
 e.hp=e.max/2
 T.begin(e,T.ELDER_WOLF,T.Move.SIGIL,g.x,2.)
 brain.judge(e)
 var distance:float=T.span(T.Move.LOW,T.ELDER_WOLF)+(.45 if far else -.65)
 var next:int=brain.select(e,distance,false,false,0.,false)
 var ground:bool=spell in [T.Magic.Art.TIDE,T.Magic.Art.FAULT]
 var expected:int=T.Move.LOW if ground else T.Move.RISE
 if far: expected=T.Move.POUNCE if ground else T.Move.RUSH
 check(next==expected,"Furia %d, lado %d, retirada %s"%[spell,side,far])

func guard(id:int,side:int,hz:int)->void:
 var e:Dictionary=setup(id,side)
 var gap:float=Game.creature_gap(e)
 g.x=e.x+side*gap
 e.cool=2.
 var ok:bool=true
 for frame:int in hz:
  g.update_enemy(e,1./hz)
  if e.clock!=0. or g.life!=g.max_life or (g.x-e.x)*side<gap-.001: ok=false
 check(ok,"Guardia %d, lado %d, %d Hz"%[id,side,hz])

func group(side:int,hz:int)->void:
 var first:Dictionary=setup(T.SOLDIER,side)
 var dt:float=1./hz
 first.cool=dt*.5
 g.add_creature(T.WATCHMAN,0,g.x+1.6*side,Vector2(-24.,-2.))
 var other:Dictionary=g.foes.back()
 other.side=-side
 other.cool=dt*.5
 other.arrival=0.
 g.update_enemy(first,dt)
 g.update_enemy(other,dt)
 check(first.step==1 and other.step==0 and other.cool>.29,"Aperturas simultáneas %d Hz"%hz)
 var left:float=other.cool
 g.panel="pause"
 g._physics_process(.3)
 g.panel=""
 check(other.cool==left,"Pausa entre avisos")
 for tick:int in hz/2: g.update_enemy(other,dt)
 check(other.step==1,"Segundo aviso %d Hz"%hz)

# Al ver alzar el arma durante la pausa, el lobo sólo da un paso atrás.
# Mantenerla en alto no debe impedirle tomar la iniciativa indefinidamente.
func charge(side:int,hz:int)->void:
 for held:bool in [false,true]:
  g.spawn()
  var e:Dictionary=setup(T.WOLF,side)
  var brain:Game.RivalMind=g.rival_mind(e,T.WOLF) as Game.RivalMind
  var dt:float=1./hz
  g.request_attack(true)
  g.charge_ratio=.25
  e.cool=brain.reaction
  var early:bool=false
  for tick:int in hz:
   g.update_enemy(e,dt)
   if brain.charge_seen>=brain.reaction: break
   if e.step>0: early=true
  # Durante la latencia todavía se acercaba. Medir desde el instante
  # en que reconoce el gesto y darle tiempo para invertir la marcha.
  var start:float=e.x
  for tick:int in ceili(.15*hz): g.update_enemy(e,dt)
  check(not early and e.step==0 and (e.x-start)*side<0.,"Paso de respuesta a la carga")
  if not held: g.charge_ratio=0.
  for tick:int in ceili(.65*hz):
   g.update_enemy(e,dt)
   if e.step>0: break
  check(e.step==1 and e.clock>0.,"Volver al ataque tras la carga")

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Mind=Game.HomunculusMind
const Move=Tactics.Move
const WARNING:=Game.Duel.WARNING
var game:Game=Game.new()
var foe:Dictionary
var dt:float
var warnings:int=0

func _init()->void:
 game.test_mode=true
 game.equipped_blessings[0]=Game.Blessing.DASH
 game.combat_sound.connect(func(cue:StringName,_pitch:float)->void:
  if cue==&"warn": warnings+=1)
 only_homunculus()
 for hz:int in [30,60,120]:
  dt=1./hz
  for facing:int in [-1,1]:
   healing(facing)
   whiffs(facing)
   stalking(facing)
   jumper(facing)
   tracking(facing)
   punish_window(facing)
  print("PASS Lectura, acecho, castigo y series del Homúnculo a %d Hz"%hz)
 for style:int in range(4): duel(style)
 print("PASS Avisos, límite de serie y distancia de compromiso en duelos largos")
 rebirth()
 game.free()
 quit()

func reset(facing:int,distance:float)->Mind:
 game.spawn()
 game.foes.clear()
 game.add_minion(1,game.tile,-13.-facing*.6)
 foe=game.foes[0]
 foe.side=facing
 foe.cool=1.
 foe.arrival=0.
 game.x=foe.x+facing*distance
 game.side=-facing
 warnings=0
 # Crear la mente sin concederle todavía la iniciativa.
 game.update_enemy(foe,0.)
 foe.cool=0.
 return foe.mind

# Los otros 53 rivales piensan con su propia mente, nunca con ésta.
func only_homunculus()->void:
 dt=1./60.
 for id:int in range(Game.CREATURES.size()):
  game.spawn()
  game.foes.clear()
  game.add_creature(id,game.tile,-13.)
  foe=game.foes[0]
  foe.arrival=0.
  game.x=-11.4
  for tick:int in range(30): game.update_enemy(foe,dt)
  assert((foe.mind is Game.RivalMind)==(id!=Tactics.HOMUNCULUS))

func healing(facing:int)->void:
 var mind:=reset(facing,2.8)
 foe.step=1
 mind.patience=9.
 game.timers.sip=.64
 var seen:=0.
 while foe.step==1:
  game.update_enemy(foe,dt)
  seen+=dt
  assert(seen<.6,"No castiga la cura")
 assert(seen>=Mind.REACTION and Mind.closing(foe.move))

func whiffs(facing:int)->void:
 var punished:=0
 for attempt:int in range(40):
  var mind:=reset(facing,2.8)
  foe.step=1
  mind.patience=9.
  game.serial+=1
  game.duel.begin(false,0,false,false,false,-1)
  var seen:=0.
  while seen<.42 and foe.step==1:
   game.timers.attack=game.duel.duration*.6
   game.update_enemy(foe,dt)
   seen+=dt
  if foe.step>1:
   punished+=1
   assert(seen>=Mind.REACTION and foe.move==Move.POUNCE)
 # Castiga a menudo, pero no es infalible.
 assert(punished>=20 and punished<40,"Castigos %d"%punished)

func stalking(facing:int)->void:
 var mind:=reset(facing,2.)
 foe.step=1
 mind.patience=9.
 for tick:int in range(ceili(1.2/dt)): game.update_enemy(foe,dt)
 assert(foe.step==1)
 assert(absf(absf(game.x-foe.x)-Mind.MEASURE)<.4)
 # Contra la pared no puede ceder terreno. Invadirlo provoca el zarpazo.
 mind=reset(facing,1.4)
 foe.x=Game.PRACTICE_WEST if facing>0 else Game.PRACTICE_EAST
 game.x=foe.x+facing*1.4
 foe.step=1
 mind.patience=9.
 for tick:int in range(ceili(1.5/dt)):
  game.update_enemy(foe,dt)
  if foe.step>1: break
 assert(foe.step==2 and foe.move in Mind.CLOSE)

func jumper(facing:int)->void:
 var mind:=reset(facing,1.5)
 foe.read.jumps=.64
 foe.step=3
 foe.move=Move.LOW
 mind.chain=1
 mind.outcome=Mind.Outcome.JUMP
 for attempt:int in range(12): assert(mind.follow_up(foe,1.5)==Move.RISE)
 mind.outcome=Mind.Outcome.HIT
 assert(mind.follow_up(foe,1.5)==Move.SLAM)
 mind.outcome=Mind.Outcome.MISS
 assert(mind.follow_up(foe,2.8)==Move.POUNCE)
 # No encadena dos persecuciones ni salta sobre un blanco inalcanzable.
 foe.move=Move.RUSH
 assert(mind.follow_up(foe,2.8)==Mind.NONE)
 foe.move=Move.LOW
 assert(mind.follow_up(foe,4.5)==Mind.NONE)

func tracking(facing:int)->void:
 # Corrige el salto mientras carga. Una vez en el aire, el avance es fijo.
 reset(facing,2.4)
 Tactics.begin(foe,3,Move.POUNCE,game.x,Game.body_gap(1)+.22)
 var before:float=foe.lunge
 game.x+=facing*.4
 while foe.clock<.38: game.update_enemy(foe,dt)
 assert(foe.lunge>before+.2 and foe.lunge<=Tactics.SHAPE[Move.POUNCE].w)
 while foe.clock<.41: game.update_enemy(foe,dt)
 var fixed:float=foe.lunge
 game.x+=facing*.7
 while foe.clock<Game.CLAW_END: game.update_enemy(foe,dt)
 assert(foe.lunge==fixed and not foe.spent and game.life==100)

# El último golpe de una serie concede tiempo para responder.
func punish_window(facing:int)->void:
 reset(facing,1.5)
 game.timers.inv=99.
 Tactics.begin(foe,3,Move.SLAM,game.x,Game.body_gap(1)+.22)
 while foe.clock<Game.CLAW_END: game.update_enemy(foe,dt)
 var opening:=0.
 while foe.step==1:
  # El jugador se mantiene fuera de su espacio.
  game.x=foe.x+facing*2.4
  game.update_enemy(foe,dt)
  opening+=dt
 assert(opening>=1.1,"Ventana %.2f"%opening)

# Cuatro formas de jugar durante un minuto. Ningún golpe llega sin aviso.
func duel(style:int)->void:
 dt=1./60.
 var mind:=reset(1,3.)
 var step:=0
 var streak:=0
 var pressed:=false
 var used:={}
 for tick:int in range(3600):
  var toward:int=1 if foe.x>game.x else -1
  var far:float=absf(foe.x-game.x)
  var left:float=foe.wind*(1.-foe.clock/Game.CLAW_START) if foe.clock>0. else INF
  game.energy=100.
  game.life=100
  game.auto_move=toward if far>1.8 else 0
  if far<=1.8 and game.remaining("dash")<=0.: game.side=toward
  match style:
   1: if far<2. and game.remaining("attack")<=0.: game.request_attack(false)
   2: if left<.12 and left>0. and game.remaining("dash")<=0.: game.dodge_roll()
   3: if left<.26 and left>0. and game.grounded: game.jump_pending=true
  var linked:bool=mind.linking
  var life:int=game.life
  game._physics_process(dt)
  if foe.hp<=0:
   foe.hp=foe.max
   foe.fade=0.
   game.soul_flights.clear()
  if foe.step!=step:
   assert(foe.step==step+1 and foe.wind>=.37)
   assert(foe.wind*(1.-foe.clock/Game.CLAW_START)>=WARNING)
   if Mind.closing(foe.move): assert(far>=Mind.POINT_BLANK-.1,"Salto a quemarropa %.2f"%far)
   streak=streak+1 if linked else 1
   assert(streak<=3)
   used[foe.move]=true
   step=foe.step
   warnings=0
   pressed=true
  if game.life<life: assert(pressed and warnings==1)
 assert(used.size()>=4 and step>=15,"Estilo %d, %d golpes, %s"%[style,step,used.keys()])

func rebirth()->void:
 dt=1./60.
 var mind:=reset(1,1.5)
 for tick:int in range(120): game.update_enemy(foe,dt)
 game.strike(foe,foe.hp)
 game.update_enemy(foe,foe.fade+.01)
 assert(foe.hp==foe.max and not foe.has("mind"))
 foe.arrival=0.
 game.update_enemy(foe,dt)
 assert(foe.has("mind") and not is_same(foe.mind,mind))
 # Un desvío corta la serie en curso.
 mind=foe.mind
 mind.linking=true
 mind.chain=2
 Game.Duel.expose(foe,Game.STUN_TIME)
 game.update_enemy(foe,dt)
 assert(not mind.linking and mind.chain==0 and mind.patience>0.)

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Move=Tactics.Move
var game:Game=Game.new()
var foe:Dictionary
var dt:float
var warnings:int=0

func _init()->void:
 game.test_mode=true
 game.equipped_blessings[0]=Game.Blessing.DASH
 game.combat_sound.connect(func(cue:StringName,_pitch:float)->void:
  if cue==&"warn": warnings+=1)
 assert(Tactics.EXTRA.size()==Game.CREATURES.size())
 assert(Tactics.STYLE.size()==Game.CREATURES.size())
 assert(Tactics.PROFILE.size()==Game.CREATURES.size())
 assert(Tactics.SHAPE.size()==Move.size())
 for hz:int in [30,60,120]:
  dt=1./hz
  for facing:int in [-1,1]:
   for id:int in range(Game.CREATURES.size()):
    pursuit(id,facing)
    repertoire(id,facing)
    rear_turn(id,facing)
   intercept(facing)
   adaptation(facing)
   bull(facing)
   roll_past_bull(facing)
   cross_during_cut(facing)
   for id:int in [15,16,17,Tactics.SENTINEL]: fencing(id,facing)
   for move:int in [Move.BOLT,Move.WAVE]: flight(move,facing)
   area_and_bait(facing)
  print("PASS Repertorios, fintas, desvíos enemigos, áreas y proyectiles a %d Hz"%hz)
  print("PASS Persecución, vuelo y prioridad del toro a %d Hz"%hz)
  print("PASS Giro tras el contacto, memoria y aturdimiento a %d Hz"%hz)
 pressure()
 decisions()
 game.free()
 quit()

func reset(id:int,facing:int,distance:float=1.52)->void:
 game.spawn()
 game.foes.clear()
 game.add_minion(id/3,game.tile,-13.-facing*.9)
 foe=game.foes[0]
 foe.form=id%3
 foe.side=facing
 foe.cool=0.
 foe.arrival=0.
 game.x=foe.x+facing*distance
 game.side=-facing
 warnings=0

func start(id:int,move:int,facing:int,distance:float=1.52)->void:
 reset(id,facing,distance)
 Tactics.begin(foe,id,move,game.x,Game.creature_gap(foe)+.22)

func pursuit(id:int,facing:int)->void:
 reset(id,facing)
 foe.x=Game.PRACTICE_WEST+.1 if facing>0 else Game.PRACTICE_EAST-.1
 foe.base=foe.x
 game.x=foe.x+facing*6.86
 if id==Tactics.ELDER_WOLF:
  # Con el hacha el salto ya alcanza 6,86. Empezar fuera del salto.
  foe.arena=Vector2(-30.,-4.)
  foe.x=-17.
  foe.base=foe.x
  game.x=foe.x+facing*9.7
 var walk:float=Tactics.TEMPO[id].x
 var limit:float=Tactics.pursuit_speed(id)
 assert(limit>walk and limit<=1.15*walk+.00001)
 # Medir el paso de cada especie después de aplicar su cadencia de marcha.
 var scale:float={5:.75,Tactics.SOLDIER:.55,Tactics.LANCER:.62,Tactics.JAILER:.69}.get(id,1.)
 walk*=.72 if id==Tactics.JAILER else scale
 limit*=scale
 if id==Tactics.GHOUL:
  walk*=.48
  limit*=.52
 # La llegada del velo y la voltereta tienen su propio recorrido y reloj.
 var special:bool=false
 var peak:=0.
 var lift:=0.
 var crossed:=false
 for tick:int in range(ceili(4./dt)):
  var at:float=foe.x
  var roll:float=foe.get("tumble",0.)
  game.update_enemy(foe,dt)
  if foe.step>0: break
  if id==Tactics.WIDOW and foe.get("veil_arrival",0.)>0.:
   assert(foe.veil_origin!=foe.x and foe.velocity==0. and foe.veil_cd>0.)
   special=true
   continue
  if id==Tactics.GRAVEDIGGER and (roll!=0. or foe.get("tumble",0.)!=0.):
   assert(foe.tumble_cd>0. and (foe.x-at)*facing>=0. and absf(foe.x-at)<=4.5)
   special=true
   continue
  assert((foe.x-at)*facing>=0. and absf(foe.x-at)<=dt*limit+.0001)
  assert(foe.run<.15 or Game.Gait.PACE.has(Tactics.model_id(id)))
  crossed=crossed or absf(game.x-foe.x)<(Tactics.reach(Move.POUNCE,id)+.25 if id==Tactics.ELDER_WOLF else 5.2)
  peak=maxf(peak,absf(foe.velocity))
  lift=maxf(lift,foe.lift)
 assert(foe.step==1 and peak<=limit+.0001,"Persecución %d"%id)
 if id in [Tactics.WIDOW,Tactics.GRAVEDIGGER]:
  assert(special and absf(foe.origin-game.x)<=Tactics.reach(foe.move,id))
 elif id in [Tactics.ORACLE,Tactics.CROSSBOW]:
  assert(peak>walk and foe.move==Tactics.PRIMARY[id] and absf(foe.origin-game.x)<=Tactics.reach(foe.move,id))
 else: assert(crossed and peak>walk,"Carrera %d"%id)
 assert((lift>.04)==(id in Game.Gait.GLIDE))
 if id in Game.Gait.GLIDE: assert(not foe.has("footfalls"))
 if id==Tactics.GHOUL: assert(foe.move==Move.WAVE and foe.volley==1)
 elif Tactics.STYLE[id] not in [Tactics.Style.CAST,Tactics.Style.HYBRID]: assert(not Tactics.ranged(foe.move))
 if id==10: assert(foe.move==Move.RUSH and foe.plant>0.)
 var launch:float=foe.flight
 for tick:int in range(ceili(1.7/dt)):
  game.update_enemy(foe,dt)
  if id in [6,8,20,22]: assert(foe.lift==0.,"Levitación inesperada %d"%id)
  if foe.move==Move.DIVE and foe.clock<.49:
   assert(foe.lift>=launch-.001,"Pérdida de altura antes del picado %d"%id)
  if foe.spent: break
 assert(foe.spent and warnings==1,"Impacto tras carrera %d"%id)
 assert(absf(game.x-foe.x)>=Game.creature_gap(foe)-.001)
 assert(foe.flight==0.)

func bull(facing:int)->void:
 reset(10,facing)
 var waves:=0
 # El jugador vuelve a abrir distancia después de cada intercambio.
 for turn:int in range(10):
  foe.x=Game.PRACTICE_WEST+.1 if facing>0 else Game.PRACTICE_EAST-.1
  game.x=foe.x+facing*4.85
  var before:int=foe.step
  for tick:int in range(ceili(2.5/dt)):
   game.update_enemy(foe,dt)
   if foe.step>before: break
  assert(foe.step==before+1)
  if Tactics.ranged(foe.move):
   assert(foe.move==Move.WAVE and turn>=4 and foe.volley==1)
   waves+=1
  else: assert(absf(foe.origin-game.x)<=Tactics.OPENING[10]+.001)
  for tick:int in range(ceili(4./dt)):
   game.update_enemy(foe,dt)
   if foe.clock==0.: break
  assert(foe.clock==0.)
 assert(waves>0 and waves<=2)
 game.strike(foe,foe.hp)
 game.update_enemy(foe,foe.fade+.01)
 assert(foe.volley==0 and foe.last_cast==0 and foe.run==0. and foe.velocity==0.)

func pressure()->void:
 # Simular cambios bruscos de distancia. Las cartas antiguas y los
 # intentos de curación no deben anular el límite de ataques a distancia.
 for id:int in range(Game.CREATURES.size()):
  reset(id,1)
  var physical:=0
  var casts:=0
  for exchange:int in range(32):
   var move:int=Tactics.choose(id,foe,4.52,exchange%3==0,false,1.)
   if move<0:
    move=Tactics.choose(id,foe,1.52,false)
   assert(move>=0)
   if Tactics.ranged(move):
    if id==Tactics.GRAVEDIGGER:
     assert(foe.volley<2 and move in [Move.SIGIL,Move.WAVE])
    elif id==Tactics.GHOUL:
     assert(move==Move.WAVE and (casts==0 or physical>=2))
    elif Tactics.STYLE[id]!=Tactics.Style.CAST and casts>0:
     assert(physical>=Tactics.PROFILE[id].w,"Distancia repetida %d"%id)
    physical=0
    casts+=1
   else: physical+=1
   Tactics.begin(foe,id,move,game.x,Game.creature_gap(foe)+.22)
   # A distancia el Oráculo alterna hechizos y el Ballestero recarga cada virote.
   if id==Tactics.CROSSBOW: assert(move==Move.BOLT and foe.recovery>=.87)
   elif id==Tactics.ORACLE: assert(move in [Move.SIGIL,Move.WAVE,Move.BOLT] and foe.wind>=.96)
   else: assert(foe.volley<=2)
  if id==Tactics.GRAVEDIGGER: assert(casts<=22)
  elif Tactics.STYLE[id]==Tactics.Style.CAST: assert(casts>16)
  elif Tactics.STYLE[id]!=Tactics.Style.HYBRID: assert(casts<=11)
 reset(10,1)
 game.x=Game.PRACTICE_EXIT+.01
 for tick:int in range(120): game.update_enemy(foe,dt)
 assert(foe.step==0 and foe.x==foe.base)
 print("PASS Prioridades de los ",Game.CREATURES.size()," rivales y límite del patio")

func repertoire(id:int,facing:int)->void:
 var kit:Array=[Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id]
 assert(kit.size()>=5)
 for move:int in kit:
  assert(kit.count(move)==1)
  start(id,move,facing,3.8 if Tactics.projectile(move) else 1.52)
  for tick:int in range(ceili(2.5/dt)):
   game.update_enemy(foe,dt)
   if id in [20,22]: assert(foe.lift==0.,"Reptil en el aire %d, ataque %d"%[id,move])
   if foe.spent: break
   assert(game.life==game.max_life)
  var power:int=Game.ENEMY_POWER[foe.kind]
  if id==Tactics.ORACLE: power+=4 if Tactics.marked(move) else 2
  if id==Tactics.WIDOW and Tactics.ranged(move): power+=3
  if Tactics.charged(move): power+=ceili(power*.4)
  assert(foe.spent and warnings==1 and game.life==game.max_life-power)
  assert(foe.clock>=Game.CLAW_START and foe.clock<=Game.CLAW_END)
  game.timers.clear()
  for tick:int in range(ceili(.4/dt)): game.update_enemy(foe,dt)
  assert(game.life==game.max_life-power)

func decisions()->void:
 # El blanco de la medición de repertorio debe sobrevivir los 42 segundos.
 var original_life:int=game.max_life
 game.max_life=10000
 for id:int in range(Game.CREATURES.size()):
  reset(id,1)
  # Entradas y salidas de alcance, sin imponer ninguna técnica al rival.
  var choices:Dictionary={}
  for turn:int in range(48):
   var distance:float=3.74 if turn%4==3 else (1.51 if turn%3 else 1.91)
   if id==Tactics.ELDER_WOLF: distance=distance*Tactics.AXE_SCALE+Tactics.AXE_EXTRA_REACH
   var move:int=Tactics.choose(id,foe,distance,false,id==Tactics.ORACLE and turn%5==1)
   if move<0: continue
   choices[move]=true
   Tactics.begin(foe,id,move,foe.x+distance,Game.creature_gap(foe)+.22)
  assert(choices.size()==Tactics.EXTRA[id].size()+2,"Repertorio incompleto %d %s"%[id,choices.keys()])
  reset(id,1)
  for frame:int in range(ceili(42./dt)):
   # A quemarropa el Patriarca reserva el salto y la carrera. Abrir espacio.
   if id==Tactics.ELDER_WOLF and frame==ceili(18./dt):
    game.x=Game.PRACTICE_WEST if foe.x>-14. else -8.1
   if id==Tactics.CROSSBOW:
    # Presionarlo durante la recarga y conceder distancia para el virote.
    game.auto_move=int(signf(foe.x-game.x)) if frame*dt<30. and absf(game.x-foe.x)>1.5 else 0
   game._physics_process(dt)
   var bounds:=Game.pursuit_bounds(foe)
   assert(foe.x>=bounds.x and foe.x<=bounds.y)
  game.auto_move=0
  assert(foe.history.size()>=5,"Poca variedad en el patio %d"%id)
  game.strike(foe,foe.hp)
  game.update_enemy(foe,foe.fade+.01)
  assert(foe.history.is_empty() and foe.fence==0. and foe.fence_cd==0. and foe.bait==0.)
 game.max_life=original_life
 reset(15,1)
 assert(Tactics.choose(15,foe,1.52,false,true)==Move.RISE)
 assert(Tactics.choose(15,foe,3.5,true)==Move.RUSH)
 reset(6,1)
 assert(Tactics.choose(6,foe,4.9,true)==Move.BOLT)
 foe.guard=1.
 assert(not Tactics.can_fence(foe,1.52))

func fencing(id:int,facing:int)->void:
 reset(id,facing)
 foe.step=2 if id==Tactics.SENTINEL else 1
 game._physics_process(dt)
 assert(foe.fence>0. and not Tactics.parrying(foe))
 # El primer ligero llega en 60 ms. Lanzarlo cuando ya se ve la guardia.
 for tick:int in range(ceili(Tactics.FENCE_DURATION/dt)):
  if foe.fence<=Tactics.FENCE_START+.02: break
  game._physics_process(dt)
 game.request_attack(false)
 for tick:int in range(ceili(.32/dt)): game._physics_process(dt)
 assert(foe.hp==foe.max and game.life==game.max_life and not game.duel.connected)
 assert(foe.fence_cd>0. and foe.move==(Move.SWEEP if id==Tactics.SENTINEL else Move.THRUST) and foe.clock>0.)
 for tick:int in range(ceili(.65/dt)):
  if foe.wind*(1.-foe.clock/Game.CLAW_START)<.075: break
  game._physics_process(dt)
 game.request_parry()
 for tick:int in range(ceili(.1/dt)): game._physics_process(dt)
 assert(foe.opened>0. and game.life==game.max_life)
 for scenario:int in range(6):
  reset(id,facing)
  foe.fence=[.4,.1,.25,.25,.25,.25][scenario]
  foe.clock=.21
  game.strong=scenario==2
  game.duel.begin(game.strong,0,false,false,false,5 if scenario==3 else -1)
  if scenario==4: foe.side*=-1
  if scenario==5: foe.opened=.5
  game.resolve_cut(foe,game.x-foe.x)
  assert(foe.hp<foe.max and not foe.retort)
 reset(id,facing)
 foe.step=2 if id==Tactics.SENTINEL else 1
 for tick:int in range(ceili(.64/dt)): game._physics_process(dt)
 assert(foe.clock==0. and foe.cool>0. and foe.fence_cd>0.)

func flight(move:int,facing:int)->void:
 for scenario:int in range(5):
  start(8,move,facing,3.6)
  for tick:int in range(ceili(1./dt)):
   if foe.clock>=Game.CLAW_START: break
   game.update_enemy(foe,dt)
  assert(foe.clock>=Game.CLAW_START and game.life==game.max_life and not foe.spent)
  var release:float=foe.clock
  game.panel="pause"
  game._physics_process(.8)
  assert(foe.clock==release)
  game.panel=""
  match scenario:
   0: game.y=Tactics.SHAPE[move].y+.02
   1:
    game.x=foe.x-facing*1.52
    game.update_enemy(foe,dt)
    assert(foe.side==facing and Tactics.shot_direction(foe)==facing)
    assert((Tactics.shot_x(foe,.7)-foe.origin)*facing>0.)
   2:
    game.next_rival(true)
    assert(game.foes[0].clock==0. and game.foes[0].history.is_empty())
    continue
   3: foe.stun=.5
   4:
    for tick:int in range(ceili(1./dt)):
     var progress:float=(foe.clock-Game.CLAW_START)/(Game.CLAW_END-Game.CLAW_START)
     if (game.x-Tactics.shot_x(foe,progress))*facing<=.57: break
     game._physics_process(dt)
    game.request_parry()
    for tick:int in range(ceili(.15/dt)): game._physics_process(dt)
    assert(not Tactics.can_deflect(8,move))
    assert(game.life<game.max_life and foe.opened==0.)
    continue
  for tick:int in range(ceili(.96/dt)): game.update_enemy(foe,dt)
  assert(game.life==game.max_life and not foe.spent)
 start(8,move,facing,3.6)
 foe.clock=lerpf(Game.CLAW_START,Game.CLAW_END,.48)
 var tip:float=Tactics.shot_x(foe,.48)
 game.x=tip-.35*facing
 game.timers.inv=.26
 game.timers.dash=.4
 game.update_enemy(foe,dt,-1.,tip+.35*facing)
 assert(foe.evaded and game.remaining("perfect")>0. and game.life==game.max_life)
 assert(is_equal_approx(foe.read.rolls,.4))
 start(8,move,facing,3.6)
 foe.clock=Game.CLAW_END
 game.x=Tactics.shot_x(foe,1.)
 game.update_enemy(foe,dt)
 assert(game.life==game.max_life and not foe.spent)

func roll_past_bull(facing:int)->void:
 # Tanto el dash como la rodada pueden cruzar la embestida antes del impacto.
 for dash:bool in [false,true]:
  start(10,Move.RUSH,facing,3.1)
  for tick:int in range(ceili(1.3/dt)):
   if game.stamina==Game.STAMINA_MAX and foe.wind*(1.-foe.clock/Game.CLAW_START)<.34:
    game.dodge_roll(dash)
   game._physics_process(dt)
   if foe.clock>=Game.CLAW_END: break
  assert(foe.read.dodge_cross and foe.step==1 and not foe.spent)
  assert(warnings==1 and game.life==game.max_life)
 # Una rodada tardía aún permite superar el impacto y desviar la respuesta.
 start(10,Move.RUSH,facing,3.1)
 var rolled:=false
 for tick:int in range(ceili(2.5/dt)):
  if not rolled and foe.wind*(1.-foe.clock/Game.CLAW_START)<.157:
   game.dodge_roll()
   rolled=true
  game._physics_process(dt)
  if foe.step>1: break
 assert(rolled and game.life==game.max_life and foe.step==2)
 assert(foe.side==-facing and foe.read.rear>0.)
 assert(foe.move in [Move.SWEEP,Move.REAP] and warnings==1)
 # El contragolpe conserva su aviso y se puede desviar de frente.
 game.side=facing
 for tick:int in range(ceili(1.5/dt)):
  if foe.wind*(1.-foe.clock/Game.CLAW_START)<.06: game.request_parry()
  game._physics_process(dt)
  if foe.dazed>0.: break
 assert(warnings==2 and game.life==game.max_life and foe.dazed>0.)

func cross_during_cut(facing:int)->void:
 var saved:Dictionary=game.profile
 var female:bool=game.female
 var hero:int=game.hero
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 game.hero=0
 game.female=true
 game.profile={"look":look,"mfu_base":look.duplicate()}
 for dash:bool in [true,false]:
  start(0,Move.CUT,facing,Game.body_gap(0))
  game.auto_move=-facing
  foe.clock=Game.CLAW_START*(1.-.26/foe.wind)
  game.dodge_roll(dash)
  assert(game.remaining("dash")==game.roll_duration(dash))
  game.auto_move=0
  for tick:int in range(ceili(1./dt)):
   game._physics_process(dt)
   if foe.clock>=Game.CLAW_END: break
  assert(foe.read.dodge_cross and game.life==game.max_life and not foe.spent)
  assert((game.x-foe.x)*facing<0. and game.remaining("inv")==0.)
  Tactics.begin(foe,0,Move.CUT,game.x,Game.body_gap(0))
  assert(not foe.read.dodge_cross)
 game.profile=saved
 game.female=female
 game.hero=hero

func rear_turn(id:int,facing:int)->void:
 start(id,Tactics.PRIMARY[id],facing)
 foe.clock=Game.CLAW_START-.01
 game.x=foe.x-facing*1.52
 var mark:float=foe.mark
 var read:Tactics.Read=foe.read
 game.update_enemy(foe,dt)
 # Con el filo o las fauces ya lanzadas, la presa puede cruzar la espalda.
 assert(foe.side==facing and read.crosses==1. and foe.mark==mark)
 for frame:int in ceili(4./dt):
  if foe.clock>=Game.CLAW_END: break
  game.update_enemy(foe,dt)
 assert(foe.clock>=Game.CLAW_END)
 var radial:bool=foe.move==Move.QUAKE or (foe.move==Move.REAP and not Tactics.EDGE_REACH.has(id))
 assert(foe.spent==radial and (game.life<game.max_life)==radial,"Espalda %d"%id)
 if id!=Tactics.WIDOW: assert(foe.side==facing)
 var duration:float=read.turn_time(id,foe.move)
 while foe.clock>0.: game.update_enemy(foe,dt)
 assert(read.settle>0. and read.crossed and foe.side==-facing)
 # Un cruce por segunda vez acelera el giro. El vaivén sobre el eje
 # central no cuenta como una nueva maniobra.
 game.x=foe.x+facing*1.52
 game.update_enemy(foe,dt)
 assert(foe.side==facing and read.crosses>1.5)
 assert(read.turn_time(id,foe.move)<duration)
 var count:float=read.crosses
 for i:int in range(12): read.observe(.09 if i%2 else -.09,0.,0.,dt)
 assert(read.crosses<=count)
 Game.Duel.expose(foe,Game.STUN_TIME)
 game.x=foe.x-facing*1.52
 game.update_enemy(foe,dt)
 assert(foe.side==facing and read.settle==0. and read.rear==0.)

func area_and_bait(facing:int)->void:
 start(9,Move.QUAKE,facing)
 assert(foe.wind>1.)
 assert(Tactics.in_arc(foe,foe.x-facing*2.,0.))
 assert(not Tactics.in_arc(foe,foe.x-facing*2.,.7))
 assert(not Tactics.in_arc(foe,foe.x+facing*2.7,0.))
 start(15,Move.FEINT,facing)
 var at:float=foe.x
 for tick:int in range(ceili(.5/dt)):
  if foe.bait<=0.: break
  game.update_enemy(foe,dt)
  assert(warnings==0 and game.life==game.max_life)
 assert((at-foe.x)*facing>.3)
 game.x=foe.x-facing*1.52
 for tick:int in range(ceili(2./dt)):
  if foe.clock>=Game.CLAW_END: break
  game.update_enemy(foe,dt)
  assert(foe.side==facing)
 assert(foe.clock>=Game.CLAW_END and game.life==game.max_life and warnings==1)
 game.update_enemy(foe,dt)
 assert(foe.side==-facing and foe.read.crossed)

func intercept(facing:int)->void:
 reset(0,facing,3.2)
 assert(Tactics.choose(0,foe,3.2,false)==-1)
 game.pace=facing
 game.update_enemy(foe,dt,-1.,game.x-facing*dt*4.)
 assert(foe.step==1 and foe.move==Move.POUNCE)
 # Anticipar la retirada desde el primer sello y fijarlo al iniciar el gesto.
 reset(6,facing,3.)
 for tick:int in range(ceili(.1/dt)):
  foe.read.observe(3.*facing,0.,dt*3.*facing,dt)
 Tactics.begin(foe,6,Move.SIGIL,game.x,1.3)
 var mark:float=foe.mark
 assert((mark-game.x)*facing>.15)
 game.x-=facing
 game.update_enemy(foe,dt)
 assert(foe.mark==mark)

func adaptation(facing:int)->void:
 # Dos saltos reales sobre el filo bajo, incluso si al decidir ya ha aterrizado.
 reset(15,facing)
 for attempt:int in range(2):
  game.y=1.1
  Tactics.begin(foe,15,Move.LOW,game.x,1.3)
  for tick:int in range(ceili(2./dt)):
   game.update_enemy(foe,dt)
   if foe.clock>=Game.CLAW_END: break
  assert(not foe.spent and foe.read.jumped)
  assert(is_equal_approx(foe.read.jumps,.4 if attempt==0 else .64))
 game.y=0.
 assert(Tactics.choose(15,foe,1.52,false)==Move.RISE)
 reset(15,facing)
 for attempt:int in range(2):
  game.timers.clear()
  game.timers.parry=.16
  foe.stun=0.
  foe.recoil=0.
  Tactics.begin(foe,15,Move.CUT,game.x,1.3)
  foe.clock=Game.CLAW_START
  game.update_enemy(foe,dt)
  assert(foe.stun>0. and not foe.read.delayed)
 assert(is_equal_approx(foe.read.parries,.64))
 assert(Tactics.choose(15,foe,1.52,false)==Move.FEINT)
 Tactics.begin(foe,15,Move.THRUST,game.x,1.3)
 var delayed:float=foe.wind
 Tactics.begin(foe,15,Move.THRUST,game.x,1.3)
 assert(is_equal_approx(delayed-foe.wind,.18))
 foe.read.learn(Tactics.Outcome.HIT,Move.THRUST)
 assert(foe.read.adaptation(Move.FEINT)==0.)
 reset(6,facing)
 for attempt:int in range(2):
  Tactics.begin(foe,6,Move.SIGIL,game.x,1.3)
  game.x+=facing*.9
  for tick:int in range(ceili(2./dt)):
   game.update_enemy(foe,dt)
   if foe.clock>=Game.CLAW_END: break
 assert(is_equal_approx(foe.read.retreats,.64))
 for tick:int in range(ceili(.4/dt)):
  foe.read.observe(game.x-foe.x,0.,facing*3.*dt,dt)
 Tactics.begin(foe,6,Move.SIGIL,game.x,1.3)
 var mark:float=foe.mark
 assert((mark-game.x)*facing>.2 and absf(mark-foe.x)<=Tactics.reach(Move.SIGIL,6))
 game.x-=facing*.7
 game.update_enemy(foe,dt)
 assert(foe.mark==mark)
 game.strike(foe,foe.hp)
 game.update_enemy(foe,foe.fade+.01)
 assert(foe.read.retreats==0. and foe.read.last_denied==-1)

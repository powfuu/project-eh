extends SceneTree

const Game=preload("res://scripts/game.gd")
const Duel=Game.Duel
var g:=Game.new()
var foe:Dictionary
var dt:float
var cues:Array[StringName]=[]

func _init()->void:
 g.test_mode=true
 var startup:=Game.new()
 startup.hero=3
 startup.select_starting_hero()
 assert(startup.hero==0 and startup.female and startup.night_look[0]==1 and startup.profile.is_empty())
 startup.hero=2
 startup.profile={"look":Game.BASE_LOOK.duplicate(),"label":"Test"}
 startup.select_starting_hero()
 assert(startup.hero==0 and not startup.female and startup.hero_name(0)=="Test")
 startup.free()
 g.combat_sound.connect(func(cue:StringName,_pitch:float)->void: cues.append(cue))
 for hz:int in [30,60,120]:
  dt=1./hz
  for facing:int in [-1,1]:
   locked_movement(facing)
   contact_roll(facing)
   stamina_pressure(facing)
   retreat_recovery(facing)
   for id:int in range(Game.CREATURES.size()):
    duel(id,facing)
    parry_at(.033)
    assert(g.remaining("precision")>0. and g.energy==g.effect(4))
    assert(cues.count(&"perfect")==1 and cues.count(&"warn")==1)
    assert(foe.clock==0. and foe.opened>0. and g.life==g.max_life)
    g.request_attack(true)
    assert(g.remaining("buffer")>0.)
    tick(hz*2)
    assert(g.duel.cut==Duel.Cut.ECLIPSE and g.energy<=g.effect(4))
    assert(foe.hp==maxi(0,foe.max-12))
    assert(g.hits==(1 if foe.max<=9 else 2))
   for hero:int in range(Game.FORMS.size()):
    g.hero=hero
    routes(facing)
  responses()
  defenses()
  weapons()
  charged_attack(hz)
  print("PASS Duelo, %d Hz"%hz)
 g.free()
 quit()

func duel(id:int=15,facing:int=-1)->void:
 g.spawn()
 g.x=-13.-facing*.8
 g.side=facing
 g.foes.clear()
 g.add_minion(int(id/3),0,g.x+facing*1.6)
 foe=g.foes[0]
 foe.form=id%3
 foe.side=-facing
 foe.arrival=0.
 foe.cool=0.
 cues.clear()

func tick(count:int=1)->void:
 for i:int in range(count): g._physics_process(dt)

func stamina_pressure(facing:int)->void:
 for big:bool in [false,true]:
  duel(15,facing)
  g.stamina=0.
  g.exhausted=true
  var energy:float=g.energy
  g.attack(big)
  assert(g.remaining("attack")>0. and g.energy==energy-g.attack_cost(big))
  assert(g.stamina==0. and g.remaining("stamina_delay")==0.)
  g.update_stamina(dt,false)
  assert(g.stamina>0.)
 duel(15,facing)
 foe.cool=4.
 contact(false)
 assert(g.stamina==Game.STAMINA_MAX and g.stamina_alpha==0.)
 assert(g.remaining("withdrawal")>0.)
 g.timers.attack=0.
 g.moving=-facing
 g.pace=float(g.moving)
 g.gait=1.
 var retreat:float=absf(g.travel_step(dt))
 g.timers.withdrawal=0.
 assert(retreat>0. and retreat<absf(g.travel_step(dt))*.5)
 duel(15,facing)
 g.stamina=0.
 g.exhausted=true
 parry_at(.033)
 assert(g.stamina>=45. and not g.exhausted)
 g.timers.riposte=0.
 var reserve:float=g.stamina
 g.attack(true)
 assert(g.duel.countering() and g.stamina==reserve)

func retreat_recovery(facing:int)->void:
 var first:float=0.
 for attempt:int in range(2):
  duel(15,facing)
  Game.Tactics.begin(foe,15,Game.Tactics.Move.CUT,g.x,Game.creature_gap(foe))
  foe.read.retreats=.4*attempt
  foe.clock=Game.CLAW_END-.001
  var normal:float=foe.recovery
  g.x-=facing*3.
  g.update_enemy(foe,dt)
  assert(not foe.spent and foe.read.retreats>0. and foe.recovery<normal)
  if attempt==0: first=foe.recovery
  else: assert(foe.recovery<first)

func contact_roll(facing:int)->void:
 var player:=Game.new()
 player.test_mode=true
 player.hero=0
 player.female=true
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 look[32]=2
 player.profile={"look":look,"mfu_base":look.duplicate(),"label":"MFU"}
 for slot:int in Game.SLOTS.size(): player.outfit["0/%d"%slot]=3
 player.spawn()
 player.x=-13.
 player.foes.clear()
 var gap:float=Game.body_gap(7)
 player.add_minion(7,0,player.x+facing*gap)
 var blocker:Dictionary=player.foes[0]
 blocker.arrival=0.
 blocker.stun=2.
 player.auto_move=facing
 player.dodge_roll()
 assert(player.remaining("dash")==Game.MFU_ROLL_SECONDS)
 assert(player.stamina==Game.STAMINA_MAX-Game.ROLL_COST)
 while player.remaining("dash")>0.: player._physics_process(dt)
 assert((player.x-blocker.x)*facing>=gap-.00001)
 player.free()

func locked_movement(facing:int)->void:
 duel(15,facing)
 g.toggle_target()
 foe.stun=2.
 g.auto_move=-facing
 Input.action_press(Game.TOGGLE_GAIT)
 tick(ceili(.2/dt))
 var before:float=g.x
 tick()
 assert(is_same(g.focus_enemy,foe) and g.side==facing)
 assert(is_equal_approx(g.x,before-facing*Game.WALK_SPEED*g.travel_factor()*dt))
 assert(g.run_blend==0. and g.stamina==Game.STAMINA_MAX)
 g.toggle_target()
 tick(ceili(.2/dt))
 assert(g.run_blend==1. and g.stamina<Game.STAMINA_MAX)
 g.toggle_target()
 var stamina:float=g.stamina
 tick()
 assert(g.run_blend==0. and g.stamina==stamina)
 g.auto_move=facing
 tick(ceili(.2/dt))
 assert(g.run_blend==1. and g.stamina<stamina)
 Input.action_release(Game.TOGGLE_GAIT)
 g.auto_move=0

func parry_at(seconds:float)->void:
 # Con menos margen que un paso de física, el contacto podría caer entre dos lecturas.
 var margin:float=maxf(seconds,dt)+.0001
 for i:int in range(200):
  tick()
  if foe.clock>0. and foe.wind*(1.-foe.clock/Game.CLAW_START)<=margin: break
 g.start_parry()
 for i:int in range(30):
  tick()
  if g.life<g.max_life or g.remaining("counter")>0.: return
 assert(false,"El rival no ha llegado al contacto")

func contact(big:bool)->void:
 var previous:int=g.hits
 while g.combo_attack() and Game.Combo.link_at(g.duel.cut)-g.duel.duration+g.remaining("attack")>Game.Combo.BUFFER:
  tick()
 g.request_attack(big)
 for i:int in range(180):
  tick()
  if g.hits==previous+1: return
 assert(false,"El corte no ha conectado")

func routes(facing:int)->void:
 for rank:int in range(Duel.POISE.size()):
  duel(rank*3,facing)
  assert(not Duel.pressure(foe,Duel.POISE[rank]-.5))
  assert(Duel.pressure(foe,.5))
  assert(foe.guard==0. and foe.break_flash>0. and foe.opened>0.)
  Duel.tick(foe,.5)
  assert(foe.break_flash==0.)
 g.ranks[4]=25
 duel(21,facing)
 foe.guard=Duel.POISE[foe.kind]-6.5
 foe.cool=8.
 contact(false)
 assert(g.combo==1 and foe.hp==58)
 contact(false)
 assert(g.combo==2 and foe.hp==55 and foe.brace>0.)
 contact(true)
 assert(g.duel.cut==Duel.Cut.SUNDER and foe.hp==48 and foe.opened>0.)
 assert(foe.guard==0. and foe.clock==0. and cues.count(&"break")==1)
 assert(is_equal_approx(g.energy,g.effect(4)-56.))
 tick(ceili(.54/dt))
 contact(false)
 assert(foe.hp==42 and foe.opened==0.)
 g.ranks[4]=0
 duel(21,facing)
 foe.cool=8.
 contact(false)
 foe.x=g.x+g.side*2.7
 contact(true)
 assert(g.duel.cut==Duel.Cut.LUNGE and g.hits==2 and foe.hp==53)
 duel(21,facing)
 foe.cool=8.
 for i:int in range(3): contact(false)
 assert(g.duel.cut==Duel.Cut.THIRD and foe.hp==51 and foe.opened==0.)
 assert(foe.guard>0. and foe.guard<Duel.POISE[foe.kind] and cues.count(&"break")==0)
 var pressure:float=foe.guard
 tick(ceili(1.3/dt))
 assert(foe.guard<pressure)

func responses()->void:
 duel()
 parry_at(.128)
 assert(g.life==g.max_life and g.remaining("precision")==0. and g.energy==g.effect(4))
 contact(false)
 assert(g.duel.cut==Duel.Cut.REPLY and foe.hp==30)
 contact(false)
 assert(g.combo==2 and foe.hp==27)
 duel()
 parry_at(.2)
 assert(g.life<g.max_life and g.remaining("counter")==0.)
 duel()
 g.target_lock(dt)
 assert(g.focus_enemy.is_empty())
 g.toggle_target()
 assert(is_same(g.focus_enemy,foe))
 g.toggle_target()
 g.side=1
 parry_at(.055)
 assert(g.focus_enemy.is_empty())
 assert(g.life<g.max_life and foe.stun==0.)
 duel()
 foe.cool=4.
 contact(false)
 g.request_parry()
 assert(not g.parrying())
 tick(ceili(.095/dt))
 assert(g.parrying() and g.remaining("attack")==0.)
 duel()
 foe.cool=4.
 contact(false)
 g.perform_action(&"dodge_roll")
 assert(g.remaining("dash")==0.)
 tick(ceili(.095/dt))
 assert(g.remaining("dash")>0. and g.remaining("attack")==0.)
 duel()
 tick()
 foe.clock=Game.CLAW_START-.055
 g.dodge_roll()
 tick(ceili(.09/dt))
 assert(foe.evaded and g.remaining("perfect")>0.)
 assert(g.stamina>=Game.STAMINA_MAX-Game.ROLL_COST+30.)
 contact(true)
 assert(g.side==1 and g.duel.cut==Duel.Cut.ECLIPSE and foe.hp==27)

func defenses()->void:
 for available:float in [74.,75.,100.]:
  duel()
  g.stamina=available
  g.dodge_roll()
  assert((g.remaining("dash")>0.)==(available>=75.))
  assert(g.stamina==(available-75. if available>=75. else available))
  assert(g.exhausted==(available==75.))
 duel()
 foe.clock=.12
 g.attack(false)
 g.resolve_cut(foe,g.x-foe.x)
 assert(foe.clock==.12 and foe.stun==0. and foe.guard>0.)
 for age:float in [.14,.22,Game.ROLL_SECONDS-.005,Game.ROLL_SECONDS]:
  duel()
  tick()
  g.dodge_roll()
  g.timers.dash=Game.ROLL_SECONDS-age
  g.timers.inv=maxf(0.,Game.ROLL_INVULNERABILITY-age)
  foe.clock=Game.CLAW_START
  g.update_enemy(foe,dt)
  assert(foe.evaded==(age<Game.ROLL_SECONDS) and g.remaining("perfect")==0.)
  assert((g.life<g.max_life)==(age>=Game.ROLL_SECONDS))
 duel()
 foe.cool=4.
 contact(false)
 contact(false)
 tick(ceili(.2/dt))
 g.request_attack(false)
 tick(ceili(.4/dt))
 assert(g.hits==0 and foe.hp==31 and foe.clock>0.)
 assert(foe.wind<=.55 and g.remaining("chain")==0.)
 duel()
 foe.cool=4.
 contact(false)
 g.energy=0.
 g.request_attack(true)
 tick(ceili(.46/dt))
 assert(g.combo==1 and g.remaining("attack")==0. and foe.hp==34)
 duel()
 parry_at(.033)
 g.request_attack(true)
 g.next_rival()
 tick(ceili(.6/dt))
 assert(g.duel.target.is_empty() and g.remaining("attack")==0.)
 duel()
 parry_at(.033)
 contact(true)
 assert(foe.echo>0.)
 g.panel="pause"
 tick(80)
 assert(foe.hp==27)
 g.panel=""
 tick(ceili(.57/dt))
 assert(foe.hp==24 and foe.echo==0.)

func weapons()->void:
 g.hero=0
 g.profile={"look":Game.BASE_LOOK.duplicate()}
 assert(Duel.STYLE.size()==Game.ARMS.size())
 for arm:int in range(Game.ARMS.size()):
  g.profile.look[Game.INITIAL_WEAPON_INDEX]=arm
  for heavy:bool in [false,true]:
   duel(21)
   foe.cool=2.
   contact(heavy)
   assert(g.duel.weapon==arm and g.duel.connected)
   var fired:bool=arm in [5,6,10,11] or (arm==8 and not heavy)
   assert(g.duel.ranged==fired and g.duel.released==fired)
   var hp:int=foe.hp
   tick(ceili(1./dt))
   assert(foe.hp==hp and cues.count(&"shot")==int(fired))
  if arm==7:
   duel()
   g.start_parry()
   assert(g.energy==g.effect(4))
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=5
 duel()
 foe.x=-15.82
 g.add_minion(3,0,-14.35)
 var nearer:Dictionary=g.foes[1]
 nearer.arrival=0.
 contact(false)
 assert(foe.hp==foe.max and nearer.hp==nearer.max-2)
 duel()
 g.side=1
 g.attack(false)
 tick(ceili(.74/dt))
 assert(g.duel.released and not g.duel.connected and foe.hp==foe.max)
 g.profile={}

func charged_attack(hz:int)->void:
 if not InputMap.has_action(&"heavy_attack"): InputMap.add_action(&"heavy_attack")
 g.profile={"look":Game.BASE_LOOK.duplicate()}
 for direction:int in [-1,1]:
  duel(21)
  foe.cool=5.
  var origin:float=g.x
  g.auto_move=direction
  Input.action_press(&"heavy_attack")
  g.request_attack(true)
  tick(hz/2)
  assert(g.charge_held and g.x==origin and g.moving==0 and g.gait==0.)
  Input.action_release(&"heavy_attack")
  tick()
  assert(not g.charge_held and g.moving==direction)
  g.auto_move=0
 for hold:float in [0.,.4,Game.CHARGE_SECONDS]:
  duel(21)
  foe.cool=5.
  var hp:int=foe.hp
  Input.action_press(&"heavy_attack")
  g.request_attack(true)
  var cost:float=g.energy
  tick(roundi((g.duel.duration*Game.CHARGE_POSE+hold)*hz))
  assert(foe.hp==hp and g.energy==cost)
  assert(g.unit==Game.REFUGE_UNIT)
  assert(absf(g.charge_ratio-minf(1.,hold/Game.CHARGE_SECONDS))<.04)
  if hold==Game.CHARGE_SECONDS:
   tick()
   assert(not g.charge_held and g.charge_ratio==1.)
   tick(hz/2)
   assert(foe.hp==hp-8 and g.hits==1)
  elif hold>0.:
   assert(g.charge_held)
  Input.action_release(&"heavy_attack")
  tick(hz)
  assert(foe.hp==hp-4-roundi(minf(1.,hold/Game.CHARGE_SECONDS)*4.))
  assert(g.hits==1 and not g.charge_held)
 duel()
 Input.action_press(&"heavy_attack")
 g.request_attack(true)
 tick(2)
 g.hurt(1)
 Input.action_release(&"heavy_attack")
 assert(not g.charge_held and g.charge_ratio==0.)
 g.profile={}

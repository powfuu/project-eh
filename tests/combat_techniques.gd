extends SceneTree

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const Magic=T.Magic
const Lands=preload("res://scripts/territories.gd")
enum Trial { HIT, EXIT, PARRY, ROLL, INTERRUPT, CROSS }

var g:=Game.new()
var checks:int=0
var failures:int=0
var spells:int=0
var id:int
var move:int
var hz:int
var side:int
var style:int
var fury:bool
var warden:bool=false
var contact_tick:int

func _init()->void:
 g.test_mode=true
 g.dev_max_life=false
 g.dev_infinite_roll=false
 for rival:int in Game.CREATURES.size():
  repertoire(rival)
 warden=true
 for room:Array in Lands.VAULTS: repertoire(room[4])
 g.free()
 print("Técnicas del bestiario y bóvedas · %d situaciones, %d a distancia o de área, %d fallos"%[checks,spells,failures])
 quit(int(failures>0))

func repertoire(rival:int)->void:
 id=rival
 for attack:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
  move=attack
  for rate:int in [30,60,120]:
   hz=rate
   for direction:int in [-1,1]:
    side=direction
    if id==T.ELDER_WOLF and move==T.Move.SIGIL:
     for art:int in Magic.Art.size():
      for enraged:bool in [false,true]: technique(art,enraged)
    else: technique(-1,false)

func physical()->bool:
 if id==T.HOMUNCULUS: return move in [T.Hunt.BITE,T.Hunt.PIN,T.Hunt.SCISSORS]
 return not T.ranged(move) and move not in [T.Move.QUAKE,T.Move.FROST]

func technique(art:int,enraged:bool)->void:
 style=art
 fury=enraged
 contact_tick=-1
 for mode:Trial in [Trial.HIT,Trial.EXIT,Trial.PARRY,Trial.ROLL,Trial.INTERRUPT,Trial.CROSS]:
  if mode==Trial.CROSS and not physical(): continue
  checks+=1
  if not physical(): spells+=1
  if not trial(mode):
   failures+=1
   push_error("Rival %d, golpe %d, magia %d, furia %s, %d Hz, perfil %d, caso %s"%[id,move,style,fury,hz,side,Trial.keys()[mode]])

func distance_to_target()->float:
 if style>=0: return 5.2
 if physical(): return minf(2.,T.span(move,id))
 if id==T.HOMUNCULUS: return 2.45
 if move==T.Move.FROST: return 1.55
 return 3.74 if T.projectile(move) else 2.15

func trial(mode:Trial)->bool:
 g.spawn()
 g.foes.clear()
 g.add_creature(id,0,-13.,Vector2(-24.,-2.))
 var e:Dictionary=g.foes[0]
 if warden:
  e.warden=true
  e.max=roundi(e.max*1.65)
  e.hp=e.max
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.side=-side
 g.x=e.x+side*distance_to_target()
 g.rival_mind(e,id).rng.seed=234
 if style>=0:
  e.next_spell=style
  if fury: e.hp=e.max/2
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 var deflectable:bool=physical() or (id==T.CROSSBOW and move==T.Move.BOLT)
 if T.direct_strike(id,move,warden)!=physical() or T.can_deflect(id,move,warden)!=deflectable: return false
 if warden and id!=T.ELDER_WOLF and physical():
  if e.wind<.429 or e.wind>.721 or e.active<.049 or e.active>.061: return false
  if not is_equal_approx(e.recovery,e.wind*.56): return false
 if style>=0 and (e.spell!=style or e.fury!=fury): return false
 var dt:float=1./hz
 var changed:bool=false
 var hits:int=0
 for tick:int in 5*hz:
  if not changed and e.bait<=0. and e.clock>.35:
   changed=true
   match mode:
    Trial.CROSS: g.x=e.x-side*1.52
    Trial.EXIT: g.x=-13.+side*10.
    Trial.INTERRUPT:
     Game.Duel.interrupt(e,Game.STUN_TIME)
     for step:int in ceili(.1*hz): g.update_enemy(e,dt)
     return e.clock==0. and g.life==g.max_life and not e.spent and g.fx.is_empty()
  # Aislar el instante del choque. El desplazamiento completo de la
  # rodada y la pulsación real se comprueban en combat_duels y combat_response.
  if tick==contact_tick:
   if mode==Trial.PARRY: g.start_parry(.06)
   elif mode==Trial.ROLL: g.dodge_roll()
  var old:float=e.clock
  var life:int=g.life
  g.update_enemy(e,dt)
  if e.side!=side and e.clock>0. and e.clock<Game.CLAW_END: return false
  if mode==Trial.PARRY and e.spent and deflectable:
   return g.life==g.max_life and e.opened>0. and is_same(g.duel.target,e)
  if mode==Trial.ROLL and e.spent: return g.life==g.max_life and e.evaded and g.remaining("freeze")==0.
  if g.life<life:
   if not is_equal_approx(g.remaining("freeze"),.082 if T.heavy_contact(id,move) else .045): return false
   if mode==Trial.HIT: contact_tick=tick
   hits+=1
   g.timers.inv=0.
  if old<Game.CLAW_END and e.clock>=Game.CLAW_END and physical():
   var left:float=dt-(Game.CLAW_END-old)*e.active/(Game.CLAW_END-Game.CLAW_START)
   var used:float=(e.clock-Game.CLAW_END)*T.recovery_time(id,e)/.26
   if absf(used-left)>.00001: return false
  if e.clock<=0.:
   match mode:
    Trial.HIT: return hits==1 and e.spent
    Trial.EXIT,Trial.CROSS:
     # La siega con dos estelas cubre también la espalda.
     if mode==Trial.CROSS and move==T.Move.REAP and not T.EDGE_REACH.has(id): return changed and hits==1 and e.spent
     return changed and hits==0 and not e.spent and g.fx.is_empty() and g.remaining("freeze")==0.
    Trial.PARRY: return not deflectable and hits==1 and g.remaining("counter")==0.
    _: return false
 return false

extends "res://scripts/homunculus_mind.gd"

# Mente del resto del bestiario. Hereda los sentidos del Homúnculo y su
# retraso de reacción. El carácter sale del concepto de cada criatura y la
# astucia, de su rango: los rivales humildes dudan y perdonan más errores.
# El repertorio, sus límites y la memoria del duelo siguen en Tactics.
const Concept=preload("res://scripts/rival_concept.gd")
const Stalk=Concept.Stalk
const Blood=Concept.Blood
const VEIL_SPELLS:=[Move.SIGIL,Move.BOLT,Move.WAVE]

# Continuaciones por orden de preferencia, según lo que acaba de ver.
const ANTI_AIR:Array[int]=[Move.RISE,Move.SWEEP]
const BEHIND:Array[int]=[Move.REAP,Move.SWEEP,Move.LOW,Move.CUT]
const CLOSERS:Array[int]=[Move.POUNCE,Move.DIVE,Move.THRUST,Move.RUSH]
const AFTER:={
 Outcome.HIT:[Move.SLAM,Move.REAP,Move.THRUST,Move.SWEEP],
 Outcome.ROLL:[Move.REAP,Move.LOW,Move.SWEEP,Move.CUT],
 Outcome.JUMP:[Move.RISE,Move.CUT,Move.SWEEP],
 Outcome.MISS:[Move.LOW,Move.CUT,Move.THRUST,Move.SWEEP]}
const HEAVY:Array[int]=[Move.CRUSH,Move.QUAKE,Move.SLAM,Move.ERUPTION,Move.FROST]
# Remates de quien se sabe condenado.
const FINISHERS:Array[int]=[Move.CRUSH,Move.QUAKE,Move.SLAM,Move.REAP]
# Duración de un compás de quien camina contando y parte en la que avanza.
const BEAT:=.9
const BEAT_STEP:=.46
# Holgura con la que un acechador inmóvil deja ir y venir a la presa.
const SLACK:=.55

var id:int
var concept:Concept
# De 0 en los peones a 1 en los señores.
var skill:float
var reaction:float
var kit:Array[int]=[]
var spells_used:=0
const WOLF_OPENINGS:Array[int]=[Move.POUNCE,Move.RUSH,Move.CUT,Move.LOW]
var opening:int=NONE

func _init(creature:int,grade:float)->void:
 super()
 id=creature
 concept=Concept.of(id)
 skill=grade
 reaction=lerpf(.27,REACTION,skill)
 kit.assign([Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id])
 standing_range=0.
 for move:int in kit:
  if move!=Move.FEINT and not Tactics.ranged(move) and not Tactics.closing(move):
   standing_range=maxf(standing_range,Tactics.span(move,id))
 if id==Tactics.ELDER_WOLF: opening=WOLF_OPENINGS.pick_random()

func longest_chain(e:Dictionary)->int:
 if id==Tactics.SPINNER: return 5
 return 2+int(id in Tactics.CHAINS or (wounded(e) and (e.get("warden",false) or skill>.6 or concept.blood==Blood.FRENZY)))

func judge(e:Dictionary)->void:
 if judged: return
 judged=true
 var read:Tactics.Read=e.read
 if e.evaded: outcome=Outcome.ROLL
 elif e.spent: outcome=Outcome.HIT
 elif read.jumped: outcome=Outcome.JUMP
 else: outcome=Outcome.MISS
 chain+=1
 if id==Tactics.SPINNER:
  if chain<longest_chain(e) and not read.crossed and not read.dodge_cross and not Tactics.ranged(e.move):
   linking=true
   patience=0.
  else:
   rest(e)
  return
 if prepare_series(e,id):
  # El enlace conserva la recuperación entera. Se mide al volver a apoyar.
  linking=true
  patience=0.
  return
 if e.get("warden",false) and wounded(e) and chain==2 and outcome==Outcome.HIT and not read.crossed:
  linking=true
  return
 var odds:float=concept.temper.w*lerpf(.6,1.15,skill)
 match outcome:
  Outcome.HIT: odds*=.75
  Outcome.ROLL,Outcome.JUMP: odds*=1.35
 if wounded(e): odds+=.24 if concept.blood in [Blood.FRENZY,Blood.DOOM] else .08
 linking=e.move not in HEAVY and not Tactics.ranged(e.move) and chain<longest_chain(e) and rng.randf()<odds
 # Una caída o una cuchillada al vacío deja tiempo para el contragolpe.
 if id==Tactics.SENTINEL and (outcome==Outcome.MISS or e.move==Move.POUNCE): linking=false
 if id==Tactics.GHOUL:
  # Una caída fallida o la descarga dejan una abertura completa.
  linking=chain<(3 if wounded(e) else 2) and e.move not in [Move.WAVE,Move.QUAKE] and (outcome!=Outcome.MISS or e.move==Move.FEINT)
 if id==Tactics.PORTER: linking=false
 if id==Tactics.THIEF and (outcome!=Outcome.HIT or e.move==Move.POUNCE): linking=false
 if id in [Tactics.RODENT,Tactics.WOLF,Tactics.ELDER_WOLF] and (outcome!=Outcome.HIT or e.move in [Move.POUNCE,Move.RUSH]): linking=false
 if read.crossed or read.dodge_cross: linking=false
 # Encadenar recoge antes el arma, nunca más deprisa de lo que pesa.
 if linking: e.recovery=minf(e.recovery,LINK_RECOVERY+.12*Tactics.TEMPO[id].y)
 else: rest(e)

func rest(e:Dictionary)->void:
 linking=false
 branching=false
 chain=0
 patience=rng.randf_range(concept.temper.x,concept.temper.y)*lerpf(1.25,.85,skill)
 if wounded(e): patience*=.5 if concept.blood==Blood.FRENZY else (1. if concept.blood==Blood.WARY else .75)

# El gesto de recogida se ve entero también dentro de una serie.
func pause(cooldown:float)->float:
 if id==Tactics.SPINNER and linking: return 0.
 return cooldown

func within(move:int,far:float)->bool:
 return far<=Tactics.reach(move,id)-.2

func fits(e:Dictionary,move:int,far:float)->bool:
 if move==e.move or move not in kit or not within(move,far): return false
 if id==Tactics.ELDER_WOLF and Tactics.closing(move): return far>Tactics.span(Move.LOW,id)
 if id==Tactics.RODENT and Tactics.closing(move): return far>=POINT_BLANK
 return not Tactics.closing(move) or far>=POINT_BLANK

func pick(e:Dictionary,far:float,wanted:Array)->int:
 for move:int in wanted:
  if fits(e,move,far): return move
 return NONE

# Primero contesta a lo que acaba de ver. Si nada lo obliga, sigue su
# propia serie, que es lo que el jugador puede aprenderse.
func respond(e:Dictionary,far:float)->int:
 if air_seen>=reaction:
  var caught:int=pick(e,far,ANTI_AIR)
  if caught!=NONE: return caught
 if e.read.rear>0.: return pick(e,far,BEHIND)
 if concept.blood==Blood.DOOM and wounded(e):
  var last:int=pick(e,far,FINISHERS)
  if last!=NONE: return last
 if id==Tactics.GHOUL:
  if outcome==Outcome.JUMP: return pick(e,far,ANTI_AIR)
  if (outcome==Outcome.ROLL or chain==2) and within(Move.QUAKE,far): return Move.QUAKE
  if far>=2.65 and Tactics.can_cast(id,e,false) and within(Move.WAVE,far): return Move.WAVE
  if e.move==Move.FEINT and fits(e,Move.LOW,far): return Move.LOW
 if id==27 and e.move==Move.POUNCE:
  # Tras aterrizar, aprovechar el espacio que dejó la presa.
  var reply:int=Move.THRUST if far>1.72 else (Move.SWEEP if far<1.42 else Move.CUT)
  if fits(e,reply,far) and e.step-e.history.get(reply,-4)>2: return reply
 if outcome==Outcome.HIT or outcome==Outcome.MISS:
  var own:int=concept.next.get(e.move,NONE)
  if own!=NONE and fits(e,own,far): return own
 if far>POINT_BLANK and not closing(e.move): return pick(e,far,CLOSERS)
 return pick(e,far,AFTER[outcome])

# Decide si esta abertura merece romper la espera. Cada criatura tiene su
# debilidad: unas no resisten ver una cura y otras no soportan la cercanía.
func provoked(e:Dictionary,far:float,cornered:bool)->bool:
 if e.retort or e.read.rear>0.: return true
 var eager:Vector4=concept.eager
 if heal_seen>=reaction and not answered_heal:
  answered_heal=true
  if rng.randf()<eager.x: return true
 if open_swing and swing_seen>=reaction and answered_swing!=swing:
  answered_swing=swing
  if rng.randf()<minf(.9,lerpf(.32,.86,skill)*eager.y): return true
 if near_seen>(.14 if cornered else DWELL+.12*(1.-skill)):
  near_seen=0.
  return rng.randf()<(.85 if cornered else lerpf(.4,.7,skill)*eager.w)
 return false

func select(e:Dictionary,far:float,healing:bool,airborne:bool,drift:float,cornered:bool)->int:
 if id==Tactics.SPINNER and not e.retort:
  if linking:
   linking=false
   var cut:int=Move.LOW if chain in [1,3] else (Move.SWEEP if chain==2 else Move.REAP)
   if airborne: cut=Move.RISE
   if not e.read.crossed and not e.read.dodge_cross and e.read.rear<=0. and within(cut,far): return cut
   rest(e)
   return NONE
  if patience>0.: return NONE
  if far<=Tactics.reach(Move.THRUST,id): return Move.RISE if airborne and within(Move.RISE,far) else Move.THRUST
  if far>3.6 and Tactics.can_cast(id,e,healing) and e.volley==0 and within(Move.SIGIL,far): return Move.SIGIL
  return NONE
 if e.retort:
  branching=false
  linking=false
  chain=0
  return Tactics.choose(id,e,far,healing,airborne,drift,cornered)
 if branching:
  var follow:int=second_move(e,id,far,airborne)
  if follow==NONE: rest(e)
  return follow
 if id==Tactics.ORACLE:
  linking=false
  return Tactics.choose(id,e,far,healing,airborne) if far<=Tactics.reach(Move.SIGIL,id) else NONE
 if id==Tactics.CROSSBOW and far>=2.25:
  linking=false
  return Move.BOLT if far<=Tactics.reach(Move.BOLT,id) else NONE
 if id==Tactics.ELDER_WOLF and e.step==0:
  if airborne and within(Move.RISE,far): return Move.RISE
  # Mantener la intención durante la aproximación, incluso fuera de alcance.
  if far<=Tactics.span(Move.LOW,id):
   if opening==Move.POUNCE: return Move.CUT
   if opening==Move.RUSH: return Move.LOW
  return opening if far<=Tactics.reach(opening,id) else NONE
 if id==Tactics.SENTINEL:
  if air_seen>=reaction and fits(e,Move.RISE,far):
   linking=false
   return Move.RISE
  if heal_seen>=reaction and not answered_heal:
   var answer:=pick(e,far,[Move.RUSH,Move.THRUST,Move.POUNCE])
   if answer!=NONE:
    answered_heal=true
    linking=false
    return answer
 if id==Tactics.ELDER_WOLF and e.move!=Move.SIGIL and far<=Tactics.reach(Move.SIGIL,id):
  var interval:=2 if wounded(e) else 3
  if e.step-e.last_cast>=interval or (healing and e.step>e.last_cast):
   linking=false
   chain=0
   patience=0.
   # A distancia alterna la grieta del hacha con la rotación de conjuros.
   if far>4.75 and not airborne and e.get("spell",-1)!=Tactics.Magic.Art.FAULT:
    e.next_spell=Tactics.Magic.Art.FAULT
    return Move.SIGIL
   if spells_used==15: spells_used=0
   var order:=[0,1,2,3]
   if airborne or healing: order=[2,0,3,1]
   elif far<2.8: order=[1,3,0,2]
   elif absf(drift)>.45: order=[3,2,0,1]
   for style:int in order:
    if (spells_used & (1<<style))==0 and style!=e.get("spell",-1):
     e.next_spell=style
     spells_used|=1<<style
     break
   return Move.SIGIL
 if linking:
  linking=false
  var next:int=respond(e,far)
  if next!=NONE: return next
  rest(e)
  return NONE
 if id==Tactics.RODENT:
  if air_seen>=reaction and fits(e,Move.SWEEP,far): return Move.SWEEP
  if heal_seen>=reaction and not answered_heal:
   var chase:=pick(e,far,[Move.RUSH,Move.POUNCE])
   if chase!=NONE:
    answered_heal=true
    return chase
 if id==Tactics.THIEF:
  if air_seen>=reaction and fits(e,Move.RISE,far): return Move.RISE
  if heal_seen>=reaction and not answered_heal:
   var punish:=pick(e,far,[Move.THRUST,Move.POUNCE])
   if punish!=NONE:
    answered_heal=true
    return punish
 if patience>0.:
  # Una oportunidad por salto. Repetir el sorteo cada paso haría que el
  # rival casi nunca perdonase un salto al aumentar la frecuencia de física.
  if air_seen>=reaction and not answered_air and fits(e,Move.RISE,far):
   answered_air=true
   if rng.randf()<.5*skill*concept.eager.z: return Move.RISE
  if not provoked(e,far,cornered): return NONE
  patience=0.
 if id==Tactics.GRAVEDIGGER and far>=2.65 and Tactics.can_cast(id,e,healing):
  if within(Move.SIGIL,far):
   if within(Move.WAVE,far) and not airborne and e.history.get(Move.WAVE,0)<=e.history.get(Move.SIGIL,0):
    return Move.WAVE
   return Move.SIGIL
 if id==Tactics.GHOUL and not airborne and far>=2.65 and within(Move.WAVE,far):
  if (healing or drift>.4 or wounded(e) or (e.step==0 and far>=3.65)) and Tactics.can_cast(id,e,healing): return Move.WAVE
 if Tactics.is_wolf(id) and far>Tactics.reach(Move.RUSH,id) and within(Move.POUNCE,far): return Move.POUNCE
 # La campana alterna conjuros. A quemarropa sólo cabe el sello.
 if id==Tactics.WIDOW and e.volley<VEIL_SPELLS.size():
  var spell:int=NONE
  for move:int in VEIL_SPELLS:
   if far>Tactics.reach(move,id) or (Tactics.projectile(move) and far<2.25): continue
   if spell==NONE or e.history.get(move,0)<e.history.get(spell,0): spell=move
  if spell!=NONE: return spell
 var choice:=Tactics.choose(id,e,far,healing,airborne,drift,cornered)
 # Si ya tiene el tobillo al alcance, no iniciar una carrera sin recorrido.
 if id==Tactics.RODENT and far<POINT_BLANK and Tactics.closing(choice):
  if airborne: return Move.SWEEP
  var close:int=Move.CUT
  for bite:int in [Move.LOW,Move.SWEEP]:
   if e.history.get(bite,0)<e.history.get(close,0): close=bite
  return close
 if not airborne and far<=standing_range and (choice==NONE or far>Tactics.reach(choice,id)):
  for move:int in kit:
   if move!=Move.FEINT and not Tactics.ranged(move) and not Tactics.closing(move) and far<=Tactics.span(move,id):
    return move
 return choice

# Espera a su manera. Positivo hacia el jugador.
func prowl(e:Dictionary,far:float,approach:float,time:float,cornered:bool)->float:
 if air_seen<=0. and far<=standing_range: return 0.
 var hold:float=maxf(concept.temper.z,approach+.25)
 if charge_seen>=reaction or pain>=2: hold+=.45*skill
 if concept.blood==Blood.WARY and wounded(e): hold+=.45
 if id in [Tactics.THIEF,Tactics.RODENT] and outcome in [Outcome.ROLL,Outcome.MISS,Outcome.JUMP]:
  hold+=.54*smoothstep(0.,.28,patience)
 var clock:float=time+e.base
 var travel:float=far-hold
 match concept.stalk:
  Stalk.PRESS: return maxf(0.,travel)
  Stalk.STILL:
   # Inmóvil dentro de su holgura. Sólo corrige si la presa se le escapa.
   travel=signf(travel)*maxf(0.,absf(travel)-SLACK)
  Stalk.DART: travel-=.42*sin(clock*(2.3+.07*(id%7)))
  Stalk.DRIFT: travel-=.30*sin(clock*(.9+.05*(id%5)))
  Stalk.BEAT:
   if fposmod(clock,BEAT)>BEAT_STEP: travel=0.
  _: travel-=.21*sin(clock*(1.7+.09*(id%7)))
 return maxf(0.,travel) if cornered else travel

func hesitate(e:Dictionary)->void:
 if id==Tactics.SPINNER: return
 if skill<.25 or e.move==Move.FEINT or e.move in HEAVY or Tactics.ranged(e.move): return
 super(e)

# Los rivales de poco rango se lanzan a donde estabas, no a donde vas.
func track(e:Dictionary,far:float,approach:float,dt:float)->void:
 if e.bait>0. or Tactics.ranged(e.move): return
 # Al terminar el amago ya se midió el avance desde el apoyo retrasado.
 if id==Tactics.GRAVEDIGGER and e.move==Move.FEINT: return
 if id in [Tactics.SENTINEL,Tactics.WOLF,Tactics.ELDER_WOLF]:
  if id==Tactics.ELDER_WOLF: approach=Tactics.axe_approach(e.move)
  var limit:=Tactics.strike_shape(id,e.move).w
  var goal:=clampf((e.x-e.origin)*e.side+far+e.read.lead()-approach,e.plant,limit)
  e.lunge=move_toward(e.lunge,goal,dt*3.2)
  return
 if id==Tactics.RODENT:
  # Con rango cero el seguimiento genérico siempre daba cero. Corregir
  # sólo el tramo previo al impulso, sin buscar al jugador en el aire.
  var advanced:float=(e.x-e.origin)*e.side
  var goal:float=clampf(advanced+far-approach,e.plant,Tactics.BITE_SHAPE[e.move].w)
  e.lunge=move_toward(e.lunge,goal,dt*2.36)
  return
 super(e,far,approach,dt*skill)

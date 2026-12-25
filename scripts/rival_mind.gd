extends "res://scripts/homunculus_mind.gd"

# Mente del resto del bestiario. Hereda los sentidos del Homúnculo y su
# retraso de reacción. El carácter depende del estilo de cada criatura y la
# astucia, de su rango: los rivales humildes dudan y perdonan más errores.
# El repertorio, sus límites y la memoria del duelo siguen en Tactics.
const Style=Tactics.Style

# Pausa mínima y máxima entre series, distancia de acecho y ganas de enlazar.
const TEMPER:={
 Style.DUEL:Vector4(.36,.80,2.35,.52),
 Style.HUNT:Vector4(.28,.68,2.60,.62),
 Style.CHARGE:Vector4(.42,.92,3.00,.38),
 Style.HEAVY:Vector4(.50,1.05,2.05,.30),
 Style.CAST:Vector4(.34,.78,3.60,.24),
 Style.HYBRID:Vector4(.34,.76,2.55,.46)}
# Continuaciones por orden de preferencia, según lo que acaba de ver.
const ANTI_AIR:Array[int]=[Move.RISE,Move.SWEEP]
const BEHIND:Array[int]=[Move.REAP,Move.SWEEP,Move.LOW,Move.CUT]
const CLOSERS:Array[int]=[Move.POUNCE,Move.DIVE,Move.THRUST,Move.RUSH]
const AFTER:={
 Outcome.HIT:[Move.SLAM,Move.REAP,Move.THRUST,Move.SWEEP],
 Outcome.ROLL:[Move.REAP,Move.LOW,Move.SWEEP,Move.CUT],
 Outcome.JUMP:[Move.RISE,Move.CUT,Move.SWEEP],
 Outcome.MISS:[Move.LOW,Move.CUT,Move.THRUST,Move.SWEEP]}
const HEAVY:=[Move.SLAM,Move.CRUSH,Move.QUAKE,Move.ERUPTION,Move.FROST]

var id:int
var temper:Vector4
# De 0 en los peones a 1 en los señores.
var skill:float
var reaction:float
var kit:Array[int]=[]

func _init(creature:int,grade:float)->void:
 super()
 id=creature
 skill=grade
 temper=TEMPER[Tactics.STYLE[id]]
 reaction=lerpf(.27,REACTION,skill)
 kit.assign([Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id])

func longest_chain(e:Dictionary)->int:
 return 2+int(id in Tactics.CHAINS or (skill>.6 and wounded(e)))

func judge(e:Dictionary)->void:
 if judged: return
 judged=true
 var read:Tactics.Read=e.read
 if e.evaded: outcome=Outcome.ROLL
 elif e.spent: outcome=Outcome.HIT
 elif read.jumped: outcome=Outcome.JUMP
 else: outcome=Outcome.MISS
 chain+=1
 var odds:float=temper.w*lerpf(.6,1.15,skill)
 match outcome:
  Outcome.HIT: odds*=.75
  Outcome.ROLL,Outcome.JUMP: odds*=1.35
 if wounded(e): odds+=.12
 linking=e.move not in HEAVY and not Tactics.ranged(e.move) and chain<longest_chain(e) and rng.randf()<odds
 # Encadenar recoge antes el arma, nunca más deprisa de lo que pesa.
 if linking: e.recovery=minf(e.recovery,LINK_RECOVERY+.12*Tactics.TEMPO[id].y)
 else: rest(e)

func rest(e:Dictionary)->void:
 linking=false
 chain=0
 patience=rng.randf_range(temper.x,temper.y)*lerpf(1.25,.85,skill)*(.65 if wounded(e) else 1.)

# El gesto de recogida se ve entero también dentro de una serie.
func pause(cooldown:float)->float:
 return cooldown

func within(move:int,far:float)->bool:
 return far<=Tactics.reach(move,id)-.2

func pick(e:Dictionary,far:float,wanted:Array)->int:
 for move:int in wanted:
  if move==e.move or move not in kit or not within(move,far): continue
  if closing(move) and far<POINT_BLANK: continue
  return move
 return NONE

func respond(e:Dictionary,far:float)->int:
 if air_seen>=reaction:
  var caught:int=pick(e,far,ANTI_AIR)
  if caught!=NONE: return caught
 if e.read.rear>0.: return pick(e,far,BEHIND)
 if far>POINT_BLANK and not closing(e.move): return pick(e,far,CLOSERS)
 return pick(e,far,AFTER[outcome])

# Decide si esta abertura merece romper la espera.
func provoked(e:Dictionary,far:float,cornered:bool)->bool:
 if e.retort or e.read.rear>0.: return true
 if heal_seen>=reaction and not answered_heal:
  answered_heal=true
  return true
 if open_swing and swing_seen>=reaction and answered_swing!=swing:
  answered_swing=swing
  if rng.randf()<lerpf(.32,.86,skill): return true
 if near_seen>(.14 if cornered else DWELL+.12*(1.-skill)):
  near_seen=0.
  return rng.randf()<(.85 if cornered else lerpf(.4,.7,skill))
 return false

func select(e:Dictionary,far:float,healing:bool,airborne:bool,drift:float,cornered:bool)->int:
 if e.retort: return Tactics.choose(id,e,far,healing,airborne,drift,cornered)
 if linking:
  linking=false
  var next:int=respond(e,far)
  if next!=NONE: return next
 if patience>0.:
  if air_seen>=reaction and rng.randf()<.5*skill and Move.RISE in kit and e.move!=Move.RISE and within(Move.RISE,far):
   return Move.RISE
  if not provoked(e,far,cornered): return NONE
  patience=0.
 return Tactics.choose(id,e,far,healing,airborne,drift,cornered)

# Mide a la presa sin quedarse quieto. Los colosos nunca ceden terreno y los
# jinetes de carga se abren para tomar impulso.
func prowl(e:Dictionary,far:float,approach:float,time:float,cornered:bool)->float:
 var hold:float=maxf(temper.z,approach+.25)
 if charge_seen>=reaction or pain>=2: hold+=.45*skill
 var travel:float=far-hold-.19*sin(time*(1.7+.09*(id%7))+e.base)
 if cornered or Tactics.STYLE[id]==Style.HEAVY: return maxf(0.,travel)
 return travel

func hesitate(e:Dictionary)->void:
 if skill<.25 or e.move==Move.FEINT or e.move in HEAVY or Tactics.ranged(e.move): return
 super(e)

# Los rivales de poco rango se lanzan a donde estabas, no a donde vas.
func track(e:Dictionary,far:float,approach:float,dt:float)->void:
 if e.bait>0. or Tactics.ranged(e.move): return
 super(e,far,approach,dt*skill)

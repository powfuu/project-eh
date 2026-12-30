extends RefCounted

# Mente del Homúnculo. Mide la distancia, espera un error y enlaza golpes
# según lo que acaba de ver. Sólo conoce posiciones y gestos visibles del
# jugador, y siempre con un retraso de reacción humano.
const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move
const Hunt=Tactics.Hunt

const KIT:Array[int]=[Hunt.BITE,Hunt.PIN,Hunt.RIFT,Hunt.SCISSORS,Hunt.HEART,Hunt.GAZE]
const CLOSE:Array[int]=[Hunt.RIFT,Hunt.BITE,Hunt.SCISSORS]
const REACTION:=.17
# Fuera del alcance de los cortes ligeros, pero dentro del salto.
const MEASURE:=2.65
const WARY_MEASURE:=3.15
const CROWDED:=1.95
const DWELL:=.30
const LINK_RECOVERY:=.31
const LINK_PAUSE:=.09
const POINT_BLANK:=2.05
const PAIN_MEMORY:=1.6
const STALK_PACE:=.62
const PLAN_SECONDS:=1.5
const NONE:=-1

# Por ficha, entrada y dos continuaciones. El apoyo después del contacto
# permite distinguir una respuesta corta de otra que cubre la retirada.
# Los índices 3 y 32 conservan, respectivamente, Hunt y la recarga del virote.
const SERIES:Array[Vector3i]=[
 Vector3i(Move.CUT,Move.LOW,Move.THRUST), # 0
 Vector3i(Move.LOW,Move.CUT,Move.POUNCE), # 1
 Vector3i(Move.THRUST,Move.CUT,Move.FEINT), # 2
 Vector3i(Move.SWEEP,Move.LOW,Move.POUNCE), # 3
 Vector3i(Move.POUNCE,Move.LOW,Move.RUSH), # 4
 Vector3i(Move.DIVE,Move.CUT,Move.BOLT), # 5
 Vector3i(Move.SIGIL,Move.SWEEP,Move.BOLT), # 6
 Vector3i(Move.SWEEP,Move.REAP,Move.THRUST), # 7
 Vector3i(Move.SIGIL,Move.QUAKE,Move.WAVE), # 8
 Vector3i(Move.SWEEP,Move.LOW,Move.RUSH), # 9
 Vector3i(Move.RUSH,Move.SWEEP,Move.WAVE), # 10
 Vector3i(Move.SWEEP,Move.LOW,Move.THRUST), # 11
 Vector3i(Move.POUNCE,Move.SWEEP,Move.WAVE), # 12
 Vector3i(Move.FROST,Move.REAP,Move.BOLT), # 13
 Vector3i(Move.RUSH,Move.REAP,Move.WAVE), # 14
 Vector3i(Move.THRUST,Move.CUT,Move.RUSH), # 15
 Vector3i(Move.DIVE,Move.CUT,Move.THRUST), # 16
 Vector3i(Move.REAP,Move.SLAM,Move.THRUST), # 17
 Vector3i(Move.DIVE,Move.SWEEP,Move.BOLT), # 18
 Vector3i(Move.THRUST,Move.LOW,Move.DIVE), # 19
 Vector3i(Move.SIGIL,Move.SWEEP,Move.WAVE), # 20
 Vector3i(Move.SWEEP,Move.REAP,Move.RUSH), # 21
 Vector3i(Move.ERUPTION,Move.SWEEP,Move.POUNCE), # 22
 Vector3i(Move.THRUST,Move.CUT,Move.DIVE), # 23
 Vector3i(Move.CUT,Move.LOW,Move.THRUST), # 24
 Vector3i(Move.THRUST,Move.SWEEP,Move.SLAM), # 25
 Vector3i(Move.THRUST,Move.CUT,Move.FEINT), # 26
 Vector3i(Move.POUNCE,Move.CUT,Move.THRUST), # 27
 Vector3i(Move.SWEEP,Move.LOW,Move.RUSH), # 28
 Vector3i(Move.SIGIL,Move.LOW,Move.WAVE), # 29
 Vector3i(Move.REAP,Move.CUT,Move.FEINT), # 30
 Vector3i(Move.POUNCE,Move.SWEEP,Move.RUSH), # 31
 Vector3i(Move.BOLT,Move.SLAM,Move.BOLT), # 32
 Vector3i(Move.SWEEP,Move.LOW,Move.RUSH), # 33
 Vector3i(Move.THRUST,Move.CUT,Move.RUSH), # 34
 Vector3i(Move.SIGIL,Move.REAP,Move.WAVE), # 35
 Vector3i(Move.SWEEP,Move.RISE,Move.RUSH), # 36
 Vector3i(Move.RUSH,Move.REAP,Move.WAVE), # 37
 Vector3i(Move.SWEEP,Move.SLAM,Move.THRUST), # 38
 Vector3i(Move.SIGIL,Move.REAP,Move.BOLT), # 39
 Vector3i(Move.POUNCE,Move.LOW,Move.THRUST), # 40
 Vector3i(Move.THRUST,Move.REAP,Move.WAVE), # 41
 Vector3i(Move.RUSH,Move.RISE,Move.POUNCE), # 42
 Vector3i(Move.DIVE,Move.REAP,Move.THRUST), # 43
 Vector3i(Move.SWEEP,Move.SLAM,Move.RUSH), # 44
 Vector3i(Move.CUT,Move.FEINT,Move.THRUST), # 45
 Vector3i(Move.REAP,Move.SWEEP,Move.THRUST), # 46
 Vector3i(Move.REAP,Move.SLAM,Move.RUSH), # 47
 Vector3i(Move.RUSH,Move.SWEEP,Move.THRUST), # 48
 Vector3i(Move.THRUST,Move.SWEEP,Move.DIVE), # 49
 Vector3i(Move.REAP,Move.LOW,Move.RUSH), # 50
 Vector3i(Move.ERUPTION,Move.SWEEP,Move.BOLT), # 51
 Vector3i(Move.THRUST,Move.CUT,Move.DIVE), # 52
 Vector3i(Move.SWEEP,Move.RISE,Move.THRUST), # 53
 Vector3i(Move.THRUST,Move.LOW,Move.RUSH), # 54
 Vector3i(Move.POUNCE,Move.LOW,Move.RUSH), # 55
]

enum Outcome { HIT, ROLL, JUMP, MISS }

static var births:int=0

var rng:=RandomNumberGenerator.new()
var patience:float=0.
var plan:int=NONE
var plan_age:float=0.
var chain:int=0
var linking:bool=false
var branching:bool=false
var outcome:Outcome=Outcome.MISS
var hesitated:bool=false

var last_step:int=0
var judged:bool=false
var last_hp:int=-1
var pain:int=0
var pain_left:float=0.

# Tiempo que lleva a la vista cada gesto del jugador.
var heal_seen:float=0.
var charge_seen:float=0.
var air_seen:float=0.
var swing_seen:float=0.
var near_seen:float=0.
var answered_swing:int=-1
var answered_heal:bool=false
var answered_air:bool=false
var swing:int=-1
var open_swing:bool=false

var standing_range:float=0.

func _init()->void:
 standing_range=maxf(Tactics.span(Hunt.BITE,Tactics.HOMUNCULUS),Tactics.span(Hunt.SCISSORS,Tactics.HOMUNCULUS))
 # Cada aparición pelea distinto y las pruebas siguen siendo reproducibles.
 births+=1
 rng.seed=births*7919

static func wounded(e:Dictionary)->bool:
 return e.hp*2<=e.max

# La abertura de guardia dura mientras un tajo no puede alcanzarle o ya pasó.
func perceive(e:Dictionary,far:float,healing:bool,charging:bool,airborne:bool,swing_id:int,exposed:bool,dt:float)->void:
 if e.step!=last_step:
  last_step=e.step
  judged=false
 if last_hp>e.hp:
  pain+=1
  pain_left=PAIN_MEMORY
 last_hp=e.hp
 pain_left=maxf(0.,pain_left-dt)
 if pain_left<=0.: pain=0
 heal_seen=heal_seen+dt if healing else 0.
 if not healing: answered_heal=false
 charge_seen=charge_seen+dt if charging else 0.
 air_seen=air_seen+dt if airborne else 0.
 if not airborne: answered_air=false
 near_seen=near_seen+dt if far<CROWDED else 0.
 open_swing=exposed
 if swing_id!=swing:
  swing=swing_id
  swing_seen=0.
 swing_seen=swing_seen+dt if exposed else 0.
 if e.clock<=0.:
  patience=maxf(0.,patience-dt)
  # La pausa voluntaria termina al tener blanco. El recobro obligatorio sigue intacto.
  if not airborne and (far<=standing_range or is_equal_approx(far,standing_range)) and e.cool<=0.:
   patience=0.
  plan_age+=dt

# Un desvío o una rotura de postura cortan la serie y lo vuelven cauto.
func disrupt(e:Dictionary)->void:
 linking=false
 branching=false
 chain=0
 plan=NONE
 if e.dazed>0.: patience=.42

# Una sola bifurcación por serie. Una esquiva que cruza al otro lado,
# una interrupción o salir del alcance permiten cortar la presión.
func prepare_series(e:Dictionary,id:int)->bool:
 branching=false
 if chain!=1 or e.read.crossed or e.read.dodge_cross: return false
 if id==Tactics.ELDER_WOLF and wounded(e) and e.move==Move.SIGIL:
  branching=true
  return true
 if e.move!=SERIES[id].x: return false
 if outcome==Outcome.MISS and not Tactics.ranged(e.move): return false
 branching=true
 return true

func second_move(e:Dictionary,id:int,far:float,airborne:bool)->int:
 branching=false
 linking=false
 if e.read.crossed or e.read.rear>0.: return NONE
 var pair:Vector3i=SERIES[id]
 if id==Tactics.HOMUNCULUS:
  if airborne and far<=trigger(Hunt.SCISSORS): return Hunt.SCISSORS
  if far<POINT_BLANK: return Hunt.RIFT
  return Hunt.PIN if far<=trigger(Hunt.PIN) else NONE
 if id==Tactics.CROSSBOW:
  if far>=2.25: return Move.BOLT if far<=Tactics.reach(Move.BOLT,id) else NONE
  return Move.SLAM if far<=Tactics.reach(Move.SLAM,id) else NONE
 if id==Tactics.WIDOW:
  if e.volley>=3: return Move.SWEEP if far<=Tactics.reach(Move.SWEEP,id)-.1 else NONE
  if far<2.25: return NONE
  return Move.BOLT if far<=Tactics.reach(Move.BOLT,id) else NONE
 if airborne and (Move.RISE in Tactics.EXTRA[id] or Tactics.SECONDARY[id]==Move.RISE) and far<=Tactics.reach(Move.RISE,id)-.12:
  return Move.RISE
 if id==Tactics.ELDER_WOLF and e.move==Move.SIGIL:
  # En furia, la trayectoria del conjuro anuncia el siguiente ataque.
  # El remate siempre vuelve a preparar el hacha desde el apoyo en tierra.
  var outer:bool=far>Tactics.span(Move.LOW,id)
  var surge:bool=e.spell in [Tactics.Magic.Art.TIDE,Tactics.Magic.Art.FAULT]
  var finish:int=Move.LOW if surge else Move.RISE
  if outer: finish=Move.POUNCE if surge else Move.RUSH
  return finish if far<=Tactics.reach(finish,id)-.1 else NONE
 var split:float=minf(maxf(POINT_BLANK,Tactics.span(pair.y,id)),Tactics.reach(pair.y,id)-.1)
 if Tactics.projectile(pair.z): split=maxf(2.65,split)
 var move:int=pair.y if far<=split else pair.z
 if far>Tactics.reach(move,id)-.1: return NONE
 if Tactics.ranged(move) and id!=Tactics.ORACLE and not Tactics.can_cast(id,e,false): return NONE
 return move

# Se decide una sola vez, al soltar cada golpe. Una serie recoge pronto el
# brazo. El último golpe deja la recuperación completa para castigarla.
func judge(e:Dictionary)->void:
 if judged: return
 judged=true
 var read:Tactics.Read=e.read
 if e.evaded: outcome=Outcome.ROLL
 elif e.spent: outcome=Outcome.HIT
 elif read.jumped: outcome=Outcome.JUMP
 else: outcome=Outcome.MISS
 chain+=1
 if prepare_series(e,Tactics.HOMUNCULUS):
  linking=true
  patience=0.
  return
 var odds:float=.55
 match outcome:
  Outcome.HIT: odds=.34
  Outcome.ROLL: odds=.8
  Outcome.JUMP: odds=.72
 if wounded(e): odds+=.14
 linking=e.move not in [Hunt.HEART,Hunt.GAZE] and chain<(3 if wounded(e) else 2) and rng.randf()<odds
 if read.crossed or read.dodge_cross: linking=false
 if linking: e.recovery=LINK_RECOVERY
 else: rest(e)

func rest(e:Dictionary)->void:
 linking=false
 branching=false
 chain=0
 plan=NONE
 patience=rng.randf_range(.45,.95)*(.6 if wounded(e) else 1.)

func pause(cooldown:float)->float:
 return minf(cooldown,LINK_PAUSE) if linking else cooldown

func decide(e:Dictionary,far:float,cornered:bool)->int:
 if e.cool>0.: return NONE
 if branching:
  var follow:int=second_move(e,Tactics.HOMUNCULUS,far,air_seen>=REACTION)
  if follow==NONE: rest(e)
  return follow
 if linking:
  linking=false
  var next:int=follow_up(e,far)
  if next!=NONE: return next
  rest(e)
 var answer:int=opportunity(e,far,cornered)
 if answer!=NONE: return answer
 if patience>0.: return NONE
 if plan==Hunt.HEART and far<Tactics.HEART_SAFE: plan=NONE
 if plan==NONE or plan_age>PLAN_SECONDS or (closing(plan) and far<POINT_BLANK): choose_plan(e,far)
 # El primer ataque nace a la vista, salvo que el jugador ya esté huyendo.
 var limit:float=trigger(plan)
 if e.step==0 and e.read.away<=.4: limit=minf(limit,Tactics.OPENING[Tactics.HOMUNCULUS])
 if far<=limit: return plan
 if air_seen<=0. and far<=standing_range: return close_cut(e,far)
 return NONE

# Cada continuación responde a la defensa que acaba de ver.
func follow_up(e:Dictionary,far:float)->int:
 var read:Tactics.Read=e.read
 if air_seen>=REACTION and far<=trigger(Hunt.SCISSORS): return Hunt.SCISSORS
 # Recibe al que rueda a la espalda con los colmillos.
 if read.rear>0. and far<=trigger(Hunt.BITE): return Hunt.BITE
 if far>maxf(POINT_BLANK,trigger(Hunt.BITE)):
  if closing(e.move): return NONE
  return Hunt.PIN if far<=trigger(Hunt.PIN) else NONE
 match outcome:
  # El pulso obliga a decidir si acercarse o escapar tras el impacto.
  Outcome.HIT: return Hunt.HEART if far>=Tactics.HEART_SAFE-.04 else Hunt.BITE
  Outcome.JUMP: return close_cut(e,far,Hunt.SCISSORS)
  Outcome.ROLL: return Hunt.HEART if far>=Tactics.HEART_SAFE and read.rolls>.6 and chain>1 else close_cut(e,far,Hunt.RIFT)
 match e.move:
  Hunt.BITE: return close_cut(e,far,Hunt.RIFT)
  Hunt.RIFT: return close_cut(e,far,Hunt.SCISSORS)
 return close_cut(e,far,Hunt.BITE)

# Golpes de corto recorrido. La memoria del duelo puede vencer a la inercia del gesto.
func close_cut(e:Dictionary,far:float,favored:int=NONE)->int:
 var best:int=Hunt.RIFT
 var highest:float=-INF
 for move:int in CLOSE:
  if far>trigger(move) or (move==Hunt.SCISSORS and far<1.34 and air_seen<REACTION): continue
  var score:float=minf(e.step-e.history.get(move,0),5)*.5+rng.randf()
  score+=clampf(e.read.adaptation(move),-4.,4.)
  if move==favored: score+=1.5
  if move==e.move: score-=3.
  if score>highest:
   highest=score
   best=move
 return best

func opportunity(e:Dictionary,far:float,cornered:bool)->int:
 if heal_seen>=REACTION and not answered_heal:
  answered_heal=true
  pounce_on_error(far)
 # Un tajo al aire se castiga una vez y no siempre.
 if open_swing and swing_seen>=REACTION and answered_swing!=swing:
  answered_swing=swing
  if rng.randf()<(.9 if wounded(e) else .74): pounce_on_error(far)
 if air_seen>=REACTION and far<=trigger(Hunt.SCISSORS) and patience>0. and e.move!=Hunt.SCISSORS:
  return Hunt.SCISSORS
 if charge_seen>=REACTION and cornered and far<=trigger(Hunt.RIFT): return Hunt.RIFT
 # Si invaden su espacio, cede terreno un instante y luego muerde.
 if patience>0. and near_seen>(.12 if cornered else DWELL) and (charge_seen<=0. or cornered):
  near_seen=0.
  if rng.randf()<(.85 if cornered else .6): return close_cut(e,far)
 return NONE

func pounce_on_error(far:float)->void:
 plan=reaching(far)
 plan_age=0.
 patience=0.

static func closing(move:int)->bool:
 return move==Hunt.PIN or move==Hunt.GAZE

# El golpe más corto que cubre la distancia.
static func reaching(far:float)->int:
 if far<=trigger(Hunt.BITE): return Hunt.BITE
 return Hunt.PIN if far<=trigger(Hunt.PIN) else Hunt.GAZE

# Distancia de compromiso. Deja margen para que el blanco dé un paso atrás.
static func trigger(move:int)->float:
 var limit:float=Tactics.reach(move,Tactics.HOMUNCULUS)
 match move:
  Hunt.PIN,Hunt.GAZE: limit-=.3
  Hunt.HEART: limit-=.55
  _: limit-=.2
 return limit

func choose_plan(e:Dictionary,far:float)->void:
 var read:Tactics.Read=e.read
 var guarded:float=maxf(0.,read.parries+read.rolls-.4)
 var highest:float=-INF
 plan_age=0.
 for move:int in KIT:
  var score:float=minf(e.step-e.history.get(move,0),7)*.42+rng.randf()*1.5
  score+=clampf(read.adaptation(move),-4.,4.)
  if move==e.move and e.step>0: score-=3.
  if move==Hunt.HEART and far<Tactics.HEART_SAFE: continue
  if move==Hunt.SCISSORS and far<1.34 and air_seen<REACTION: continue
  if move==Hunt.RIFT and far<1.6: score-=1.4
  if move==Hunt.BITE and far<1.65: score+=1.8
  if closing(move):
   # Reservar el salto y la mirada para media y larga distancia.
   if far<POINT_BLANK: continue
   score+=1.3+2.4*clampf(read.away,0.,1.)
   if move==Hunt.GAZE: score+=2.6 if far>3.2 else -2.4
  else:
   score-=.9*maxf(0.,far-trigger(move))
   match move:
    Hunt.HEART: score+=guarded*6.-(1.2 if pain>0 else 0.)
    Hunt.RIFT: score+=1. if pain>0 else 0.
    Hunt.SCISSORS: score-=2.4 if read.jumps<=.4 else 0.
  if score>highest:
   highest=score
   plan=move

# Positivo hacia el jugador. Acecha en el borde de su alcance sin quedarse quieto.
func spacing(e:Dictionary,far:float,approach:float,time:float,cornered:bool)->float:
 if air_seen<=0. and far<=standing_range: return 0.
 if patience<=0.: return maxf(0.,far-approach)
 var hold:float=WARY_MEASURE if charge_seen>=REACTION or pain>=2 else MEASURE
 var sway:float=.21*sin(time*2.3+e.base)
 var travel:float=far-hold-sway
 return maxf(0.,travel) if cornered else travel

# Al replegarse usa el paso completo. Al medir, camina despacio.
func pace(travel:float)->float:
 return STALK_PACE if patience>0. and absf(travel)<.6 else 1.

# Tras varios desvíos o rodadas retiene el brazo en alto para romper el ritmo.
# El destello y el sonido siguen avisando con la misma antelación.
func hesitate(e:Dictionary)->void:
 var read:Tactics.Read=e.read
 if read.delayed or hesitated or read.rear>0.:
  hesitated=false
  return
 var habit:float=read.parries+read.rolls
 hesitated=habit>.35 and rng.randf()<habit
 if hesitated: e.wind+=rng.randf_range(.14,.30)

# Corrige el impulso durante la carga. Al despegar, la distancia queda fijada.
func track(e:Dictionary,far:float,approach:float,dt:float)->void:
 var advanced:float=(e.x-e.origin)*e.side
 var limit:float=Tactics.strike_shape(e.kind*3+e.form,e.move).w
 var goal:float=clampf(advanced+far+e.read.lead()-approach,0.,limit)
 e.lunge=move_toward(e.lunge,maxf(goal,e.plant),dt*3.2)

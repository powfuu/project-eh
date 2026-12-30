extends RefCounted

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Gait=Game.Gait
const Scythe=preload("res://scripts/rival_scythe.gd")
const Oracle=preload("res://scripts/rival_oracle.gd")
const CryptMotion=preload("res://scripts/crypt_motion.gd")
const Gesture=preload("res://scripts/rival_gesture.gd")
const Footwork=preload("res://scripts/rival_footwork.gd")
const Homunculus=preload("res://scripts/homunculus_motion.gd")
const Smear=preload("res://scripts/homunculus_smear.gd")
const Grip=preload("res://scripts/homunculus_grip.gd")
const Concept=preload("res://scripts/rival_concept.gd")
const Ratero=preload("res://scripts/ratero_motion.gd")
const Repertoire=preload("res://scripts/rival_repertoire.gd")
const Move=Tactics.Move
const FRAMES:=48
# Los fotogramas 23 y 32 son los dos bordes de la ventana activa.
const SWING_START:=15
const CONTACT:=23
const RELEASE:=32
enum State { IDLE, WALK, BRACE, FENCE, BAIT, HIT, STUN, BREAK, ATTACK, ARRIVE, DEFEAT, RECOVER, TROT, RUN, FLY }
const CYCLES:=[State.IDLE,State.WALK,State.TROT,State.RUN,State.FLY]
enum Cel { REST, CROUCH, LOAD, STRIKE, LOW, RECOIL, RETURN, READY }
# Inclinación de reposo, elasticidad de columna, arrastre de capa, altura del hombro.
# Cada terna corresponde a una página del bestiario.
const BODY:Array[Vector4]=[
 Vector4(.04,1.12,.54,.67),Vector4(.06,1.19,.88,.62),Vector4(.025,1.,.84,.71),
 Vector4(.035,1.,.55,.65),Vector4(.052,1.2,.51,.64),Vector4(.03,1.22,1.,.61),
 Vector4(.012,.83,1.,.73),Vector4(.02,.91,1.,.72),Vector4(.017,.87,1.,.7),
 Vector4(.018,.73,.32,.71),Vector4(.024,.68,.39,.69),Vector4(.02,.8,.71,.7),
 Vector4(.04,1.07,.54,.65),Vector4(.028,.71,.29,.68),Vector4(.034,1.11,.63,.66),
 Vector4(.017,.84,1.,.71),Vector4(.038,1.02,1.,.67),Vector4(.026,.85,.82,.7),
 Vector4(.026,1.02,.92,.65),Vector4(.016,1.,1.,.71),Vector4(.02,.86,.93,.73),
 Vector4(.021,.76,1.,.71),Vector4(.041,.91,.72,.67),Vector4(.018,.88,1.,.69),
 Vector4(0.0266,0.8904,0.44,0.69), Vector4(0.0237,0.8248,0.5,0.69), Vector4(0.026,0.8776,0.56,0.69),
 Vector4(0.0328,1.0328,0.62,0.64), Vector4(0.0242,0.836,0.68,0.69), Vector4(0.0252,0.8584,0.74,0.69),
 Vector4(0.0269,0.8968,0.8,0.69), Vector4(0.0324,1.0232,0.86,0.64), Vector4(0.0264,0.8872,0.92,0.69),
 Vector4(0.0245,0.8424,0.98,0.69), Vector4(0.0316,1.0056,0.44,0.69), Vector4(0.0238,0.828,0.5,0.69),
 Vector4(0.0234,0.8184,0.56,0.69), Vector4(0.028,0.924,0.62,0.69), Vector4(0.0227,0.8024,0.68,0.69),
 Vector4(0.0248,0.8504,0.74,0.69), Vector4(0.0318,1.0088,0.8,0.64), Vector4(0.0264,0.8872,0.86,0.69),
 Vector4(0.0275,0.9112,0.92,0.69), Vector4(0.0334,1.0456,0.98,0.64), Vector4(0.0225,0.7976,0.44,0.69),
 Vector4(0.0321,1.0168,0.5,0.69), Vector4(0.0302,0.9736,0.56,0.69), Vector4(0.0258,0.8728,0.62,0.69),
 Vector4(0.028,0.9224,0.68,0.69), Vector4(0.0289,0.9432,0.74,0.69), Vector4(0.0241,0.8328,0.8,0.69),
 Vector4(0.0253,0.8616,0.86,0.69), Vector4(0.0311,0.9944,0.92,0.69), Vector4(0.0283,0.9288,0.98,0.69),
 Vector4(.027,1.,.76,.72), Vector4(.052,1.2,.51,.64)]
# Elevación en milésimas de altura, asimetría del aliento, retraso del brazo
# en poses y giro del hombro en milirradianes. Mismo orden que BODY.
const RESPIRATION:Array[Vector4]=[
 Vector4(17,.42,4,83),Vector4(14,.32,6,31),Vector4(13,.25,6,56),
 Vector4(16,.45,4,87),Vector4(16,.29,5,44),Vector4(14,.33,5,49),
 Vector4(13,.22,7,67),Vector4(14,.29,6,81),Vector4(14,.22,7,46),
 Vector4(18,.32,7,54),Vector4(22,.41,6,61),Vector4(16,.28,7,49),
 Vector4(19,.47,4,91),Vector4(21,.31,7,59),Vector4(18,.44,4,75),
 Vector4(14,.26,6,48),Vector4(13,.28,6,24),Vector4(14,.23,7,32),
 Vector4(17,.39,5,92),Vector4(13,.23,7,71),Vector4(14,.30,6,51),
 Vector4(15,.24,7,53),Vector4(22,.46,5,78),Vector4(14,.21,7,63),
 Vector4(14,0.19,4,35), Vector4(13,0.202,5,42), Vector4(14,0.214,6,49),
 Vector4(15,0.226,7,56), Vector4(16,0.238,8,63), Vector4(17,0.25,4,70),
 Vector4(18,0.262,5,77), Vector4(19,0.274,6,35), Vector4(20,0.286,7,42),
 Vector4(14,0.298,8,49), Vector4(13,0.31,4,56), Vector4(14,0.322,5,63),
 Vector4(15,0.334,6,70), Vector4(16,0.346,7,77), Vector4(17,0.358,8,35),
 Vector4(18,0.37,4,42), Vector4(19,0.382,5,49), Vector4(20,0.394,6,56),
 Vector4(14,0.19,7,63), Vector4(13,0.202,8,70), Vector4(14,0.214,4,77),
 Vector4(15,0.226,5,35), Vector4(16,0.238,6,42), Vector4(17,0.25,7,49),
 Vector4(18,0.262,8,56), Vector4(19,0.274,4,63), Vector4(20,0.286,5,70),
 Vector4(14,0.298,6,77), Vector4(13,0.31,7,35), Vector4(14,0.322,8,42),
 Vector4(17,.28,5,72), Vector4(16,.29,5,44)]

# Columna (radianes), flexión de cadera (fracción de altura), giro del brazo,
# desplazamiento de la pelvis. Orden de Tactics.Move.
const PREP:Array[Vector4]=[
 Vector4(-.1,.035,-.16,-.042),Vector4(.12,.081,-.07,-.04),Vector4(-.06,.051,-.13,-.072),
 Vector4(.08,.095,-.17,-.05),Vector4(-.15,.048,-.19,-.061),Vector4(-.17,.017,-.12,-.05),
 Vector4(-.084,-.014,-.15,-.019),Vector4(.065,.065,.09,-.048),Vector4(-.13,.074,-.15,-.05),
 Vector4(-.16,-.009,-.14,-.037),Vector4(-.14,.051,-.16,-.055),Vector4(.13,.079,-.04,-.085),
 Vector4(.15,.097,.14,-.068),Vector4(.016,.073,.06,-.073),Vector4(-.21,.012,-.19,-.046),
 Vector4(-.07,.086,-.13,-.02),Vector4(-.1,.022,-.16,-.043),Vector4(.05,.074,.08,-.034)]
const STRIKE:Array[Vector4]=[
 Vector4(.058,.024,.1,.036),Vector4(.126,.087,.19,.04),Vector4(.04,.023,-.026,.061),
 Vector4(.074,.05,.083,.05),Vector4(.108,.036,.13,.048),Vector4(.154,.092,.28,.044),
 Vector4(.063,.036,.032,.014),Vector4(.13,.083,.21,.03),Vector4(.112,.042,.16,.036),
 Vector4(.148,.082,.19,.028),Vector4(.037,.058,.075,.03),Vector4(.051,.055,-.05,.062),
 Vector4(-.102,-.012,-.24,.037),Vector4(.12,.073,.19,.042),Vector4(.148,.09,.26,.055),
 Vector4(.12,.096,.2,.018),Vector4(.032,.023,-.06,.033),Vector4(.11,.079,.18,.029)]

# Por movimiento, en el orden de Tactics.Move. Altura de la guardia,
# extensión, alcance de punta y caída del golpe después del contacto.
const ARC:Array[Vector4]=[
 Vector4(.96,1.,0.,.39), Vector4(.78,1.,0.,.97), Vector4(.68,1.,1.,0.),
 Vector4(.9,1.,.62,.24), Vector4(.84,1.,.08,.12), Vector4(1.,1.,0.,1.),
 Vector4(.94,.89,.26,.28), Vector4(.93,.94,0.,.86), Vector4(.99,1.,.52,.62),
 Vector4(1.,.93,0.,.78), Vector4(.89,1.,.15,.54), Vector4(.68,1.,.94,.04),
 Vector4(.24,.95,.32,-.57), Vector4(.68,1.,.41,.84), Vector4(1.,1.,0.,.58),
 Vector4(1.,.98,0.,1.), Vector4(.74,1.,1.,.03), Vector4(.86,.95,.45,.86)]

class Clip:
 var core:=PackedVector4Array()
 var detail:=PackedVector4Array()
 var core_slope:=PackedVector4Array()
 var detail_slope:=PackedVector4Array()

 # Una tangente común a ambos lados de cada clave. La media armónica
 # se anula en los extremos del gesto para no sobrepasar el impacto.
 static func slopes(track:PackedVector4Array,loop:bool)->PackedVector4Array:
  var result:=PackedVector4Array()
  result.resize(FRAMES)
  for i:int in range(0 if loop else 1,FRAMES if loop else FRAMES-1):
   var a:Vector4=track[i]-track[(i+FRAMES-1)%FRAMES]
   var b:Vector4=track[(i+1)%FRAMES]-track[i]
   var tangent:=Vector4.ZERO
   for channel:int in range(4):
    if a[channel]*b[channel]>0.:
     tangent[channel]=2.*a[channel]*b[channel]/(a[channel]+b[channel])
   result[i]=tangent
  return result

# Pistas compartidas de apoyo, arrastre, carga mágica y recorrido lineal.
static func build_phases()->PackedVector4Array:
 var keys:=PackedVector4Array()
 for i:int in range(FRAMES):
  var t:float=float(i)/(FRAMES-1)
  var ease:float=smoothstep(0.,1.,t)
  keys.append(Vector4(ease,smoothstep(0.,1.,t*t*.32+t*.68),lerpf(t,ease,.28),t))
 return keys

static var phases:PackedVector4Array=build_phases()
static var phase_slopes:PackedVector4Array=Clip.slopes(phases,false)

static func phase_at(time:float)->Vector4:
 var at:float=clampf(time,0.,1.)*(FRAMES-1)
 var i:int=mini(int(at),FRAMES-2)
 var t:float=at-i
 var a:Vector4=phase_slopes[i] if i>0 else Vector4(0.,0.,.72,1.)/(FRAMES-1)
 var b:Vector4=phase_slopes[i+1] if i<FRAMES-2 else Vector4(0.,0.,.72,1.)/(FRAMES-1)
 return phases[i].lerp(phases[i+1],smoothstep(0.,1.,t))+a*t*(1.-t)*(1.-t)+b*t*t*(t-1.)

var clips:Dictionary[int,Clip]={}
var frame:=0.
var knife:=Vector4.ZERO
var hunt_move:int=-1
var spinner_chain:int=0
var bat_near:bool=false
var spell_style:=0
var bite_frame:float=0.
var bite_distance:float=0.
var bite_progress:float=0.
var paw_phase:float=0.
var paw_weight:float=0.
var paw_stride:float=0.
var state:=State.IDLE
var cel:=Cel.REST
var body:=Vector4.ZERO
# Cabeza, arrastre del dobladillo, avance del pie delantero y altura de la zancada.
var detail:=Vector4.ZERO
var gait:=0.
var foot_lock:=Vector2.ZERO
var footwork:Footwork
var weight:=0.
var landing:=0.
var fall:=0.
var shock:=0.
# Preparación, extensión, estocada y barrido bajo, en el reloj del ataque.
var stroke:=Vector4.ZERO
# Canales propios de la criatura. Se conservan junto con el gesto al
# interrumpir el ataque o congelar la pose de derrota.
var articulation:=Vector4.ZERO
# Giro del codo, orientación de la palma y apoyo sobre el arma. En el
# Homúnculo, giro del tronco sobre la cadera, avance y descenso.
var balance:Vector3=Vector3.ZERO
# Manos del Homúnculo, la cercana y la del fondo. Pertenecen a su Flow.
var grips:Array[Grip]=[]
var passage:=1.
var intensity:=0.
# Destello del arma que anuncia el contacto, de 0 a 1.
var flare:float=0.
var float_height:=0.
# Aire libre bajo los pies, en alturas de la criatura.
var clearance:float=0.
# Recorrido vivo que se está dibujando. Las poses sueltas no tienen ninguno.
var live:Flow
var step:=Vector4.ZERO
var run:=0.
var wing:=0.
var wing_lag:=0.
var wing_cycle:Vector2=Vector2.ZERO
var opening:float=0.
var air_phase:=0.
# Fase del aliento, arrastre, seguimiento vertical y ajuste de guardia.
var vital:Vector4=Vector4.ZERO
# Recogida en el salto, impacto, defensa y avance del hombro libre.
var effort:Vector4=Vector4.ZERO
var seconds:float=0.

# Descarga del resto del bestiario. Más larga que la del Homúnculo porque
# un filo recorre más arco que una garra en el mismo giro.
const SNAP:=.21
const COILED:=11.7
# La guadaña barre el doble de arco que cualquier otra arma.
const SCYTHE_SNAP:=.29

static func attack_frame(clock:float,wind:float=0.,id:int=-1,move:int=-1,warden:bool=false)->float:
 var timed:bool=Tactics.impact_rhythm(id,warden)
 id=Tactics.model_id(id)
 if id==Tactics.SPINNER and Tactics.direct_strike(id,move,warden):
  # El enlace ya recibe el arma en tensión. Usar toda la preparación
  # para moverla, sin detenerla y volver a dispararla antes del contacto.
  if clock<Game.CLAW_START:
   var phase:float=clock/Game.CLAW_START
   var chamber:float=.50 if wind>=.3 else .36
   if phase<chamber: return 13.*phase/chamber
   return lerpf(13.,float(CONTACT),inverse_lerp(chamber,1.,phase))
  # El revés sigue subiendo durante la recogida y entrega el filo arriba.
  if move==Move.SWEEP and wind<.3:
   if clock<Game.CLAW_END: return lerpf(float(CONTACT),24.5,inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock))
   var follow:float=clampf((clock-Game.CLAW_END)/.26,0.,1.)
   if follow<.8: return lerpf(24.5,30.,follow/.8)
   return lerpf(30.,47.,inverse_lerp(.8,1.,follow))
 # La ventana de daño termina antes que la inercia del arma.
 if timed and id not in [Tactics.HOMUNCULUS,Tactics.PORTER] and Tactics.direct_strike(id,move,warden) and clock>=Game.CLAW_START:
  # En el ascendente del Vigía la punta sigue subiendo al acabar el daño.
  var drag:float=25.5 if id==Tactics.WATCHMAN and move==Move.RISE else 27.
  if clock<Game.CLAW_END: return lerpf(float(CONTACT),drag,inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock))
  return lerpf(drag,47.,clampf((clock-Game.CLAW_END)/.26,0.,1.))
 if id==Tactics.JAILER and clock<Game.CLAW_START:
  # Elevar, sostener y descargar. La carrera conserva el mismo reloj de brazos.
  var phase:float=clock/Game.CLAW_START
  if phase<.6: return 13.*smoothstep(0.,.48,phase)
  return lerpf(13.,float(CONTACT),inverse_lerp(.6,1.,phase))
 if timed and id!=Tactics.HOMUNCULUS and clock<Game.CLAW_START and wind>0. and (id==27 or Tactics.grounded_strike(id,move)):
  # Los filos largos arrancan antes para que el extremo no salte.
  var left:float=wind*(1.-clock/Game.CLAW_START)
  var snap:float=minf(.14,wind*.35)
  # Empezar antes los barridos amplios sin adelantar la clave de impacto.
  if id==Tactics.SOLDIER and move==Move.SLAM: snap=.19
  elif id==Tactics.LANCER and move==Move.SLAM: snap=.205
  elif (id==27 or id==Tactics.ACOLYTE) and move in [Move.RISE,Move.SWEEP]: snap=.18
  elif id==Tactics.THIEF and move==Move.LOW: snap=.178
  elif id==Tactics.WATCHMAN and move==Move.CUT: snap=.155
  snap=minf(snap,.46*wind)
  if left<snap: return lerpf(13.,float(CONTACT),1.-left/snap)
  return 13.*smoothstep(0.,.54,clock/Game.CLAW_START)
 # El Porteador reparte la inercia de la campana a lo largo de toda la carga.
 if id==Tactics.PORTER and clock<Game.CLAW_START: return CONTACT*clock/Game.CLAW_START
 if id==Tactics.HOMUNCULUS:
  if move==Tactics.Hunt.PIN and clock<Game.CLAW_START: return Homunculus.pin_frame(clock,wind,Game.CLAW_START)
  if clock<Game.CLAW_START: return Homunculus.windup_frame(wind*(1.-clock/Game.CLAW_START),wind,move)
  if clock<Game.CLAW_END: return Homunculus.follow_frame(inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock),move)
  return Homunculus.return_frame(clampf((clock-Game.CLAW_END)/.26,0.,1.))
 if Repertoire.has(id):
  if clock<Game.CLAW_START: return Repertoire.windup_frame(id,wind*(1.-clock/Game.CLAW_START),wind)
  if clock<Game.CLAW_END: return Repertoire.follow_frame(inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock))
  return Homunculus.return_frame(clampf((clock-Game.CLAW_END)/.26,0.,1.))
 if clock<Game.CLAW_START:
  # En los avisos largos, armar rápido y conservar la tensión arriba.
  # La pendiente sigue siendo positiva y el contacto cae en la misma clave.
  var t:float=clock/Game.CLAW_START
  var hold:float=clampf((wind-.52)*2.1,0.,1.62)
  var even:float=CONTACT*(t+hold*t*(1.-t)*(1.-2.*t))
  var snap:float=SCYTHE_SNAP if id==7 else SNAP
  if wind<=snap: return even
  # Se arma, aguanta en tensión y lo suelta todo junto. La velocidad de
  # llegada al contacto es la máxima del gesto.
  var left:float=wind*(1.-t)
  if left<=snap: return COILED+(CONTACT-COILED)*pow(1.-left/snap,1.03)
  var load_up:float=(wind-left)/(wind-snap)
  return COILED*(.34*smoothstep(0.,1.,load_up)+.66*load_up)
 if clock<Game.CLAW_END:
  # El peso del arma frena el final del arco en lugar de cortarlo.
  var t:float=inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock)
  return CONTACT+(RELEASE-CONTACT)*(1.-pow(1.-t,1.3))
 return lerpf(RELEASE,FRAMES-1,clampf((clock-Game.CLAW_END)/.26,0.,1.))

# Acercar el pie trasero, plantar el delantero y recuperar la guardia.
# Cada fase mueve una sola bota. Descontar el avance físico de la cadera.
func porter_support(advance:float=-1.)->Vector4:
 var distance:float=stroke.z
 var stride:float=smoothstep(0.,.16,distance)
 var travel:float=advance if advance>=0. else smoothstep(13.,CONTACT,frame)
 var gather:float=smoothstep(4.,11.5,frame)
 var lead:float=smoothstep(11.5,20.5,frame)
 var follow:float=smoothstep(20.5,28.,frame)
 var release:float=smoothstep(32.,43.,frame)
 if footwork!=null:
  # Si el pie trasero sigue en el aire, el delantero debe aguantar la frenada.
  if not footwork.previous_strike and footwork.soles[0].y<0.: footwork.catching=0.
  footwork.entry=smoothstep(0.,4.,frame)
  footwork.gather_phase=gather
  footwork.lead_phase=lead
 var heel:float=distance*(.65*gather+.35*follow-travel)
 # A quemarropa basta un apoyo corto para terminar el paso que traía.
 var plant:float=lerpf(.55,1.,stride)
 var toe:float=distance*(lead-travel)+.071*plant*(lead-release)
 var back_lift:float=absf(sin(PI*(gather+follow)))
 var front_lift:float=absf(sin(PI*(lead+release)))
 return Vector4(heel,-.045*stride*back_lift,toe,-.045*plant*front_lift)

# Pose compartida entre el final del golpe y el primer apoyo de la recuperación.
static func finish(id:int,move:int)->Vector4:
 id=Tactics.model_id(id)
 if Tactics.ranged(move): return Vector4(-.036,.016,.092,-.018)
 if Tactics.charged(move) or move==Move.SLAM: return Vector4(.103,.057,.151,.032)
 if Tactics.closing(move): return Vector4(.093,.037,-.058,.048)
 return STRIKE[move]*.46+Vector4(BODY[id].x,.014,-.068,.011)

# El avance se calcula en física. El movimiento de la pelvis es relativo a los pies.
func bake(id:int,action:State,move:int)->Clip:
 id=Tactics.model_id(id)
 var result:=Clip.new()
 var build:Vector4=BODY[id]
 # El ataque ya devuelve los pies a guardia. Conservar la inercia del torso
 # sin iniciar otro paso durante la pausa entre dos ataques.
 var planted:bool=action==State.RECOVER and Game.rank_for(id) in ["F","C","B",Game.BOSS_RANK]
 for i:int in range(FRAMES):
  var t:float=float(i)/(FRAMES-1)
  var cycle:float=TAU*i/FRAMES
  var wave:float=sin(cycle)
  var b:=Vector4.ZERO
  var d:=Vector4.ZERO
  match action:
   State.IDLE:
    # Inspiración corta y espiración larga. La pelvis inicia el movimiento,
    # el pecho se abre y la mirada compensa el giro antes de que caiga el arma.
    var breath:Vector4=RESPIRATION[id]
    var phase:float=cycle+breath.y*(1.-cos(cycle))
    var lag:float=TAU*breath.z/FRAMES
    var lift:float=-cos(phase)
    var chest:float=-cos(phase-.22)
    var sway:float=sin(cycle-.4)
    b.x=-(build.x+.011)*chest+.009*sway
    b.y=-.001*breath.x*lift
    b.z=.001*breath.w*cos(phase-lag)
    b.w=.013*sway+.006*chest
    d.x=-.64*b.x*build.y+.033*sin(phase-.46)
    d.y=.041*sin(phase-lag-.68)+.008*sin(2.*cycle-lag)
    if id in [1,4,5,8,16,17]:
     # Mantener el peso entre los apoyos y compensar el giro del pecho.
     b.x*=.38 if id in [1,4,16] else .55
     b.w=.004*sway+.002*chest
     d.x=-.8*b.x*build.y+.014*sin(phase-.46)
     d.y*=.82 if id in [5,8,16] else .46
   State.WALK,State.TROT,State.RUN:
    b=Gait.hips(id,cycle)
    d=Vector4(-.49*b.x-.028*cos(2.*cycle-.44),-.052+.046*sin(cycle-.9),0.,0.)
    if action!=State.WALK:
     var drive:float=.15 if id in [4,10,14] else .096
     var load:float=sin(2.*cycle-.55)
     var elbow:float=sin(cycle-.36)
     if action==State.TROT:
      b+=Vector4(.46*drive+.017*load,.012*load,-.041-.056*elbow,.011)
      d+=Vector4(-.24*drive,-.051+.019*elbow,0.,0.)
     else:
      b+=Vector4(drive+.031*load,-.01+.022*load,-.063-.125*elbow,.025)
      d+=Vector4(-.57*drive,-.115+.034*elbow,0.,0.)
   State.FLY:
    # La altura se retrasa respecto al empuje. El pecho amortigua la
    # batida mientras la cabeza sigue mirando al objetivo.
    match id:
     5:
      # El carpo describe el tramo rápido antes de que la membrana
      # se tense. Repartir el descenso evita un latigazo de la punta.
      var beat:float=cycle-.28*(1.-cos(cycle))
      var rise:float=cos(cycle-1.04)
      b=Vector4(.127-.061*rise,.014*cos(beat),-.151+.117*sin(cycle-.93),.024*sin(cycle+.32))
      d=Vector4(-.09+.044*rise,-.11+.074*sin(cycle-1.26),cos(beat),.122+.085*rise)
     19:
      # Suspensión con el ala abierta, golpe largo, recogida en dos tiempos.
      var beat:float=cycle-.43*sin(cycle)+.22*(1.-cos(cycle))
      var rise:float=sin(cycle-1.09)
      b=Vector4(.066-.033*rise,.009*cos(beat),-.077+.066*sin(cycle-1.2),.013*sin(cycle-.24))
      d=Vector4(-.041+.029*rise,-.161+.084*sin(cycle-1.44),cos(beat),.071+.058*rise)
     _:
      # El manto ondula desde el broche. La corona viaja casi nivelada.
      b=Vector4(.034+.013*sin(cycle),.005*wave,-.061+.028*cos(cycle-.62),.012*sin(cycle-.5))
      d=Vector4(-.032-.011*wave,-.145+.063*sin(cycle-.8),cos(cycle)+.13*sin(2.*cycle),.055+.049*sin(cycle-.94))
   State.BRACE,State.FENCE:
    var hold:float=smoothstep(.0,.32,t)*(1.-smoothstep(.72,1.,t))
    var flick:float=sin(PI*smoothstep(.32,.68,t)) if action==State.FENCE else 0.
    b=Vector4(-.052+.11*flick,.055,-.16+.31*flick,-.026+.047*flick)*hold
    d=Vector4(.06,-.044,.031,.0)*hold
   State.BAIT:
    var fake:float=sin(PI*t)
    b=Vector4(.17*fake,.054*fake,-.14*wave,.066*wave)
    d=Vector4(-.061*fake,-.05*wave,.066*fake,0.)
   State.HIT:
    var kick:float=(.59+.69*sin(PI*minf(1.,t*2.7)))*(1.-smoothstep(.19,1.,t))
    b=Vector4(-.106,.037,-.102,-.038)*kick
    d=Vector4(-.061*kick,.049*kick,0.,0.)
   State.ARRIVE,State.DEFEAT:
    # La ceniza converge en los pies y sale despedida al caer.
    var forming:bool=action==State.ARRIVE
    var ash:float=1.-t if forming else t
    var drift:float=smoothstep(.0,.68,ash)
    var kick:float=sin(PI*smoothstep(.0,.31,ash))
    b=Vector4(0.,-.16*drift-.041*kick,0.,(-.12*drift-.067*kick) if not forming else 0.)
    d=Vector4(0.,0.,ash*1.5,sin(PI*ash))
   State.STUN,State.BREAK:
    var snap:float=(1.-smoothstep(.032,.23,t))*(.53+.47*sin(PI*minf(1.,t*8.)))
    var drop:float=smoothstep(.07,.31,t)*(1.-smoothstep(.69,1.,t))
    var heave:float=sin((t-.18)*PI*6.)*drop
    var sink:float=1.18 if action==State.BREAK else .91
    b=Vector4(-.191,.025,-.18,-.034)*snap+Vector4(.18,.091,.143,-.016)*drop*sink
    b+=Vector4(.045,.018,.036,.019)*heave
    d=Vector4(.112*drop-.088*snap,.084*snap-.049*heave,-.033*drop,.025*snap)
   State.RECOVER:
    # La pelvis frena primero. La muñeca vuelve más tarde y la tela
    # completa una oscilación mientras el pie toma el siguiente apoyo.
    var heavy:bool=Tactics.charged(move) or move==Move.SLAM
    var catch:float=smoothstep(.0,.82 if heavy else .68,t)
    var shift:float=sin(PI*smoothstep(.04,.91,t))
    var hand:float=smoothstep(.16,1.,t)
    var end:Vector4=finish(id,move)
    b=end.lerp(Vector4(build.x,.012,-.072,.008),catch)
    b.x-=(.08 if heavy else .047)*shift
    b.w-=.022*shift
    b.z=lerpf(end.z,-.072,hand)-.059*sin(PI*hand)
    var step:float=0. if planted else shift
    d=Vector4(-.48*end.x*(1.-catch),.081*sin(TAU*hand),.044*step,.036*step)
   State.ATTACK:
    var load_up:float=smoothstep(.0,9.+id%3,i)
    var swing:float=smoothstep(14.,CONTACT+1.,i)
    var active:float=smoothstep(CONTACT,RELEASE,i)
    var reset:float=smoothstep(RELEASE-1,FRAMES-1,i)
    var push:float=sin(PI*smoothstep(19.,30.,i))
    var cast:bool=Tactics.projectile(move) or Tactics.marked(move)
    # Recoger primero el peso del golpe. Al pasar de la extensión a la
    # guardia el centro de gravedad ya está volviendo sobre los talones.
    var settle:float=smoothstep(26.,36.,i) if cast else smoothstep(28.,39.,i)
    var pull:Vector4=PREP[move]*load_up
    if move==Move.POUNCE or move==Move.DIVE or move==Move.QUAKE:
     pull.y-=.088*sin(PI*smoothstep(6.,22.,i))
    # El empuje nace en el apoyo, cruza el pecho y alcanza el puño al contacto.
    var drive:float=smoothstep(12.,CONTACT-1.,i)
    var reach:float=smoothstep(15.,CONTACT+2.,i)
    b=pull.lerp(STRIKE[move],swing)
    b.w=lerpf(pull.w,STRIKE[move].w,drive)
    b.z=lerpf(pull.z,STRIKE[move].z,reach)
    if move==Move.THRUST and id in [15,21]:
     # Nivelar la punta desde la guardia y extender el codo al final.
     b.z+=.26*smoothstep(7.,18.,i)*(1.-reach)
    b*=1.-settle
    # El apoyo entra antes que la mano. El pecho rebasa la vertical
    # durante el impacto y vuelve al recobrar el pie.
    var coil:float=sin(PI*smoothstep(5.,19.,i))
    b.w+=.048*push-.029*coil
    b.x+=.103*push-.052*coil
    b.y+=.035*coil
    b.y*=.54+.46*sin(PI*smoothstep(20.,34.,i))
    b.z+=(.126 if move!=Move.RISE else -.16)*push
    b.y+=.025*sin(PI*active)
    b.x-=.032*sin(PI*reset)
    d.x=-.48*b.x+.032*sin(cycle*2.)
    d.y=.038*load_up*(1.-swing)-.112*sin(PI*smoothstep(17.,37.,i))+.039*sin(PI*reset)
    d.z=.031*load_up*(1.-settle)
    d.w=.066*sin(PI*smoothstep(10.,CONTACT-1.,i))
    # La pisada del temblor coincide con la onda. En el aplastamiento
    # el pie frena antes y el peso del arma sigue por encima del hombro.
    if move==Move.QUAKE:
     d.w=.128*sin(PI*smoothstep(5.,CONTACT,i))
     b.w-=.033*push
     b.y+=.037*sin(PI*smoothstep(18.,36.,i))
    elif move==Move.CRUSH:
     d.w=.074*sin(PI*smoothstep(7.,19.,i))
     b+=Vector4(-.067,-.033,-.074,.018)*push
    elif move==Move.REAP:
     # La torsión nace en la cadera. La cara sigue al objetivo y
     # el manto cruza el eje después de haber pasado la mano.
     b.w-=.041*sin(PI*smoothstep(2.,18.,i))
     d.y+=.083*sin(TAU*smoothstep(11.,39.,i))
     d.x+=.057*coil
    elif move==Move.BOLT:
     b+=Vector4(-.061,.014,-.082,-.03)*sin(PI*smoothstep(CONTACT,33.,i))
    # El antebrazo y la capa terminan de oscilar después de recoger el pie.
    var recoil:float=sin(TAU*reset)*(1.-reset)
    var heavy:float=1.35 if Tactics.charged(move) or move==Move.SLAM else .85
    b+=Vector4(-.036,.009,-.092,-.023)*recoil*heavy
    if id==20 and not cast:
     # El pontífice se apoya en el báculo y se incorpora antes de
     # recoger las mangas. La túnica sigue cubriendo los tobillos.
     b.y-=minf(.037,STRIKE[move].y*.4)*sin(PI*smoothstep(30.,42.,i))
    d.y+=.053*sin(PI*reset)*heavy
    d.w+=.029*sin(PI*smoothstep(33.,44.,i))
    b+=finish(id,move)*smoothstep(33.,47.,i)
    d.x=lerpf(d.x,-.48*b.x,smoothstep(38.,47.,i))
  # El pulso del agarre continúa durante la pausa del amago y de la guardia.
  if action not in CYCLES:
   d.x+=.014*sin(TAU*t)*sin(PI*t)
   d.y+=.016*sin(TAU*t*1.7)*sin(PI*t)
  b.x*=build.y
  d.y*=build.z
  result.core.append(b)
  result.detail.append(d)
 var loop:bool=action in CYCLES
 result.core_slope=Clip.slopes(result.core,loop)
 result.detail_slope=Clip.slopes(result.detail,loop)
 return result

func sample(id:int,action:State,move:int,at:float)->void:
 id=Tactics.model_id(id)
 live=null
 var key:int=(id*16+action)*32+(move if action in [State.ATTACK,State.RECOVER] else 0)
 if not clips.has(key): clips[key]=bake(id,action,move)
 var clip:Clip=clips[key]
 state=action
 frame=clampf(at,0.,FRAMES-.0001)
 var index:int=int(frame)
 var next:int=(index+1)%FRAMES if action in CYCLES else mini(index+1,FRAMES-1)
 var t:float=frame-index
 var blend:float=t*t*(3.-2.*t)
 var start:float=t*(1.-t)*(1.-t)
 var end:float=t*t*(t-1.)
 body=clip.core[index].lerp(clip.core[next],blend)+clip.core_slope[index]*start+clip.core_slope[next]*end
 detail=clip.detail[index].lerp(clip.detail[next],blend)+clip.detail_slope[index]*start+clip.detail_slope[next]*end

# El tronco gira entero sobre la cadera. La cabeza corrige por su cuenta.
func lean(pose:Vector4)->void:
 balance=Vector3(pose.x,pose.y,pose.z)
 detail.x+=pose.w

func cover(amount:float)->void:
 articulation=Homunculus.GUARD.lerp(Homunculus.BLOCK,amount)
 lean(Homunculus.CROUCH.lerp(Homunculus.HUDDLE,amount))

# Cierra la guardia: el arma sube entre el cuerpo y la presa.
func shield(id:int,amount:float)->void:
 articulation=Repertoire.GUARD[id]+Repertoire.RETREAT[id]*amount
 lean(Repertoire.CROUCH[id]+Vector4(-.05,-.016,.03,.05)*amount)

func locomotion(id:int)->void:
 var at:float=fposmod(gait/TAU,1.)*FRAMES
 var fast:bool=run>.5
 sample(id,State.TROT if fast else State.WALK,0,at)
 if run>0.:
  var core:Vector4=body
  var train:Vector4=detail
  var fraction:float=phase_at(run*2.-(1. if fast else 0.)).x
  sample(id,State.RUN if fast else State.TROT,0,at)
  body=core.lerp(body,fraction)
  detail=train.lerp(detail,fraction)
 # El cambio de ritmo conserva el apoyo y no reinicia la transición.
 state=State.WALK

# Misma antelación para todo el bestiario: aprenderla sirve contra cualquiera.
# El amago y la guardia no destellan, así que un arma apagada miente.
static func warning(e:Dictionary)->float:
 if e.clock<=0. or e.clock>=Game.CLAW_START or e.bait>0. or e.fence>0. or e.dazed>0.: return 0.
 var left:float=e.wind*(1.-e.clock/Game.CLAW_START)
 return smoothstep(-Smear.CUE-.04,-Smear.CUE,-left)*smoothstep(Smear.CUE-.13,Smear.CUE,left)

var tumble:float

func solve(e:Dictionary,id:int,time:float)->void:
 tumble=e.get("tumble",0.) if id==Tactics.GRAVEDIGGER and e.has("tumble") and e.get("hp",1)>0 and e.get("stun",0.)<=0. else 0.
 id=Tactics.model_id(id)
 var move:int=e.move
 # El sello usa la base de apoyo del amago y la piel dirige el hacha.
 spell_style=e.get("spell",0) if id==Tactics.WOLF else 0
 if id==Tactics.WOLF and move==Move.SIGIL: move=Move.FEINT
 knife=Vector4.ZERO
 paw_phase=e.get("paw_phase",0.)
 paw_weight=e.get("paw_weight",0.)
 paw_stride=e.get("paw_stride",0.)
 hunt_move=move
 spinner_chain=e.mind.chain if id==Tactics.SPINNER and e.get("mind")!=null else 0
 bat_near=id==5 and e.get("bat_near",false) and not Tactics.ranged(move)
 var read:Tactics.Read=e.read
 cel=Cel.REST
 swivel.sample(1.,1.)
 pivot=0.
 tuck=0.
 weight=0.
 fall=0.
 landing=0.
 passage=1.
 stroke=Vector4.ZERO
 articulation=Vector4.ZERO
 balance=Vector3.ZERO
 if not grips.is_empty(): grips=[]
 intensity=0.
 flare=warning(e)
 shock=0.
 gait=e.stride
 # El desfase es estable por lugar de aparición. Dos criaturas de la
 # misma especie no respiran ni baten las alas al unísono.
 seconds=time+fposmod(e.get("base",0.)*.379,1.73)
 effort=Vector4.ZERO
 foot_lock=e.get("foot_lock",Vector2.ZERO)
 footwork=null
 run=e.get("run",0.)
 wing=0.
 wing_lag=0.
 opening=0.
 step=Gait.stride(id,run)
 float_height=0.
 # La batida sigue el reloj de juego al retroceder y durante la frenada
 # de un ataque. Interrumpir el avance no congela el ala en pleno vuelo.
 var gliding:bool=id in Gait.GLIDE
 var air_body:=Vector4.ZERO
 var air_detail:=Vector4.ZERO
 var air_frame:=0.
 if gliding:
  air_phase=fposmod(seconds*Gait.HOVER[id]+id*.173,1.)
  air_frame=air_phase*FRAMES
  sample(id,State.FLY,0,air_frame)
  air_body=body
  air_body.x+=.069*run
  air_detail=Vector4(detail.x,detail.y,0.,0.)
  var glide:float=clampf(e.flight/Gait.FLIGHT[id],0.,1.)
  var rest_open:float=.78 if id==5 else .16
  opening=lerpf(rest_open,1.,.29*smoothstep(0.,1.,e.motion)+.71*glide)
  if e.dazed>0.: opening=0.
  elif e.clock>0. and e.bait<=0. and e.fence<=0.:
   var beat_frame:float=attack_frame(e.clock,e.wind,id,move,e.get("warden",false))
   var fold:float=smoothstep(0.,12.,beat_frame)*(1.-smoothstep(26.,47.,beat_frame))
   opening*=1.-.81*fold
  wing_cycle.x=detail.z
  float_height=detail.w*glide
  if id==5:
   # En suspensión la batida sigue sustentando el cuerpo incluso sin avance.
   if e.get("stun",0.)>0.: opening=0.
   float_height=detail.w*opening
  var delay:float=6.0 if id==5 else (6.5 if id==19 else 8.)
  sample(id,State.FLY,0,fposmod(air_frame-delay,FRAMES))
  wing_cycle.y=detail.z
 var rhythm:float=seconds*Gait.BREATH[id]+id*.381966
 var rest_frame:float=fposmod(rhythm,1.)*FRAMES
 sample(id,State.IDLE,move,rest_frame)
 if gliding:
  wing_cycle.x*=1.-body.y*(8. if id==5 else 16.)
  wing_cycle.y*=1.+body.z*3.
  wing=wing_cycle.x*opening
  wing_lag=wing_cycle.y*opening
 var gesture:Vector4=Gait.gesture(id,rhythm/(2.1+.13*(id%5)))
 var phase:float=TAU*fposmod(rhythm,1.)
 phase+=RESPIRATION[id].y*(1.-cos(phase))
 vital=Vector4(-cos(phase),-cos(phase-TAU*RESPIRATION[id].z/FRAMES),read.aim,gesture.z)
 body+=Vector4(gesture.x,gesture.y,gesture.z,.29*gesture.x)
 detail+=Vector4(gesture.w,-.38*gesture.x,0.,0.)
 var rest:Vector4=body
 var cloth:Vector4=detail
 var dazed:bool=e.dazed>0.
 if dazed:
  var total:float=maxf(e.get("exposure",e.dazed),.001)
  var age:float=total-e.dazed
  var t:float=clampf(age/total,0.,1.)
  sample(id,State.BREAK if is_equal_approx(total,Game.Duel.OPEN_TIME) else State.STUN,move,t*(FRAMES-1))
  intensity=1.-smoothstep(.76,1.,t)
  effort.y=intensity
  fall=e.get("interrupted_lift",0.)*(1.-smoothstep(.0,.16,age))
  landing=sin(PI*smoothstep(.14,.43,t))
  if id==Tactics.HOMUNCULUS:
   # Los brazos cuelgan sin fuerza y se mecen hasta que recobra el equilibrio.
   var sway:float=sin(5.1*seconds)
   articulation=Homunculus.GUARD.lerp(Vector4(-7.+4.*sway,-2.+6.*sway,-16.+8.*sway,-4.-5.*sway),intensity)
   lean(Homunculus.CROUCH.lerp(Vector4(.13+.012*sway,-.012,.03,-.02),intensity))
  elif Repertoire.has(id):
   # Se le vencen las rodillas y el cuerpo cuelga hacia delante.
   articulation=Repertoire.GUARD[id]*(1.-intensity)
   lean(Repertoire.CROUCH[id].lerp(Vector4(.10+.014*sin(5.1*seconds),-.01,.024,.02),intensity))
  if t<.162: cel=Cel.RECOIL
  elif t<.85: cel=Cel.CROUCH
  elif t<.95: cel=Cel.RETURN
 elif e.fence>0.:
  sample(id,State.FENCE,move,(1.-e.fence/Tactics.FENCE_DURATION)*(FRAMES-1))
  stroke.x=.34*smoothstep(.0,12.,frame)*(1.-smoothstep(33.,47.,frame))
  effort.z=stroke.x*2.9
  if id==Tactics.SENTINEL:
   var raised:=stroke.x/.34
   articulation=Repertoire.GUARD[id].lerp(Vector4(49,113,99,-12),raised)
   lean(Repertoire.CROUCH[id].lerp(Vector4(-.095,-.038,.053,.08),raised))
   flare=smoothstep(.0,.046,minf(Tactics.FENCE_START-e.fence,e.fence-Tactics.FENCE_END))
  elif id==7: articulation=Vector4(68,173,164,0)*stroke.x
  elif id==Tactics.HOMUNCULUS: cover(stroke.x/.34)
  elif Repertoire.has(id): shield(id,stroke.x/.34)
  if frame>8. and frame<37.: cel=Cel.READY
 elif e.bait>0.:
  sample(id,State.BAIT,move,(1.-e.bait/Tactics.bait_time(id))*(FRAMES-1))
  weight=e.motion
  stroke.x=.43*sin(PI*frame/(FRAMES-1))
  effort.w=sin(TAU*frame/(FRAMES-1))
  if id==7: articulation=Vector4(28,158,109,0)*stroke.x
  elif id>=CryptMotion.Atlas.FIRST and id!=Tactics.SENTINEL: articulation=CryptMotion.feint(id,frame)
  elif Repertoire.has(id):
   var at:float=Homunculus.feint_frame(frame)
   articulation=Repertoire.GUARD[id].lerp(Repertoire.arms(id,Repertoire.PROMISE,at),Repertoire.sham(id))
   lean(Repertoire.CROUCH[id].lerp(Repertoire.trunk(id,Repertoire.PROMISE,at),Repertoire.sham(id)))
  elif id==Tactics.HOMUNCULUS:
   var shown:Homunculus.Track=Homunculus.track(move)
   var at:float=Homunculus.feint_frame(frame)
   articulation=Homunculus.sample(shown.arms,at)
   lean(Homunculus.sample(shown.trunk,at))
  if frame>9. and frame<29.: cel=Cel.READY
 elif e.clock>0.:
  var source_id:int=Game.creature_id(e) if id==Tactics.WOLF else id
  sample(id,State.ATTACK,move,attack_frame(e.clock,e.wind,source_id,move,e.get("warden",false)))
  # El despegue, los apoyos y el cierre usan el mismo reloj que la física.
  if id==Tactics.WOLF:
   var takeoff:=Tactics.lunge_start(e,.22,Game.CLAW_START)
   bite_progress=clampf(inverse_lerp(takeoff,Game.CLAW_START,e.clock),0.,1.)
   bite_distance=e.lunge-e.plant
  if id==Tactics.RODENT:
   var launch:=Tactics.lunge_start(e,.22,Game.CLAW_START)
   var start:float=12. if move==Move.POUNCE else (9. if move==Move.RUSH else 14.)
   bite_frame=frame
   bite_distance=maxf(0.,e.lunge-e.plant)
   bite_progress=smoothstep(launch,Game.CLAW_START,e.clock)
   if e.clock<Game.CLAW_START and Tactics.closing(move):
    if e.clock<launch: bite_frame=start*e.clock/launch
    else: bite_frame=lerpf(start,CONTACT,inverse_lerp(launch,Game.CLAW_START,e.clock))
  # El paso ya frena con la velocidad real. Cortarlo de nuevo con el
  # reloj de la carga hacía que un pie cruzado recorriese la zancada
  # restante en dos poses al empezar los ataques rápidos.
  weight=e.motion
  if move==Move.RUSH: weight*=1.-smoothstep(10.,22.,frame)
  if gliding and move==Move.DIVE:
   weight=maxf(weight,e.climb*(1.-smoothstep(6.,11.,frame)))
  var low:bool=move in [Move.LOW,Move.SLAM,Move.FROST,Move.FEINT,Move.QUAKE,Move.WAVE]
  var cast:bool=Tactics.projectile(move) or Tactics.marked(move)
  # El alzado se lee antes del aviso. La descarga dura una fracción
  # corta de la preparación incluso en los golpes de mayor peso.
  var arc:Vector4=ARC[move]
  if id<CryptMotion.Atlas.FIRST and id not in [3,Tactics.WOLF,5,7]:
   # La siega parte de atrás. El barrido va a media altura y la
   # embestida conserva la punta baja mientras gana terreno.
   match move:
    Move.SWEEP: arc.x=.56
    Move.RUSH: arc.x=.45
    Move.QUAKE: arc.x=.52 if id==10 else (.69 if id!=Oracle.ID else arc.x)
    Move.CRUSH: arc.x=.86
  # Los filos largos necesitan espacio para recorrer el arco sin saltar.
  var sweep:float=10. if id>=24 or id in [1,3,9,10,11,12,14,15,16,17,18,21] else 6.6
  var span:float=clampf(CONTACT*.208/maxf(.001,e.wind),sweep,10.5)
  var windup:float=smoothstep(0.,14.8 if id in [1,17] else 12.5,frame)
  var long_arc:bool=id in [0,2,9,10,11,15,16,19,21,23]
  var swing:float=smoothstep(CONTACT-10.48,CONTACT+2.84,frame) if long_arc else smoothstep(CONTACT-span,CONTACT+2.,frame)
  # El primer rebote acaba en el límite de la ventana activa. Así el
  # cambio al reloj de recuperación ocurre con la muñeca en reposo.
  var rebound:float=.36 if id==17 else (.30 if cast else .22)
  var release:float=lerpf(1.,1.-rebound,smoothstep(26.,RELEASE,frame))
  release*=1.-smoothstep(RELEASE,40.,frame)
  var pull:float=windup*(1.-swing)*arc.x
  var extend:float=swing*release
  var follow:float=smoothstep(19.,26.,frame)*(1.-smoothstep(27.,36.,frame))
  stroke=Vector4(pull,extend*arc.y,extend*arc.z,follow*arc.w)
  if id==Tactics.JAILER:
   # El apoyo mueve la cadera antes de que el peso de la maza venza la muñeca.
   var drive:float=smoothstep(12.,21.,frame)*(1.-smoothstep(29.,45.,frame))
   var load:float=clampf(frame/13.,0.,1.)*(1.-smoothstep(13.,23.,frame))
   var blow:float=smoothstep(13.,23.,frame)*(1.-smoothstep(31.,47.,frame))
   var drag:float=smoothstep(22.,30.,frame)*(1.-smoothstep(30.,45.,frame))
   stroke=Vector4(load,blow,drive,drag)
  if id==27:
   # La pelvis arranca antes que el filo. Flow guarda las cuatro fases
   # para poder salir de la carga incluso si el golpe se interrumpe.
   var coil:float=smoothstep(0.,13.,frame)*(1.-smoothstep(14.,21.,frame))
   var drive:float=smoothstep(13.,21.,frame)*(1.-smoothstep(28.,45.,frame))
   var cut:float=smoothstep(18.,23.,frame)*(1.-smoothstep(31.,45.,frame))
   var trail:float=smoothstep(23.,32.,frame)*(1.-smoothstep(32.,46.,frame))
   stroke=Vector4(coil,cut,drive,trail)
  if id==5 and not cast:
   # El pecho lanza el brazo, la muñeca atraviesa el contacto y luego frena.
   var drive:float=smoothstep(11.,21.,frame)*(1.-smoothstep(27.,43.,frame))
   var lash:float=smoothstep(14.,22.,frame)*(1.-smoothstep(30.,44.,frame))
   var carry:float=smoothstep(19.,31.,frame)*(1.-smoothstep(31.,43.,frame))
   stroke=Vector4(windup*(1.-smoothstep(14.,21.,frame)),lash,drive,carry)
  if id==Tactics.PORTER:
   # Cargar, extender y dejar caer el peso. Conservar estas tres fases
   # en Flow para que el aturdimiento recoja la postura alcanzada.
   var cast_off:float=smoothstep(13.4,23.,frame)
   var settle:float=smoothstep(24.,32.,frame)
   var carry:float=1.-smoothstep(32.,46.,frame)
   var step_length:float=maxf(0.,e.lunge-e.plant)/Game.ENEMY_HEIGHT[e.kind]
   stroke=Vector4(smoothstep(0.,12.8,frame)*(1.-cast_off),
    cast_off*(1.-settle),step_length,settle*carry)
  if move in [Move.DIVE,Move.POUNCE] and id not in [20,22]:
   # Las rodillas se recogen al despegar y se abren antes del contacto.
   var jump:float=clampf((e.clock-.22)/.54,0.,1.)
   effort.x=sin(PI*jump)**2
   if id in [Tactics.THIEF,Tactics.RODENT,Tactics.SENTINEL,Tactics.WOLF]: effort.x=clampf(e.lift/Tactics.strike_shape(Game.creature_id(e) if id==Tactics.WOLF else id,move).z,0.,1.)
   if id==Tactics.HOMUNCULUS: effort.x=e.lift/Tactics.HUNT_SHAPE[move].z
  effort.w=(windup*(1.-swing)-.86*follow)
  if id>=CryptMotion.Atlas.FIRST and id!=Tactics.SENTINEL:
   articulation=CryptMotion.gesture(id,move,frame)
   balance=CryptMotion.balance(id,move,frame)
  elif id==Tactics.HOMUNCULUS:
   var strike:Homunculus.Track=Homunculus.track(move)
   articulation=Homunculus.strike_pose(strike.arms,frame)+Homunculus.strain(frame,seconds)
   lean(Homunculus.strike_pose(strike.trunk,frame))
   # Las fauces se abren con la carga y muerden al descargar.
   var snarl:=Homunculus.snarl(move,frame)
   detail.x+=snarl.x
   effort.w=snarl.y
  elif Repertoire.has(id):
   if id==Tactics.THIEF: knife=Ratero.at(move,frame)-Ratero.REST
   var key:float=bite_frame if id==Tactics.RODENT else frame
   if id==Tactics.RODENT:
    var bite:=Repertoire.track(id,move)
    articulation=Homunculus.strike_pose(bite.arms,key)
    lean(Homunculus.strike_pose(bite.trunk,key))
   else:
    articulation=Repertoire.arms(id,move,key)+Repertoire.strain(id,key,seconds)
    lean(Repertoire.trunk(id,move,key))
  elif id==7:
   articulation=Scythe.swing(move,frame)
   body.x+=articulation.w
   detail.x-=.54*articulation.w
  elif id==Oracle.ID and Oracle.SPELLS.has(move):
   articulation=Oracle.gesture(move,frame)
   var lean:float=.073*stroke.y-.095*stroke.x
   if move==Move.SIGIL: lean=-.14*stroke.y
   body.x+=lean
   body.w+=.044*stroke.y-.032*stroke.x
   detail.x-=.62*lean
   detail.w*=.14
  elif id!=Oracle.ID:
   articulation=Gesture.attack(id,move,frame)
   if id in [6,11,17,19,20,22,23]: balance=Gesture.off_hand(id,move,frame)
  # El reloj del golpe determina el recorrido, incluso durante el hitstop.
  # La mano arranca antes del cambio de dibujo y llega a tiempo al contacto.
  var withdraw:float=28. if cast else 32.
  # El último fotograma de cada tramo debe alcanzar la pose completa.
  var overhead:bool=id==9 and move not in [Move.RISE,Move.RUSH,Move.THRUST,Move.LOW,Move.FEINT]
  if frame<3.:
   cel=Cel.READY if e.step>1 or read.rear>0. else Cel.REST
  elif overhead and frame>=7. and frame<11.:
   # El dibujo con el mango en diagonal une la guardia y el armado alto.
   cel=Cel.RECOIL
   passage=clampf((frame-7.)/3.,0.,1.)
  elif frame<9.:
   cel=Cel.CROUCH if move==Move.RISE else Cel.READY
   passage=clampf((frame-3.)/(3. if overhead else 5.),0.,1.)
  elif frame<SWING_START:
   # Reservar el armado alto para cortes y golpes descendentes.
   var direct:bool=move==Move.RISE or move==Move.RUSH
   if move in [Move.THRUST,Move.LOW,Move.FEINT] and id in [0,1,2,9,15,16,21]:
    direct=true
   cel=Cel.LOAD
   if direct: cel=Cel.CROUCH if move==Move.RISE else Cel.READY
   var start:float=11. if overhead else 9.
   passage=clampf((frame-start)/(SWING_START-1.-start),0.,1.)
  elif overhead and low and frame<20.:
   cel=Cel.STRIKE
   passage=clampf((frame-SWING_START)/(19.-SWING_START),0.,1.)
  elif overhead and low and frame<withdraw:
   cel=Cel.LOW
   passage=clampf((frame-20.)/(CONTACT-20.),0.,1.)
  elif frame<withdraw:
   cel=Cel.LOW if low else Cel.STRIKE
   passage=clampf((frame-SWING_START)/(CONTACT-SWING_START),0.,1.)
  elif frame<39.:
   cel=Cel.READY if id in [3,12,18] else Cel.RETURN
   passage=clampf((frame-withdraw)/(38.-withdraw),0.,1.)
  else:
   cel=Cel.READY
   passage=clampf((frame-39.)/(FRAMES-1.-39.),0.,1.)
  landing=sin(PI*smoothstep(23.,34.,frame))*minf(1.,Tactics.SHAPE[move].z*2.5)
 elif e.brace>0.:
  sample(id,State.BRACE,move,(1.-e.brace/.66)*(FRAMES-1))
  effort.z=smoothstep(.0,12.,frame)*(1.-smoothstep(33.,47.,frame))
  if id==Tactics.HOMUNCULUS: cover(effort.z)
  elif Repertoire.has(id): shield(id,effort.z)
  weight=e.motion
  if frame>8. and frame<38.: cel=Cel.READY
 elif read.settle>0. and e.stun<=0.:
  var t:float=1.-read.settle/read.duration
  sample(id,State.RECOVER,move,t*(FRAMES-1))
  if Repertoire.has(id):
   articulation=Repertoire.GUARD[id]*(1.-.45*Homunculus.exhale(t))
   lean(Repertoire.CROUCH[id]+Repertoire.sigh(id,t))
  elif id==Tactics.HOMUNCULUS:
   var sigh:float=Homunculus.exhale(t)
   articulation=Homunculus.GUARD-Vector4(6.,11.,15.,9.)*sigh
   lean(Homunculus.CROUCH+Vector4(.042,-.004,.016,-.03)*sigh)
   effort.w=.55*sigh
  cel=Cel.READY
  var step_in:float=sin(PI*t)*read.follow
  body+=Vector4(.083,.012,-.047,.048)*step_in
  detail.x-=.056*step_in+.063*read.aim*smoothstep(.0,.46,t)
  weight=smoothstep(.0,.46,t)*e.motion
 else:
  weight=smoothstep(0.,1.,e.motion)
  if weight>0.:
   if gliding:
    state=State.WALK
    frame=air_frame
    body=air_body
    detail=air_detail
   else:
    locomotion(id)
   var retreat:float=maxf(0.,-e.get("drive",1.))
   body.x-=retreat*(.046+Gait.SWAY[id].x*.72)
   body.z-=retreat*.066
   detail.y+=retreat*.103*BODY[id].z
   body+=rest*.28
   detail+=cloth*.37
   body=rest.lerp(body,weight)
   detail=cloth.lerp(detail,weight)
  if Repertoire.ECHO.has(id):
   # Un solo cuerpo, un solo ritmo: la animación común apenas acompaña.
   var echo:float=lerpf(Repertoire.ECHO[id].x,Repertoire.ECHO[id].y,weight)
   body*=echo
   detail=Vector4(detail.x*echo,detail.y,detail.z,detail.w)
  if id==19: float_height+=.033+.02*sin(TAU*rhythm)
  if e.step>0 and e.stun<=0.:
   var guard:float=1.-smoothstep(.0,1.3,-e.cool)
   body+=Vector4(BODY[id].x,.012,-.072,.008)*guard
   detail.x-=.063*read.aim
   if guard>.52 and run<.32: cel=Cel.READY
 if weight>.001 and cel==Cel.READY: cel=Cel.REST
 if e.flash>0.:
  var t:float=clampf(1.-e.flash/.16,0.,1.)
  var saved_body:Vector4=body
  var saved_detail:Vector4=detail
  var active_state:State=state
  var before:float=frame
  sample(id,State.HIT,move,t*(FRAMES-1))
  var direction:float=e.get("hit_side",-e.side)*-e.side
  var force:float=e.get("hit_power",1.)*(.46 if dazed or e.clock>0. else 1.)
  # El destello es inmediato. La sacudida cruza el cuerpo antes de
  # llegar a la muñeca, también cuando el golpe no interrumpe el ataque.
  force*=smoothstep(0.,.29,t)
  body.x*=direction
  body.w*=direction
  body=saved_body+body*force
  detail=saved_detail+detail*force
  shock=1.-smoothstep(.04,.74,t)
  effort.y=maxf(effort.y,shock*force)
  if dazed or e.clock>0.:
   state=active_state
   frame=before
  elif t<.61: cel=Cel.RECOIL

# El atlas y las pistas se comparten. El enlace entre poses guarda sólo el
# último apoyo de cada criatura, incluso si hay dos ejemplares iguales.
class Flow:
 var hunt_move:int=-1
 var spinner_link:int=0
 var spinner_return:float=0.
 var bat_near:bool=false
 var spell_style:int=0
 var bite_progress:float=0.
 var landing:float=0.
 var warden:bool=false
 var maul_space:float=INF
 var maul_contact:=Vector2.INF
 var interrupted_key:float=-1.
 var bite_frame:float=0.
 var bite_distance:float=0.
 var flare:float=0.
 var id:int
 var time:float
 var frame:float
 var state:State
 var cel:Cel
 var drawing:Cel
 var progress:=1.
 # Puntos del dibujo en alturas del personaje. Guardar la trayectoria realmente
 # alcanzada para poder interrumpir una recogida a mitad de camino.
 var registered:=false
 var upper:=Vector4.ZERO
 var feet:=Vector2.ZERO
 var start_upper:=Vector4.ZERO
 var start_feet:=Vector2.ZERO
 var weapon_angle:=0.
 var start_angle:=0.
 var travel:=0.
 var start_travel:=0.
 var wrist_turn:=0.
 var start_turn:=0.
 var span:=.12
 var stroke:=Vector4.ZERO
 var start_stroke:=Vector4.ZERO
 var articulation:=Vector4.ZERO
 var knife:=Vector4.ZERO
 var start_knife:=Vector4.ZERO
 var attack_step:=-1
 var start_articulation:=Vector4.ZERO
 var balance:Vector3=Vector3.ZERO
 var start_balance:Vector3=Vector3.ZERO
 var start_intensity:=0.
 var intensity:=0.
 var gait:=0.
 var foot_lock:=Vector2.ZERO
 var footwork:Footwork
 var altitude:=0.
 var shock:=0.
 var core:=Vector4.ZERO
 var cloth:=Vector4.ZERO
 var weight:=0.
 var velocity:=Vector4.ZERO
 var carry:=Vector4.ZERO
 var cloth_velocity:=Vector4.ZERO
 var cloth_carry:=Vector4.ZERO
 var origin:=Vector4.ZERO
 var fabric:=Vector4.ZERO
 var contact:=0.
 var lift:=0.
 var opening:float=0.
 var watch:Vector3=Vector3.ZERO
 # Tensión con la que el Homúnculo sostiene la guardia, de 0 a 1.
 var alert:float=0.
 var gaze_weight:float=0.
 # Falta de aliento, de 0 a 1.
 var fatigue:float=0.
 var smear:Smear
 var grips:Array[Grip]=[]
 # Punta del arma en la pose dibujada, en alturas de la criatura.
 var edge:=Vector2.ZERO
 var muzzle:=Vector2.ZERO
 var vital:Vector4=Vector4.ZERO
 var effort:Vector4=Vector4.ZERO
 var start_effort:Vector4=Vector4.ZERO
 var rest_guard:=0.
 var seconds:float=0.
 var paw_phase:float=0.
 var paw_weight:float=0.
 var paw_stride:float=0.
 var paw_travel:float=0.
 var paw_time:float=0.
 var paw_mark:=Vector4(INF,INF,INF,INF)
 var paw_adjust:=Vector4.ZERO
 var duration:=.18
 var arm_time:=.18
 var age:=1.
 var heading:=1.
 var turn_origin:=1.
 # Los dos extremos del paño y el bajo conservan inercia entre estados.
 # Cada rival tiene su memoria aunque comparta la malla de dibujo.
 var folds:=Vector3.ZERO
 var folds_rate:=Vector3.ZERO
 var fold:float=0.
 var turn_span:float=.24
 var turn_rate:float=0.
 var claw_return:=0.
 var coil_frame:float=-1.
 var momentum:=0.
 var run:=0.
 var wing:=0.
 var wing_lag:=0.

var drawing:=Cel.REST
var progress:=1.
const Turn=preload("res://scripts/rival_turn.gd")
var swivel:=Turn.new()
var facing:=1.
var pivot:=0.
var tuck:float=0.

# Al invertir el rumbo se recoge el brazo, se carga la rodilla de apoyo
# y se abre el paso hacia el otro lado. El giro se puede deshacer a medias.
const TURN_SECONDS:=Tactics.TURN_SECONDS

func turn_pose(heading:float,fold:float=1.)->void:
 var profile:=live!=null and live.id in [Tactics.HOMUNCULUS,Tactics.THIEF]
 swivel.sample(heading,live.turn_origin if live!=null else 1.,profile)
 var extent:float=absf(heading)
 pivot=1.-smoothstep(0.,1.,extent)
 tuck=0.
 facing=-1. if heading<0. else 1.
 if pivot<=0.: return
 # Durante el cruce del filo no se puede recoger el codo y extenderlo
 # a la vez. Aplazar la flexión hasta que se descargue el peso.
 if fold>0.:
  tuck=fold*(1.-lerpf(extent,Scythe.arc(extent),.44))
  # La recogida de las garras ya devuelve ambos brazos a la guardia.
  if profile and live.claw_return>0.: tuck=0.
  elif profile and live.state==State.ATTACK: tuck*=.75
  stroke*=1.-tuck
  balance*=1.-tuck
 pivot*=1.-.86*smoothstep(.04,.68,stroke.y+.48*stroke.x)
 body+=Vector4(-.088,.042,-.13,-.033)*pivot
 detail+=Vector4(-.048,.062,-.018,.034)*pivot

# Reposo y desplazamiento del Homúnculo. Relajado mientras nadie lo provoca.
# Al ver a la presa se encoge, abre las garras y ya no baja la guardia entre
# un golpe y el siguiente.
func prowl(flow:Flow,e:Dictionary,dt:float)->void:
 var threat:float=1. if e.read.side!=0. or e.step>0 else 0.
 flow.alert=lerpf(flow.alert,threat,1.-exp(-dt*4.2))
 var worn:float=.6 if e.hp<.35*e.max else 0.
 flow.fatigue=lerpf(flow.fatigue,worn,1.-exp(-dt*.8))
 var retreat:float=maxf(0.,-flow.momentum)
 # Acecha erguido. Cuando se lanza a por la presa se inclina sobre el paso
 # y barre los brazos hacia atrás, aunque todavía no haya roto a correr.
 var forward:float=maxf(0.,e.velocity*e.side)
 var chase:float=smoothstep(.72,1.1,forward*flow.momentum/Tactics.TEMPO[Tactics.HOMUNCULUS].x)
 var hunt:float=maxf(run*(1.-retreat),.6*chase)
 articulation+=Homunculus.arms(flow.alert,vital,seconds,gait,weight,hunt,retreat)
 var posture:=Homunculus.trunk(flow.alert,vital,seconds,gait,weight,hunt,retreat)
 var puff:float=Homunculus.pant(seconds)*flow.fatigue
 articulation+=Vector4(2.4,4.6,6.8,4.4)*puff
 lean(posture+Vector4(-.026*puff,0.,-.006*puff,.027*puff))
 effort.w+=.34*flow.fatigue+.3*puff

# El resto del bestiario pone el cuerpo según su concepto: guardia propia al
# ver a la presa, golpe con todo el tronco, suspiro al acabar y jadeo cuando
# la vida se le escapa. Se suma a los canales comunes antes de enlazar poses.
func embody(flow:Flow,e:Dictionary,id:int,dt:float)->void:
 var staged:bool=Repertoire.has(id)
 var concept:Concept=Concept.of(id)
 var threat:float=1. if e.read.side!=0. or e.step>0 else 0.
 flow.alert=lerpf(flow.alert,threat,1.-exp(-dt*4.2))
 var worn:float=.6 if e.hp<.35*e.max else 0.
 flow.fatigue=lerpf(flow.fatigue,1. if state==State.RECOVER else worn,1.-exp(-dt*(2.2 if state==State.RECOVER else .8)))
 var pose:=Vector4.ZERO
 match state:
  State.ATTACK,State.RECOVER:
   # La coreografía propia ya reparte el golpe por todo el cuerpo.
   if staged: return
   pose=concept.strike(e.move,frame,seconds) if state==State.ATTACK else concept.sigh(frame/(FRAMES-1.))
  State.IDLE,State.WALK,State.HIT:
   var chase:float=maxf(run,.6*smoothstep(.72,1.1,e.velocity*e.side*flow.momentum/Tactics.TEMPO[id].x))
   if staged:
    var retreat:float=maxf(0.,-flow.momentum)
    articulation+=Repertoire.poise(id,flow.alert,vital,seconds,weight,chase,retreat)
    lean(Repertoire.carriage(id,flow.alert,vital,seconds,gait,weight,chase,retreat))
    var gasp:float=Homunculus.pant(seconds)*flow.fatigue
    lean(Vector4(balance.x-.022*gasp,balance.y,balance.z-.006*gasp,.02*gasp))
    effort.w+=.26*flow.fatigue+.2*gasp
    return
   pose=concept.guard(flow.alert,vital,seconds,gait,weight,chase)
   var puff:float=Homunculus.pant(seconds)*flow.fatigue
   pose+=Vector4(-.014,-.004,-.018,0.)*puff
   detail.x+=concept.gaze(flow.alert,pose.x,seconds,weight)
   effort.z+=concept.stance.z*flow.alert*(1.-.5*weight)
   effort.w+=.22*flow.fatigue+.18*puff
   body+=pose
   return
  _: return
 body+=pose
 detail.x-=.55*pose.x

# La mano elige un gesto y sus muelles lo alcanzan. Se resuelve al final,
# con el brazo ya colocado, para que los dedos noten cada tirón.
func clutch(flow:Flow,dt:float)->void:
 if flow.grips.is_empty(): flow.grips=[Grip.new(Grip.Hand.NEAR),Grip.new(Grip.Hand.FAR)]
 var strength:float=0.
 for grip:Grip in flow.grips:
  match state:
   State.ATTACK,State.BAIT:
    grip.strike(Homunculus.feint_frame(frame) if state==State.BAIT else frame,seconds)
    strength=1.
   State.STUN,State.BREAK: grip.limp()
   _:
    grip.rest(flow.alert,vital,seconds,weight)
    if state==State.HIT: grip.recoil(effort.y)
  var tilt:float=rad_to_deg(balance.x)
  grip.advance((articulation.z if grip.hand==Grip.Hand.NEAR else articulation.w)+tilt,dt,strength)
 grips=flow.grips

func present(e:Dictionary,id:int,time:float)->void:
 var source_id:int=id
 id=Tactics.model_id(id)
 solve(e,id,time)
 var flow:Flow=e.get("_flow")
 var repeated:bool=flow!=null and flow.id==id and flow.time==time
 # La física ya puede haber cerrado el golpe mientras la pantalla
 # conserva el mismo instante. No consumir la pose que causó el impacto.
 if repeated and state!=flow.state and state in [State.HIT,State.STUN,State.BREAK] and Tactics.impact_rhythm(id,flow.warden):
  last_pose(flow,id,0.)
  cel=flow.cel
  progress=flow.progress
  fall=flow.altitude-e.lift
  float_height=0.
  return
 if flow==null or flow.id!=id or time<flow.time or time-flow.time>.25:
  flow=Flow.new()
  flow.id=id
  flow.warden=e.get("warden",false)
  flow.rest_guard=1. if state==State.IDLE else 0.
  if id==Tactics.HOMUNCULUS and state in [State.IDLE,State.WALK]: flow.gaze_weight=1.
  flow.time=time
  flow.state=state
  flow.cel=cel
  flow.drawing=cel
  flow.heading=e.side
  # Si el giro empezó fuera de cámara, recuperar el apoyo que reserva
  # la simulación en lugar de reaparecer ya en el perfil de salida.
  if id in [Tactics.HOMUNCULUS,Tactics.THIEF] and e.read.pivot_left>0.:
   flow.turn_span=Tactics.Read.turn_duration(id)
   flow.turn_origin=-e.side
   flow.fold=1.
   flow.heading=e.side*(1.-2.*clampf(e.read.pivot_left/flow.turn_span,0.,1.))
  flow.momentum=e.get("drive",0.)
  flow.core=body
  flow.cloth=detail
  flow.vital=vital
  flow.effort=effort
  flow.opening=opening
  flow.wing=wing
  flow.wing_lag=wing_lag
  flow.weight=weight
  flow.gait=gait
  flow.foot_lock=foot_lock
  e["_flow"]=flow
 var dt:float=time-flow.time
 if id in Gait.GLIDE:
  # Interpolar la amplitud, nunca la fase de una batida en curso.
  # La punta sigue al hombro durante el despegue, la frenada y el picado.
  flow.opening=lerpf(flow.opening,opening,1.-exp(-dt*24.))
  wing=lerpf(flow.wing,wing_cycle.x*flow.opening,1.-exp(-dt*32.))
  wing_lag=lerpf(flow.wing_lag,wing_cycle.y*flow.opening,1.-exp(-dt*27.))
 var swordsman:=id in [Tactics.SENTINEL,Tactics.WATCHMAN]
 var changed:bool=flow.state!=state
 if swordsman:
  flow.rest_guard=move_toward(flow.rest_guard,1. if state==State.IDLE else 0.,dt*(3.6 if state==State.IDLE else 8.))
 if swordsman and state==State.ATTACK:
  # Una serie puede saltarse el fotograma de reposo a baja frecuencia.
  if flow.attack_step>=0 and flow.attack_step!=e.step: changed=true
  flow.attack_step=e.step
 var walking:bool=state in [State.WALK,State.IDLE]
 if id==Tactics.SPINNER:
  # Si el objetivo sale del alcance entre dos cortes, la mente cancela
  # la serie de inmediato. El asta todavía tiene que volver a la guardia.
  if spinner_chain>0 or (not walking and state!=State.RECOVER):
   flow.spinner_link=spinner_chain
   flow.spinner_return=1. if spinner_chain>0 else 0.
  elif flow.spinner_return>0.:
   flow.spinner_return=maxf(0.,flow.spinner_return-dt/.21)
 var hit:bool=state in [State.HIT,State.STUN,State.BREAK]
 var to_contact:float=0.
 if state==State.ATTACK and frame<CONTACT:
  to_contact=e.wind*maxf(0.,1.-e.clock/Game.CLAW_START)
 var turning:bool=absf(flow.heading)==1. and flow.heading!=e.side
 var early_turn:bool=turning and to_contact>0. and to_contact+dt>.12
 if changed:
  flow.coil_frame=0. if state==State.ATTACK and flow.fold>0. and absf(flow.heading)<.999 else -1.
 if early_turn and frame<9. and to_contact>.33: flow.coil_frame=frame
 if flow.coil_frame>=0. and frame<CONTACT:
  # Al salir de un giro ya hay impulso. Evitar que la muñeca haga
  # toda la carga desde la cadera en los pocos cuadros que quedan.
  # El aviso del cuerpo y el instante de contacto se conservan.
  var charge:float=(.59 if id==Tactics.WOLF else .5)*(1.-smoothstep(5.,9.,flow.coil_frame))
  var reach:float=1.-charge*smoothstep(flow.coil_frame,flow.coil_frame+4.,frame)*(1.-smoothstep(12.,CONTACT,frame))
  stroke.x*=reach
  articulation*=reach
  balance*=reach
 var drive:float=e.get("drive",0.)
 flow.momentum=lerpf(flow.momentum,drive,1.-exp(-dt/(.042+.084*step.z)))
 # Usar la misma lectura que guía las decisiones del rival. Ante varios
 # desvíos cubre el puño, tras una retirada sigue al blanco con el pecho
 # y si éste suele saltar conserva la mirada algo más alta.
 var read:Tactics.Read=e.read
 var target:=Vector3.ZERO
 if walking and read.side!=0. and e.stun<=0.:
  target=Vector3(read.parries+.31*read.rolls,.64*read.retreats+.36*read.away,read.jumps)
 flow.watch=flow.watch.lerp(target,1.-exp(-dt*9.))
 vital.z=lerpf(flow.vital.z,maxf(vital.z,.33*flow.watch.z),1.-exp(-dt*21.))
 effort.z+=.22*flow.watch.x
 if walking:
  var caution:float=flow.watch.x
  var pursuit:float=flow.watch.y
  if Tactics.STYLE[id]==Tactics.Style.HEAVY: pursuit*=.61
  body+=Vector4(.046,.014,-.062,.026)*pursuit+Vector4(-.039,.016,-.081,-.024)*caution
  detail.x+=.028*caution-.032*pursuit
  # El torso continúa unos centímetros al frenar. La suela no se desplaza.
  var brake:float=flow.momentum-drive
  var load:float=brake*brake
  body+=Vector4(.083*brake,.054*load,-.106*brake,.063*brake)
  detail+=Vector4(-.052*brake,-.092*brake*BODY[id].z,0.,0.)
  if id==Tactics.HOMUNCULUS:
   prowl(flow,e,dt)
 elif id==Tactics.HOMUNCULUS and state==State.HIT:
  # El golpe le sacude los brazos sin hacerle perder la guardia.
  prowl(flow,e,dt)
  var jolt:float=effort.y
  articulation+=Vector4(12.,21.,29.,24.)*jolt
  balance+=Vector3(-.05,-.012,.006)*jolt
 elif state in [State.ATTACK,State.RECOVER,State.BAIT]: flow.alert=1.
 if id!=Tactics.HOMUNCULUS: embody(flow,e,id,dt)
 if id==Tactics.HOMUNCULUS and state==State.RECOVER: flow.fatigue=lerpf(flow.fatigue,1.,1.-exp(-dt*4.))
 # Si el jugador cruza detrás tras el impacto, el combate adelanta el
 # reloj a la recogida. Enlazar el brazo desde la postura que alcanzó.
 var releasing:bool=state==State.ATTACK and flow.frame<CONTACT and frame>=CONTACT and frame<RELEASE
 var turn_after_hit:bool=state==State.ATTACK and e.read.crossed and (frame>=RELEASE or (Tactics.impact_rhythm(id,e.get("warden",false)) and e.clock>=Game.CLAW_END))
 var retract:bool=turn_after_hit and flow.state==State.ATTACK and flow.frame<RELEASE and frame-flow.frame>2.
 if retract or (changed and not (walking and flow.state in [State.WALK,State.IDLE])):
  flow.duration=.13+step.z*.11
  if retract: flow.duration=.21
  elif hit: flow.duration=.105 if state==State.HIT else .14
  elif state==State.RECOVER and flow.state==State.ATTACK: flow.duration=.052
  elif state==State.ATTACK: flow.duration=minf(flow.duration,e.wind*.22)
  if swordsman and not hit and not retract:
   if state==State.ATTACK: flow.duration=minf(.19,e.wind*.44)
   elif state==State.RECOVER: flow.duration=.145
   elif walking: flow.duration=.225
  flow.age=0.
  flow.origin=flow.core
  flow.fabric=flow.cloth
  flow.start_stroke=flow.stroke
  flow.start_knife=flow.knife
  flow.start_articulation=flow.articulation
  flow.start_balance=flow.balance
  # El impacto detiene el avance. La mano y el extremo del arma aún
  # recorren el arco pendiente, incluso al interrumpir una finta o un giro.
  flow.arm_time=flow.duration
  if hit or retract or (flow.state==State.ATTACK and state!=State.RECOVER):
   var long_arm:bool=id in [1,7,9,10,11,16,17,19,20,23]
   var length:float=.32 if long_arm else .245
   var lifted:Vector4=flow.articulation.abs()
   var extent:float=maxf(flow.stroke.x,flow.stroke.y)
   flow.arm_time=maxf(flow.arm_time,maxf(length*extent,lifted[lifted.max_axis_index()]*.0019))
  flow.interrupted_key=-1.
  if flow.state==State.ATTACK and hit and id in [Tactics.RODENT,Tactics.WOLF,Tactics.SOLDIER,Tactics.LANCER,Tactics.ACOLYTE]:
   flow.interrupted_key=flow.bite_frame if id==Tactics.RODENT else flow.frame
   var stop:float=.36 if id==Tactics.WOLF and flow.frame<CONTACT else .24
   flow.arm_time=maxf(flow.arm_time,stop)
  elif flow.state==State.ATTACK and hit and id==Tactics.JAILER:
   flow.arm_time=maxf(flow.arm_time,.31)
  elif flow.state==State.ATTACK and hit and id==Tactics.THIEF:
   flow.arm_time=maxf(flow.arm_time,.36)
  flow.start_intensity=flow.intensity
  flow.contact=flow.weight
  flow.lift=flow.altitude-e.lift-fall
  flow.start_effort=flow.effort
  flow.carry=flow.velocity*(1.7/maxf(1.7,flow.velocity.length()))
  flow.cloth_carry=flow.cloth_velocity*(1.4/maxf(1.4,flow.cloth_velocity.length()))
 flow.age+=dt
 # Al aturdir, el torso reacciona de inmediato. El brazo termina de bajar
 # desde la altura a la que se interrumpió el golpe.
 if flow.age<flow.arm_time:
  var reach:float=smoothstep(0.,flow.arm_time,flow.age)
  if id==Tactics.THIEF: knife=flow.start_knife.lerp(knife,reach)
  # La carga ya arranca con velocidad nula. Evitar una segunda aceleración
  # sobre la trayectoria al entrar desde un apoyo con el brazo en reposo.
  if state!=State.ATTACK or flow.start_articulation!=Vector4.ZERO or flow.age==0.:
   articulation=flow.start_articulation.lerp(articulation,reach)
  if state!=State.ATTACK or flow.start_stroke!=Vector4.ZERO or flow.age==0.:
   stroke=flow.start_stroke.lerp(stroke,reach)
  if state!=State.ATTACK or flow.start_balance!=Vector3.ZERO or flow.age==0.:
   balance=flow.start_balance.lerp(balance,reach)
 if flow.age<flow.duration:
  var s:float=flow.age/flow.duration
  var phase:Vector4=phase_at(s)
  var settle:float=phase.x
  intensity=lerpf(flow.start_intensity,intensity,settle)
  effort=flow.start_effort.lerp(effort,settle)
  # La tangente de salida da continuidad a la pelvis sin filtrar el contacto.
  var momentum:Vector4=flow.carry*flow.age*(1.-s)*(1.-s)
  body=flow.origin.lerp(body,settle)+momentum
  detail=flow.fabric.lerp(detail,phase.y)
  detail+=flow.cloth_carry*flow.age*(1.-s)*(1.-s)
  weight=lerpf(flow.contact,weight,settle)
  float_height=lerpf(flow.lift,float_height,settle)
 if id==Tactics.WATCHMAN and repeated:
  # Una segunda presentación durante el impacto conserva el filtro de los brazos.
  articulation=flow.articulation
  balance=flow.balance
 if swordsman and dt>0.:
  # Amortiguar la vuelta a la guardia y los enlaces. Soltar el filtro
  # antes de descargar para que el filo llegue en el instante de daño.
  var free:=0.
  if state==State.ATTACK:
   free=smoothstep(8.,17.,frame)*(1.-smoothstep(31.,40.,frame))
  elif hit: free=1.
  articulation=flow.articulation.lerp(articulation,1.-exp(-dt/.052)*(1.-free))
  balance=flow.balance.lerp(balance,1.-exp(-dt/.036)*(1.-free))
 if state==State.ATTACK:
  # Conservar la fase del pie hasta que la suela alcance la guardia,
  # incluso cuando el avance físico ya se ha detenido.
  var ease:float=1.-exp(-dt/.043)
  weight=move_toward(flow.weight,lerpf(flow.weight,weight,ease),dt*4.8)
  if weight<.001: weight=0.
 if e.motion==0. and weight>0.:
  gait=flow.gait
  foot_lock=flow.foot_lock
 if flow.cel!=cel:
  flow.start_upper=flow.upper
  flow.start_feet=flow.feet
  flow.start_angle=flow.weapon_angle
  flow.start_travel=flow.travel
  flow.start_turn=flow.wrist_turn
  flow.cel=cel
  flow.progress=0.
  flow.span=.085+.079*step.z
  if cel==Cel.RECOIL: flow.span=.065
  elif cel==Cel.RETURN: flow.span=.145
 if state==State.ATTACK and frame>=3.:
  flow.progress=maxf(flow.progress,passage)
 else:
  flow.progress=minf(1.,flow.progress+dt/flow.span)
 # El dibujo dominante conserva el agarre si se interrumpe el gesto.
 if flow.progress>=.5: flow.drawing=cel
 drawing=flow.drawing
 progress=flow.progress
 if dt>.00001:
  var response:float=1.-exp(-22.*dt)
  flow.velocity=flow.velocity.lerp((body-flow.core)/dt,response)
  flow.cloth_velocity=flow.cloth_velocity.lerp((detail-flow.cloth)/dt,response)
 if id==Tactics.HOMUNCULUS:
  # Tras el contacto, el giro consume la recogida del golpe. Guardar la
  # nueva postura en el flujo para que al salir no reaparezca el zarpazo.
  if state!=State.ATTACK or e.clock<Game.CLAW_END:
   flow.claw_return=0.
  elif flow.heading!=e.side or flow.claw_return>0.:
   flow.claw_return=move_toward(flow.claw_return,1.,dt/(.8*Tactics.TURN_SECONDS[id]))
   var close:=smoothstep(0.,1.,flow.claw_return)
   articulation=articulation.lerp(Homunculus.GUARD,close)
   stroke*=1.-close
   var guard:=Homunculus.CROUCH
   balance=balance.lerp(Vector3(guard.x,guard.y,guard.z),close)
  clutch(flow,dt)
  flow.gaze_weight=move_toward(flow.gaze_weight,1. if state in [State.IDLE,State.WALK] else 0.,dt*8.)
 flow.core=body
 flow.cloth=detail
 flow.run=run
 flow.wing=wing
 flow.wing_lag=wing_lag
 flow.weight=weight
 flow.altitude=e.lift+fall+float_height
 clearance=flow.altitude/Game.ENEMY_HEIGHT[id/3]
 live=flow
 flow.gait=gait
 flow.foot_lock=foot_lock
 flow.stroke=stroke
 if id==Tactics.JAILER: flow.maul_space=e.get("maul_space",INF)
 flow.knife=knife
 flow.articulation=articulation
 flow.balance=balance
 flow.intensity=intensity
 flow.vital=vital
 flow.effort=effort
 flow.paw_phase=paw_phase
 flow.paw_weight=paw_weight
 flow.paw_stride=paw_stride
 flow.seconds=seconds
 flow.state=state
 flow.shock=shock
 flow.frame=frame
 flow.hunt_move=hunt_move
 flow.bat_near=bat_near
 flow.landing=landing
 flow.flare=flare
 if flow.interrupted_key>=0. and flow.age<flow.arm_time:
  bite_progress=flow.bite_progress
  bite_distance=flow.bite_distance
 elif id==Tactics.RODENT:
  flow.bite_frame=bite_frame
  flow.bite_distance=bite_distance
  flow.bite_progress=bite_progress
 elif id==Tactics.WOLF:
  flow.paw_travel=e.get("paw_travel",0.)
  flow.spell_style=spell_style
  flow.bite_progress=bite_progress
 flow.time=time
 if id not in Gait.GLIDE:
  if flow.footwork==null: flow.footwork=Footwork.new()
  footwork=flow.footwork
  footwork.time=time
  var height:float=Game.ENEMY_HEIGHT[source_id/3]
  footwork.position=e.get("x",0.)/height
  footwork.side=e.side
  footwork.goal=e.side
  var rush:bool=id!=Tactics.HOMUNCULUS and state==State.ATTACK and e.move==Move.RUSH
  footwork.walking=walking or rush or state==State.BAIT
  if id==Tactics.JAILER and hit and footwork.pace>=0.:
   footwork.stop_charge=true
  footwork.pace=-1.
  if rush or state==State.BAIT:
   footwork.pace=e.motion if e.clock<Game.CLAW_START else 0.
  footwork.striking=state==State.ATTACK and not rush
  if footwork.striking:
   var jump:bool=e.move in [Move.POUNCE,Move.DIVE] and id not in [20,22]
   var travel:float=0. if jump else maxf(0.,e.lunge-e.plant)/height
   var launch:float=.54 if Tactics.charged(e.move) else .4
   if Tactics.grounded_strike(id,e.move) or id==Tactics.HOMUNCULUS or Repertoire.has(id): launch=Tactics.lunge_start(e,launch,Game.CLAW_START)
   var reach:=Vector2(.136 if e.move==Move.THRUST else .114,.066)
   if e.move==Move.QUAKE: reach.y=.128
   elif e.move==Move.CRUSH: reach.y=.074
   if id==Tactics.CROSSBOW and e.move==Move.BOLT: reach=Vector2.ZERO
   elif id==Tactics.SPINNER:
    # Una sola zancada de entrada. A distancia corta el giro se apoya
    # en ambas plantas, sin levantar el pie por cada corte de la serie.
    reach=Vector2(.075,.066)*smoothstep(0.,.11,travel)
   elif id==Oracle.ID and articulation!=Vector4.ZERO: reach=Vector2(.028,.012)
   if id==Tactics.HOMUNCULUS and e.move in [Tactics.Hunt.HEART,Tactics.Hunt.GAZE]:
    reach=Vector2(.065,.032)
   footwork.keep_support=id==Tactics.SPINNER
   footwork.strike(e.clock,Game.CLAW_START,launch,travel,frame,reach)
   if id==Tactics.PORTER: footwork.support_step=porter_support(smoothstep(launch,Game.CLAW_START,e.clock))
   if id==Tactics.HOMUNCULUS and e.move==Tactics.Hunt.PIN:
    footwork.support_step=Homunculus.pin_feet(e.clock,e.wind,Game.CLAW_START,frame)
 if swordsman:
  var step_load:=sin(gait-.42)*weight
  var push:=.17*flow.momentum+.12*step_load+.19*stroke.y-.095*stroke.x
  push+=.11*effort.x-.10*landing+.065*intensity
  var carry_turn:=sin(PI*absf(flow.heading))*signf(flow.heading*flow.turn_origin)
  var target_folds:=Vector3(push+.16*carry_turn,flow.folds.x,.59*push+.11*step_load-.08*carry_turn)
  var frequency:=Vector3(24.,18.,21.) if id==Tactics.SENTINEL else Vector3(28.,21.,25.)
  var count:=maxi(1,ceili(dt*120.))
  var h:=dt/count
  for i:int in range(count):
   target_folds.y=flow.folds.x
   flow.folds_rate+=frequency*((target_folds-flow.folds)*frequency-1.42*flow.folds_rate)*h
   flow.folds+=flow.folds_rate*h
 if flow.heading==e.side:
  swivel.sample(e.side,e.side)
  facing=e.side
  return
 # Guardar la base sin el giro para no aplicarlo dos veces al cambiar de estado.
 # Conservar el tipo de giro hasta terminarlo. Si el ataque acaba a
 # medio giro, la mano debe completar su arco de salida sin saltar
 # a la posición que usaría al cambiar de dirección en reposo.
 if turning:
  flow.turn_origin=flow.heading
  # El disparo ya lleva su propio rumbo. Para un golpe consumido,
  # dejar primero que el puño recorra la distancia hasta el pecho.
  var fired:bool=state==State.ATTACK and frame>=CONTACT and not releasing and Tactics.ranged(e.move)
  flow.fold=1. if walking or state==State.RECOVER or turn_after_hit or fired else 0.
  flow.turn_rate=0.
  # Las zarpas se pliegan junto al pecho. Con un arma hay que
  # compensar también la inercia de la hoja antes de volver a correr.
  var inertia:float=.018 if id in [3,4,12,14,18,22] else .056
  flow.turn_span=.225+.021*step.z+inertia*weight
  if fired or turn_after_hit:
   flow.turn_span=.49 if id in [1,7,9,10,11,16,17,19,20,23,37,41] else .43
   if id==7 and fired: flow.turn_span=.59
  elif early_turn:
   # Con el filo ya en alto hace falta más tiempo para devolverlo
   # a la guardia. Recoger sólo la parte del arco que quepa en el aviso.
   var high:float=smoothstep(4.,11.,frame)
   var span:float=.31+.135*high
   if id in [7,9,16,17,19,23,37]: span+=.05+.122*high
   if id==Tactics.WOLF or id==7: span+=.122
   elif e.move==Move.RISE: span+=.073
   elif id in [0,27,52]: span+=.064
   var available:float=to_contact+dt
   var share:float=.88 if id==0 else lerpf(.72,.88,high)
   flow.turn_span=minf(available*share,span)
   flow.fold=smoothstep(.12,span,available)
  if (TURN_SECONDS.has(id) or e.get("warden",false)) and (not early_turn or id in [Tactics.HOMUNCULUS,Tactics.THIEF]):
   flow.turn_span=Tactics.Read.turn_duration(id,weight)
   if id==Tactics.JAILER and walking: flow.turn_span=.28
 var turn:float=flow.turn_span
 if id==Tactics.WIDOW:
  turn=minf(turn,.20 if state==State.ATTACK else .26)
  if releasing and Tactics.ranged(e.move):
   flow.heading=e.side
   flow.turn_rate=0.
   turn_pose(flow.heading,flow.fold)
   return
 if state==State.ATTACK and flow.fold==0. and flow.heading*e.side<0.:
  # El juego resuelve el cruce antes de soltar el golpe. Incluso si el
  # blanco cambia de lado en el último paso, mirar hacia el lado que daña.
  turn=minf(turn,maxf(.001,maxf(1.8*dt,to_contact*1.75)))
 var rate:float=signf(e.side-flow.heading)*2./turn
 var previous:float=flow.heading
 # Si el jugador vuelve a cruzar a mitad del giro, agotar el impulso
 # que llevaba el brazo antes de cambiar el sentido del recorrido.
 if flow.fold>0. and flow.turn_rate!=0. and flow.turn_rate!=rate:
  var next:float=move_toward(flow.turn_rate,rate,dt*34.*absf(rate))
  flow.heading=clampf(flow.heading+.5*(flow.turn_rate+next)*dt,-1.,1.)
  flow.turn_rate=next
 else:
  flow.heading=move_toward(flow.heading,e.side,2.*dt/turn)
  flow.turn_rate=rate
 # En un segundo cruce, reservar el recorrido de vuelta antes del
 # contacto. La pausa de impacto no consume tiempo de esta trayectoria.
 if dt>0. and flow.fold>0. and (to_contact>0. or releasing):
  var required:float=(e.side-previous)/(to_contact+dt)
  if (flow.heading-previous)*e.side<required*dt*e.side:
   flow.heading=move_toward(previous,e.side,absf(required)*dt)
   flow.turn_rate=required
 if absf(flow.heading-e.side)<.00001: flow.heading=e.side
 turn_pose(flow.heading,flow.fold)
 if footwork!=null:
  footwork.side=facing
  # El relevo de plantas tiene que seguir activo cuando cambia el perfil.
  # El apoyo libre termina de asentarse después de cruzar la mitad del giro.
  if id in [Tactics.HOMUNCULUS,Tactics.THIEF,Tactics.PORTER,Tactics.JAILER,Tactics.ACOLYTE]:
   footwork.pivot_seconds=flow.turn_span
  elif id in [Tactics.SOLDIER,Tactics.LANCER,Tactics.WOLF]:
   # Plantar antes de que termine de girar el tronco. La cadera aún
   # avanza durante la frenada y necesita espacio para el último apoyo.
   footwork.pivot_seconds=flow.turn_span*.86

func arriving(e:Dictionary,id:int,time:float)->void:
 id=Tactics.model_id(id)
 var flow:Flow=e.get("_flow")
 if flow==null or flow.id!=id or flow.state!=State.ARRIVE:
  flow=Flow.new()
  flow.id=id
  flow.warden=e.get("warden",false)
  flow.rest_guard=1. if state==State.IDLE else 0.
  flow.heading=e.side
  flow.state=State.ARRIVE
  e["_flow"]=flow
 flow.time=time
 flow.core=body
 flow.cloth=detail
 flow.vital=vital
 flow.effort=effort
 flow.paw_phase=paw_phase
 flow.paw_weight=paw_weight
 flow.paw_stride=paw_stride
 flow.seconds=seconds
 flow.opening=opening
 flow.wing=wing
 flow.wing_lag=wing_lag
 flow.altitude=e.lift+fall+float_height
 flow.gait=gait
 flow.foot_lock=foot_lock
 flow.weight=weight
 flow.run=run

# Las pieles con una curva propia de arma o mandíbula conservan su clave
# al perder el ataque. Un aviso cancelado vuelve a guardia sin dar el golpe.
func strike_key()->float:
 if state==State.ATTACK: return frame
 if live==null or live.age>=live.arm_time: return 0.
 return maxf(0.,live.interrupted_key)

func strike_pose(bite:bool=false)->float:
 if state==State.ATTACK: return bite_frame if bite else frame
 var key:float=strike_key()
 if key<=0.: return 0.
 return lerpf(key,float(FRAMES-1) if key>=CONTACT else 0.,live.age/live.arm_time)

func strike_weight()->float:
 if state==State.ATTACK: return 1.
 if strike_key()<=0.: return 0.
 return 1.-smoothstep(0.,live.arm_time,live.age)

func last_pose(flow:Flow,id:int,t:float)->void:
 if Tactics.impact_rhythm(id,flow.warden) or Tactics.EDGE_REACH.has(id):
  state=flow.state
  frame=flow.frame
  hunt_move=flow.hunt_move
  bat_near=flow.bat_near
  spell_style=flow.spell_style
  bite_progress=flow.bite_progress
  landing=flow.landing
  bite_frame=flow.bite_frame
  bite_distance=flow.bite_distance
  flare=flow.flare
  shock=flow.shock
  clearance=flow.altitude/Game.ENEMY_HEIGHT[Tactics.model_id(id)/3]
 id=Tactics.model_id(id)
 var recoil:float=sin(PI*smoothstep(0.,.29,t))
 cel=flow.drawing
 drawing=cel
 body=flow.core+Vector4(-.096,.027,-.121,-.029)*recoil
 detail=flow.cloth+Vector4(-.074,.039,0.,0.)*recoil
 gait=flow.gait
 foot_lock=flow.foot_lock
 footwork=flow.footwork
 stroke=flow.stroke
 knife=flow.knife
 articulation=flow.articulation
 balance=flow.balance
 grips=flow.grips
 intensity=flow.intensity
 weight=flow.weight
 run=flow.run
 wing=flow.wing
 wing_lag=flow.wing_lag
 vital=flow.vital
 effort=flow.effort
 paw_phase=flow.paw_phase
 paw_weight=flow.paw_weight
 paw_stride=flow.paw_stride
 seconds=flow.seconds
 step=Gait.stride(id,run)
 live=flow
 turn_pose(flow.heading,flow.fold)

extends RefCounted

enum Move { CUT, LOW, THRUST, POUNCE, SWEEP, SLAM, SIGIL, FROST, DIVE, ERUPTION, REAP, RUSH,
 RISE, FEINT, CRUSH, QUAKE, BOLT, WAVE }
# Orden del bestiario. Velocidad, anticipación, contacto y recuperación en segundos.
const TEMPO:Array[Vector4]=[
 Vector4(2.36,.39,.14,.67), Vector4(3.304,.52,.17,.81), Vector4(1.66,.68,.15,.57),
 Vector4(2.40,.61,.22,.59), Vector4(2.92,.47,.16,.68), Vector4(3.12,.55,.13,.48),
 Vector4(2.49,.79,.19,.54), Vector4(3.18,.74,.24,.71), Vector4(2.21,.93,.21,.65),
 Vector4(2.34,.88,.19,.76), Vector4(3.05,.81,.26,.88), Vector4(2.67,.97,.18,.84),
 Vector4(3.76,.53,.2,.55), Vector4(1.96,1.08,.24,.91), Vector4(4.14,.66,.17,.69),
 Vector4(3.37,.58,.16,.49), Vector4(3.906,.69,.15,.62), Vector4(2.77,.84,.27,.68),
 Vector4(4.14,.63,.21,.51), Vector4(4.65,.57,.17,.53), Vector4(2.57,1.02,.2,.61),
 Vector4(3.61,.71,.18,.46), Vector4(2.95,1.14,.28,.74), Vector4(3.89,.77,.15,.44),
 Vector4(2.88,0.55,0.15,0.68), Vector4(2.52,0.73,0.22,0.82), Vector4(3.07,0.62,0.16,0.54),
 Vector4(3.269,0.42,0.13,0.55), Vector4(2.64,0.86,0.23,0.85), Vector4(2.87,0.78,0.19,0.63),
 Vector4(3.27,0.69,0.18,0.73), Vector4(3.656,0.49,0.15,0.51), Vector4(3.17,0.64,0.16,0.58),
 Vector4(2.71,0.82,0.21,0.78), Vector4(3.512,0.48,0.14,0.49), Vector4(2.56,0.87,0.2,0.65),
 Vector4(2.46,0.96,0.24,0.83), Vector4(3.55,0.67,0.22,0.69), Vector4(2.29,0.98,0.23,0.94),
 Vector4(2.79,0.79,0.21,0.6), Vector4(3.536,0.54,0.16,0.56), Vector4(3.17,0.75,0.18,0.72),
 Vector4(3.078,0.82,0.25,0.86), Vector4(3.84,0.44,0.14,0.51), Vector4(2.24,1.05,0.27,0.88),
 Vector4(4.5,0.45,0.13,0.47), Vector4(4.06,0.59,0.19,0.54), Vector4(3.02,0.84,0.23,0.65),
 Vector4(3.53,0.79,0.21,0.74), Vector4(3.375,0.68,0.19,0.53), Vector4(2.61,1.02,0.26,0.81),
 Vector4(2.9,0.91,0.2,0.59), Vector4(4.27,0.52,0.15,0.48), Vector4(3.6,0.72,0.21,0.58),
 Vector4(2.98,.52,.15,.46)]
const PRIMARY:=[Move.CUT,Move.LOW,Move.THRUST,Move.SWEEP,Move.POUNCE,Move.DIVE,
 Move.SIGIL,Move.REAP,Move.SIGIL,Move.SLAM,Move.RUSH,Move.SWEEP,
 Move.POUNCE,Move.FROST,Move.RUSH,Move.THRUST,Move.DIVE,Move.REAP,
 Move.DIVE,Move.THRUST,Move.SIGIL,Move.SWEEP,Move.ERUPTION,Move.THRUST,
 Move.CUT, Move.SWEEP, Move.THRUST, Move.POUNCE, Move.SLAM, Move.SIGIL,
 Move.REAP, Move.POUNCE, Move.BOLT, Move.SLAM, Move.THRUST, Move.SIGIL,
 Move.SLAM, Move.RUSH, Move.SWEEP, Move.SIGIL, Move.POUNCE, Move.THRUST,
 Move.RUSH, Move.DIVE, Move.SLAM, Move.CUT, Move.REAP, Move.SLAM,
 Move.RUSH, Move.THRUST, Move.SLAM, Move.ERUPTION, Move.THRUST, Move.SWEEP,
 Move.THRUST]
const SECONDARY:=[Move.LOW,Move.POUNCE,Move.CUT,Move.POUNCE,Move.LOW,Move.CUT,
 Move.SWEEP,Move.LOW,Move.FROST,Move.SWEEP,Move.SLAM,Move.RUSH,
 Move.FROST,Move.SLAM,Move.REAP,Move.CUT,Move.THRUST,Move.SLAM,
 Move.REAP,Move.DIVE,Move.THRUST,Move.SIGIL,Move.SWEEP,Move.RUSH,
 Move.LOW, Move.POUNCE, Move.CUT, Move.LOW, Move.SWEEP, Move.SWEEP,
 Move.SLAM, Move.RISE, Move.CUT, Move.LOW, Move.REAP, Move.REAP,
 Move.SWEEP, Move.REAP, Move.SLAM, Move.FROST, Move.LOW, Move.REAP,
 Move.SLAM, Move.THRUST, Move.SWEEP, Move.FEINT, Move.THRUST, Move.REAP,
 Move.SWEEP, Move.FROST, Move.REAP, Move.SWEEP, Move.FEINT, Move.THRUST,
 Move.CUT]
# Las dos firmas de cada criatura se completan en el orden del bestiario.
const EXTRA:Array[Array]=[
 [Move.THRUST,Move.POUNCE,Move.RISE],
 [Move.CUT,Move.SWEEP,Move.RUSH],
 [Move.LOW,Move.RISE,Move.FEINT],
 [Move.LOW,Move.RISE,Move.SLAM,Move.RUSH],
 [Move.CUT,Move.RUSH,Move.RISE,Move.FEINT],
 [Move.POUNCE,Move.LOW,Move.RISE,Move.BOLT],
 [Move.BOLT,Move.REAP,Move.LOW,Move.FEINT,Move.WAVE],
 [Move.SWEEP,Move.RISE,Move.SIGIL,Move.THRUST,Move.FEINT],
 [Move.BOLT,Move.QUAKE,Move.SWEEP,Move.WAVE,Move.REAP],
 [Move.CRUSH,Move.REAP,Move.RUSH,Move.RISE,Move.LOW,Move.QUAKE],
 [Move.CRUSH,Move.QUAKE,Move.POUNCE,Move.RISE,Move.SWEEP,Move.WAVE],
 [Move.FEINT,Move.REAP,Move.LOW,Move.CRUSH,Move.THRUST,Move.SLAM],
 [Move.RISE,Move.WAVE,Move.RUSH,Move.QUAKE,Move.SWEEP,Move.DIVE],
 [Move.QUAKE,Move.WAVE,Move.CRUSH,Move.BOLT,Move.REAP,Move.RISE],
 [Move.RISE,Move.POUNCE,Move.FROST,Move.FEINT,Move.CRUSH,Move.WAVE],
 [Move.RISE,Move.FEINT,Move.CRUSH,Move.SWEEP,Move.RUSH,Move.LOW,Move.REAP],
 [Move.FEINT,Move.RISE,Move.POUNCE,Move.SWEEP,Move.RUSH,Move.BOLT,Move.CUT],
 [Move.CRUSH,Move.QUAKE,Move.THRUST,Move.FEINT,Move.RISE,Move.WAVE,Move.RUSH],
 [Move.BOLT,Move.SIGIL,Move.FEINT,Move.RISE,Move.SWEEP,Move.POUNCE,Move.QUAKE,Move.RUSH],
 [Move.RISE,Move.FEINT,Move.BOLT,Move.REAP,Move.LOW,Move.SIGIL,Move.RUSH,Move.CRUSH],
 [Move.BOLT,Move.WAVE,Move.ERUPTION,Move.QUAKE,Move.FEINT,Move.DIVE,Move.REAP,Move.SWEEP],
 [Move.CRUSH,Move.FEINT,Move.BOLT,Move.QUAKE,Move.REAP,Move.THRUST,Move.RUSH,Move.RISE,Move.ERUPTION],
 [Move.QUAKE,Move.WAVE,Move.BOLT,Move.RUSH,Move.SLAM,Move.POUNCE,Move.CRUSH,Move.REAP,Move.DIVE],
 [Move.FEINT,Move.CRUSH,Move.RISE,Move.DIVE,Move.LOW,Move.REAP,Move.WAVE,Move.SIGIL,Move.CUT],
 [Move.THRUST,Move.RISE,Move.SLAM],
 [Move.SLAM,Move.LOW,Move.RISE],
 [Move.LOW,Move.FEINT,Move.SLAM],
 [Move.CUT,Move.FEINT,Move.RISE,Move.SLAM],
 [Move.CRUSH,Move.RUSH,Move.RISE,Move.LOW],
 [Move.BOLT,Move.LOW,Move.RISE,Move.WAVE,Move.REAP],
 [Move.LOW,Move.RISE,Move.THRUST,Move.FEINT],
 [Move.SWEEP,Move.FEINT,Move.RUSH,Move.QUAKE],
 [Move.LOW,Move.WAVE,Move.THRUST,Move.SLAM,Move.FEINT],
 [Move.CRUSH,Move.RISE,Move.SWEEP,Move.RUSH],
 [Move.DIVE,Move.CUT,Move.RISE,Move.FEINT,Move.SLAM],
 [Move.WAVE,Move.FROST,Move.BOLT,Move.RISE,Move.THRUST],
 [Move.QUAKE,Move.CRUSH,Move.RUSH,Move.RISE,Move.ERUPTION],
 [Move.SWEEP,Move.LOW,Move.SLAM,Move.RISE,Move.WAVE],
 [Move.THRUST,Move.CRUSH,Move.QUAKE,Move.FROST,Move.RUSH],
 [Move.WAVE,Move.BOLT,Move.RISE,Move.REAP,Move.SWEEP],
 [Move.RISE,Move.THRUST,Move.FEINT,Move.DIVE,Move.SLAM,Move.BOLT],
 [Move.SIGIL,Move.RUSH,Move.WAVE,Move.SLAM,Move.RISE,Move.FEINT],
 [Move.CRUSH,Move.QUAKE,Move.SWEEP,Move.POUNCE,Move.RISE,Move.LOW],
 [Move.RUSH,Move.RISE,Move.FEINT,Move.REAP,Move.SLAM,Move.BOLT],
 [Move.CRUSH,Move.QUAKE,Move.RISE,Move.RUSH,Move.ERUPTION,Move.WAVE],
 [Move.THRUST,Move.LOW,Move.RISE,Move.POUNCE,Move.REAP,Move.SLAM,Move.BOLT],
 [Move.DIVE,Move.FEINT,Move.RISE,Move.SLAM,Move.SWEEP,Move.WAVE,Move.SIGIL],
 [Move.CRUSH,Move.QUAKE,Move.RUSH,Move.FEINT,Move.RISE,Move.SIGIL,Move.BOLT],
 [Move.THRUST,Move.SLAM,Move.QUAKE,Move.CRUSH,Move.RISE,Move.REAP,Move.FEINT],
 [Move.RISE,Move.DIVE,Move.SWEEP,Move.FEINT,Move.SIGIL,Move.BOLT,Move.WAVE],
 [Move.RUSH,Move.CRUSH,Move.QUAKE,Move.RISE,Move.ERUPTION,Move.SWEEP,Move.LOW],
 [Move.SIGIL,Move.BOLT,Move.QUAKE,Move.REAP,Move.RISE,Move.THRUST,Move.WAVE,Move.CRUSH],
 [Move.RISE,Move.RUSH,Move.CUT,Move.SWEEP,Move.DIVE,Move.CRUSH,Move.SLAM,Move.LOW],
 [Move.CRUSH,Move.QUAKE,Move.DIVE,Move.RUSH,Move.FEINT,Move.RISE,Move.WAVE,Move.ERUPTION,Move.BOLT],
 [Move.LOW,Move.RISE,Move.FEINT,Move.CRUSH,Move.RUSH,Move.POUNCE,Move.SWEEP]]
# Alcance horizontal, altura, salto del atacante y avance máximo.
const SHAPE:Array[Vector4]=[
 Vector4(1.6,1.2,.04,.68),Vector4(1.88,.5,0,.51),Vector4(2.29,1.18,0,.84),
 Vector4(1.77,1.18,.49,1.7),Vector4(2.03,1.44,.05,.48),Vector4(2.46,.65,.19,.72),
 Vector4(.69,1.86,0,0),Vector4(2.84,.49,0,0),Vector4(1.95,1.69,.84,1.63),
 Vector4(.96,2.1,0,0),Vector4(2.22,1.06,0,.18),Vector4(1.87,1.42,0,2.02),
 Vector4(1.72,2.36,.27,.54),Vector4(1.94,.72,0,1.13),Vector4(2.13,1.84,0,.61),
 Vector4(2.65,.63,.24,0),Vector4(5.3,1.24,0,0),Vector4(5.3,.46,0,0)]
const WATCHMAN:=2
const SENTINEL:=54
const WATCHMAN_MOVES:=[Move.THRUST,Move.CUT,Move.LOW,Move.RISE,Move.FEINT,Move.CRUSH]
# Alcance desde la planta tras el paso, altura, elevación y fondo.
const SWORD_SHAPE:={
 Move.RUSH:Vector4(2.53,1.35,0,1.66), Move.POUNCE:Vector4(2.31,1.72,.87,1.53),
 Move.SWEEP:Vector4(2.33,1.24,0,.46),
 Move.THRUST:Vector4(2.53,1.42,0,.67), Move.CUT:Vector4(2.23,1.58,0,.41),
 Move.LOW:Vector4(2.19,.58,0,.4), Move.RISE:Vector4(2.06,2.04,0,.39),
 Move.FEINT:Vector4(2.32,.81,0,.63), Move.CRUSH:Vector4(2.43,1.65,0,.48)}
const SWORD_TEMPO:={
 Move.RUSH:Vector3(.61,.13,.58), Move.POUNCE:Vector3(.86,.16,.79),
 Move.SWEEP:Vector3(.45,.14,.48),
 Move.THRUST:Vector3(.51,.12,.52), Move.CUT:Vector3(.6,.15,.55),
 Move.LOW:Vector3(.58,.14,.61), Move.RISE:Vector3(.54,.16,.63),
 Move.FEINT:Vector3(.49,.12,.64), Move.CRUSH:Vector3(.98,.19,.95)}
const THIEF:=0
const RODENT:=1
const RAT_SCALE:=1.69
# Cinco cierres de incisivos. El alcance se mide tras el último apoyo.
# Distancia al centro de la presa, altura de sus pies, salto, avance máximo.
const BITE_SHAPE:={
 Move.LOW:Vector4(1.75,.40,0,.69), Move.CUT:Vector4(1.74,.64,0,.52),
 Move.SWEEP:Vector4(1.74,1.05,0,.61), Move.POUNCE:Vector4(1.82,.56,.68,1.7),
 Move.RUSH:Vector4(1.89,.47,0,1.82)}
const BITE_TEMPO:={
 Move.LOW:Vector3(.46,.095,.46), Move.CUT:Vector3(.38,.09,.4),
 Move.SWEEP:Vector3(.55,.12,.58), Move.POUNCE:Vector3(.82,.115,.72),
 Move.RUSH:Vector3(.72,.105,.69)}
const RAT_FLIGHT:=.40

static func bite_launch(move:int,wind:float,impact:float)->float:
 var drive:float=RAT_FLIGHT if move==Move.POUNCE else (.49 if move==Move.RUSH else .15)
 return impact*maxf(.32,1.-drive/wind)

static func strike_shape(id:int,move:int)->Vector4:
 if (id==SENTINEL or (id==WATCHMAN and move in WATCHMAN_MOVES)) and SWORD_SHAPE.has(move):
  var sword:Vector4=SWORD_SHAPE[move]
  if id==WATCHMAN: sword*=Vector4(.76,.78,1.,.81)
  return sword
 if id==RODENT and BITE_SHAPE.has(move): return BITE_SHAPE[move]
 if id==HOMUNCULUS and HUNT_SHAPE.has(move): return HUNT_SHAPE[move]
 return SHAPE[move]
# Preparación, contacto y salida. El salto consume los últimos 380 ms
# de preparación, incluso cuando el Ratero retiene el golpe.
const KNIFE_TEMPO:={
 Move.CUT:Vector3(.43,.11,.39), Move.LOW:Vector3(.53,.13,.47),
 Move.THRUST:Vector3(.47,.095,.46), Move.POUNCE:Vector3(.76,.125,.67),
 Move.RISE:Vector3(.49,.15,.54)}

# Hasta el centro del blanco, con margen para el ancho del cuerpo.
const KNIFE_RANGE:={Move.CUT:1.60,Move.LOW:1.61,Move.THRUST:1.91,Move.POUNCE:1.64,Move.RISE:1.53}

static func thief_takeoff(wind:float,impact:float)->float:
 return impact*maxf(.32,1.-.38/wind)

const HOMUNCULUS:=3
# El libro y la memoria guardan las seis casillas comunes. El Homúnculo
# les asigna ataques propios, con su geometría, recorrido y tiempo de defensa.
enum Hunt { BITE=Move.SWEEP, PIN=Move.POUNCE, RIFT=Move.LOW,
 SCISSORS=Move.RISE, HEART=Move.SLAM, GAZE=Move.RUSH }
const HOMUNCULUS_TEMPO:={
 Hunt.BITE:Vector3(.54,.105,.57), Hunt.PIN:Vector3(1.21,.135,.88),
 Hunt.RIFT:Vector3(.71,.38,.62), Hunt.SCISSORS:Vector3(.56,.14,.70),
 Hunt.HEART:Vector3(1.12,.48,1.03), Hunt.GAZE:Vector3(1.03,.46,.87)}
# Alcance, altura, elevación del cuerpo y desplazamiento máximo.
const HUNT_SHAPE:={
 Hunt.BITE:Vector4(1.63,1.29,0,.69), Hunt.PIN:Vector4(1.77,1.64,1.05,1.7),
 Hunt.RIFT:Vector4(3.42,.49,0,0), Hunt.SCISSORS:Vector4(1.83,2.52,0,.39),
 Hunt.HEART:Vector4(2.94,1.7,0,0), Hunt.GAZE:Vector4(4.72,1.21,0,0)}
const HEART_SAFE:=1.52
const PIN_INNER:=.78
# Los amagos alargan el apoyo en el suelo, nunca el tiempo de vuelo.
const PIN_FLIGHT:=.48
static func pin_launch(wind:float,impact:float)->float:
 return maxf(.16,impact*(1.-PIN_FLIGHT/wind))

static func pin_progress(clock:float,wind:float,impact:float)->float:
 return clampf(inverse_lerp(pin_launch(wind,impact),impact,clock),0.,1.)

const RIFT_RADIUS:=.36
const GAZE_INNER:=1.06
const GAZE_TRAVEL:=.43
const GAZE_RELEASE:=.57
const GAZE_END:=.92
const BLOOM_START:=.17
const BLOOM_END:=.71

# Frente y cola comparten reloj con el dibujo. Al agotarse el núcleo,
# la cola se despega del ojo y deja libre primero la corta distancia.
static func beam_limits(t:float)->Vector2:
 var length:float=HUNT_SHAPE[Hunt.GAZE].x-GAZE_INNER
 return Vector2(GAZE_INNER+length*clampf((t-GAZE_RELEASE)/(GAZE_END-GAZE_RELEASE),0.,1.),
  GAZE_INNER+length*clampf(t/GAZE_TRAVEL,0.,1.))

static func beam_arrival(ahead:float)->float:
 return inverse_lerp(GAZE_INNER,HUNT_SHAPE[Hunt.GAZE].x,ahead)*GAZE_TRAVEL


static func rift_front(t:float)->float:
 return lerpf(.76,HUNT_SHAPE[Hunt.RIFT].x-RIFT_RADIUS,clampf(t,0.,1.))

# El radio se mide desde el eje de los pies. La grieta barre también
# el espacio entre dos pasos de física. La pinza deja pasar por debajo.
static func hunt_zone(move:int,ahead:float,height:float,t:float,previous:float)->bool:
 var shape:Vector4=HUNT_SHAPE[move]
 if height>shape.y: return false
 match move:
  Hunt.HEART: return t>=BLOOM_START and t<=BLOOM_END and absf(ahead)>=HEART_SAFE-1e-9 and absf(ahead)<=shape.x+1e-9
  Hunt.RIFT: return ahead>=rift_front(previous)-RIFT_RADIUS and ahead<=rift_front(t)+RIFT_RADIUS
  Hunt.PIN: return ahead>=PIN_INNER and ahead<=shape.x
  Hunt.GAZE:
   var beam:=beam_limits(t)
   return t<GAZE_END and ahead>=beam.x and ahead<=beam.y
  Hunt.SCISSORS: return ahead>=.12 and ahead<=shape.x and (height>.19 or ahead>=1.34)
 return ahead>=.05 and ahead<=shape.x

# Compás del resto. Multiplica anticipación y recuperación según el gesto:
# un corte corto se recoge pronto y un golpe a plomo deja castigarlo.
const COMPASS:Array[Vector2]=[
 Vector2(1.05,.9),Vector2(1.1,.86),Vector2(1.,.95),Vector2(1.04,1.1),Vector2(1.04,1.),Vector2(1.16,1.3),
 Vector2(1.,1.),Vector2(1.08,1.15),Vector2(1.04,1.1),Vector2(1.,1.),Vector2(1.08,1.08),Vector2(1.08,1.),
 Vector2(1.,1.05),Vector2(1.,.9),Vector2(1.,1.15),Vector2(1.,1.1),Vector2(1.,1.),Vector2(1.,1.)]
const WOLF:=4
const CLAW_EXTENSION:=.50
const OPENING:=[2.19,2.35,2.94,2.45,3.32+CLAW_EXTENSION,3.44,3.05,2.35,3.9,3.18,3.15,2.5,3.04,2.8,3.38,3.,3.5,2.38,3.08,3.09,4.1,2.45,4.35,3.06,
 2.23, 2.32, 2.93, 3.17, 2.51, 3.65,
 2.39, 3.21, 4.12, 2.53, 2.95, 3.94,
 2.72, 3.28, 2.09, 4.1, 3.34, 2.96,
 3.54, 3.34, 2.49, 2.22, 2.31, 2.58,
 2.99, 2.92, 2.77, 4.22, 2.89, 2.34,
 2.76]

enum Style { DUEL, HUNT, CHARGE, HEAVY, CAST, HYBRID }
const STYLE:=[
 Style.DUEL,Style.HUNT,Style.DUEL,
 Style.HEAVY,Style.HUNT,Style.HUNT,
 Style.CAST,Style.DUEL,Style.CAST,
 Style.HEAVY,Style.CHARGE,Style.HEAVY,
 Style.HUNT,Style.HEAVY,Style.CHARGE,
 Style.DUEL,Style.HUNT,Style.HEAVY,
 Style.HUNT,Style.DUEL,Style.CAST,
 Style.HYBRID,Style.HYBRID,Style.DUEL,
 Style.DUEL, Style.HEAVY, Style.DUEL,
 Style.HUNT, Style.HEAVY, Style.CAST,
 Style.DUEL, Style.HUNT, Style.CAST,
 Style.HEAVY, Style.DUEL, Style.CAST,
 Style.HEAVY, Style.CHARGE, Style.HEAVY,
 Style.CAST, Style.HUNT, Style.HYBRID,
 Style.CHARGE, Style.HUNT, Style.HEAVY,
 Style.DUEL, Style.HYBRID, Style.HYBRID,
 Style.CHARGE, Style.HYBRID, Style.HEAVY,
 Style.CAST, Style.DUEL, Style.HYBRID,
 Style.DUEL]
# Distancia preferida, límite para iniciar un golpe sin carrera, factor de
# marcha rápida y acciones físicas entre dos ataques a distancia.
const PROFILE:Array[Vector4]=[
 Vector4(1.24,1.91,1.14,0), Vector4(1.27,1.86,1.15,0), Vector4(1.26,1.8,1.11,0),
 Vector4(1.52,2.28,1.13,0), Vector4(1.42,1.94+CLAW_EXTENSION,1.15,0), Vector4(1.54,2.08,1.15,3),
 Vector4(3.13,2.36,1.09,0), Vector4(1.96,2.28,1.12,3), Vector4(3.68,2.66,1.08,0),
 Vector4(1.73,2.45,1.11,0), Vector4(1.48,2.12,1.14,4), Vector4(1.65,2.33,1.10,0),
 Vector4(1.53,2.18,1.14,3), Vector4(1.98,2.72,1.08,2), Vector4(1.56,2.25,1.15,3),
 Vector4(1.85,2.56,1.12,0), Vector4(1.71,2.31,1.15,3), Vector4(1.91,2.42,1.10,3),
 Vector4(1.65,2.27,1.15,2), Vector4(1.95,2.54,1.12,2), Vector4(3.87,2.45,1.09,0),
 Vector4(2.11,2.54,1.10,1), Vector4(2.28,2.72,1.13,1), Vector4(1.94,2.51,1.08,2),
 Vector4(1.6252,2.38,1.12,3), Vector4(1.6824,2.44,1.1,3), Vector4(1.6188,2.38,1.12,3),
 Vector4(1.6264,2.1,1.15,3), Vector4(1.688,2.44,1.1,3), Vector4(3.3992,2.44,1.1,0),
 Vector4(1.6284,2.38,1.12,3), Vector4(1.6216,2.1,1.15,3), Vector4(3.4136,2.44,1.1,0),
 Vector4(1.6912,2.44,1.1,3), Vector4(1.6828,2.38,1.12,3), Vector4(3.384,2.44,1.1,0),
 Vector4(1.6792,2.44,1.1,3), Vector4(1.522,2.25,1.14,4), Vector4(1.6712,2.44,1.1,3),
 Vector4(3.3952,2.44,1.1,0), Vector4(1.6144,2.1,1.15,3), Vector4(2.0336,2.48,1.13,1),
 Vector4(1.5156,2.25,1.14,4), Vector4(1.6328,2.1,1.15,3), Vector4(1.6688,2.44,1.1,3),
 Vector4(1.6884,2.38,1.12,3), Vector4(2.0768,2.48,1.13,1), Vector4(2.0264,2.48,1.13,1),
 Vector4(1.5212,2.25,1.14,4), Vector4(2.0616,2.48,1.13,1), Vector4(1.6864,2.44,1.1,3),
 Vector4(3.4008,2.44,1.1,0), Vector4(1.6772,2.38,1.12,3), Vector4(2.0544,2.48,1.13,1),
 Vector4(1.81,2.52,1.14,0)]

static func pursuit_speed(id:int)->float:
 return TEMPO[id].x*PROFILE[id].z

const RETREAT:=[0,4,5,6,8,16,19,20,
 27, 29, 32, 34, 35, 39, 40, 43, 45, 46, 49, 51,
 54]
const CHAINS:=[4,15,19,23,
 26, 27, 31, 34, 43, 45, 48, 52, 53,
 54]
const FENCE_DURATION:=.56
const FENCE_START:=.34
const FENCE_END:=.15
const SHOT_START:=.58
const SHOT_RADIUS:=.16
const BAIT_TIME:=.44

const CHARGED:=[Move.CRUSH,Move.QUAKE]
# Memoria por rival. Sólo se observan posiciones y acciones ya visibles.
# La distancia al jugador se filtra en el tiempo de simulación.
enum Outcome { HIT, PARRY, ROLL, JUMP, RETREAT, MISS }

class Read:
 # Cada intercambio pesa un 40 % menos que el siguiente. Una sola
 # defensa no basta para anticiparla y los aciertos deshacen la lectura.
 var parries:float=0.
 var rolls:float=0.
 var jumps:float=0.
 var retreats:float=0.
 var last_denied:int=-1
 var target_x:float=0.
 var jumped:bool=false
 var delayed:bool=false

 var shot_side:=0.
 var away:=0.
 var aim:=0.
 var side:=0.
 var rear:=0.
 var crosses:=0.
 var follow:=0.
 var settle:=0.
 var duration:=0.
 var turn_cd:=0.
 var crossed:=false
 var dodge_cross:bool=false

 func learn(result:Outcome,move:int)->void:
  parries=parries*.6+(.4 if result==Outcome.PARRY else 0.)
  rolls=rolls*.6+(.4 if result==Outcome.ROLL else 0.)
  jumps=jumps*.6+(.4 if result==Outcome.JUMP else 0.)
  retreats=retreats*.6+(.4 if result==Outcome.RETREAT else 0.)
  last_denied=-1 if result==Outcome.HIT else move

 func adaptation(move:int)->float:
  var score:float=0.
  var timing:float=maxf(0.,parries+rolls-.4)
  if move==Move.FEINT: score+=timing*19.
  elif move in CHARGED: score+=timing*9.
  elif move==Move.REAP: score+=maxf(0.,rolls-.4)*12.
  if jumps>.4:
   if move==Move.RISE: score+=(jumps-.4)*22.
   elif SHAPE[move].y>=1.6: score+=(jumps-.4)*12.
   elif SHAPE[move].y<1.: score-=(jumps-.4)*16.
  if retreats>.4:
   if move in [Move.THRUST,Move.POUNCE,Move.DIVE,Move.RUSH,Move.BOLT,Move.WAVE]:
    score+=(retreats-.4)*15.
   elif SHAPE[move].w<.6: score-=(retreats-.4)*8.
  return clampf(score,-5.,5.)-(1.5 if move==last_denied else 0.)

 func lead()->float:
  # Solo extrapolar una retirada que sigue en curso al iniciar el gesto.
  return clampf(.55+retreats,0.,1.)*clampf(away,0.,1.)*.62

 func missed(player:float,heading:float,move:int)->void:
  if jumped: learn(Outcome.JUMP,move)
  elif not crossed and (player-target_x)*heading>.24: learn(Outcome.RETREAT,move)
  else: learn(Outcome.MISS,move)

 func reset_contact(dt:float,stunned:bool)->void:
  rear=0.
  side=0.
  settle=0. if stunned else maxf(0.,settle-dt)
  crosses=maxf(0.,crosses-dt*.105) if stunned else 0.
  crossed=false
  dodge_cross=false
  turn_cd=0.
  away=0.
  aim=0.

 func turn_time(id:int,move:int)->float:
  var heavy:bool=STYLE[id]==Style.HEAVY or move in CHARGED
  return maxf(.18,.20+.20*TEMPO[id].y-.038*crosses)+(.09 if heavy else 0.)

 func observe(delta:float,height:float,player_dx:float,dt:float)->void:
  rear=maxf(0.,rear-dt)
  turn_cd=maxf(0.,turn_cd-dt)
  crosses=maxf(0.,crosses-dt*.105)
  settle=maxf(0.,settle-dt)
  var current:float=signf(delta)
  if absf(delta)>.09:
   if side!=0. and current!=side and turn_cd<=0.:
    rear=.96
    crosses=minf(3.,crosses+1.)
    turn_cd=.28
   side=current
  var rate:float=clampf(player_dx*side/(maxf(dt,.00001)*3.2),-1.,1.)
  away=lerpf(away,rate,1.-exp(-dt*11.))
  aim=lerpf(aim,clampf(height/maxf(1.2,absf(delta)),0.,1.),1.-exp(-dt*12.))

 func release(id:int,e:Dictionary)->void:
  var missed:bool=not e.spent or e.evaded
  var press:bool=id in CHAINS and not missed and e.step%2==1
  follow=.72 if press else (.34 if away>.24 else -.28)
  if STYLE[id]==Style.CAST: follow=.46 if e.volley>=2 else -.65
  if missed: follow=.8 if retreats>.4 else -.86
  if crossed or rear>0.: follow=.64
  duration=.075+.045*TEMPO[id].y
  if missed: duration+=.065
  if e.move in CHARGED or STYLE[id]==Style.HEAVY: duration+=.07
  if press: duration*=.66
  if crossed: duration=.065+.05*TEMPO[id].y
  settle=duration

 func response(move:int,distance:float)->float:
  var score:=0.
  if rear>0. and distance<2.6:
   if move in [Move.REAP,Move.SWEEP,Move.LOW,Move.CUT]: score+=3.8
   if move in CHARGED or move in [Move.BOLT,Move.WAVE,Move.SIGIL,Move.ERUPTION]: score-=3.
  if crosses>1.15:
   if move in [Move.REAP,Move.FEINT,Move.QUAKE]: score+=2.8
   if move==Move.RUSH: score-=1.4
  if away>.28 and (move==Move.THRUST or move==Move.POUNCE or move==Move.DIVE): score+=1.8
  if away<-.32 and move in [Move.LOW,Move.RISE,Move.SWEEP]: score+=1.6
  return score

static func skirmisher(id:int)->bool:
 return id in RETREAT

static func casting_distance(id:int,e:Dictionary)->bool:
 return STYLE[id]==Style.CAST and e.step>0 and e.volley==0

static func ranged(move:int)->bool:
 return projectile(move) or marked(move)

static func closing(move:int)->bool:
 return move in [Move.RUSH,Move.POUNCE,Move.DIVE]

static func can_cast(id:int,e:Dictionary,healing:bool)->bool:
 # Tras hostigar, un luchador debe volver a comprometerse en cuerpo a
 # cuerpo. Esperar, fallar o cambiar de proyectil no renueva el permiso.
 if STYLE[id]==Style.CAST: return e.volley<2
 if e.volley>0: return false
 if e.last_cast==0 and healing: return true
 return e.step-e.last_cast>=int(PROFILE[id].w)

static func spacing(id:int,e:Dictionary)->float:
 if id==RODENT: return 1.86
 if STYLE[id]==Style.CAST and e.volley>=2: return 1.94
 if STYLE[id]==Style.HYBRID and e.volley>0: return 1.82
 return PROFILE[id].x

static func affinity(id:int,move:int,distance:float)->float:
 match STYLE[id]:
  Style.CHARGE:
   if distance>2.12 and move==Move.RUSH: return 5.
   if move in [Move.SLAM,Move.REAP,Move.CRUSH]: return 1.7
  Style.HUNT:
   if closing(move) and distance>2.1: return 2.25
   if move in [Move.CUT,Move.LOW] and distance<1.8: return 1.25
  Style.DUEL:
   if move in [Move.THRUST,Move.FEINT,Move.REAP]: return 1.32
  Style.HEAVY:
   if move in [Move.CRUSH,Move.SLAM,Move.SWEEP,Move.QUAKE]: return 1.55
  Style.CAST:
   if ranged(move) and distance>2.48: return 2.8
  Style.HYBRID:
   if ranged(move)==(distance>2.63): return 1.65
 return 0.

static func marked(move:int)->bool:
 return move==Move.SIGIL or move==Move.ERUPTION

static func projectile(move:int)->bool:
 return move==Move.BOLT or move==Move.WAVE

# El peso depende del gesto. Una finta o un disparo siguen siendo ligeros.
# El Homúnculo comparte índices de movimiento con otros rivales.
# Sólo la mordida y los dos golpes de garra chocan contra la guardia.
static func can_deflect(id:int,move:int)->bool:
 if id==HOMUNCULUS: return move in [Hunt.BITE,Hunt.PIN,Hunt.SCISSORS]
 return true

static func heavy_contact(id:int,move:int)->bool:
 if charged(move) or move in [Move.SLAM,Move.ERUPTION]: return true
 return STYLE[id]==Style.HEAVY and move in [Move.SWEEP,Move.REAP,Move.RUSH,Move.DIVE]

static func charged(move:int)->bool:
 return move in CHARGED

static func can_fence(e:Dictionary,distance:float)->bool:
 if e.kind*3+e.form==SENTINEL:
  # Cubrir la próxima entrada tras recibir presión o fallar una serie.
  return e.fence_cd<=0. and not e.retort and distance<2.32 and e.opened<=0. and (
   e.guard>0. or (e.step>0 and (e.missed or e.step%3==2)))
 return e.kind==5 and e.fence_cd<=0. and distance<2.48 and not e.retort and (
  e.guard>0. or (e.step>0 and (e.missed or e.step%3==1)))

static func parrying(e:Dictionary)->bool:
 return e.fence<=FENCE_START and e.fence>FENCE_END

static func signature(id:int,e:Dictionary,distance:float,healing:bool)->int:
 var follow:bool=e.step%2==1
 var wounded:bool=e.hp*2<=e.max
 match id:
  RODENT: follow=distance>1.7 or healing
  SENTINEL: follow=distance<1.78 or e.evaded
  0,2: follow=distance<1.46 and e.step>0
  3,11: follow=distance>2.1 or healing
  4,5,16: follow=distance<1.85
  6,8,20: follow=distance<1.75 and not healing
  7,9,10,13,14: follow=distance<1.8 or (follow and distance<2.1)
  12: follow=distance>2.35 or e.missed
  15,17: follow=distance<1.65 or e.missed
  18,19: follow=follow!=wounded
  21: follow=distance>2.25 or healing or (wounded and follow)
  22: follow=distance<1.9 and (not wounded or follow)
  23: follow=distance>2.65 or e.missed or healing
  24,26,30,34,41,46,49,52: follow=distance<1.73 or e.evaded
  25: follow=distance>2.11 or healing
  27,31,37,40,42,43,48: follow=distance<1.85 or e.missed
  28,33,36,38,44,47,50: follow=distance<1.72 or (follow and wounded)
  29,32,35,39,51: follow=distance<2.22 or e.volley>=2
  45: follow=e.evaded or (wounded and follow)
  53: follow=distance>2.1 or healing or e.missed
 return SECONDARY[id] if follow else PRIMARY[id]

static func span(move:int,id:int)->float:
 if id==THIEF and KNIFE_RANGE.has(move): return KNIFE_RANGE[move]
 return strike_shape(id,move).x+(CLAW_EXTENSION if id==WOLF and not ranged(move) else 0.)

static func reach(move:int,id:int)->float:
 if id!=HOMUNCULUS and marked(move): return 4.65
 return span(move,id)+strike_shape(id,move).w

# La técnica se decide una vez. La orientación sigue al jugador durante el gesto.
static func choose(id:int,e:Dictionary,distance:float,healing:bool,airborne:bool=false,drift:float=0.,blocked:bool=false)->int:
 var preferred:int=signature(id,e,distance,healing)
 if id==SENTINEL:
  if e.retort: return Move.SWEEP if distance<2.25 else Move.THRUST
  if distance>2.65 and distance<=reach(Move.RUSH,id) and (drift>.4 or healing or e.step>0):
   if distance<=reach(Move.POUNCE,id) and e.move!=Move.POUNCE and (e.evaded or e.history.get(Move.RUSH,0)>e.history.get(Move.POUNCE,0)):
    return Move.POUNCE
   return Move.RUSH
 if e.retort: return Move.THRUST if e.kind==5 else preferred
 # El Draco repite la primera erupción fallida si aún le dejan espacio.
 if id==RODENT and e.step==0 and distance>reach(Move.LOW,id): preferred=Move.POUNCE
 if not healing and not airborne:
  # Ante una retirada, buscar desde la apertura una técnica que cierre distancia.
  if e.step==0 and not blocked and drift<=.4 and not (projectile(preferred) and distance<2.25):
   return preferred if distance<=minf(OPENING[id],reach(preferred,id)) else -1
  if id==22 and e.step==1 and e.missed and distance<=reach(preferred,id): return preferred
 var best:int=-1
 var highest:float=-INF
 var wounded:bool=e.hp*2<=e.max
 var chain:bool=id in CHAINS and e.step%2==1 and not e.missed
 var spells:bool=can_cast(id,e,healing)
 var chase:bool=distance>PROFILE[id].y and not blocked
 var extra:Array=EXTRA[id]
 var read:Read=e.read
 for index:int in range(extra.size()+2):
  var move:int=extra[index-2] if index>=2 else (PRIMARY[id] if index==0 else SECONDARY[id])
  if distance>reach(move,id) or (projectile(move) and distance<2.25): continue
  if ranged(move):
   if not spells: continue
   if STYLE[id] not in [Style.CAST,Style.HYBRID] and distance<2.65: continue
  elif chase and not healing and not airborne and drift<=.4:
   if not closing(move) or distance>OPENING[id]: continue
   if closing(e.move) and e.step>0: continue
   if STYLE[id]==Style.CAST and e.volley>=2: continue
  var age:int=e.step-e.history.get(move,0)
  var score:float=minf(age,12)*.7+affinity(id,move,distance)+read.response(move,distance)
  score+=read.adaptation(move)
  if id==SENTINEL:
   if closing(move) and distance<2.1: continue
   if move==Move.POUNCE and (e.evaded or read.rolls>.5): score+=3.8
   if move==Move.SWEEP and drift<-.4: score+=3.
  if move==preferred: score+=1.35
  if e.step>0 and move==e.move: score-=5.
  if airborne and id==RODENT:
   score+=5. if move==Move.SWEEP else -1.
  elif airborne:
   score+=6. if move==Move.RISE else (2. if SHAPE[move].y>=1.65 else -3.)
  if drift>.4 and not ranged(move):
   # Penalizar golpes que agotarían su avance antes de alcanzar al objetivo.
   score-=4.*clampf(distance+1.1-reach(move,id),0.,1.)
  if healing or drift>.4:
   if move==Move.THRUST or closing(move): score+=3.5
   if marked(move) or projectile(move): score+=4. if distance>2.6 else 1.
  if drift<-.4 and move in [Move.REAP,Move.LOW,Move.FEINT]: score+=2.5
  if distance>2.85 and (projectile(move) or marked(move)): score+=1.5
  if distance<1.7 and move in [Move.CUT,Move.LOW,Move.REAP,Move.SWEEP]: score+=1.2
  if e.evaded and move in [Move.FEINT,Move.QUAKE,Move.REAP]: score+=3.
  if e.missed and move in [Move.THRUST,Move.RUSH,Move.FEINT]: score+=1.6
  if wounded and (charged(move) or move==Move.ERUPTION): score+=2.
  if chain and move==SECONDARY[id]: score+=2.
  if score>highest:
   best=move
   highest=score
 return best

# Los cortes del Homúnculo avanzan de una sola zancada, a la vez que el
# brazo. El salto y la embestida conservan su propio recorrido.
const HOMUNCULUS_LUNGE:=.18
const HUNTER_LUNGE:=.21
static func lunge_start(e:Dictionary,usual:float,impact:float)->float:
 if e.kind*3+e.form==SENTINEL and closing(e.move):
  return impact*(1.-(.46 if e.move==Move.POUNCE else .29)/e.wind)
 if e.kind*3+e.form==RODENT: return bite_launch(e.move,e.wind,impact)
 if e.kind*3+e.form==HOMUNCULUS and e.move==Hunt.PIN: return pin_launch(e.wind,impact)
 if e.kind*3+e.form==THIEF and e.move==Move.POUNCE: return thief_takeoff(e.wind,impact)
 if closing(e.move): return usual
 var span:float=HOMUNCULUS_LUNGE if e.kind*3+e.form==HOMUNCULUS else HUNTER_LUNGE
 return maxf(usual,impact*(1.-span/e.wind))

static func begin(e:Dictionary,id:int,move:int,target:float,gap:float)->void:
 var read:Read=e.read
 if read.side==0.: read.side=signf(target-e.x)
 read.crossed=false
 read.dodge_cross=false
 read.shot_side=0.
 read.settle=0.
 var timing:Vector4=TEMPO[id]
 var alternate:bool=move==SECONDARY[id]
 var enraged:bool=(id in [18,19,20,21,22,23] or id>=42) and e.hp*2<=e.max
 e.move=move
 e.step+=1
 e.history[move]=e.step
 if ranged(move):
  e.last_cast=e.step
  e.volley+=1
 else:
  e.volley=0
 e.bait=0.
 e.wind=timing.y*(.82 if alternate else 1.)
 e.active=timing.z
 e.recovery=timing.w*.62*(.76 if enraged else 1.)
 if id in CHAINS and e.step%2==1: e.recovery*=.64
 match move:
  Move.RISE:
   e.wind=clampf(timing.y*.62,.34,.52)
   e.active=.19
  Move.FEINT:
   e.bait=BAIT_TIME
   e.wind=.32+timing.y*.33
   e.active=.14
  Move.CRUSH,Move.QUAKE:
   e.wind=.78+timing.y*.55
   e.active=.21
   e.recovery=maxf(.86,timing.w)
  Move.BOLT,Move.WAVE:
   e.wind=clampf(timing.y,.53,.85)
   e.active=(SHAPE[move].x-SHOT_START)/(7.8 if move==Move.BOLT else 5.65)
 # Acortar la espera de los gestos largos sin comprimir los golpes rápidos.
 if not charged(move): e.wind=minf(e.wind,maxf(.61,e.wind*.76))
 e.wind*=COMPASS[move].x
 e.recovery*=COMPASS[move].y
 if (id==SENTINEL or (id==WATCHMAN and move in WATCHMAN_MOVES)) and SWORD_TEMPO.has(move):
  var sword:Vector3=SWORD_TEMPO[move]
  e.wind=sword.x*(1.29 if id==WATCHMAN else (.86 if not closing(move) else 1.))
  e.active=sword.y
  e.recovery=sword.z*(1.45 if id==WATCHMAN else (.82 if not closing(move) else 1.))
 elif id==RODENT and BITE_TEMPO.has(move):
  var bite:Vector3=BITE_TEMPO[move]
  e.wind=bite.x
  e.active=bite.y
  e.recovery=bite.z
 elif id==HOMUNCULUS or (id==THIEF and KNIFE_TEMPO.has(move)):
  var tempo:Vector3=HOMUNCULUS_TEMPO[move] if id==HOMUNCULUS else KNIFE_TEMPO[move]
  e.wind=tempo.x
  e.active=tempo.y
  e.recovery=tempo.z
 e.evaded=false
 # Un giro anticipado desemboca en una respuesta legible. Conservar
 # siempre el aviso, el alcance y las ventanas activas del golpe.
 if read.rear>0. and move in [Move.REAP,Move.SWEEP,Move.LOW,Move.CUT]:
  e.wind=maxf(.37,e.wind*(.91-.045*read.crosses))
 # Alternar el compás sin acortar el aviso ni cambiar un ataque en curso.
 read.target_x=target
 read.jumped=false
 read.delayed=not read.delayed and read.parries+read.rolls>.4 and not e.retort and move!=Move.FEINT and not charged(move)
 if read.delayed: e.wind+=.18
 var lead:float=minf(read.lead(),maxf(0.,reach(move,id)-absf(target-e.x)))
 e.mark=target+signf(target-e.x)*lead if marked(move) else target
 e.origin=e.x
 var stride_limit:float=strike_shape(id,move).w
 e.lunge=clampf(absf(target-e.x)+lead-gap,0.,stride_limit)
 # Absorber la carrera en el primer apoyo sin añadir alcance.
 e.plant=minf(e.lunge*.36,maxf(0.,e.velocity*e.side)*e.wind*.11) if move!=Move.FEINT else 0.
 e.clock=.001
 e.spent=false
 e.cool=0.

static func shot_direction(e:Dictionary)->float:
 return e.read.shot_side if e.read.shot_side!=0. else e.side

static func shot_x(e:Dictionary,progress:float)->float:
 return e.origin+shot_direction(e)*lerpf(SHOT_START,SHAPE[e.move].x,clampf(progress,0.,1.))

# Solo cuenta el tramo del paso físico en que el proyectil estaba en vuelo.
# Se barren ambos cuerpos para que una rodada rápida no atraviese el frente.
static func shot_contact(e:Dictionary,progress:float,previous:float,player:float,height:float,dt:float)->float:
 if dt<=0. or height>SHAPE[e.move].y: return -1.
 var start:float=progress-dt/e.active
 if start>=1. or progress<0.: return -1.
 var first:float=maxf(0.,-start*e.active/dt)
 var last:float=minf(1.,(1.-start)*e.active/dt)
 var before:float=lerpf(previous,player,first)-shot_x(e,start)
 var after:float=lerpf(previous,player,last)-shot_x(e,progress)
 if absf(before)<=SHOT_RADIUS: return dt*(1.-first)
 if after*signf(before)>SHOT_RADIUS: return -1.
 var crossing:float=inverse_lerp(before,after,signf(before)*SHOT_RADIUS)
 return dt*(1.-lerpf(first,last,crossing))

static func in_arc(e:Dictionary,player:float,height:float)->bool:
 if e.kind*3+e.form==HOMUNCULUS and HUNT_SHAPE.has(e.move):
  var shape_h:Vector4=HUNT_SHAPE[e.move]
  return height<=shape_h.y and absf(player-e.x)<=shape_h.x and (e.move==Hunt.HEART or (player-e.x)*e.side>=0.)
 var shape:Vector4=strike_shape(e.kind*3+e.form,e.move)
 if height>shape.y or projectile(e.move): return false
 if marked(e.move): return absf(player-e.mark)<=shape.x
 var ahead:float=(player-e.x)*e.side
 if e.move==Move.REAP or e.move==Move.QUAKE: return absf(ahead)<=shape.x
 var id:int=e.kind*3+e.form
 var limit:float=span(e.move,id)
 # Al deshacer el paso de la finta, la suma de avances puede dejar la
 # garra a unas milmillonésimas del límite exacto.
 if id==WOLF: limit+=1e-9
 if ahead<0. and (id in [THIEF,RODENT] or e.read.dodge_cross): return false
 return ahead>=-.24 and ahead<=limit

extends RefCounted

enum Move { CUT, LOW, THRUST, POUNCE, SWEEP, SLAM, SIGIL, FROST, DIVE, ERUPTION, REAP, RUSH }
# Orden del bestiario. Velocidad, anticipación, contacto y recuperación en segundos.
const TEMPO:Array[Vector4]=[
 Vector4(2.4,.39,.14,.67), Vector4(2.12,.52,.17,.81), Vector4(1.43,.68,.15,.57),
 Vector4(1.72,.61,.22,.59), Vector4(2.95,.47,.16,.68), Vector4(2.65,.55,.13,.48),
 Vector4(1.51,.79,.19,.54), Vector4(1.93,.74,.24,.71), Vector4(1.34,.93,.21,.65),
 Vector4(1.42,.88,.19,.76), Vector4(1.85,.81,.26,.88), Vector4(1.62,.97,.18,.84),
 Vector4(2.28,.53,.2,.55), Vector4(1.19,1.08,.24,.91), Vector4(2.79,.66,.17,.69),
 Vector4(2.04,.58,.16,.49), Vector4(2.63,.69,.15,.62), Vector4(1.68,.84,.27,.68),
 Vector4(2.51,.63,.21,.51), Vector4(2.82,.57,.17,.53), Vector4(1.56,1.02,.2,.61),
 Vector4(2.19,.71,.18,.46), Vector4(1.79,1.14,.28,.74), Vector4(2.36,.77,.15,.44)]
const PRIMARY:=[Move.CUT,Move.LOW,Move.THRUST,Move.SWEEP,Move.POUNCE,Move.DIVE,
 Move.SIGIL,Move.REAP,Move.SIGIL,Move.SLAM,Move.RUSH,Move.SWEEP,
 Move.POUNCE,Move.FROST,Move.RUSH,Move.THRUST,Move.DIVE,Move.REAP,
 Move.DIVE,Move.THRUST,Move.SIGIL,Move.SWEEP,Move.ERUPTION,Move.THRUST]
const SECONDARY:=[Move.LOW,Move.POUNCE,Move.CUT,Move.POUNCE,Move.LOW,Move.CUT,
 Move.SWEEP,Move.LOW,Move.FROST,Move.SWEEP,Move.SLAM,Move.RUSH,
 Move.FROST,Move.SLAM,Move.REAP,Move.CUT,Move.THRUST,Move.SLAM,
 Move.REAP,Move.DIVE,Move.THRUST,Move.SIGIL,Move.SWEEP,Move.RUSH]
# Alcance horizontal, altura, salto del atacante y avance máximo.
const SHAPE:Array[Vector4]=[
 Vector4(1.6,1.2,.04,.68),Vector4(1.88,.5,0,.51),Vector4(2.29,1.18,0,.84),
 Vector4(1.77,1.18,.49,1.7),Vector4(2.03,1.44,.05,.48),Vector4(2.46,.65,.19,.72),
 Vector4(.69,1.86,0,0),Vector4(2.84,.49,0,0),Vector4(1.95,1.69,.84,1.63),
 Vector4(.96,2.1,0,0),Vector4(2.22,1.06,0,.18),Vector4(1.87,1.42,0,2.02)]
const OPENING:=[2.19,2.35,2.94,2.45,3.32,3.44,3.05,2.35,3.9,3.18,3.75,2.5,3.04,2.8,3.68,3.,3.5,2.38,3.08,3.09,4.1,2.45,4.35,3.06]

const RETREAT:=[0,4,5,6,8,16,19,20]
const CHAINS:=[4,15,19,23]

static func skirmisher(id:int)->bool:
 return id in RETREAT

static func marked(move:int)->bool:
 return move==Move.SIGIL or move==Move.ERUPTION

static func choose(id:int,e:Dictionary,distance:float,healing:bool)->int:
 if id in CHAINS and e.step%2==1 and not e.missed and distance<2.35:
  return SECONDARY[id] if e.move==PRIMARY[id] else PRIMARY[id]
 var follow:bool=e.step%2==1
 var wounded:bool=e.hp*2<=e.max
 match id:
  0,1,2: follow=distance<1.46 and e.step>0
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
 return SECONDARY[id] if follow else PRIMARY[id]

static func begin(e:Dictionary,id:int,move:int,target:float,gap:float)->void:
 var timing:Vector4=TEMPO[id]
 var alternate:bool=move==SECONDARY[id]
 var enraged:bool=id>=18 and e.hp*2<=e.max
 e.move=move
 e.step+=1
 e.wind=timing.y*(.82 if alternate else 1.)*(1.16 if e.missed and id>=9 else 1.)
 e.active=timing.z
 e.recovery=timing.w*(.76 if enraged else 1.)
 if id in CHAINS and e.step%2==1: e.recovery*=.64
 e.evaded=false
 e.mark=target
 e.lunge=clampf(absf(target-e.x)-gap,0.,SHAPE[move].w)
 e.clock=.001
 e.spent=false
 e.cool=0.

static func in_arc(e:Dictionary,player:float,height:float)->bool:
 var shape:Vector4=SHAPE[e.move]
 if height>shape.y: return false
 if marked(e.move): return absf(player-e.mark)<=shape.x
 var ahead:float=(player-e.x)*e.side
 if e.move==Move.REAP: return absf(ahead)<=shape.x
 return ahead>=-.24 and ahead<=shape.x

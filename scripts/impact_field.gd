extends RefCounted

const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move
const LIMIT:=12
const MEND_TIME:=2.2
const FAST_MEND_TIME:=.68
const PARRY:=-1
const STRIKE:=-2
const WAKE:=-3

# Una huella pertenece al mundo, incluso si su autor retrocede o queda aturdido.
class Trace:
 var move:int
 var source:int
 var x:float
 var side:float
 var span:float
 var power:float
 var variant:int
 var age:=0.
 var duration:float
 var fractures:bool
 var fault:=false

 func restoration()->float:
  if not fractures: return 0.
  return clampf(1.-(duration-age)/MEND_TIME,0.,1.)

var traces:Array[Trace]=[]
# Si otra ráfaga llena el cupo, terminar de cerrar las losas antiguas por debajo.
var closing:Array[Trace]=[]
var sequence:=0

func clear()->void:
 traces.clear()
 closing.clear()
 sequence=0

func advance(dt:float)->void:
 for i:int in range(closing.size()-1,-1,-1):
  closing[i].age+=dt*MEND_TIME/FAST_MEND_TIME
  if closing[i].age>=closing[i].duration: closing.remove_at(i)
 for i:int in range(traces.size()-1,-1,-1):
  traces[i].age+=dt
  if traces[i].age>=traces[i].duration: traces.remove_at(i)

func add(move:int,id:int,x:float,side:float,span:float,power:float,fractures:bool=false)->void:
 if traces.size()>=LIMIT:
  # Conservar el estallido inicial, retirando antes una marca ya fría.
  var oldest:=0
  for i:int in range(traces.size()):
   if traces[i].age>1.3:
    oldest=i
    break
  var old:Trace=traces.pop_at(oldest)
  if old.fractures and old.age>1.3:
   old.age=maxf(old.age,old.duration-MEND_TIME)
   if closing.size()>=4: closing.pop_front()
   closing.append(old)
 var t:=Trace.new()
 t.x=x
 t.side=side
 t.span=span
 t.source=id
 t.move=move
 t.power=power
 t.fractures=fractures
 t.variant=sequence%31
 sequence+=1
 t.duration=16. if fractures else (0.44 if Tactics.projectile(move) else 1.25)
 traces.append(t)

# Los mismos metros y el mismo origen que in_arc. En los ataques direccionales
# el centro del área queda a medio camino entre el pie y el límite de alcance.
func release(e:Dictionary,id:int)->void:
 if id==Tactics.GRAVEDIGGER and Tactics.ranged(e.move):
  add(Move.SLAM,id,e.x+e.side*Tactics.PICK_GROUND,e.side,.56,.84,true)
  if e.move==Move.WAVE: return
 if id==Tactics.SENTINEL and e.move==Move.POUNCE:
  add(e.move,id,e.x+e.side*1.96,e.side,.48,.76,true)
  return
 if id==Tactics.ELDER_WOLF and e.move==Move.SIGIL:
  if e.get("spell",0)==Tactics.Magic.Art.PINCER: return
  if e.get("spell",0)==Tactics.Magic.Art.FAULT:
   var half:float=e.fault_length*.5
   add(e.move,id,e.mark+e.fault_side*half,e.fault_side,half,.97,true)
   traces.back().fault=true
   return
  add(e.move,id,e.mark,e.side,Tactics.Magic.RADIUS[e.get("spell",0)],.85,true)
  return
 if id==Tactics.ELDER_WOLF and e.move in [Move.LOW,Move.POUNCE]:
  add(e.move,id,e.x+e.side*(3.13*Tactics.AXE_SCALE+Tactics.AXE_EXTRA_REACH),e.side,.76*Tactics.AXE_SCALE,.93,true)
  return
 if Tactics.is_wolf(id):
  # Polvo bajo las manos al caer o debajo de la pata que empuja la estocada.
  var landing:bool=Tactics.closing(e.move)
  var low:bool=e.move in [Move.LOW,Move.FEINT]
  var contact:float=1.12 if landing else (1.69 if low else -.72)
  add(e.move,id,e.x+e.side*contact*Tactics.wolf_scale(id),e.side,.45 if landing else .26,.41 if landing else .18)
  return
 if id==Tactics.RODENT:
  # Polvo en el apoyo, sin grietas ni golpe mágico a distancia.
  var landing:bool=e.move in [Move.POUNCE,Move.RUSH]
  add(e.move,id,e.x+e.side*Tactics.RAT_SCALE*(-.36 if e.move==Move.SWEEP else .28),e.side,.30,.32 if landing else .14)
  return
 if id==Tactics.HOMUNCULUS:
  var reach_h:float=Tactics.HUNT_SHAPE[e.move].x
  match e.move:
   Tactics.Hunt.PIN:
    var half:float=(reach_h-Tactics.PIN_INNER)*.5
    add(e.move,id,e.x+e.side*(reach_h-half),e.side,half,.75,true)
   Tactics.Hunt.HEART:
    var half:float=(reach_h-Tactics.HEART_SAFE)*.5
    for side:float in [-1.,1.]:
     add(e.move,id,e.x+side*(reach_h-half),side,half,.9,true)
   Tactics.Hunt.RIFT:
    # Una sola huella para todo el surco, aunque se abra por tramos.
    var start:float=Tactics.rift_front(0.)-Tactics.RIFT_RADIUS
    var half:float=(reach_h-start)*.5
    add(e.move,id,e.x+e.side*(start+half),e.side,half,.84,true)
  return
 var reach:float=Tactics.span(e.move,id)
 match e.move:
  Move.ERUPTION,Move.SIGIL: add(e.move,id,e.mark,e.side,reach,1.,true)
  Move.QUAKE: add(e.move,id,e.x,e.side,reach,1.15,true)
  Move.SLAM,Move.FROST: add(e.move,id,e.x+e.side*reach*.5,e.side,reach*.5,.9,true)
  Move.CRUSH: add(e.move,id,e.x+e.side*reach*.68,e.side,reach*.43,.97,true)
  Move.DIVE,Move.POUNCE,Move.RUSH,Move.RISE: add(e.move,id,e.x,e.side,.69,.52)
  Move.LOW,Move.FEINT,Move.REAP: add(e.move,id,e.x+e.side*reach*.6,e.side,.73,.36)
  Move.CUT,Move.SWEEP,Move.THRUST: add(e.move,id,e.x,e.side,.48,.22)
  Move.WAVE: add(WAKE,id,e.x+e.side*Tactics.SHOT_START,e.side,.54,.32)

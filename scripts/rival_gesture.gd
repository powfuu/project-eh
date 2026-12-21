extends RefCounted

const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move

# Cruce de las manos al pasar de un perfil al otro. La daga corta
# desciende hacia el cinturón y las armas largas se arriman al hombro.
# Las tres criaturas en vuelo recogen las alas en su propia articulación.
const TURN:Array[Vector4]=[
 Vector4(26,24,-51,0),Vector4(9,8,105,0),Vector4(29,31,-53,0),
 Vector4(27,8,-8,-16),Vector4(-43,-27,-57,-36),Vector4.ZERO,
 Vector4(0,0,-61,0),Vector4(-15,-12,0,0),Vector4.ZERO,
 Vector4(0,19,59,0),Vector4(0,23,69,0),Vector4(15,19,112,0),
 Vector4(22,16,-7,-13),Vector4(0,-62,0,27),Vector4(16,12,4,-18),
 Vector4(0,-16,61,0),Vector4(0,18,63,0),Vector4(39,51,7,0),
 Vector4(26,11,-7,-11),Vector4.ZERO,Vector4(0,0,-39,0),
 Vector4(0,-21,63,0),Vector4(0,-50,-65,-29),Vector4.ZERO]

# Desvíos sobre el arco principal en grados. Hombro, codo, muñeca y
# mano contraria. Un valor positivo alza la pieza. En las garras el
# último canal es la zarpa del fondo, en vuelo regula la apertura.
const READY:Array[Vector4]=[
 Vector4(6,9,13,6),Vector4(-13,-16,-23,-9),Vector4(-7,-12,-30,2),
 Vector4(11,7,-4,17),Vector4(-10,-8,18,-16),Vector4(4,4,11,14),
 Vector4(-11,-17,9,19),Vector4(9,8,17,-12),Vector4(5,12,8,21),
 Vector4(-15,-18,-16,-13),Vector4(7,12,18,-6),Vector4(-9,-12,-26,4),
 Vector4(-9,-8,-14,-13),Vector4(-8,-11,-15,6),Vector4(7,5,9,11),
 Vector4(10,6,14,17),Vector4(-15,-12,-17,6),Vector4(-6,-8,3,-8)]
const CONTACT:Array[Vector4]=[
 Vector4(2,2,-5,-4),Vector4(-6,-10,-14,8),Vector4(3,3,7,-6),
 Vector4(7,6,6,12),Vector4(5,7,9,7),Vector4(-4,-6,-10,-6),
 Vector4(13,21,24,18),Vector4(4,11,6,15),Vector4(-4,-3,-5,9),
 Vector4(12,21,18,14),Vector4(-3,-7,-13,4),Vector4(6,4,2,3),
 Vector4(9,12,18,-8),Vector4(-7,-9,-11,11),Vector4(-3,-6,-7,-5),
 Vector4(-5,-9,-12,-8),Vector4(7,8,9,16),Vector4(-4,-5,8,7)]

static func attack(id:int,move:int,frame:float)->Vector4:
 var raised:Vector4=READY[move]
 var hit:Vector4=CONTACT[move]
 var out:=Vector4(-3,-9,-15,7)
 var direct:bool=move==Move.THRUST or move==Move.RUSH or move==Move.BOLT
 if direct: out=Vector4(4,12,8,-5)
 elif move==Move.RISE: out=Vector4(10,18,26,-8)
 elif move==Move.SIGIL or move==Move.ERUPTION: out=Vector4(1,6,17,13)
 elif move==Move.FEINT: out=Vector4(-8,-17,-22,14)
 var strength:float=1.
 match id:
  0: # La daga corta con la muñeca, el hombro sale pronto del cruce.
   raised.z*=1.24
   out=Vector4(7,11,-18,6)
  1:
   strength=.67
   if move==Move.LOW:
    # El filo cruza bajo los ojos y no pierde de vista los tobillos.
    raised=Vector4(-17,-31,-54,-9)
  2: raised.y+=6.
  6: # La mano que invoca queda suspendida sobre la marca.
   if move==Move.SIGIL: hit.z=27.
  9: strength=.16 if move==Move.QUAKE else .29
  10: strength=.46
  11: strength=.56
  12: # Zarpas enfrentadas, luego abiertas al exhalar la escarcha.
   raised+=Vector4(8,12,12,21)
   hit+=Vector4(6,4,-4,-9)
   out=Vector4(9,12,17,-6)
  13: # Los puños no llegan al mismo tiempo.
   raised.w-=19.
   hit.w+=11.
  14: # Se agacha bajo las astas para entrar con ambas manos.
   raised+=Vector4(-8,-9,-16,-6)
   hit+=Vector4(4,3,7,16)
  15: strength=.72
  16: strength=.54
  17: strength=.47
  18: # La zarpa del fondo inicia la caída, la otra barre al aterrizar.
   raised+=Vector4(-8,-5,-12,28)
   hit+=Vector4(-3,4,10,5)
   out=Vector4(3,3,-18,19)
  19: strength=.61
  20: strength=.57
  21:
   strength=.68
   raised.z+=12.
   out=Vector4(0,8,16,2)
  22: # La garra se encoge antes de abrirse sobre la erupción.
   raised.z-=17.
   hit.z+=14.
  23: strength=.68
 var start:float=13.7 if direct else 10.1
 var end:float=22. if direct else 25.6
 var pose:Vector4=raised*smoothstep(.0,11.8,frame)
 var wrist:float=pose.z
 pose=pose.lerp(hit,smoothstep(start,end,frame))
 pose.z=lerpf(wrist,hit.z,smoothstep(start+1.3,end+.8,frame))
 pose.w=lerpf(raised.w*smoothstep(.0,10.,frame),hit.w,smoothstep(9.,23.,frame))
 pose=pose.lerp(out,smoothstep(25.,36.,frame))
 return pose*strength*(1.-smoothstep(35.,47.,frame))

static func carry(id:int,phase:float,weight:float,run:float,vital:Vector4,effort:Vector4,turn:float)->Vector4:
 var strength:float=weight*(1.+.27*run)
 var mass:float=1.
 match id:
  1,11,17,20: mass=.49
  9,10,13,15,16,21: mass=.63
  12,14,18,22: mass=.78
 var lead:float=cos(phase-.37)*strength
 var drag:float=cos(phase-.82)*strength
 var wrist:float=cos(phase-1.17)*strength
 var stance:float=effort.z+turn*.42
 var hold:float=.93*vital.y-5.8*vital.w
 var arm:float=12.*lead+1.6*vital.x+8.*stance
 var elbow:float=14.*drag+hold+12.*stance+3.*effort.x
 var hand:float=9.*wrist+2.*hold+18.*stance-4.*effort.y
 return Vector4(arm,elbow,hand,-9.*drag+hold+4.*stance)*mass

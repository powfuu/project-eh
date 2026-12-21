extends RefCounted

const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move
const Atlas=preload("res://scripts/crypt_atlas.gd")

# Al pasar por el eje de giro, el puño se guarda junto al pecho
# o baja hacia la cadera. Ángulos de antebrazo y herramienta en grados.
const TURN:Array[Vector2]=[
 Vector2(-84,-68),Vector2(-112,-104),Vector2(-74,-69),
 Vector2(-93,-70),Vector2(-87,-54),Vector2(-111,-49),
 Vector2(-89,-53),Vector2(103,83),Vector2(-75,-86),
 Vector2(-87,-66),Vector2(-102,-64),Vector2(-107,-59),
 Vector2(96,85),Vector2(103,87),Vector2(78,81),
 Vector2(-70,-58),Vector2(95,88),Vector2(15,17),
 Vector2(-105,-69),Vector2(-71,-67),Vector2(-106,-73),
 Vector2(-84,-64),Vector2(-88,-59),Vector2(-81,-63),
 Vector2(-97,-74),Vector2(-82,-63),Vector2(-109,-69),
 Vector2(-66,-53),Vector2(-75,-61),Vector2(-75,-64)]

# Desde el Soldado hasta el Draco. Recorrido de hombro, antebrazo y
# muñeca, seguido del retardo del filo en fotogramas de la coreografía.
# Los guanteletes pesados tienen menos libertad que una hoja corta.
const GRIP:Array[Vector4]=[
 Vector4(1.,.86,1.,.6),Vector4(1.13,.97,.71,1.3),Vector4(.8,.71,.63,.4),
 Vector4(1.14,1.04,1.09,.2),Vector4(.91,1.01,.92,1.6),Vector4(.79,.88,.81,.9),
 Vector4(.89,1.06,1.03,1.2),Vector4(1.17,.92,.72,.35),Vector4(.81,.8,.58,.55),
 Vector4(.87,.92,.91,1.32),Vector4(.94,1.08,1.03,.22),Vector4(.68,.76,.58,1.05),
 Vector4(1.12,1.,.71,1.26),Vector4(.92,1.08,.94,1.29),Vector4(1.08,.92,.78,1.59),
 Vector4(.89,.94,.86,.61),Vector4(1.16,1.05,.89,.53),Vector4(.66,.62,.48,1.21),
 Vector4(1.12,1.04,.93,1.49),Vector4(1.09,.97,.79,.09),Vector4(1.08,.99,.67,1.74),
 Vector4(1.16,1.07,1.06,.31),Vector4(.96,1.05,.97,.73),Vector4(.73,.88,.9,1.16),
 Vector4(.98,.89,.73,1.54),Vector4(.87,.86,.76,.64),Vector4(.94,.97,.99,1.72),
 Vector4(.72,.88,.72,1.34),Vector4(1.02,.96,.91,.47),Vector4(1.06,1.03,.95,.82)]

# En grados desde la guardia. El último canal compensa la inclinación
# del pecho para que el arma apunte al blanco durante la extensión.
# Orden de Move. Cada acción se arma, cruza el contacto y sale por un
# arco distinto del de entrada antes de recuperar el agarre.
const LOAD:Array[Vector4]=[
 Vector4(10,-38,-53,0),Vector4(19,18,-16,0),Vector4(23,-36,12,.51),
 Vector4(18,-48,-39,0),Vector4(19,-26,-57,0),Vector4(-9,-67,-61,0),
 Vector4(7,-56,-39,.42),Vector4(-4,-49,-44,0),Vector4(13,-52,-58,0),
 Vector4(16,21,24,0),Vector4(19,-39,-60,0),Vector4(21,-26,14,.58),
 Vector4(12,39,41,0),Vector4(15,-38,-41,0),Vector4(-13,-71,-66,0),
 Vector4(-19,-66,-69,0),Vector4(18,-38,-7,.6),Vector4(13,-43,-54,0)]
const EXTEND:Array[Vector4]=[
 Vector4(-19,4,36,.36),Vector4(-11,27,51,.1),Vector4(-27,-9,16,1),
 Vector4(-21,-10,28,.76),Vector4(-17,11,45,.22),Vector4(-12,39,57,.16),
 Vector4(-23,-57,-38,.79),Vector4(-18,24,46,.24),Vector4(-18,19,49,.31),
 Vector4(-16,-65,-43,.7),Vector4(-17,5,52,.28),Vector4(-25,-14,18,.95),
 Vector4(-22,-59,-49,.22),Vector4(-20,21,47,.3),Vector4(-14,28,58,.21),
 Vector4(-2,44,55,.23),Vector4(-24,-8,17,1),Vector4(-21,32,49,.34)]
const EXIT:Array[Vector4]=[
 Vector4(1,26,38,0),Vector4(12,36,32,0),Vector4(9,-24,-10,.18),
 Vector4(1,12,16,0),Vector4(14,32,27,0),Vector4(8,27,34,0),
 Vector4(3,-27,-7,0),Vector4(9,24,31,0),Vector4(9,13,31,0),
 Vector4(7,-22,-9,0),Vector4(16,30,17,0),Vector4(6,-18,-16,.21),
 Vector4(9,-39,-43,0),Vector4(6,23,29,0),Vector4(4,17,31,0),
 Vector4(9,34,24,0),Vector4(9,-26,-8,0),Vector4(6,-15,-19,0)]

# Separar la carga del hocico o del borde del casco. El codo se adelanta
# antes de alzar la muñeca, de modo que el aviso siga visible de perfil.
const HIGH_GUARD:={
 27:Vector3(-19,13,9),28:Vector3(-13,10,9),29:Vector3(-16,12,16),
 30:Vector3(-8,6,6),31:Vector3(-6,6,4),34:Vector3(-5,7,3),
 39:Vector3(-13,8,11),40:Vector3(-21,15,12),42:Vector3(-14,12,10),
 43:Vector3(-8,7,6),45:Vector3(-9,6,8),47:Vector3(-11,7,6),
 50:Vector3(-8,7,4),52:Vector3(-14,9,7),53:Vector3(-15,11,14)}

static func feint(id:int,at:float)->Vector4:
 var profile:Vector4=GRIP[id-Atlas.FIRST]
 var open:float=sin(PI*smoothstep(.0,24.,at))
 var draw:float=sin(PI*smoothstep(14.,47.,at))
 var flick:float=sin(PI*smoothstep(4.+profile.w,28.+profile.w,at))
 return Vector4((14.*open-9.*draw)*profile.x,(-27.*open+11.*draw)*profile.y,
  (-31.*flick+17.*draw)*profile.z,0.)

static func gesture(id:int,move:int,at:float)->Vector4:
 var profile:Vector4=GRIP[id-Atlas.FIRST]
 var delay:float=profile.w
 var lift:Vector4=LOAD[move]
 var strike:Vector4=EXTEND[move]
 var recover:Vector4=EXIT[move]
 # La ballesta ya se encuentra en la línea de tiro. El Prior mantiene
 # ambas manos sobre el asta. El guante encadenado entra de nudillos.
 if id==32 and move==Move.BOLT:
  lift=Vector4(16,-23,-9,.82)
  strike=Vector4(-16,-14,6,1.)
  recover=Vector4(21,-35,-16,.32)
 elif id==41:
  lift.z=clampf(lift.z,-38.,22.)
  strike.z=clampf(strike.z,-31.,32.)
 elif id==48 and strike.z>32.:
  # El doble filo alcanza las losas antes que una hoja recta.
  strike.y-=14.
  strike.z-=10.
 elif id==25 or id==36 or id==38 or id==44:
  strike.y-=9.
  strike.z=strike.y
  lift.z=lift.y
  recover.z=recover.y
 if HIGH_GUARD.has(id):
  var space:Vector3=HIGH_GUARD[id]
  var high:float=smoothstep(7.,47.,-minf(lift.y,lift.z))
  lift+=Vector4(space.x,space.y,space.z,0.)*high
  if move==Move.RISE:
   strike+=Vector4(space.x*.58,space.y*.96,space.z,0.)
   recover+=Vector4(space.x*.46,space.y*.87,space.z*.67,0.)
 # El cetro traza el sello desde la cintura y lo sostiene arriba.
 # El foco ondula en sentido contrario al brazo al disolverse la marca.
 if move==Move.SIGIL and id in [29,35,39]:
  lift=Vector4(13,11,7,.13) if id!=35 else Vector4(9,-7,-13,.18)
  strike=Vector4(-22,-45,-27,.79) if id!=39 else Vector4(-19,-38,-21,.79)
  recover=Vector4(8,-21,14,.0)
 elif move==Move.ERUPTION and id==53:
  strike=Vector4(-24,-49,-25,.7)
 var heavy:bool=Tactics.charged(move) or move==Move.SLAM
 var point:bool=move==Move.THRUST or move==Move.RUSH or move==Move.BOLT
 var start:float=9.4 if heavy or move==Move.RISE else (14. if point else 12.6)
 var end:float=22. if point else (25.1 if heavy else 24.)
 var coil:float=smoothstep(.0,10.6,at)
 var load_arm:float=smoothstep(.6,12.,at)
 var settle:float=smoothstep(26.,38.,at)
 var release:float=smoothstep(start-1.6,end-2.1,at)
 var hand:float=smoothstep(start,end,at)
 var tool:float=smoothstep(start+.73*delay,end+delay*.57,at)
 var pose:=Vector4(
  lerpf(lift.x*coil,strike.x,release),
  lerpf(lift.y*load_arm,strike.y,hand),
  lerpf(lift.z*smoothstep(delay,12.5+delay*.72,at),strike.z,tool),
  lerpf(lift.w*load_arm,strike.w,hand))
 # El codo tira primero. Al frenar, el arma completa la curva mientras
 # el hombro vuelve a la línea del pecho.
 pose.y-=sin(hand*PI)*(3. if point else 8.)
 pose.z-=sin(tool*PI)*delay*3.1
 pose.x=lerpf(pose.x,recover.x,smoothstep(24.,35.,at))
 pose.y=lerpf(pose.y,recover.y,settle)
 pose.z=lerpf(pose.z,recover.z,smoothstep(26.+delay,39.,at))
 pose.w=lerpf(pose.w,recover.w,settle)
 pose.x*=profile.x*(1.-smoothstep(34.,45.,at))
 pose.y*=profile.y*(1.-smoothstep(35.,46.,at))
 pose.z*=profile.z*(1.-smoothstep(36.,47.,at))
 pose.w*=1.-smoothstep(35.,46.,at)
 return pose

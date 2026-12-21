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
 Vector2(-70,-58),Vector2(95,88),Vector2(-87,-62),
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
 Vector4(18,-48,-39,0),Vector4(24,7,-24,0),Vector4(-9,-67,-61,0),
 Vector4(7,-56,-39,.42),Vector4(-4,-49,-44,0),Vector4(-6,-62,-71,0),
 Vector4(16,21,24,0),Vector4(23,-42,-67,0),Vector4(12,7,23,.78),
 Vector4(12,39,41,0),Vector4(23,-16,-35,0),Vector4(-23,-53,-34,0),
 Vector4(-19,-34,-56,0),Vector4(22,-44,-32,.6),Vector4(13,-43,-54,0)]
const EXTEND:Array[Vector4]=[
 Vector4(-19,4,36,.36),Vector4(-11,27,51,.1),Vector4(-27,-9,16,1),
 Vector4(-21,-10,28,.76),Vector4(-24,-12,19,.41),Vector4(-12,39,57,.16),
 Vector4(-23,-57,-38,.79),Vector4(-18,24,46,.24),Vector4(-23,25,48,.31),
 Vector4(-16,-65,-43,.7),Vector4(-17,5,52,.28),Vector4(-25,-14,18,.95),
 Vector4(-22,-59,-49,.22),Vector4(-20,21,47,.3),Vector4(-21,4,26,.21),
 Vector4(4,45,54,.23),Vector4(-24,-8,17,1),Vector4(-21,32,49,.34)]
const EXIT:Array[Vector4]=[
 Vector4(1,26,38,0),Vector4(12,36,32,0),Vector4(9,-24,-10,.18),
 Vector4(1,12,16,0),Vector4(13,11,-16,.27),Vector4(8,-12,4,0),
 Vector4(3,-27,-7,0),Vector4(9,24,31,0),Vector4(9,13,31,0),
 Vector4(7,-22,-9,0),Vector4(16,30,17,0),Vector4(14,12,-5,.21),
 Vector4(9,-39,-43,0),Vector4(6,23,29,0),Vector4(-8,33,45,0),
 Vector4(11,39,41,0),Vector4(9,-26,-8,0),Vector4(6,-15,-19,0)]

# Antebrazo y palma libres en la carga y en la descarga, en grados.
# En el corte equilibran la hoja. En el salto ambas manos buscan la presa.
const BALANCE:Array[Vector4]=[
 Vector4(-28,-19,24,36),Vector4(-17,-31,17,29),Vector4(-34,-26,32,49),
 Vector4(19,31,-49,-62),Vector4(-32,-46,33,49),Vector4(-39,-28,-5,18),
 Vector4(-18,-31,-54,-78),Vector4(-42,-53,-21,-33),Vector4(27,36,-57,-68),
 Vector4(-11,-17,-62,-71),Vector4(-24,-32,37,44),Vector4(-30,-16,38,51),
 Vector4(14,32,-24,-39),Vector4(-23,-35,31,42),Vector4(-47,-56,-9,12),
 Vector4(-65,-68,-17,-4),Vector4(-31,-22,14,16),Vector4(-48,-53,-29,-24)]

static func balance(id:int,move:int,at:float)->Vector3:
 var key:Vector4=BALANCE[move]
 var delay:float=GRIP[id-Atlas.FIRST].w
 var support:float=0.
 if id in [36,38,44]:
  # El peso de los nudillos de piedra o bronce inicia el golpe doble.
  if move==Move.SLAM: key=Vector4(-44,-57,12,21)
  elif move==Move.QUAKE: key=Vector4(-66,-79,14,28)
  elif move==Move.CRUSH: key=Vector4(18,33,-65,-73)
  elif move==Move.SWEEP: key=Vector4(22,31,-64,-77)
  elif move==Move.ERUPTION:
   key=Vector4(12,21,-69,-93) if id==44 else Vector4(-54,-61,-6,9)
 elif id==25:
  if move==Move.SWEEP: key=Vector4(29,46,-45,-54)
  elif move==Move.SLAM: key=Vector4(-47,-67,18,24)
 elif id==27 and move==Move.POUNCE:
  key=Vector4(39,44,-36,-51)
 elif id==30 and move==Move.REAP:
  key=Vector4(-39,-58,30,36)
 elif id==31:
  # Primero sale la zarpa lejana. La segunda cierra la pinza
  # al caer o traza un gancho al levantarse de la guardia.
  if move==Move.POUNCE: key=Vector4(32,43,-53,-73)
  elif move==Move.RISE: key=Vector4(7,18,-56,-103)
  elif move==Move.SWEEP: key=Vector4(24,36,-71,-85)
  elif move==Move.RUSH: key=Vector4(-16,-28,-48,-61)
  elif move==Move.QUAKE: key=Vector4(-52,-83,-21,-28)
  elif move==Move.FEINT: key=Vector4(-43,-58,31,32)
  delay+=1.2
 elif id==32 and move in [Move.BOLT,Move.WAVE]:
  # Cargar el peso antes del disparo y acompañar el retroceso
  # con las dos manos. Al bajar el arma se abre primero la palma.
  support=smoothstep(3.,11.,at)*(1.-smoothstep(29.,41.,at))
  key=Vector4(-52,-75,-45,-62) if move==Move.BOLT else Vector4(-43,-58,-31,-53)
 elif id==34:
  if move==Move.DIVE: key=Vector4(23,39,-28,-51)
  elif move==Move.THRUST: key=Vector4(-32,-42,52,68)
 elif id==37 and move==Move.RUSH:
  key=Vector4(-36,-47,27,42)
 elif id==40:
  if move==Move.POUNCE: key=Vector4(38,51,-51,-61)
  elif move==Move.LOW: key=Vector4(-41,-62,-28,-41)
  elif move==Move.DIVE: key=Vector4(14,32,-32,-53)
  elif move==Move.SLAM: key=Vector4(-51,-79,-35,-28)
  elif move==Move.RISE: key=Vector4(11,28,-52,-65)
  elif move==Move.BOLT: key=Vector4(-16,-32,-33,-52)
  delay+=1.3
 elif id==42:
  if move==Move.RUSH: key=Vector4(-24,-36,53,64)
  elif move==Move.CRUSH: key=Vector4(27,36,-44,-63)
 elif id==45:
  if move==Move.CUT: key=Vector4(-16,-29,51,59)
  elif move==Move.FEINT: key=Vector4(-54,-61,18,37)
 elif id==46:
  if move==Move.DIVE: key=Vector4(39,51,-38,-46)
  elif move==Move.SIGIL: key=Vector4(-24,-44,-64,-91)
 elif id==47:
  if move==Move.BOLT: key=Vector4(-34,-55,-67,-74)
  elif move==Move.QUAKE: key=Vector4(17,26,-32,-46)
 elif id==48:
  # Con el hacha baja, el antebrazo protege el pecho en la embestida.
  if move==Move.RUSH: key=Vector4(-17,-34,-54,-63)
  elif move==Move.SLAM: key=Vector4(-52,-71,12,31)
  elif move==Move.CRUSH: key=Vector4(22,36,-38,-53)
 elif id==49:
  # Iria guía el hielo con la palma, separada del eje de la lanza.
  if move==Move.FROST: key=Vector4(-11,-31,-54,-86)
  elif move==Move.SIGIL: key=Vector4(-63,-81,-32,-58)
  elif move==Move.DIVE: key=Vector4(21,46,-46,-57)
  elif move==Move.BOLT: key=Vector4(-41,-72,23,29)
  elif move==Move.WAVE: key=Vector4(-53,-68,-6,-19)
 elif id==50:
  if move==Move.SLAM: key=Vector4(-55,-73,13,22)
  elif move==Move.REAP: key=Vector4(11,26,-48,-63)
  elif move==Move.ERUPTION: key=Vector4(-19,-34,-66,-85)
  delay+=.7
 elif id==51:
  if move==Move.ERUPTION: key=Vector4(-17,-36,-78,-99)
  elif move==Move.SIGIL: key=Vector4(-31,-44,-63,-84)
  elif move==Move.BOLT: key=Vector4(-62,-76,-8,-11)
 elif id==53:
  if move==Move.DIVE: key=Vector4(24,43,-59,-73)
  elif move==Move.CRUSH: key=Vector4(-46,-68,22,35)
  elif move==Move.RISE: key=Vector4(-26,-47,34,43)
  elif move==Move.ERUPTION: key=Vector4(-26,-41,-68,-88)
  elif move==Move.WAVE: key=Vector4(-39,-69,-13,-23)
 var lead:float=11.4+delay
 var arm:float=lerpf(key.x*smoothstep(0.,lead,at),key.z,smoothstep(lead,24.,at))
 var hand:float=lerpf(key.y*smoothstep(1.,lead+1.,at),key.w,smoothstep(lead+1.,25.+delay,at))
 # La mano rebasa el codo al frenar y queda la última en abrirse.
 arm*=1.-smoothstep(25.,43.,at)
 hand*=1.-smoothstep(27.+delay,46.,at)
 return Vector3(deg_to_rad(arm),deg_to_rad(hand),support)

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
  if move==Move.SIGIL:
   # La mano trasera hace palanca para alzar la hoja desde la cintura.
   lift=Vector4(29,55,76,.14)
   strike=Vector4(-27,-72,-58,.7)
   recover=Vector4(4,-18,35,.18)
  else:
   lift.z=clampf(lift.z,-38.,22.)
   strike.z=clampf(strike.z,-31.,32.)
 elif id==48 and strike.z>32.:
  # El doble filo alcanza las losas antes que una hoja recta.
  strike.y-=14.
  strike.z-=10.
  if move==Move.QUAKE:
   strike.z-=5.
   recover=Vector4(11,21,19,0.)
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
  lift=Vector4(26,52,61,.13) if id!=35 else Vector4(23,65,68,.22)
  strike=Vector4(-28,-53,-14,.87) if id!=39 else Vector4(-27,-46,-6,.79)
  if id==35: strike=Vector4(-26,-62,-23,.9)
  recover=Vector4(6,-29,26,.21)
 elif move==Move.SIGIL and id in [47,51]:
  # La maza oscila como un péndulo. El Sol alza el cetro, mantiene
  # despejada la corona y apunta a la marca antes de abrir la otra mano.
  lift=Vector4(19,53,72,.19) if id==47 else Vector4(-14,-49,-38,.33)
  strike=Vector4(-26,-55,-16,.84) if id==47 else Vector4(-31,7,32,.95)
  recover=Vector4(6,13,39,.33) if id==47 else Vector4(12,-18,-6,.12)
 elif move==Move.ERUPTION:
  # Tirar de la marca hacia arriba. La muñeca baja hacia la rodilla
  # antes de que irrumpa la columna, con el otro brazo como contrapeso.
  match id:
   36,44:
    lift=Vector4(21,62,69,0.) if id==36 else Vector4(33,81,84,0.)
    strike=Vector4(-28,-46,-39,.85) if id==36 else Vector4(-29,-53,-41,.86)
    recover=Vector4(-8,-17,-8,.29)
   50:
    lift=Vector4(23,65,81,.16)
    strike=Vector4(-34,-53,-23,.92)
    recover=Vector4(9,8,31,.11)
   51:
    lift=Vector4(28,66,79,.12)
    strike=Vector4(-26,-59,-24,.72)
    recover=Vector4(-7,-28,-18,.18)
   53: strike=Vector4(-24,-49,-25,.7)
 var heavy:bool=Tactics.charged(move) or move==Move.SLAM
 var point:bool=move==Move.THRUST or move==Move.RUSH or move==Move.BOLT
 var start:float=9.4 if heavy or move==Move.RISE else (14. if point else 12.6)
 # El ariete ya avanza con el arma baja. En la siega, la hoja
 # rodea el hombro antes de atravesar ambos lados del cuerpo.
 if move==Move.RUSH: start=10.4
 elif move==Move.REAP: start=10.9
 var end:float=22. if point else (25.1 if heavy else 24.)
 var coil:float=smoothstep(.0,10.6,at)
 var load_arm:float=smoothstep(.6,12.,at)
 var settle:float=smoothstep(26.,38.,at)
 # El golpe frontal rebota. En el temblor el peso permanece sobre
 # los nudillos hasta que la onda ha dejado atrás los pies.
 if move==Move.SLAM: settle=smoothstep(25.,35.,at)
 elif move==Move.QUAKE: settle=smoothstep(31.,40.,at)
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
 if move==Move.BOLT:
  # El proyectil ya se ha separado de la mano al retroceder.
  # La culata empuja primero el codo y después levanta la punta.
  var kick:float=sin(PI*smoothstep(23.,31.,at))
  var recoil:float=sin(PI*smoothstep(23.6,32.6,at))
  pose+=Vector4(16.*kick,-13.*kick,-21.*recoil,0.)*(1. if id==32 else .62)
 pose.x*=profile.x*(1.-smoothstep(34.,45.,at))
 pose.y*=profile.y*(1.-smoothstep(35.,46.,at))
 pose.z*=profile.z*(1.-smoothstep(36.,47.,at))
 pose.w*=1.-smoothstep(35.,46.,at)
 return pose

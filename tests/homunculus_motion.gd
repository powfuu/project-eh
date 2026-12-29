extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const Choreography=preload("res://scripts/homunculus_motion.gd")
const Smear=preload("res://scripts/homunculus_smear.gd")
const RivalArt=preload("res://scripts/rival_art.gd")
const Tactics=Game.Tactics
const Move=Tactics.Move
const ID:int=Tactics.HOMUNCULUS
const DT:float=1./60.

var motion:=Motion.new()

func _initialize()->void:
 call_deferred("run")

# Punto más bajo de las dos garras. Cero es la losa. El recorte de la mano
# del fondo incluye esquinas transparentes, así que ahí se miden las uñas.
func lowest_claw(mesh:Rig.Stride)->float:
 var low:float=-INF
 for i:int in range(mesh.claw_start,mesh.posed.size()): low=maxf(low,mesh.posed[i].y)
 for i:int in range(3): low=maxf(low,(mesh.far_claw.pose*mesh.far_talons.tip(i)).y)
 return low

func fresh(g:Game)->Dictionary:
 g.foes.clear()
 g.add_creature(ID,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=1.
 return e

func check_launch()->void:
 var impact:float=Game.CLAW_START
 var wind:float=Tactics.HOMUNCULUS_TEMPO[Tactics.Hunt.PIN].x
 var track:=Choreography.track(Tactics.Hunt.PIN)
 for delay:float in [0.,.18]:
  var duration:float=wind+delay
  var launch:float=Tactics.pin_launch(duration,impact)
  assert(launch*duration/impact>.45)
  var low:float=Choreography.pin_frame(launch*.65,duration,impact)
  var hold:float=Choreography.pin_frame(launch*.8,duration,impact)
  var push:float=Choreography.pin_frame(launch,duration,impact)
  var crouch:=Choreography.sample(track.trunk,low)
  assert(absf(crouch.z-Choreography.sample(track.trunk,hold).z)<.02)
  assert(crouch.z-Choreography.sample(track.trunk,push).z>.075)
  assert(Choreography.pin_feet(launch*.8,duration,impact,hold).is_zero_approx())
  assert(Choreography.pin_feet(launch,duration,impact,push).w<0.)
  assert(is_equal_approx(Choreography.pin_frame(impact,duration,impact),Motion.CONTACT))
 for side:float in [-1.,1.]:
  var start:=Vector2(.17,-1.23)
  var target:=Vector2(2.23*side,0.)
  var previous:Vector2=start
  var vy:float=-INF
  for i:int in range(1,31):
   var at:=RivalArt.HuntArt.trajectory(start,target,Vector2.UP,i/30.)
   assert((at.x-previous.x)*side>0. and at.y<=0.)
   assert(at.y-previous.y>vy)
   vy=at.y-previous.y
   previous=at
  assert(previous.is_equal_approx(target))

func check_tracks()->void:
 assert(Choreography.KEYS.size()==6)
 for move:int in [Tactics.PRIMARY[ID],Tactics.SECONDARY[ID]]+Tactics.EXTRA[ID]:
  assert(Choreography.KEYS.has(move),"Golpe sin coreografía %d"%move)
  var track:=Choreography.track(move)
  assert(track.arms.size()==Motion.FRAMES and track.trunk.size()==Motion.FRAMES)
  # Todos los golpes salen de la guardia y vuelven a ella sin salto.
  for edge:int in [0,Motion.FRAMES-1]:
   assert(track.arms[edge].is_equal_approx(Choreography.GUARD))
   assert(track.trunk[edge].is_equal_approx(Choreography.CROUCH))
  # El codo nunca se dobla al revés: brazo y antebrazo comparten el giro.
  for pose:Vector4 in track.arms: assert(pose.y-pose.x>-50. and pose.y-pose.x<95.)

# Comparar derivadas en segundos reales. Los relojes de carga y
# contacto tienen escalas distintas incluso dentro del mismo ataque.
func check_contact_speed()->void:
 const EPS:=.0001
 for move:int in Choreography.KEYS:
  var tempo:Vector3=Tactics.HOMUNCULUS_TEMPO[move]
  for extra:float in [0.,.18]:
   var wind:float=tempo.x+extra
   var contact:float=Game.CLAW_START
   var before:float=Motion.attack_frame(contact-EPS*contact/wind,wind,ID,move)
   var after:float=Motion.attack_frame(contact+EPS*(Game.CLAW_END-contact)/tempo.y,wind,ID,move)
   assert(absf((Motion.CONTACT-before)-(after-Motion.CONTACT))<EPS*.3,"Frenazo en el contacto %d"%move)
   var last:float=-1.
   for i:int in range(481):
    var at:float=Motion.attack_frame(1.16*i/480.,wind,ID,move)
    assert(at>last,"Reloj detenido en el ataque %d"%move)
    last=at

# El fallo prolonga el apoyo hasta el mínimo del rival y añade 120 ms.
# Reservar otro tick por cada cambio de fase del reloj de combate.
func attack_ticks(e:Dictionary)->int:
 var miss:float=maxf(e.recovery,Tactics.TEMPO[ID].w*.8)+.12
 return ceili((e.wind+e.active+miss)/DT)+3

# Se arma, aguanta y descarga. El pico de velocidad pertenece al golpe,
# nunca a la carga, y antes de soltarlo el cuerpo queda casi inmóvil.
func check_rhythm(g:Game,stage:Stage)->void:
 for wind:float in [.34,.43,.57,.86,1.16]:
  var last:float=-1.
  for step:int in range(1,241):
   var at:float=Motion.attack_frame(1.16*step/240.,wind,ID)
   assert(at>last,"El golpe retrocede con preparación %.2f"%wind)
   last=at
  assert(is_equal_approx(Motion.attack_frame(Game.CLAW_START,wind,ID),Motion.CONTACT))
  assert(is_equal_approx(Motion.attack_frame(Game.CLAW_END,wind,ID),Motion.RELEASE))
 for move:int in Choreography.KEYS:
  var e:=fresh(g)
  g.x=e.x+2.6
  g.life=g.max_life
  g.timers.inv=5.
  for tick:int in range(30): motion.present(e,ID,tick*DT)
  Tactics.begin(e,ID,move,g.x,Game.body_gap(e.kind)+.22)
  e.bait=0.
  var tip:=Vector2.INF
  var start:float=e.x
  # Medir la tensión antes de la descarga propia de cada ataque.
  var snap:=Choreography.snap_time(move)
  var load_peak:float=0.
  var still:float=INF
  var strike:float=0.
  for tick:int in range(attack_ticks(e)):
   var left_before:float=e.wind*(1.-e.clock/Game.CLAW_START)
   g.update_enemy(e,DT)
   if e.clock==0.: break
   if left_before>0. and e.clock>=Game.CLAW_START:
    var elapsed:float=e.active*inverse_lerp(Game.CLAW_START,Game.CLAW_END,e.clock)
    assert(absf(elapsed-(DT-left_before))<.00001,"Tiempo perdido al soltar el golpe")
   motion.present(e,ID,(30+tick)*DT)
   var mesh:Rig.Stride=stage.posed_rival(ID,motion).stride
   var next:Vector2=mesh.claw_pose*mesh.near_talons.tip(1)
   var speed:float=next.distance_to(tip) if tip.is_finite() else 0.
   tip=next
   var left:float=e.wind*(1.-e.clock/Game.CLAW_START)
   if left>snap: load_peak=maxf(load_peak,speed)
   elif motion.frame<Motion.RELEASE: strike=maxf(strike,speed)
   if left>snap and left<snap+.06: still=minf(still,speed)
   # Los cortes no resbalan durante la carga: el paso va con el golpe.
   if not Tactics.closing(move) and left>Tactics.HOMUNCULUS_LUNGE: assert(absf(e.x-start)<.001)
  assert(strike>1.35*load_peak,"Golpe %d sin descarga: %.3f contra %.3f"%[move,strike,load_peak])
  assert(still<.02,"Golpe %d sin tensión previa: %.3f"%[move,still])

func check_neck(rig:Rig)->void:
 var skin:=rig.homunculus_skin
 var nape:=skin.nape
 assert(is_equal_approx(nape.distance_to(skin.neck_base),skin.NECK_LENGTH))
 var lever:Vector2=(skin.EYE-skin.NAPE)*skin.SKULL_SCALE
 assert(skin.eye.is_equal_approx(nape+lever.rotated(rig.head_pose.get_rotation())))
 # Medir el dibujo, no solo el hueso. La placa de la nuca no debe
 # encogerse ni ensancharse al cambiar de apoyo o lanzar un ataque.
 var neck:=skin.neck_piece
 for i:int in range(neck.start,neck.end):
  var radius:float=skin.src[i].distance_to(skin.NAPE)*skin.SKULL_SCALE
  assert(absf(skin.vertices[i].distance_to(nape)-radius)<.00001)

func check_attacks(g:Game,stage:Stage)->void:
 for move:int in Choreography.KEYS:
  var e:=fresh(g)
  g.x=e.x+2.2
  g.life=g.max_life
  g.timers.inv=5.
  Tactics.begin(e,ID,move,g.x,Game.body_gap(e.kind)+.22)
  e.bait=0.
  var lean:=Vector2(INF,-INF)
  var peak:float=0.
  var jaw:=Vector2(INF,-INF)
  for tick:int in range(attack_ticks(e)):
   g.update_enemy(e,DT)
   if e.clock==0.: break
   motion.present(e,ID,tick*DT)
   var rig:Rig=stage.posed_rival(ID,motion)
   check_neck(rig)
   var mesh:Rig.Stride=rig.stride
   var skin:=rig.homunculus_skin
   assert(skin!=null and skin.vertices.size()==skin.uv.size())
   for v:Vector2 in skin.vertices: assert(v.is_finite())
   assert(skin.eye.is_equal_approx(rig.head_pose*mesh.local(mesh.HOMUNCULUS_EYE)))
   if e.clock<Game.CLAW_START: peak=maxf(peak,skin.beat if move==Tactics.Hunt.HEART else skin.fire)
   if e.clock>=Game.CLAW_END: assert(skin.fire==0.)
   jaw=Vector2(minf(jaw.x,motion.effort.w),maxf(jaw.y,motion.effort.w))
   assert(lowest_claw(mesh)<.012,"Garra bajo la losa, golpe %d, pose %.1f"%[move,motion.frame])
   var angle:float=(mesh.posed[mesh.body_start+Rig.COLS]-mesh.posed[mesh.body_start]).angle()
   lean=Vector2(minf(lean.x,angle),maxf(lean.y,angle))
  assert(e.clock==0.,"Recuperación incompleta %d"%move)
  assert(peak>.9 and jaw.y-jaw.x>1.,"Sin aviso o mordida en el ataque %d"%move)
  assert(lean.y-lean.x>.20,"El tronco no acompaña al golpe %d (%.2f)"%[move,lean.y-lean.x])

func check_poise(g:Game,stage:Stage)->void:
 var e:=fresh(g)
 var calm:=Rect2()
 var low:=Vector2.INF
 var previous:=PackedVector2Array()
 for tick:int in range(480):
  # A mitad de la prueba aparece la presa y se encoge en guardia.
  e.read.side=1. if tick>=240 else 0.
  motion.present(e,ID,tick*DT)
  var rig:Rig=stage.posed_rival(ID,motion)
  check_neck(rig)
  var mesh:Rig.Stride=rig.stride
  var shoulder:Vector2=mesh.upper_arm.pose*mesh.upper_arm.pivot
  assert(shoulder.y-rig.homunculus_skin.eye.y<.021,"El cuello se estira en reposo")
  assert(lowest_claw(mesh)<.012)
  for i:int in range(previous.size()):
   assert(previous[i].distance_squared_to(mesh.posed[i])<.02*.02,"Tirón en reposo, instante %d"%tick)
  previous=mesh.posed.duplicate()
  for boot:Rig.Stride.Boot in mesh.boots: assert(absf(boot.contact.y)<.00001)
  var tip:Vector2=mesh.claw_pose*mesh.near_talons.tip(1)
  if tick==0: calm=Rect2(tip,Vector2.ZERO)
  elif tick<240: calm=calm.expand(tip)
  low=tip
 assert(calm.size.length()>.035,"Las garras no respiran")
 assert(e._flow.alert>.95 and low.x>calm.end.x,"La guardia no adelanta la garra")

# Los dos brazos pesan lo mismo: ninguno gira mucho más que el otro ni en
# reposo ni al andar. Y cada dedo se mueve por su cuenta.
func check_arms(g:Game,stage:Stage)->void:
 for walking:bool in [false,true]:
  var e:=fresh(g)
  e.read.side=1.
  var near:=Vector2(INF,-INF)
  var far:=Vector2(INF,-INF)
  var apart:=Vector2.ZERO
  for tick:int in range(720):
   if walking:
    e.motion=1.
    e.drive=1.
    e.velocity=2.4
    g.Gait.advance(e,ID,e.velocity*DT,Tactics.TEMPO[ID].x,Game.ENEMY_HEIGHT[e.kind],DT)
    e.x+=e.velocity*DT
   motion.present(e,ID,tick*DT)
   var mesh:Rig.Stride=stage.posed_rival(ID,motion).stride
   if tick<90: continue
   var turn:float=rad_to_deg(mesh.claw_pose.get_rotation())
   near=Vector2(minf(near.x,turn),maxf(near.y,turn))
   turn=rad_to_deg(mesh.far_claw.pose.get_rotation())
   far=Vector2(minf(far.x,turn),maxf(far.y,turn))
   apart=apart.max(Vector2(absf(motion.grips[0].knuckles.x-motion.grips[0].knuckles.y),absf(motion.grips[1].knuckles.y-motion.grips[1].knuckles.z)))
   # Ningún dedo se despega de su nudillo ni se dobla sobre la palma.
   for finger:int in range(3):
    for grip:Motion.Grip in motion.grips: assert(absf(grip.knuckles[finger])<30. and absf(grip.talons[finger])<22.)
  var ratio:float=(near.y-near.x)/(far.y-far.x)
  assert(ratio>.7 and ratio<1.35,"Brazos desiguales, andando %s: %.2f"%[walking,ratio])
  assert(minf(apart.x,apart.y)>4.,"Los dedos se mueven en bloque: %s"%apart)

# Balanceo del brazo durante un segundo, a los fotogramas indicados.
func swung(side:int,rate:int)->Motion.Grip:
 var grip:=Motion.Grip.new(side)
 grip.rest(0.,Vector4.ZERO,0.,0.)
 for tick:int in range(rate+1):
  grip.advance(40.*sin(5.*tick/rate),0. if tick==0 else 1./rate,0.)
 return grip

# La mano pesa: se retrasa al arrancar el brazo, se asienta al parar, no
# depende de los FPS y no avanza en pausa. La uña gira sin deformarse.
func check_hands(g:Game,stage:Stage)->void:
 for side:int in [Motion.Grip.Hand.NEAR,Motion.Grip.Hand.FAR]:
  var fine:=swung(side,120)
  for rate:int in [30,60]:
   var other:=swung(side,rate)
   assert((fine.knuckles-other.knuckles).length()<2.,"Nudillos distintos a %d FPS"%rate)
   assert((fine.talons-other.talons).length()<2.,"Uñas distintas a %d FPS"%rate)
   assert(absf(fine.wrist-other.wrist)<2.,"Muñeca distinta a %d FPS"%rate)
  var held:=[fine.knuckles,fine.talons,fine.wrist]
  fine.advance(fine.arm,0.,0.)
  assert(held==[fine.knuckles,fine.talons,fine.wrist],"La mano avanza en pausa")
  var grip:=Motion.Grip.new(side)
  grip.rest(0.,Vector4.ZERO,0.,0.)
  grip.advance(0.,DT,0.)
  for tick:int in range(9): grip.advance(6.*(tick+1),DT,0.)
  for finger:int in range(3): assert(grip.knuckles[finger]-grip.aim[finger]>2.,"El dedo no acusa el giro del brazo")
  for tick:int in range(90): grip.advance(54.,DT,0.)
  assert((grip.knuckles-grip.aim).length()<.1 and (grip.talons-grip.hook).length()<.1,"La mano no se asienta")
 var e:=fresh(g)
 motion.present(e,ID,0.)
 for grip:Motion.Grip in motion.grips:
  grip.knuckles=Vector3(18.,-12.,15.)
  grip.talons=Vector3(-10.,14.,12.)
  if grip.hand==Motion.Grip.Hand.FAR: grip.wrist=9.
 var mesh:Rig.Stride=stage.posed_rival(ID,motion).stride
 for hand:Rig.Stride.Talons in [mesh.near_talons,mesh.far_talons]:
  for finger:int in range(3):
   var nail:int=0
   for j:int in range(hand.first[finger],hand.first[finger+1]):
    var share:Vector3=hand.share[j-hand.start]
    if share.y<1.: continue
    nail+=1
    var before:float=mesh.points[j].distance_to(hand.tips[finger])
    assert(absf(hand.bent[j-hand.start].distance_to(hand.tip(finger))-before)<.0005,"La uña %d se deforma"%finger)
   assert(nail>3)

func check_smear(stage:Stage,g:Game)->void:
 var e:=fresh(g)
 motion.present(e,ID,0.)
 var rig:Rig=stage.posed_rival(ID,motion)
 var smear:=Smear.new()
 # Con decimales que no caben en 32 bits, la pausa no debe vaciar el rastro.
 for i:int in range(Smear.SAMPLES+6):
  for again:int in range(2):
   smear.record(1000.1+i*.005,1.,Transform2D(0.,Vector2(i*.1,0.)),rig.stride,rig.head_pose)
 assert(smear.count==Smear.SAMPLES)
 assert(is_equal_approx(smear.paths[Smear.NEAR][0].x-smear.paths[Smear.NEAR][1].x,.1))
 # Tras un corte largo o un cambio de lado empieza una estela nueva.
 smear.record(1002.,1.,Transform2D.IDENTITY,rig.stride,rig.head_pose)
 assert(smear.count==1)
 smear.record(1002.01,1.,Transform2D(0.,Vector2(9.,0.)),rig.stride,rig.head_pose)
 assert(smear.count==1)

# Destello con antelación fija, estela que se apaga sola y piedra arañada.
func check_effects(g:Game,stage:Stage)->void:
 for move:int in Choreography.KEYS:
  var e:=fresh(g)
  g.x=e.x+2.2
  g.life=g.max_life
  g.timers.inv=5.
  Tactics.begin(e,ID,move,g.x,Game.body_gap(e.kind)+.22)
  e.bait=0.
  var cue:=Vector2(0.,-1.)
  for tick:int in range(attack_ticks(e)):
   g.update_enemy(e,DT)
   if e.clock==0.: break
   motion.present(e,ID,tick*DT)
   var rig:Rig=stage.posed_rival(ID,motion)
   check_neck(rig)
   RivalArt.talon_track(e,rig.stride,rig.head_pose)
   var smear:Smear=e._flow.smear
   if smear!=null and smear.flare>cue.x and e.clock<Game.CLAW_START:
    cue=Vector2(smear.flare,e.wind*(1.-e.clock/Game.CLAW_START))
  assert(cue.x>.8 and absf(cue.y-Smear.CUE)<.03,"Aviso a destiempo en el golpe %d: %s"%[move,cue])
  var trail:Smear=e._flow.smear
  assert(trail.flare==0.,"El destello sigue encendido tras el golpe %d"%move)
  for i:int in range(Smear.EMBERS):
   assert(trail.ember_life[i]<=.5 and trail.ember_speed[i].is_finite())
  var scraped:int=0
  for born:float in trail.scratch_born: scraped+=int(born>=0.)
  if move==Move.LOW: assert(scraped>0,"El zarpazo bajo no araña la losa")

# Encajar un golpe no baja los brazos y el jadeo se pasa con el descanso.
# El jadeo no debe sustituir la inclinación de la carrera.
func check_stride(g:Game,stage:Stage)->void:
 for worn:bool in [false,true]:
  var e:=fresh(g)
  e.read.side=1.
  if worn: e.hp=1
  var speed:float=Tactics.TEMPO[ID].x
  var sprint:float=Tactics.pursuit_speed(ID)
  var height:float=Game.ENEMY_HEIGHT[e.kind]
  for tick:int in range(255):
   var space:float=5.1 if tick<95 else (-2.22 if tick<185 else 0.)
   var dx:float=Game.Gait.travel(e,ID,space,speed,sprint,DT)
   e.x+=dx
   Game.Gait.advance(e,ID,dx,speed,height,DT)
   motion.present(e,ID,tick*DT)
   var rig:=stage.posed_rival(ID,motion)
   check_neck(rig)
   var arm:=rig.stride.upper_arm
   var rise:float=(arm.pose*arm.pivot).y-rig.homunculus_skin.eye.y
   assert(absf(rise)<.042,"El cuello se alarga al cambiar de paso")
   assert(absf(rig.head_pose.get_rotation()-.055)<.019,"La mirada se desvía al caminar")
   if tick in range(65,95): assert(motion.balance.x>.066,"Carrera sin impulso")
   if tick in range(155,185):
    assert(motion.balance.x<0.,"Retroceso sin contrapeso")
    var mesh:=rig.stride
    var near_wrist:Vector2=mesh.claw_pose*mesh.wrist
    var far_wrist:Vector2=mesh.far_claw.pose*mesh.far_talons.wrist
    assert(minf(near_wrist.y,far_wrist.y)>-.51,"Guardia demasiado alta al retroceder")
    assert(lowest_claw(mesh)<.012,"Las uñas atraviesan la losa al retroceder")
   if tick>235 and not worn: assert(motion.balance.is_zero_approx())

func check_reactions(g:Game)->void:
 var e:=fresh(g)
 e.read.side=1.
 for tick:int in range(120): motion.present(e,ID,tick*DT)
 e.flash=.16
 for tick:int in range(9):
  motion.present(e,ID,(120+tick)*DT)
  e.flash=maxf(0.,e.flash-DT)
  assert(motion.articulation.y>12.,"Suelta la guardia al recibir un golpe")
 e._flow.fatigue=1.
 for tick:int in range(480): motion.present(e,ID,(129+tick)*DT)
 assert(e._flow.fatigue<.01)
 e.hp=int(.2*e.max)
 for tick:int in range(480): motion.present(e,ID,(609+tick)*DT)
 assert(e._flow.fatigue>.55,"Malherido y sin jadear")

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.get_node("RefugeMusic").stop()
 var stage:Stage=g.get_node("Stage")
 check_tracks()
 check_launch()
 check_contact_speed()
 check_rhythm(g,stage)
 check_attacks(g,stage)
 check_poise(g,stage)
 check_arms(g,stage)
 check_hands(g,stage)
 check_smear(stage,g)
 check_effects(g,stage)
 check_stride(g,stage)
 check_reactions(g)
 g.queue_free()
 await process_frame
 await process_frame
 print("PASS Coreografía, suelo, reposo y estelas del Homúnculo")
 quit()

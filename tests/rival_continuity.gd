extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Homunculus=preload("res://scripts/homunculus_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const Tactics=Game.Tactics
const DT:float=1./60.
enum Transition {WINDUP,IMPACT,CROSS,LATE_CROSS,REVERSE}

var motion:Motion=Motion.new()

func _initialize()->void:
 call_deferred("run")

# Comprobar la piel que se dibuja, después de aplicar el cuello, los
# pliegues y el brazo libre. Ambas mitades de la celda deben mirar al frente.
func check_skin(rig:Rig)->void:
 var skin:PackedVector2Array=rig.dynamics.skin
 for k:int in range(skin.size()-Rig.COLS-2):
  if k%(Rig.COLS+1)==Rig.COLS: continue
  var a:Vector2=skin[k]
  var diagonal:Vector2=skin[k+Rig.COLS+2]-a
  assert((skin[k+1]-a).cross(diagonal)>0.)
  assert(diagonal.cross(skin[k+Rig.COLS+1]-a)>0.)

func check_rest(g:Game,rig:Rig,id:int)->void:
 g.foes.clear()
 g.add_creature(id,g.tile,-12.)
 g.add_creature(id,g.tile,-14.)
 var e:Dictionary=g.foes[0]
 motion.present(e,id,0.)
 var first:Vector4=motion.vital
 motion.present(g.foes[1],id,0.)
 assert(motion.vital!=first)
 var min_y:float=INF
 var max_y:float=-INF
 for i:int in range(24):
  motion.present(e,id,i/(24.*Motion.Gait.BREATH[id]))
  rig.pose(motion)
  check_skin(rig)
  var head:Vector2=rig.head_pose*Vector2(rig.upper.x,rig.upper.y)
  min_y=minf(min_y,head.y)
  max_y=maxf(max_y,head.y)
 assert(max_y-min_y>.008,"Respiración inmóvil en %d"%id)

func check_grips(rig:Rig)->void:
 var s:Rig.Stride=rig.stride
 if s==null:
  var wing:Rig.Flight=rig.wing
  var at:Vector2=wing.hand.pivot
  assert((wing.forearm.pose*at).distance_to(wing.hand.pose*at)<.00001)
  if wing.blade!=null:
   var grip:Vector2=wing.blade.pivot
   assert((wing.guard_arm.pose*grip).distance_to(wing.blade.pose*grip)<.00001)
  return
 if s.free_hand!=null:
  var wrist:Vector2=s.free_hand.pivot
  assert((s.free_arm.pose*wrist).distance_to(s.free_hand.pose*wrist)<.00001)
  assert(is_equal_approx(s.free_hand.pose.determinant(),1.))
 if s.oracle!=null:
  var wrist:Vector2=s.oracle.palm.pivot
  assert((s.oracle.forearm.pose*wrist).is_equal_approx(s.oracle.palm.pose*wrist))
  for finger:Rig.MeshLayer.Part in s.oracle.fingers:
   assert((s.oracle.palm.pose*finger.pivot).is_equal_approx(finger.pose*finger.pivot))
 if s.rival==52:
  assert(s.appendages.spines.size()==10)
  for spine:Rig.MeshLayer.Part in s.appendages.spines:
   var root_at:Vector2=s.anchor(rig.dynamics.skin,spine.pivot)
   assert(root_at.distance_to(spine.pose*spine.pivot)<.00001)
 if s.striking_arm!=null:
  var arm:Rig.MeshLayer.Part=s.striking_arm
  var fist:Rig.MeshLayer.Part=s.gauntlet
  assert((arm.pose*fist.pivot).distance_to(fist.pose*fist.pivot)<.00001)
  if s.rival==32:
   for digit:Rig.MeshLayer.Part in s.fingers:
    assert((s.free_hand.pose*digit.pivot).distance_to(digit.pose*digit.pivot)<.00001)
   if motion.balance.z>=.99999:
    assert((s.free_hand.pose*s.fingers[1].pivot).distance_to(fist.pose*s.stock)<.00001)
  if s.rival==41:
   var other:Rig.MeshLayer.Part=s.appendages.near_arm
   var across:Vector2=other.pivot.direction_to(fist.pivot).orthogonal()
   assert((other.pose*other.pivot).distance_to(fist.pose*other.pivot)<.00001)
   assert(is_equal_approx(fist.pose.basis_xform(across).length(),1.))
   assert(fist.pose.determinant()>=.559 and fist.pose.determinant()<=1.001)
  else: assert(is_equal_approx(fist.pose.determinant(),1.))
 elif s.weapons!=null and s.weapons.second!=null:
  var hilt:Vector2=s.weapons.other_grip
  var socket:Vector2=s.weapons.weapon.pose*hilt
  assert((s.weapons.second.pose*hilt).distance_to(socket)<.00001)
 elif s.axe!=null:
  for arm:Rig.Stride.Axe.Arm in [s.axe.front,s.axe.back]:
   assert((arm.lower.pose*arm.grip).distance_to(s.axe.shaft.pose*arm.grip)<.0001)

func check_steps(g:Game,rig:Rig,id:int,turns:bool)->void:
 if rig.stride==null: return
 g.foes.clear()
 g.add_creature(id,g.tile,-12.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=1.
 var walk:float=Tactics.TEMPO[id].x
 var sprint:float=Tactics.pursuit_speed(id)
 var height:float=Game.ENEMY_HEIGHT[e.kind]
 var last:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
 var slip:float=0.
 var facing:float=1.
 var feet:=rig.stride.boots
 var paws:=PackedVector2Array()
 var paw_layer:Rig.MeshLayer
 var planted:=Vector4i.ZERO
 # Parada completa, marcha atrás y nuevo impulso antes de que el
 # segundo talón termine de asentarse. Medir ambas suelas en el mundo.
 # El último giro empieza en 262. Incluir la salida del pie libre.
 var end:=264+ceili((float(Tactics.TURN_SECONDS.get(id,0.))+Tactics.TURN_INERTIA)/DT)
 for tick:int in range(maxi(300,end) if turns else 300):
  var space:float=0.
  if turns:
   if tick<232: space=5.1
   e.side=-1. if (tick>=52 and tick<107) or (tick>=146 and tick<205) or tick>=262 else 1.
  elif tick<52 or (tick>=175 and tick<236): space=5.1
  elif tick>93 and tick<157: space=-2.22
  var dx:float=Game.Gait.travel(e,id,space,walk,sprint,DT)
  e.x+=dx
  Game.Gait.advance(e,id,dx*e.side,walk,height,DT)
  motion.present(e,id,tick*DT)
  rig.pose(motion)
  # Los dos lobos usan cuatro patas articuladas. El par de botas de la
  # malla auxiliar no llega al escenario. Medir las cuatro huellas reales.
  if Tactics.is_wolf(id):
   var skin:=rig.wolf_skin
   var mount:float=Game.wolf_mount(id)
   var grounded:bool=false
   for i:int in 4:
    var sole:Vector2=skin.paws[i]
    var floor_y:float=(skin.SOLES[i].y-skin.BASE.y)/skin.SCALE
    assert(sole.is_finite() and sole.y<.001)
    if absf(sole.y-floor_y)<.002: grounded=true
    if skin.view!=null or skin.visible_mesh()!=paw_layer: continue
    assert(sole.distance_to(paws[i])/DT<11.,"Salto de pata %d en %d"%[id,tick])
    if absf(sole.y-floor_y)<.000001 and absf(paws[i].y-floor_y)<.000001:
     slip+=absf((sole.x-paws[i].x)*motion.facing+dx/mount)
     planted[i]+=1
   if skin.view==null and motion.pivot==0. and motion.run<.55:
    assert(grounded,"Trote sin apoyo %d en %d"%[id,tick])
   paw_layer=skin.visible_mesh()
   paws=skin.paws.duplicate()
   continue
  assert(absf(maxf(feet[0].contact.y,feet[1].contact.y))<.00001)
  for i:int in range(2):
   # Al cambiar de perfil el pie cercano ocupa la profundidad del
   # lejano. Conservar su trayectoria de pantalla durante el intercambio.
   var sole:Vector2=feet[i if motion.facing>0. else 1-i].contact
   sole.x=e.x/height+sole.x*motion.facing
   if tick>0:
    if facing!=motion.facing: assert(sole.distance_to(last[i])<.045,"Giro de pie %d en %d"%[id,tick])
    if sole.y>-.0002 and last[i].y>-.0002:
     slip+=absf(sole.x-last[i].x)
    var travel:Vector2=sole-last[i]-Vector2(dx/height,0.)
    assert(travel.length()<.11,"Salto de pie %d en %d"%[id,tick])
   last[i]=sole
  facing=motion.facing
 assert(slip<(.065 if turns else .05),"Deslizamiento en %d de %.4f"%[id,slip])
 if Tactics.is_wolf(id):
  for i:int in 4:
   assert(planted[i]>0 and paws[i].is_equal_approx((rig.wolf_skin.SOLES[i]-rig.wolf_skin.BASE)/rig.wolf_skin.SCALE))
 else:
  for boot:Rig.Stride.Boot in feet: assert(boot.contact.is_equal_approx(boot.rest))

# El avance del ataque se calcula en la física. Seguir las suelas en el
# mundo desde el último paso de aproximación hasta retirar el arma.
func check_lunge(g:Game,rig:Rig,id:int,move:int,start:int)->void:
 g.foes.clear()
 g.add_creature(id,g.tile,-14.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.cool=5.
 e.side=1.
 g.life=g.max_life
 g.x=-9.62
 g.timers.inv=5.
 var height:float=Game.ENEMY_HEIGHT[e.kind]
 var last:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
 var slip:float=0.
 for tick:int in range(-start-1,240):
  if tick==0:
   g.x=e.x+minf(4.1,Tactics.reach(move,id))
   Tactics.begin(e,id,move,g.x,Game.body_gap(e.kind)+.22)
  if tick> -start-1: g.update_enemy(e,DT)
  if tick< -3: continue
  motion.present(e,id,(tick+start+1)*DT)
  rig.pose(motion)
  for i:int in range(2):
   var sole:Vector2=rig.stride.boots[i].contact
   sole+=Vector2(e.x,-e.lift-motion.fall-motion.float_height)/height
   if tick>=0 and sole.y>-.0002 and last[i].y>-.0002:
    var slide:float=absf(sole.x-last[i].x)
    slip+=slide
    assert(slide<.015,"Apoyo brusco en %d / %d, paso %d"%[id,move,tick])
   last[i]=sole
  if tick>=0 and e.clock==0.: break
 assert(e.clock==0. and slip<.04,"Deslizamiento en ataque %d / %d de %.4f"%[id,move,slip])

func check_turn(g:Game,rig:Rig,id:int)->void:
 var layer:Rig.MeshLayer=rig.stride if rig.stride!=null else rig.wing
 g.foes.clear()
 g.add_creature(id,g.tile,-12.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 var previous:=PackedVector2Array()
 var front:float=1.
 var tip:=Vector2.ZERO
 # Recorrer el giro completo, incluida la inercia de los perfiles lentos.
 var duration:float=Tactics.TURN_SECONDS.get(id,0.)+Tactics.TURN_INERTIA
 for tick:int in range(maxi(18,2+ceili(duration/DT))):
  e.side=1. if tick==0 else -1.
  motion.present(e,id,tick*DT)
  rig.pose(motion)
  check_skin(rig)
  check_grips(rig)
  if rig.stride!=null and rig.stride.gauntlet!=null:
   # Medir también la punta en pantalla al invertir el dibujo.
   var point:Vector2=rig.stride.gauntlet.pose*rig.stride.focus
   # El Soldado y el Lancero dibujan la hoja articulada en otra malla.
   if id in [Tactics.SOLDIER,Tactics.LANCER]: point=rig.guard_skin.tip
   point.x*=motion.facing
   if front!=motion.facing:
    assert(point.distance_to(tip)<.19,"Giro de arma %d, salto %.4f"%[id,point.distance_to(tip)])
   tip=point
  front=motion.facing
  for j:int in range(previous.size()):
   assert(previous[j].distance_squared_to(layer.posed[j])<.2*.2,"Giro brusco %d en %d"%[id,tick])
  previous=layer.posed.duplicate()
 assert(front==-1. and motion.tuck==0.)

func check_release(g:Game,id:int,move:int)->void:
 # Cruzar detrás al final de la carga o volver al lado inicial
 # mientras el rival recoge el arma. El primer contacto fija la dirección.
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for cross_back:bool in [false,true]:
   g.foes.clear()
   g.add_creature(id,g.tile,-12.)
   var e:Dictionary=g.foes[0]
   e.arrival=0.
   e.side=1.
   g.life=g.max_life
   g.timers.inv=5.
   Tactics.begin(e,id,move,e.x+1.6,Game.body_gap(e.kind)+.22)
   e.bait=0.
   var left:float=minf(.33,e.wind*.99) if cross_back else dt*.5
   e.clock=Game.CLAW_START*(1.-left/e.wind)
   motion.present(e,id,0.)
   for tick:int in range(1,ceili(left/dt)+2):
    g.x=e.x+(1.6 if cross_back and tick*dt>left*.7 else -1.6)
    g.update_enemy(e,dt)
    motion.present(e,id,tick*dt)
    if e.clock>=Game.CLAW_START: break
   assert(e.clock>=Game.CLAW_START and e.read.crossed)
   assert(motion.facing==e.side and motion.tuck<.001,"Dirección al soltar %d / %d a %d Hz"%[id,move,hz])
   if Tactics.projectile(move): assert(motion.facing==e.read.shot_side)

# El Homúnculo descarga el golpe en pocas décimas. Sólo en ese tramo se
# admite un recorrido largo por fotograma, que la estela cubre por completo.
func stride_limit(id:int,usual:float)->float:
 var bursting:bool=motion.state==Motion.State.ATTACK and motion.frame>Homunculus.COILED and motion.frame<=Homunculus.RELEASE
 if id==Tactics.HOMUNCULUS and bursting: return .42
 # Los cazadores de la cripta arman y descargan de verdad: la punta del
 # arma recorre como mucho un cuarto de su altura por fotograma.
 if Motion.Repertoire.has(id) and motion.state==Motion.State.ATTACK: return maxf(usual,.27)
 return usual

func check_transition(g:Game,rig:Rig,id:int,move:int,transition:Transition)->void:
 var layer:Rig.MeshLayer=rig.stride if rig.stride!=null else rig.wing
 g.foes.clear()
 g.add_creature(id,g.tile,-14.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=1.
 g.life=g.max_life
 g.x=-10.64
 g.timers.inv=5.
 Tactics.begin(e,id,move,g.x,Game.body_gap(e.kind)+.22)
 e.bait=0.
 e.clock=Game.CLAW_START
 if transition==Transition.WINDUP: e.clock*=.51
 elif transition==Transition.REVERSE: e.clock*=.18
 var previous:PackedVector2Array=PackedVector2Array()
 var peak:float=0.
 var profile:float=1.
 for tick:int in range(38 if transition==Transition.LATE_CROSS else 25):
  if (transition==Transition.CROSS and tick==1) or (transition==Transition.LATE_CROSS and tick==6):
   e.spent=true
   g.x=e.x-1.6
  elif transition==Transition.REVERSE and tick==1:
   g.x=e.x-1.6
  elif (transition==Transition.WINDUP and tick==1) or (transition==Transition.IMPACT and tick==2):
   Game.Duel.expose(e,Game.STUN_TIME)
   # Durante la pausa el estado ya ha cambiado, pero el reloj sigue
   # en la pose de carga o de contacto que recibió el golpe.
   motion.present(e,id,(tick-1)*DT)
   rig.pose(motion)
   for j:int in range(previous.size()):
    assert(previous[j].distance_squared_to(layer.posed[j])<.00001*.00001,"Salto al aturdir %d / %d en %d"%[id,move,j])
  if tick>0: g.update_enemy(e,DT)
  motion.present(e,id,tick*DT)
  rig.pose(motion)
  # El pivote y el reflejo del dibujo se aplican en el escenario.
  # Comparar la trayectoria local de todos los puntos de la malla.
  if rig.wolf_skin!=null:
   var mesh:=rig.wolf_skin.visible_mesh()
   if mesh!=layer:
    # Un perfil dibujado en otra celda tiene otra topología.
    assert(previous.is_empty() or motion.pivot>0. or mesh==rig.wolf_skin)
    layer=mesh
    previous.clear()
   elif profile!=motion.facing:
    for j:int in previous.size(): previous[j].x*=-1.
   profile=motion.facing
  var slack:float=.19/stride_limit(id,.19)
  for j:int in range(previous.size()):
   peak=maxf(peak,previous[j].distance_squared_to(layer.posed[j])*slack*slack)
  previous=layer.posed.duplicate()
  check_grips(rig)
  if tick==0 or tick==8 or tick==18:
   check_skin(rig)
   # Una segunda presentación en la misma pausa de impacto no debe
   # consumir recorrido ni adelantar el batido de las alas.
   motion.present(e,id,tick*DT)
   rig.pose(motion)
   if rig.wolf_skin!=null: assert(layer==rig.wolf_skin.visible_mesh())
   assert(previous==layer.posed,"Avance en pausa %d / %d / %d"%[id,move,tick])
   if tick==8:
    # La disolución debe salir de la pose visible, incluso a medio giro.
    motion.sample(id,Motion.State.DEFEAT,move,0.)
    motion.last_pose(e._flow,id,0.)
    rig.pose(motion)
    if rig.wolf_skin!=null: assert(layer==rig.wolf_skin.visible_mesh())
    assert(previous==layer.posed,"Salto al morir %d / %d"%[id,move])
 assert(peak<.19*.19,"Salto en %d / %d / %d de %.4f"%[id,move,transition,sqrt(peak)])

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.get_node("RefugeMusic").stop()
 var stage:Stage=g.get_node("Stage")
 var cases:int=0
 var steps:int=0
 for id:int in range(Game.CREATURES.size()):
  var rig:Rig=stage.rival_parts(id,Motion.Cel.REST)[0]
  check_rest(g,rig,id)
  check_steps(g,rig,id,false)
  check_steps(g,rig,id,true)
  check_turn(g,rig,id)
  for move:int in [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id]:
   check_release(g,id,move)
   if rig.stride!=null:
    for approach:int in [0,21]:
     check_lunge(g,rig,id,move,approach)
     steps+=1
   for transition:Transition in [Transition.WINDUP,Transition.IMPACT,Transition.CROSS,Transition.LATE_CROSS,Transition.REVERSE]:
    check_transition(g,rig,id,move,transition)
    cases+=1
 g.queue_free()
 await process_frame
 await process_frame
 print("PASS Respiración, pausas, agarres, apoyos en %d ataques y %d transiciones de combate"%[steps,cases])
 quit()

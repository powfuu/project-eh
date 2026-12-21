extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const Tactics=Game.Tactics
const DT:float=1./60.
enum Transition {WINDUP,IMPACT,CROSS}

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

func check_transition(g:Game,rig:Rig,id:int,move:int,transition:Transition)->void:
 var layer:Rig.MeshLayer=rig.stride if rig.stride!=null else rig.wing
 g.foes.clear()
 g.add_creature(id,g.tile,-14.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=1.
 g.life=100
 g.x=-10.64
 g.timers.inv=5.
 Tactics.begin(e,id,move,g.x,Game.body_gap(e.kind)+.22)
 e.bait=0.
 e.clock=Game.CLAW_START*(.51 if transition==Transition.WINDUP else 1.)
 var previous:PackedVector2Array=PackedVector2Array()
 var peak:float=0.
 for tick:int in range(25):
  if transition==Transition.CROSS and tick==1:
   e.spent=true
   g.x=e.x-1.6
  elif (transition==Transition.WINDUP and tick==1) or (transition==Transition.IMPACT and tick==2):
   Game.Duel.expose(e,Game.STUN_TIME)
  if tick>0: g.update_enemy(e,DT)
  motion.present(e,id,tick*DT)
  rig.pose(motion)
  # El pivote y el reflejo del dibujo se aplican en el escenario.
  # Comparar la trayectoria local de todos los puntos de la malla.
  for j:int in range(previous.size()):
   peak=maxf(peak,previous[j].distance_squared_to(layer.posed[j]))
  previous=layer.posed.duplicate()
  if rig.stride!=null and rig.stride.striking_arm!=null:
   var arm:Rig.MeshLayer.Part=rig.stride.striking_arm
   var fist:Rig.MeshLayer.Part=rig.stride.gauntlet
   assert((arm.pose*fist.pivot).distance_to(fist.pose*fist.pivot)<.00001)
   assert(is_equal_approx(fist.pose.determinant(),1.))
  if tick==0 or tick==8 or tick==18:
   check_skin(rig)
   # Una segunda presentación en la misma pausa de impacto no debe
   # consumir recorrido ni adelantar el batido de las alas.
   motion.present(e,id,tick*DT)
   rig.pose(motion)
   assert(previous==layer.posed,"Avance en pausa %d / %d / %d"%[id,move,tick])
 assert(peak<.19*.19,"Salto en %d / %d / %d de %.4f"%[id,move,transition,sqrt(peak)])

func run()->void:
 var g:Game=load("res://scenes/Vigilia.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.get_node("RefugeMusic").stop()
 var stage:Stage=g.get_node("Stage")
 var cases:int=0
 for id:int in range(Game.CREATURES.size()):
  var rig:Rig=stage.rival_parts(id,Motion.Cel.REST)[0]
  check_rest(g,rig,id)
  for move:int in [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id]:
   for transition:Transition in [Transition.WINDUP,Transition.IMPACT,Transition.CROSS]:
    check_transition(g,rig,id,move,transition)
    cases+=1
 g.queue_free()
 await process_frame
 await process_frame
 print("PASS Respiración, pausas, agarres y %d transiciones de combate"%cases)
 quit()

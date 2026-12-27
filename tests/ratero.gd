extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Game.Tactics

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.get_node("RefugeMusic").stop()
 g.test_mode=true
 g.spawn()
 g.dev_max_life=false
 g.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=g.get_node("Stage")
 idle(g,stage)
 walk(g,stage)
 for hz:int in [30,60,120,144]:
  for move:int in T.KNIFE_TEMPO:
   for side:float in [-1.,1.]:
    strike(g,stage,move,side,hz)
  print("PASS Ratero ",hz," Hz")
 g.queue_free()
 await process_frame
 await process_frame
 quit()

func strike(g:Game,stage:Stage,move:int,side:float,hz:int)->void:
 var dt:=1./hz
 g.foes.clear()
 g.add_creature(T.THIEF,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 g.x=e.x+side*(T.reach(move,T.THIEF)+T.contact_margin(T.THIEF,move)-.01)
 g.life=g.max_life
 g.timers.clear()
 var m:=Motion.new()
 m.present(e,T.THIEF,0.)
 T.begin(e,T.THIEF,move,g.x,Game.body_gap(0))
 assert(T.can_deflect(T.THIEF,move))
 assert(not T.in_arc(e,e.x-.1*side,0.))
 assert(not T.in_arc(e,e.x+side,T.SHAPE[move].y+.01))
 var contact:=false
 var peak:=0.
 for i:int in range(1,3*hz):
  g.update_enemy(e,dt)
  m.present(e,T.THIEF,i*dt)
  var rig:=stage.posed_rival(T.THIEF,m)
  var skin:=rig.ratero_skin
  assert(is_equal_approx(skin.hand.distance_to(skin.knife_elbow),skin.FOREARM))
  for knee:Vector2 in skin.knees: assert(knee.y<-.05)
  assert(skin.tip.is_finite() and skin.tip.y<=.001)
  assert(is_equal_approx(skin.hand.distance_to(skin.tip),skin.FIST.distance_to(skin.TIP)*skin.U))
  assert(e._flow.edge==skin.tip)
  peak=maxf(peak,e.lift)
  if e.clock<Game.CLAW_START and not contact: assert(g.life==g.max_life)
  if e.spent and not contact:
   var margin:float=T.melee_limit(T.THIEF,move,0.)-skin.tip.x*Game.ENEMY_HEIGHT[0]
   assert(margin<.29,"Alcance sin hoja %d a %d Hz, %.3f"%[move,hz,margin])
   contact=true
   assert(g.life==g.max_life-Game.ENEMY_POWER[0])
   assert(e.lift<.001 and e.clock>=Game.CLAW_START and e.clock<Game.CLAW_END)
   assert(skin.flash>0. and skin.tip.x>.1)
   var before:=skin.vertices.duplicate()
   m.present(e,T.THIEF,i*dt)
   rig.pose(m)
   assert(before==skin.vertices)
  if e.clock==0.: break
 assert(contact and e.clock==0.)
 if move==T.Move.POUNCE: assert(absf(peak-T.SHAPE[move].z)<.01)

# Los gestos se miden en el espacio de la cabeza para que el vaivén
# del cuerpo no pueda hacer pasar por articulada una cara rígida.
func idle(g:Game,stage:Stage)->void:
 g.foes.clear()
 g.add_creature(T.THIEF,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 var m:=Motion.new()
 var low:=Vector3.ONE*INF
 var high:=-low
 var previous:=Vector2.ZERO
 for i:int in range(480):
  m.present(e,T.THIEF,i/60.)
  var skin:=stage.posed_rival(T.THIEF,m).ratero_skin
  var axis:=skin.gaze.angle()
  var local_ear:=(skin.ear_tip-skin.eye).rotated(-axis)
  var local_jaw:=(skin.chin-skin.eye).rotated(-axis)
  var pose:=Vector3(local_ear.y,local_jaw.y,skin.lid)
  low=low.min(pose)
  high=high.max(pose)
  if i>0: assert(previous.distance_to(skin.ear_tip)<.025)
  previous=skin.ear_tip
 var span:=high-low
 assert(span.x>.05 and span.y>.003 and span.z>.9)
 print("PASS Oreja, mandíbula y párpado en reposo ",span)

func walk(g:Game,stage:Stage)->void:
 var dt:=1./60.
 for side:float in [-1.,1.]:
  g.foes.clear()
  g.add_creature(T.THIEF,g.tile,-13.)
  var e:Dictionary=g.foes[0]
  e.arrival=0.
  e.side=side
  var motion:=Motion.new()
  var previous:=Vector2.ZERO
  var previous_free:=Vector2.ZERO
  for i:int in range(330):
   var pace:=smoothstep(12.,36.,i)*(1.-smoothstep(139.,162.,i))*1.14
   pace-=smoothstep(168.,186.,i)*(1.-smoothstep(266.,283.,i))*1.13
   e.x+=side*pace*dt
   Game.Gait.advance(e,T.THIEF,pace*dt,T.TEMPO[T.THIEF].x,Game.ENEMY_HEIGHT[0],dt)
   motion.present(e,T.THIEF,i*dt)
   var skin:=stage.posed_rival(T.THIEF,motion).ratero_skin
   assert(is_equal_approx(skin.hand.distance_to(skin.knife_elbow),skin.FOREARM))
   if motion.weight>.9:
    assert(skin.free_wrist.y<-.31 and skin.hand.y<-.28)
   if i>0:
    assert(previous.distance_to(skin.hand)<.07,"Salto del puño %d"%i)
    assert(previous_free.distance_to(skin.free_wrist)<.07,"Salto de la mano libre %d"%i)
   previous=skin.hand
   previous_free=skin.free_wrist
 print("PASS Paso, frenada y retroceso en ambos sentidos")

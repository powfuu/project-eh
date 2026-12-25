extends SceneTree

# Los primeros cazadores de la cripta: cada golpe tiene coreografía propia,
# se arma despacio, se descarga deprisa y vuelve a la guardia sin tirones.
const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const Repertoire=preload("res://scripts/rival_repertoire.gd")
const Tactics=Game.Tactics
const DT:=1./60.

func _initialize()->void:
 call_deferred("run")

func kit(id:int)->Array:
 return [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id]

func check_tracks()->void:
 for id:int in Repertoire.KEYS:
  var shapes:Array[PackedVector4Array]=[]
  for move:int in kit(id):
   assert(Repertoire.KEYS[id].has(move),"Golpe sin coreografía %d / %d"%[id,move])
   for edge:float in [0.,Repertoire.FRAMES-1.]:
    assert(Repertoire.arms(id,move,edge).is_equal_approx(Repertoire.GUARD[id]),"Guardia %d / %d"%[id,move])
    assert(Repertoire.trunk(id,move,edge).is_equal_approx(Repertoire.CROUCH[id]),"Tronco %d / %d"%[id,move])
   # El tronco participa: gira entre la carga y el remate.
   var low:float=INF
   var high:float=-INF
   for i:int in range(Repertoire.FRAMES):
    var lean:float=Repertoire.trunk(id,move,i).x
    low=minf(low,lean)
    high=maxf(high,lean)
   assert(high-low>.1,"Tronco rígido %d / %d"%[id,move])
   var shape:PackedVector4Array=Repertoire.track(id,move).trunk
   for other:PackedVector4Array in shapes:
    var gap:float=0.
    for i:int in range(shape.size()): gap=maxf(gap,shape[i].distance_to(other[i]))
    assert(gap>.03,"Golpes repetidos en %d"%id)
   shapes.append(shape)
 # El mismo golpe no se mueve igual en dos criaturas.
 for move:int in [Tactics.Move.CUT,Tactics.Move.LOW,Tactics.Move.POUNCE,Tactics.Move.RISE]:
  var owners:Array=Repertoire.KEYS.keys().filter(func(id:int)->bool: return Repertoire.KEYS[id].has(move))
  for a:int in range(owners.size()):
   for b:int in range(a):
    var gap:float=0.
    for i:int in range(Repertoire.FRAMES): gap=maxf(gap,Repertoire.trunk(owners[a],move,i).distance_to(Repertoire.trunk(owners[b],move,i)))
    assert(gap>.03,"Golpe compartido %d: %d y %d"%[move,owners[a],owners[b]])

func check_clock()->void:
 for id:int in Repertoire.KEYS:
  for wind:float in [.34,.55,.8]:
   var last:float=-1.
   for i:int in range(101):
    var at:float=Repertoire.windup_frame(id,wind*(1.-i/100.),wind)
    assert(at>=last,"La carga retrocede en %d"%id)
    last=at
   # El contacto no cambia de instante: el juego y el dibujo coinciden.
   assert(is_equal_approx(last,Motion.CONTACT))
   assert(is_equal_approx(Repertoire.follow_frame(0.),Motion.CONTACT))
   assert(is_equal_approx(Repertoire.follow_frame(1.),Motion.RELEASE))
   # Se arma durante más tiempo del que tarda en caer.
   var snap:float=minf(Repertoire.SNAP[id],.6*wind)
   assert(is_equal_approx(Repertoire.windup_frame(id,snap,wind),Repertoire.COILED))

func check_rest()->void:
 for id:int in Repertoire.KEYS:
  var last_arms:Vector4=Vector4.ZERO
  var last_trunk:Vector4=Vector4.ZERO
  var low:float=INF
  var high:float=-INF
  for i:int in range(1500):
   var seconds:float=i*DT
   var vital:=Vector4(sin(1.9*seconds),cos(1.9*seconds),0.,0.)
   var arms:Vector4=Repertoire.poise(id,1.,vital,seconds,0.,0.,0.)
   var trunk:Vector4=Repertoire.carriage(id,1.,vital,seconds,0.,0.,0.,0.)
   if i>0:
    assert((arms-last_arms).length()<4.,"Tirón de brazos en reposo %d"%id)
    assert((trunk-last_trunk).length()<.04,"Tirón de tronco en reposo %d"%id)
   last_arms=arms
   last_trunk=trunk
   low=minf(low,trunk.x)
   high=maxf(high,trunk.x)
  assert(high-low>.02,"Reposo muerto en %d"%id)

# El combate entero, con la malla que se dibuja: el arma no atraviesa la losa
# y el tajo nace de la punta real, también cuando mira a la izquierda.
func check_strikes(g:Game,stage:Stage)->void:
 for id:int in Repertoire.KEYS:
  for move:int in kit(id):
   for side:float in [1.,-1.]:
    g.foes.clear()
    g.add_creature(id,g.tile,-13.)
    var e:Dictionary=g.foes[0]
    e.arrival=0.
    e.side=side
    g.x=-13.+2.4*side
    var motion:=Motion.new()
    for tick:int in range(6): motion.present(e,id,tick*DT)
    Tactics.begin(e,id,move,g.x,g.body_gap(e.kind))
    e.bait=0.
    var contact:bool=false
    for tick:int in range(6,170):
     g.life=g.max_life
     g.timers.inv=9.
     g.update_enemy(e,DT)
     motion.present(e,id,tick*DT)
     var rig:=stage.posed_rival(id,motion)
     if e.clock<=0.: break
     var edge:Vector2=e._flow.edge
     if id==Tactics.WOLF:
      # El Lobo no lleva arma: cuenta la uña que llega más lejos.
      edge=Vector2(-INF,-INF)
      for mark:Vector2 in Rig.Stride.WOLF_TIPS:
       var tip:Vector2=rig.stride.claw_pose*rig.stride.local(mark)
       edge=Vector2(maxf(edge.x,tip.x),maxf(edge.y,tip.y))
     assert(edge!=Vector2.ZERO,"Sin punta de arma %d / %d"%[id,move])
     assert(edge.y-motion.clearance<.03,"Arma bajo la losa %d / %d pose %.1f: %.3f"%[id,move,motion.frame,edge.y-motion.clearance])
     if rig.stride!=null:
      for boot in rig.stride.boots:
       assert(boot.joint.y-motion.clearance<.02,"Rodilla bajo la losa %d / %d pose %.1f"%[id,move,motion.frame])
     if motion.frame>=22. and motion.frame<=25.:
      contact=true
      assert(edge.x>.1,"El arma no apunta al blanco %d / %d: %.2f"%[id,move,edge.x])
    assert(contact)

func run()->void:
 check_tracks()
 check_clock()
 var g:Game=load("res://scenes/Vigilia.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.panel=""
 g.spawn()
 g.set_physics_process(false)
 var stage:Stage=g.get_node("Stage")
 check_rest()
 check_strikes(g,stage)
 print("RIVAL REPERTOIRE PASS")
 g.free()
 quit()

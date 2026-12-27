extends RefCounted

const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")

var id:int
var rig:Rig
var motion:=Motion.new()
var layer:Rig.MeshLayer
var interval:float
var next_time:float
var previous:=PackedVector2Array()
var upcoming:=PackedVector2Array()
var previous_head:Transform2D
var upcoming_head:Transform2D

func _init(index:int,model:Rig,rest:Dictionary)->void:
 id=index
 rig=model
 layer=rig.stride if rig.stride!=null else rig.wing
 if layer==null: return
 # Escalonar las claves de la cuadrícula. Las alas necesitan más muestras.
 interval=1./30. if id==43 else (1./20. if rig.wing!=null or id==34 else 1./10.)
 next_time=interval*fposmod((id+1)*.618034,1.)
 previous=layer.posed.duplicate()
 upcoming=layer.posed.duplicate()
 sample(rest,next_time-interval)
 sample(rest,next_time)

func sample(rest:Dictionary,time:float)->void:
 # Reutilizar los dos búferes sin guardar referencias a la pose del combate.
 var buffer:PackedVector2Array=previous
 previous=upcoming
 previous_head=upcoming_head
 var visible:PackedVector2Array=layer.posed
 layer.posed=buffer
 motion.solve(rest,id,time)
 rig.pose(motion)
 upcoming=layer.posed
 upcoming_head=rig.head_pose
 layer.posed=visible

func update(rest:Dictionary,time:float,selected:bool)->void:
 # El Homúnculo dibuja su propia piel, fuera del búfer interpolado
 # de la cuadrícula. Resolver también su miniatura al tiempo visible.
 if selected or layer==null or rig.guard_skin!=null or id in [Motion.Tactics.WOLF,Motion.Tactics.ELDER_WOLF,Motion.Tactics.HOMUNCULUS]:
  motion.solve(rest,id,time)
  rig.pose(motion)
  return
 if time>=next_time:
  # Al salir del primer plano, saltar directamente al intervalo actual.
  var steps:int=1+floori((time-next_time)/interval)
  next_time+=steps*interval
  if steps>1: sample(rest,next_time-interval)
  sample(rest,next_time)
 var blend:float=clampf(1.-(next_time-time)/interval,0.,1.)
 var vertices:PackedVector2Array=layer.posed
 for i:int in range(vertices.size()):
  vertices[i]=previous[i].lerp(upcoming[i],blend)
 rig.head_pose=previous_head.interpolate_with(upcoming_head,blend)
 # Los adornos y la altura de vuelo siguen el reloj de la ficha.
 motion.solve(rest,id,time)

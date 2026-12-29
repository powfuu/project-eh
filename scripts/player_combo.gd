extends AnimationPlayer

# Segundos de preparación, corte y recogida. Coordenadas de combate en unidades.
const TIMES: Array[Vector3] = [Vector3(.16,.04,.26),Vector3(.20,.04,.28),Vector3(.15,.06,.45)]
const LINK_RECOVERY: float = .19
const BUFFER: float = .14
const NAMES: Array[StringName] = [&"Cut",&"Reverse",&"Finish"]
var is_attacking: bool = false
var can_cancel: bool = false
var can_combo: bool = false
var shape: CollisionShape2D
var impulse: float = 0.

static func cancel_at(index:int)->float:
 var t:Vector3=TIMES[index]
 return t.x+t.y+(4./60. if index==2 else 0.)

static func link_at(index:int)->float:
 var t:Vector3=TIMES[index]
 return t.x+t.y+LINK_RECOVERY if index<2 else t.x+t.y+t.z

func _init()->void:
 name="PlayerCombo"
 root_node=NodePath(".")
 callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 callback_mode_method=AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
 var area:=Area2D.new()
 area.name="Hitbox"
 area.collision_layer=0
 area.collision_mask=0
 area.monitoring=false
 area.monitorable=false
 add_child(area)
 shape=CollisionShape2D.new()
 shape.name="CollisionShape2D"
 shape.shape=RectangleShape2D.new()
 shape.disabled=true
 area.add_child(shape)
 var library:=AnimationLibrary.new()
 for i:int in TIMES.size():
  var t:Vector3=TIMES[i]
  var clip:=Animation.new()
  clip.length=t.x+t.y+t.z
  flag(clip,^".:is_attacking",true,clip.length,false)
  flag(clip,^".:can_cancel",false,cancel_at(i),true)
  flag(clip,^".:can_combo",false,link_at(i),i<2)
  var gate:int=flag(clip,^"Hitbox/CollisionShape2D:disabled",true,t.x,false)
  clip.track_insert_key(gate,t.x+t.y,true)
  var method:int=clip.add_track(Animation.TYPE_METHOD)
  clip.track_set_path(method,^".")
  clip.track_insert_key(method,t.x,{"method":&"apply_step_impulse","args":[150.]})
  library.add_animation(NAMES[i],clip)
 add_animation_library(&"",library)

func flag(clip:Animation,path:NodePath,initial:bool,at:float,value:bool)->int:
 var track:int=clip.add_track(Animation.TYPE_VALUE)
 clip.track_set_path(track,path)
 clip.value_track_set_update_mode(track,Animation.UPDATE_DISCRETE)
 clip.track_insert_key(track,0.,initial)
 clip.track_insert_key(track,at,value)
 return track

func apply_step_impulse(speed:float)->void:
 impulse=speed

func start(index:int,reach:float,facing:int)->void:
 # El tercer y cuarto corte de katana comparten clip. play() por sí solo
 # continuaría la recogida anterior sin volver a activar el filo.
 if current_animation==NAMES[index]: stop()
 impulse=0.
 speed_scale=1.
 (shape.shape as RectangleShape2D).size=Vector2(reach+.36,3.3)
 shape.position=Vector2(facing*(reach-.36)*.5,0.)
 play(NAMES[index])
 advance(0.)

func contains_surface(ahead:float,feet:float)->bool:
 var size:Vector2=(shape.shape as RectangleShape2D).size
 return not shape.disabled and ahead>-.36 and ahead<size.x-.36 and absf(feet)<=size.y*.5

func finish()->void:
 stop()
 is_attacking=false
 can_cancel=false
 can_combo=false
 shape.disabled=true
 impulse=0.

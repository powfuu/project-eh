extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=Stage.RivalMotion
const Smear=preload("res://scripts/homunculus_smear.gd")
const T=Game.Tactics
const Guard=preload("res://scripts/guard_skin.gd")
# Muslos, tibias, brazos, antebrazos y arma con su agarre original.
const SOLDIER_PARTS:Array[int]=[0,1,3,4,11,12,17,18,19]
const LANCER_PARTS:Array[int]=[0,1,3,4,11,12,13,14,16]

var game:=Game.new()
var motion:=Motion.new()

func _init()->void:
 game.test_mode=true
 var cases:int=0
 var failed:int=0
 for id:int in [T.SOLDIER,T.LANCER]:
  var texture:Texture2D=Stage.CRYPT_SHEETS[(id-Stage.Crypt.FIRST)/6]
  var image:Image=texture.get_image()
  if image.is_compressed(): image.decompress()
  var mask:=BitMap.new()
  mask.create_from_image_alpha(image,.5)
  var rig:Stage.RivalRig=Stage.build_rival_parts(id,Motion.Cel.REST,texture,mask)[0]
  for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
   for hz:int in [30,60,120]:
    for side:int in [-1,1]:
     var reference:=PackedVector4Array()
     for distance:float in [T.reach(move,id)-.21,2.1,1.52,1.02]:
      cases+=1
      if not contact(rig,id,move,distance,side,hz,reference):
       failed+=1
       push_error("Filo %d, golpe %d, distancia %.2f, lado %d, %d Hz"%[id,move,distance,side,hz])
 if not trail():
  failed+=1
  push_error("La estela se arrastra entre golpes, perfiles o pausas")
 game.free()
 print("Guardia, contacto y recogida · %d situaciones, %d fallos"%[cases,failed])
 quit(int(failed>0))

func contact(rig:Stage.RivalRig,id:int,move:int,distance:float,side:int,hz:int,reference:PackedVector4Array)->bool:
 game.foes.clear()
 game.timers.clear()
 game.fx.clear()
 game.life=game.max_life
 game.add_creature(id,game.tile,-13.,Vector2(-24.,-2.))
 var e:Dictionary=game.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 game.x=e.x+side*distance
 game.side=-side
 game.rival_mind(e,id).rng.seed=927+id
 var dt:float=1./hz
 var skin:=rig.guard_skin
 var length:float=0.
 var record:bool=reference.is_empty()
 var struck_life:int=-1
 var parts:Array[int]=SOLDIER_PARTS if id==T.SOLDIER else LANCER_PARTS
 var elbow_index:int=skin.ends[18 if id==T.SOLDIER else 12]
 var elbow:Vector2=Vector2.ZERO
 for i:int in range(3*hz):
  # Un segundo de espera antes de entregar el control a la física del ataque.
  if i<hz: e.read.observe(game.x-e.x,0.,0.,dt)
  else:
   if i==hz: T.begin(e,id,move,game.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
   game.update_enemy(e,dt)
  motion.present(e,id,i*dt)
  rig.pose(motion)
  if not rigid_limbs(skin,parts): return false
  # Una inversión instantánea del codo también falla con huesos rígidos.
  var joint:Vector2=skin.vertices[elbow_index]
  if i>0 and joint.distance_to(elbow)>8.*dt: return false
  elbow=joint
  if i==0: length=skin.hand.distance_to(skin.tip)
  if absf(length-skin.hand.distance_to(skin.tip))>.00001 or skin.tip!=e._flow.edge: return false
  # El paso puede avanzar menos. La mano y la punta siguen el mismo arco local.
  var pose:=Vector4(skin.hand.x,skin.hand.y,skin.tip.x,skin.tip.y)
  if record: reference.append(pose)
  elif i>=reference.size(): return false
  elif move==T.Move.FEINT and e.motion>0.:
   # La distancia recorrida hacia atrás cambia el balanceo de la marcha.
   if pose.distance_to(reference[i])>.02: return false
  elif not pose.is_equal_approx(reference[i]): return false
  if i<hz or (struck_life<0 and e.clock<Game.CLAW_START):
   if game.life!=game.max_life: return false
  elif struck_life<0:
   var reach:float=skin.tip.x*Game.creature_height(e)
   if game.life>=game.max_life or absf(reach-T.span(move,id))>.12: return false
   if (game.x-e.x)*side>reach+T.contact_margin(id,move): return false
   struck_life=game.life
  elif game.life!=struck_life: return false
  if i>=hz and e.clock<=0.: return struck_life>=0 and i+1==reference.size()
 return false

func rigid_limbs(skin:Guard,parts:Array[int])->bool:
 # Comparar la malla que se dibuja con el contorno de la lámina original.
 for part:int in parts:
  var last:int=skin.ends[part+1]-1
  for i:int in range(skin.ends[part],last+1):
   var j:int=skin.ends[part] if i==last else i+1
   var edge:float=skin.vertices[i].distance_to(skin.vertices[j])
   var rest:float=skin.src[i].distance_to(skin.src[j])*skin.unit
   if not is_finite(edge) or absf(edge-rest)>.00001: return false
 return true

func trail()->bool:
 var stroke:=Smear.new()
 for i:int in 30:
  stroke.record_edge(i/120.,1.,Vector2(i*.04,-1.),1,1.)
 if stroke.count!=Smear.SAMPLES or not stroke.paths[Smear.NEAR][0].is_equal_approx(Vector2(1.16,-1.)): return false
 stroke.record_edge(29./120.,1.,Vector2.ZERO,1,1.)
 if stroke.paths[Smear.NEAR][0]==Vector2.ZERO: return false
 stroke.record_edge(.25,1.,Vector2.ONE,1,-1.)
 if stroke.count!=1: return false
 stroke.record_edge(.26,1.,Vector2.ONE,2,-1.)
 if stroke.count!=1: return false
 stroke.record_edge(.27,1.,Vector2.ONE,2,-1.)
 stroke.record_edge(.28,1.,Vector2(7.,0.),2,-1.)
 if stroke.count!=1: return false
 stroke.record_edge(.5,1.,Vector2(7.,0.),2,-1.)
 return stroke.count==1

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Rig=Stage.RivalRig
const Motion=Stage.RivalMotion
const T=Game.Tactics
const DT:float=1./60.
enum Moment { LOAD, SWING, CONTACT }

var g:=Game.new()
var motion:=Motion.new()
var checks:int=0
var crossings:int=0
var failures:int=0

func _init()->void:
 g.test_mode=true
 for id:int in Game.CREATURES.size():
  if Game.rank_for(id) not in ["F","C",Game.BOSS_RANK]: continue
  var texture:Texture2D=sheet(T.model_id(id))
  var image:Image=texture.get_image()
  if image.is_compressed(): image.decompress()
  var mask:=BitMap.new()
  mask.create_from_image_alpha(image,.5)
  var rig:Rig=Stage.build_rival_parts(id,Motion.Cel.REST,texture,mask)[0]
  for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
   for side:int in [-1,1]:
    for moment:Moment in [Moment.LOAD,Moment.SWING,Moment.CONTACT]:
     checks+=1
     if not interrupt(rig,id,move,side,moment):
      failures+=1
      push_error("Interrupción %d / %d, lado %d, fase %s"%[id,move,side,Moment.keys()[moment]])
    if rig.guard_skin==null: continue
    for hz:int in [30,60,120]:
     crossings+=1
     if not cross(rig,id,move,side,hz):
      failures+=1
      push_error("Giro %d / %d, lado %d, %d Hz"%[id,move,side,hz])
 g.free()
 print("Poses · %d interrupciones, %d cruces, %d fallos"%[checks,crossings,failures])
 quit(int(failures>0))

# Usar el constructor de la sala sin levantar ventanas, HUD ni una partida.
func sheet(id:int)->Texture2D:
 if id>=Stage.Crypt.FIRST: return Stage.CRYPT_SHEETS[(id-Stage.Crypt.FIRST)/6]
 var extra:int=Stage.extra_index(id)
 if extra>=0: return Stage.BESTIARY[extra/12]
 var row:int=Stage.ARMED_ROW[id/3]
 return Stage.ARMED[row] if row>=0 else Stage.RIVALS

# La malla de apoyo no siempre es la que se dibuja encima del escenario.
func visible(rig:Rig)->PackedVector2Array:
 if rig.turn_view!=null: return rig.turn_view.posed
 if rig.guard_skin!=null: return rig.guard_skin.vertices
 if rig.wolf_skin!=null: return rig.wolf_skin.visible_mesh().posed
 if rig.roedor_skin!=null: return rig.roedor_skin.visible_mesh().posed
 if rig.ratero_skin!=null: return rig.ratero_skin.vertices
 if rig.homunculus_skin!=null: return rig.homunculus_skin.vertices
 if rig.stride!=null: return rig.stride.posed
 return rig.wing.posed

func interrupt(rig:Rig,id:int,move:int,side:int,moment:Moment)->bool:
 g.foes.clear()
 g.add_creature(id,0,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.x=e.x+side*3.36
 g.side=-side
 g.timers.inv=5.
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.bait=0.
 e.clock=Game.CLAW_START*(1. if moment==Moment.CONTACT else .51)
 motion.present(e,id,0.)
 rig.pose(motion)
 if id==T.PORTER and move==T.Move.THRUST:
  var bell:Vector2=rig.guard_skin.tip-rig.guard_skin.hand
  var axis:Vector2=rig.guard_skin.point-rig.guard_skin.wrist
  if moment==Moment.LOAD and axis.angle_to(bell)>-.32: return false
  if moment==Moment.CONTACT and axis.angle_to(bell)<.18: return false
 if moment==Moment.CONTACT and id in [5,T.ACOLYTE] and T.projectile(move):
  var flow:Motion.Flow=e._flow
  var socket:Vector2=flow.muzzle if id==5 else flow.edge
  var focus:Vector2=socket*Vector2(motion.facing,1.)*Game.ENEMY_HEIGHT[e.kind]+Vector2.UP*flow.altitude
  var source:=Vector2(T.shot_x(e,0.)-e.x,-T.shot_height(e))
  # La onda cae de la brasa al suelo. Los virotes salen a la altura de su anclaje.
  if move==T.Move.WAVE: source.y-=.19
  if focus.distance_to(source)>.001: return false
 var now:float=0.
 if moment==Moment.CONTACT:
  g.update_enemy(e,DT)
  now=DT
  motion.present(e,id,now)
  rig.pose(motion)
 elif moment==Moment.SWING:
  # Interrumpir durante el relevo entre la carga y el dibujo extendido.
  while motion.frame<Motion.SWING_START+1.5 and now<1.:
   g.update_enemy(e,DT)
   now+=DT
   motion.present(e,id,now)
   rig.pose(motion)
  if motion.state!=Motion.State.ATTACK or now>=1.: return false
 var goal:Motion.Cel=motion.cel
 var drawing:Motion.Cel=motion.drawing
 var previous:PackedVector2Array=visible(rig).duplicate()
 Game.Duel.expose(e,Game.STUN_TIME)
 # Ni el cambio de estado ni una segunda presentación con el mismo reloj
 # deben desplazar la mano, el filo o las patas al congelar el impacto.
 for repeat:int in 2:
  motion.present(e,id,now)
  rig.pose(motion)
  if previous!=visible(rig) or motion.cel!=goal or motion.drawing!=drawing: return false
 for step:int in range(1,25):
  g.update_enemy(e,DT)
  motion.present(e,id,now+step*DT)
  rig.pose(motion)
  var points:PackedVector2Array=visible(rig)
  if e.clock!=0. or points.size()!=previous.size() or points.is_empty(): return false
  # A 60 Hz ninguna pieza debe saltar un quinto de la altura de la figura.
  for i:int in points.size():
   if points[i].distance_squared_to(previous[i])>.19*.19:
    return false
  previous=points.duplicate()
  if step==8:
   motion.sample(id,Motion.State.DEFEAT,move,0.)
   motion.last_pose(e._flow,id,0.)
   rig.pose(motion)
   if previous!=visible(rig): return false
 return true

# Al cruzar tarde, el cambio de perfil ocurre cuando el arma aún vuelve
# a la guardia. Medir la piel dibujada con el signo de su transformación.
func cross(rig:Rig,id:int,move:int,side:int,hz:int)->bool:
 var dt:float=1./hz
 g.foes.clear()
 g.timers.clear()
 g.fx.clear()
 g.life=g.max_life
 g.add_creature(id,0,-13.,Vector2(-24.,-1.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 g.x=e.x+side*3.36
 g.side=-side
 g.timers.inv=5.
 g.rival_mind(e,id).rng.seed=234
 T.begin(e,id,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.bait=0.
 e.clock=Game.CLAW_START
 var skin:=rig.guard_skin
 var last_tip:=Vector2.ZERO
 var last_hand:=Vector2.ZERO
 var last_eye:=Vector2.ZERO
 var flipped:bool=false
 for tick:int in hz*2:
  if tick==roundi(.1*hz):
   e.spent=true
   g.x=e.x-side*1.6
  if tick>0: g.update_enemy(e,dt)
  motion.present(e,id,tick*dt)
  rig.pose(motion)
  var scale:=Vector2(motion.facing,1.)
  var tip:Vector2=skin.tip*scale
  var hand:Vector2=skin.hand*scale
  var eye:Vector2=skin.eye*scale
  if motion.pivot>0. and tip.y>motion.clearance+.001: return false
  if motion.facing!=side and not flipped:
   if tick==0 or tip.distance_to(last_tip)>.19 or hand.distance_to(last_hand)>.19: return false
   if eye.distance_to(last_eye)>.19: return false
   flipped=true
  if flipped and motion.pivot<=0.: return motion.facing==-side
  last_tip=tip
  last_hand=hand
  last_eye=eye
 return false

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const T=Game.Tactics
const State=Motion.State
var motion:=Motion.new()

func clock_at(i:int)->float:
 if i<Motion.CONTACT: return Game.CLAW_START*i/Motion.CONTACT
 if i<Motion.RELEASE: return lerpf(Game.CLAW_START,Game.CLAW_END,float(i-Motion.CONTACT)/(Motion.RELEASE-Motion.CONTACT))
 return Game.CLAW_END+.26*(i-Motion.RELEASE)/(Motion.FRAMES-1-Motion.RELEASE)

func check_clip(id:int,state:Motion.State,move:int)->void:
 var clip:=motion.bake(id,state,move)
 assert(clip.core.size()==48 and clip.detail.size()==48)
 assert(clip.core_slope.size()==48 and clip.detail_slope.size()==48)
 for i:int in range(48):
  assert(clip.core[i].is_finite() and clip.detail[i].is_finite())
  motion.sample(id,state,move,i)
  assert(motion.body==clip.core[i] and motion.detail==clip.detail[i])
  if i<47 or state in Motion.CYCLES:
   motion.sample(id,state,move,i+.5)
   var j:int=(i+1)%48
   for channel:int in range(4):
    var core:float=motion.body[channel]
    var detail:float=motion.detail[channel]
    assert((core-clip.core[i][channel])*(core-clip.core[j][channel])<=.000001)
    assert((detail-clip.detail[i][channel])*(detail-clip.detail[j][channel])<=.000001)
  if i>0:
   assert(clip.core[i]!=clip.core[i-1] or clip.detail[i]!=clip.detail[i-1],"Pose repetida %s %s %s"%[id,state,i])

func _initialize()->void:
 call_deferred("run")

func check_skin(part:Rig,limit:float=Rig.MAX_STRAIN)->void:
 # Las dos longitudes principales del triángulo deben permanecer cerca de 1.
 var v:=part.posed
 for i:int in range(0,part.indices.size(),3):
  var a:=v[part.indices[i]]
  var b:=v[part.indices[i+1]]
  var c:=v[part.indices[i+2]]
  var x:Vector2=((b-a) if i%6==0 else (b-c))*part.inv_cell.x
  var y:Vector2=((c-b) if i%6==0 else (c-a))*part.inv_cell.y
  var strain:float=absf(.5*(x+y.orthogonal()).length()-1.)+.5*(x-y.orthogonal()).length()
  assert(x.cross(y)>0. and strain<=limit+.0001)
 # Medir largo, ancho y ángulo de toda el área del arma, incluso si
 # coincide con la suela. Una hoja que se curva puede conservar su área.
 if part.weapon==Vector2.ZERO: return
 var start:int=part.rigid.find(1.)
 if start<0:
  assert(part.split)
  return
 var end:int=part.rigid.rfind(1.)
 assert(end>start)
 var turn:float=(part.points[end]-part.points[start]).angle_to(v[end]-v[start])
 var prop:=Rig.around(part.points[start],turn,v[start])
 for i:int in range(start,end+1):
  if part.rigid[i]==1.: assert(v[i].distance_to(prop*part.points[i])<.00001)

func check_recovery(g:Game,id:int)->void:
 g.foes.clear()
 g.add_minion(id/3,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.form=id%3
 e.arrival=0.
 g.x=-11.48
 e.side=1.
 T.begin(e,id,T.PRIMARY[id],g.x,1.)
 e.clock=1.1599
 motion.present(e,id,0.)
 var end:=motion.body
 g.update_enemy(e,1./60.)
 motion.present(e,id,1./60.)
 assert(motion.state==State.RECOVER and motion.drawing==Motion.Cel.READY)
 assert(end.distance_to(motion.body)<.02)
 var samples:=1
 for tick:int in range(2,90):
  g.update_enemy(e,1./60.)
  motion.present(e,id,tick/60.)
  if e.read.settle<=0.: break
  assert(motion.state==State.RECOVER and motion.frame>0.)
  samples+=1
 assert(samples>=7 and e.read.settle==0.)

func place(stage:Stage,e:Dictionary,id:int,t:float)->Motion.Flow:
 motion.present(e,id,t)
 var flow:Motion.Flow=e._flow
 var target:Rig=stage.rival_parts(id,motion.cel)[0]
 target.guide_pose(flow)
 assert(flow.upper.is_finite() and flow.feet.x<flow.feet.y)
 assert(flow.drawing==motion.drawing)
 if motion.progress>=1.:
  assert(flow.upper==target.upper and flow.feet==target.feet)
 return flow

func check_interruption(stage:Stage,e:Dictionary,id:int)->void:
 e.erase("_flow")
 e.clock=clock_at(17)
 place(stage,e,id,0.)
 e.clock=clock_at(20)
 var flow:=place(stage,e,id,.035)
 var hand:Vector4=flow.upper
 var feet:Vector2=flow.feet
 var visible:Motion.Cel=motion.drawing
 var part:Rig=stage.rival_parts(id,visible)[0]
 part.pose(motion,flow)
 var before:PackedVector2Array=part.posed.duplicate()
 assert(motion.progress>0. and motion.progress<.5)
 Game.Duel.expose(e,Game.STUN_TIME)
 place(stage,e,id,.035)
 assert(hand.is_equal_approx(flow.upper) and feet.is_equal_approx(flow.feet))
 assert(motion.drawing==visible)
 part.pose(motion,flow)
 for i:int in range(before.size()):
  assert(before[i].distance_to(part.posed[i])<.00001,"Salto al interrumpir %d en el vértice %d"%[id,i])
 place(stage,e,id,.112)
 assert(motion.drawing==Motion.Cel.RECOIL)
 e.erase("_flow")

func check_pivot(e:Dictionary,id:int,hz:int)->void:
 e.erase("_flow")
 e.side=1
 motion.present(e,id,0.)
 e.side=-1
 var dt:float=1./hz
 var t:=0.
 while t<.24:
  t+=dt
  motion.present(e,id,t)
  var facing:float=motion.facing
  var pose:Vector4=motion.body
  var cloth:Vector4=motion.detail
  assert(absf(facing)==1.)
  motion.present(e,id,t)
  assert(motion.facing==facing and motion.body==pose and motion.detail==cloth)
 assert(motion.facing==-1. and motion.pivot==0.)
 e.side=1
 e.erase("_flow")

func check_stride(id:int)->void:
 var support:float=Game.Gait.STEP[id].z
 var eps:=.0001
 for phase:float in [0.,support]:
  var prev:=Rig.foot_path(fposmod(phase-eps,1.),support)
  var foot:=Rig.foot_path(phase,support)
  var next:=Rig.foot_path(phase+eps,support)
  assert(foot.y==0. and foot.z==0.)
  assert(((next-foot)/eps-(foot-prev)/eps).length()<.07)

# Medir los píxeles que realmente se dibujan en los triángulos del pie.
# La última fila puede contener uno o dos píxeles aislados del contorno.
func check_ink(stage:Stage,part:Rig,id:int)->void:
 var mesh:=part.stride
 var mask:BitMap=stage.rival_masks[part.source]
 var boot:=mesh.boots[0]
 var last:float=-INF
 for i:int in range(0,mesh.indices.size(),3):
  var a:int=mesh.indices[i]
  if a<boot.start or a>=boot.start+boot.count: continue
  var b:int=mesh.indices[i+1]
  var c:int=mesh.indices[i+2]
  var uv0:Vector2=(mesh.uv[a]-Vector2(6,0))*mesh.texture_size
  var uv1:Vector2=(mesh.uv[b]-Vector2(6,0))*mesh.texture_size
  var uv2:Vector2=(mesh.uv[c]-Vector2(6,0))*mesh.texture_size
  var pixel:float=mesh.points[a].distance_to(mesh.points[b])/uv0.distance_to(uv1)
  var lo:=Vector2i(uv0.min(uv1).min(uv2))
  var hi:=Vector2i(uv0.max(uv1).max(uv2))
  for y:int in range(hi.y,lo.y-1,-1):
   var offset:float=mesh.points[a].y+(y+1.-uv0.y)*pixel
   if offset<=last: break
   for x:int in range(lo.x,hi.x+1):
    if Geometry2D.point_is_inside_triangle(Vector2(x+.5,y+.5),uv0,uv1,uv2) and mask.get_bit(x,y):
     last=offset
     break
 assert(last>=-.00001 and last<.006,"Suela %d a %.4f del piso"%[id,last])

# Comprobar la geometría que se dibuja. Que avance el reloj de zancada
# no garantiza que los tobillos sigan moviéndose después del ajuste de piel.
func check_drawn_stride(stage:Stage,e:Dictionary,id:int)->void:
 var part:Rig=stage.rival_parts(id,Motion.Cel.REST)[0]
 # En el Carnicero la hoja llega hasta el pie delantero. Comprobar el
 # puño, el talón de la hoja y las dos esquinas de la punta en el atlas.
 if id==11:
  for uv:Vector2i in [Vector2i(8,12),Vector2i(11,16),Vector2i(21,18),Vector2i(19,20)]:
   assert(part.rigid[uv.y*(Rig.COLS+1)+uv.x]==1.)
 var grounded:bool=id not in Game.Gait.GLIDE
 assert((part.stride!=null)==grounded)
 assert((part.wing!=null)==(not grounded))
 # La primera décima de paso debe conservar la misma malla y el color
 # de la guardia, también al terminar la frenada en la fase opuesta.
 if grounded:
  e.motion=0.
  motion.solve(e,id,0.)
  part.pose(motion)
  assert(part.stride.active and motion.float_height==0.)
  check_ink(stage,part,id)
  var at_rest:=part.stride.posed.duplicate()
  e.motion=.003
  for k:int in [0,12,24,36]:
   e.stride=TAU*k/48.
   motion.solve(e,id,0.)
   part.pose(motion)
   assert(part.stride.active)
   for j:int in range(part.stride.posed.size()):
    assert(part.stride.posed[j].distance_to(at_rest[j])<.001,"Cambio de pierna en reposo %d"%id)
 e.motion=1.
 e.drive=1.
 e.flight=Game.Gait.FLIGHT.get(id,0.)
 for speed:float in [0.,.5,1.]:
  e.run=speed
  var last:=Vector2(INF,INF)
  var contacts:=Vector2i.ZERO
  var height:=Vector2.ZERO
  var air:=0.
  var low:=INF
  var variation:=0.
  var first:=0.
  var crossing:=Vector2.ZERO
  var wing_range:=Vector2(INF,-INF)
  var flex_range:=Vector2(INF,-INF)
  for k:int in range(48):
   e.stride=TAU*k/48.
   motion.solve(e,id,k/48.)
   part.pose(motion)
   if grounded:
    assert(motion.float_height==0.)
    var feet:=part.stride.boots
    assert(part.stride.active and feet.size()==2)
    var gap:float=feet[1].contact.x-feet[0].contact.x
    crossing=Vector2(minf(crossing.x,gap),maxf(crossing.y,gap))
    var planted:=false
    for i:int in range(2):
     var boot:=feet[i]
     var position:Vector2=boot.contact
     height[i]=maxf(height[i],-position.y)
     if absf(position.y)<.00001:
      planted=true
      var world:float=position.x+k*motion.step.x/48.
      if is_finite(last[i]):
       assert(absf(world-last[i])<.00001,"Resbalón %d, pie %d, fase %d"%[id,i,k])
       contacts[i]+=1
      last[i]=world
     else: last[i]=INF
     assert(boot.shin_end>boot.shin_start and boot.count>=3)
     assert(boot.shin_start-boot.thigh_start>=3)
     assert(absf(boot.hip.distance_to(boot.joint)-boot.thigh)<.00001,"Cadera %d, fase %d"%[id,k])
     var pivot:Vector2=part.stride.anchor(part.posed,boot.root)
     assert(boot.hip.distance_to(pivot)<.089,"Alcance %d, fase %d, distancia %.3f"%[id,k,boot.hip.distance_to(pivot)])
     for j:int in range(boot.thigh_start,boot.shin_start):
      var r:float=part.stride.points[j].distance_to(boot.upper)
      assert(absf(part.stride.posed[j].distance_to(boot.hip)-r)<.00001)
     assert(is_equal_approx(boot.hinge.distance_to(boot.joint),boot.calf))
     for j:int in range(boot.shin_start,boot.shin_end):
      var r:float=part.stride.points[j].distance_to(boot.ankle)
      assert(absf(part.stride.posed[j].distance_to(boot.hinge)-r)<.00001)
     for j:int in range(boot.start,boot.start+boot.count):
      var radius:float=part.stride.points[j].distance_to(boot.sole)
      assert(absf(part.stride.posed[j].distance_to(position)-radius)<.00001)
    assert(planted,"Salto en marcha %d"%id)
    var mesh:=part.stride
    if mesh.claw_swing>0.:
     assert(mesh.arm_start>=mesh.body_start and mesh.claw_start>mesh.arm_start)
     var elbow:Vector2=mesh.anchor(part.posed,mesh.elbow)
     var start:int=mesh.arm_start
     var angle:float=(mesh.points[start]-mesh.elbow).angle_to(mesh.posed[start]-elbow)
     var wrist:Vector2=elbow+(mesh.wrist-mesh.elbow).rotated(angle)
     for j:int in range(mesh.claw_start,mesh.posed.size()):
      var radius:float=mesh.points[j].distance_to(mesh.wrist)
      assert(absf(mesh.posed[j].distance_to(wrist)-radius)<.00001)
   else:
    var wing:=part.wing
    assert(wing.active and wing.cloak==(id not in Game.Gait.WINGED))
    var root_point:Vector2=wing.anchor(part.posed,wing.pivot)
    var start:int=0 if wing.cloak else wing.count
    assert(wing.split>=3 and wing.split<=wing.count-3)
    var wrist:Vector2=root_point+(wing.wrist-wing.pivot).rotated(wing.angle)
    for j:int in range(start,start+wing.split):
     var r:float=wing.points[j].distance_to(wing.pivot)
     assert(absf(wing.posed[j].distance_to(root_point)-r)<.00001)
    for j:int in range(start+wing.split,start+wing.count):
     var radius:float=wing.points[j].distance_to(wing.wrist)
     assert(absf(wing.posed[j].distance_to(wrist)-radius)<.00001)
    wing_range=Vector2(minf(wing_range.x,wing.angle),maxf(wing_range.y,wing.angle))
    flex_range=Vector2(minf(flex_range.x,wing.flex),maxf(flex_range.y,wing.flex))
   low=minf(low,motion.float_height)
   air=maxf(air,motion.float_height)
   var area:float=part.silhouette_area()
   if k==0: first=area
   variation=maxf(variation,absf(sqrt(area/first)-1.))
   check_skin(part,Rig.MAX_STRAIN+Rig.STRIDE_STRAIN)
  assert(variation<.045,"Volumen en movimiento %d a %.1f, %f"%[id,speed,variation])
  if id in Game.Gait.GLIDE:
   assert(air-low>.09)
   assert(flex_range.y-flex_range.x>.2)
   if id in Game.Gait.WINGED: assert(wing_range.y-wing_range.x>.8)
  else:
   assert(crossing.x<-.14 and crossing.y>.2,"Cruce de piernas %d"%id)
   assert(mini(contacts.x,contacts.y)>=21)
   assert(minf(height.x,height.y)>.023,"Altura del paso %d"%id)
 e.motion=0.
 e.drive=0.
 e.stride=0.
 e.flight=0.
 e.run=0.

func check_links(e:Dictionary,id:int,hz:int)->void:
 var dt:float=1./hz
 var t:=0.
 var speed:float=T.TEMPO[id].x
 var height:float=Game.ENEMY_HEIGHT[e.kind]
 var move:int=T.PRIMARY[id]
 e.clock=0.
 e.flash=0.
 e.dazed=0.
 e.motion=0.
 e.drive=0.
 e.erase("footfalls")
 motion.arriving(e,id,t)
 for direction:int in [1,-1,0]:
  for i:int in range(hz):
   Game.Gait.advance(e,id,direction*speed*dt,speed,height,dt)
   t+=dt
   if e.has("footfalls"):
    var marks:PackedVector4Array=e.footfalls
    assert(marks.size()<=4)
    for mark:Vector4 in marks: assert(mark.y>=0. and mark.y<.36)
   motion.present(e,id,t)
   assert(motion.body.is_finite() and motion.detail.is_finite())
   assert(motion.weight>=0. and motion.weight<=1.)
  if direction!=0: assert(motion.state==State.WALK and motion.weight==1.)
  else: assert(motion.state==State.IDLE and motion.weight==0.)
 assert(e.has("footfalls")==(id not in Game.Gait.GLIDE))
 if e.has("footfalls"): assert(e.footfalls.is_empty())
 var first:Vector4=motion.body
 T.begin(e,id,move,-11.,1.)
 motion.present(e,id,t)
 assert(motion.body.is_equal_approx(first))
 for i:int in range(1,hz+1):
  t+=dt
  e.clock=Game.CLAW_START*i/hz
  motion.present(e,id,t)
 assert(motion.frame==Motion.CONTACT and motion.progress==1. and motion.drawing==motion.cel)
 var contact:Vector4=motion.body
 Game.Duel.expose(e,Game.STUN_TIME)
 motion.present(e,id,t)
 assert(motion.body.is_equal_approx(contact))
 # La misma pose se mantiene durante la pausa de impacto.
 motion.present(e,id,t)
 assert(motion.body.is_equal_approx(contact))
 for i:int in range(ceili(Game.STUN_TIME*hz)+1):
  t+=dt
  e.dazed=maxf(0.,e.dazed-dt)
  motion.present(e,id,t)
  assert(motion.fall>=0. and motion.body.is_finite())
 assert(motion.state==State.IDLE)
 e.erase("_flow")

func check_ground_contact(id:int,hz:int)->void:
 if id in Game.Gait.GLIDE: return
 var height:float=Game.ENEMY_HEIGHT[id/3]
 var speed:float=T.TEMPO[id].x
 var dt:=1./hz
 for direction:int in [-1,1]:
  var e:Dictionary={"x":0.,"stride":0.,"side":1.,"run":0.,"motion":1.,"drive":float(direction)}
  var last:=Vector2(INF,INF)
  var samples:=0
  for i:int in range(2*hz):
   var rate:float=lerpf(speed,T.PROFILE[id].z,sin(PI*i/(2.*hz)))
   var dx:float=direction*rate*dt
   e.x+=dx
   Game.Gait.advance(e,id,dx,speed,height,dt)
   var step:=Game.Gait.stride(id,e.run)
   for leg:int in range(2):
    var phase:float=fposmod(e.stride/TAU+(.5 if leg==0 else 0.),1.)
    if phase>=step.z:
     last[leg]=INF
     continue
    var x:float=e.x+height*(step.x*step.z*Rig.foot_path(phase,step.z).x+e.foot_lock[leg])
    if is_finite(last[leg]):
     assert(absf(x-last[leg])<.00001,"Apoyo %d a %d Hz"%[id,hz])
     samples+=1
    last[leg]=x
  assert(samples>=hz)

# Reproducir la entrada y salida del patio sin forzar ni la velocidad ni
# el reloj del dibujo. El enemigo debe frenar, retroceder y volver a salir.
func check_patrol(g:Game,stage:Stage,id:int)->void:
 g.foes.clear()
 g.add_minion(id/3,g.tile,Game.PRACTICE_WEST+.1)
 var e:Dictionary=g.foes[0]
 e.form=id%3
 e.arrival=0.
 e.cool=4.
 e.side=1.
 var walk:float=T.TEMPO[id].x
 var top:float=T.PROFILE[id].z
 var phases:Dictionary={}
 for tick:int in range(156):
  g.x=-7.94 if tick>=42 and tick<86 else -8.25
  var prev:float=e.x
  var before:float=e.velocity
  g.update_enemy(e,1./60.)
  var flow:=place(stage,e,id,tick/60.)
  var part:Rig=stage.rival_parts(id,motion.drawing)[0]
  part.pose(motion,flow)
  var speed:float=60.*(e.x-prev)
  if tick<42: assert(speed-before<top*.04,"Arranque brusco %d"%id)
  if speed<-.32*walk: phases["return"]=true
  if absf(speed)<.65*walk: continue
  if tick<42 and speed<walk: phases["walk"]=true
  if tick<42 and e.run>.2 and e.run<.8: phases["trot"]=true
  if speed>walk*1.72 and tick<42: phases["run"]=true
  if speed>walk and tick>=86 and e.run>.8: phases["restart"]=true
  assert(motion.state==State.WALK and motion.weight>.65,"Deslizamiento %d, instante %d"%[id,tick])
  if id in Game.Gait.GLIDE:
   assert(part.wing.active and not e.has("footfalls"))
  else:
   assert(part.stride.active)
   var legs:=part.stride.boots
   assert(absf(maxf(legs[0].contact.y,legs[1].contact.y))<.00001)
 assert(phases.size()==5,"Fases de persecución %d %s"%[id,phases])

func run()->void:
 var g:Game=load("res://scenes/Vigilia.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.test_mode=true
 var stage:Stage=g.get_node("Stage")
 assert(Motion.BODY.size()==Game.CREATURES.size())
 assert(Game.Gait.GLIDE==[5,19,23])
 assert(Motion.PREP.size()==T.Move.size() and Motion.STRIKE.size()==T.Move.size())
 assert(Motion.attack_frame(Game.CLAW_START)==Motion.CONTACT)
 assert(Motion.attack_frame(Game.CLAW_END)==Motion.RELEASE)
 var moves:Dictionary={}
 var steps:Dictionary={}
 var gestures:Dictionary={}
 var variants:=0
 var largest_change:=0.
 var worst:=""
 for id:int in range(Game.CREATURES.size()):
  g.foes.clear()
  g.add_minion(id/3,0,-13.)
  var foe:Dictionary=g.foes[0]
  foe.form=id%3
  foe.arrival=0.
  check_drawn_stride(stage,foe,id)
  var kit:Array=[T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]
  for move:int in kit:
   check_clip(id,State.ATTACK,move)
   check_clip(id,State.RECOVER,move)
   var attack:=motion.bake(id,State.ATTACK,move)
   var recovery:=motion.bake(id,State.RECOVER,move)
   assert(attack.core[-1].is_equal_approx(recovery.core[0]))
   assert(attack.detail[-1].is_equal_approx(recovery.detail[0]))
   moves[move]=true
   variants+=1
   T.begin(foe,id,move,-11.,1.)
   foe.bait=0.
   foe.erase("_flow")
   var last_area:=0.
   var idle_area:=0.
   for i:int in range(Motion.FRAMES):
    foe.clock=maxf(.000001,clock_at(i))
    var flow:=place(stage,foe,id,i/48.)
    assert(motion.state==State.ATTACK and absf(motion.frame-i)<.001)
    if i==Motion.CONTACT:
     assert(motion.drawing in [Motion.Cel.LOW,Motion.Cel.STRIKE] and motion.progress==1.)
    if i==Motion.FRAMES-1: assert(motion.drawing==Motion.Cel.READY)
    var area:=0.
    for part:Rig in stage.rival_parts(id,motion.drawing):
     part.pose(motion,flow)
     check_skin(part)
     area+=part.silhouette_area()
     assert(part.arm_weight.size()==part.posed.size() and part.rigid.size()==part.posed.size())
     if part.tip!=Vector2.ZERO: assert((part.shoulder_pose*part.tip).y<.001)
     assert(part.posed.size()==part.uv.size() and part.posed.size()==part.floor_uv.size())
     for index:int in range(0,part.posed.size(),23):
      assert(part.posed[index].is_finite() and part.posed[index].length()<4.)
    if i==0: idle_area=area
    assert(area>0.)
    if last_area>0.:
     var jump:float=absf(sqrt(area/last_area)-1.)
     if jump>largest_change:
      largest_change=jump
      worst="rival %d, ataque %d, pose %d"%[id,move,i]
    last_area=area
    assert(absf(sqrt(area/idle_area)-1.)<.12,"Volumen %d %d %d"%[id,move,i])
  for state:Motion.State in [State.IDLE,State.WALK,State.FENCE,State.BRACE,State.BAIT,State.HIT,State.STUN,State.BREAK,State.ARRIVE,State.DEFEAT]:
   check_clip(id,state,0)
  if id in Game.Gait.GLIDE: check_clip(id,State.FLY,0)
  else:
   check_clip(id,State.TROT,0)
   check_clip(id,State.RUN,0)
  check_interruption(stage,foe,id)
  foe.lift=.6
  Game.Duel.expose(foe,Game.STUN_TIME)
  motion.solve(foe,id,0.)
  assert(motion.state==State.STUN and motion.fall==.6 and foe.lift==0.)
  foe.dazed=.1
  motion.solve(foe,id,0.)
  assert(motion.fall==0. and motion.intensity<.35)
  Game.Duel.expose(foe,Game.Duel.OPEN_TIME)
  motion.solve(foe,id,0.)
  assert(motion.state==State.BREAK)
  foe.dazed=0.
  foe.flash=.16
  motion.solve(foe,id,0.)
  assert(motion.state==State.HIT and motion.shock==1.)
  foe.flash=0.
  motion.solve(foe,id,0.)
  assert(motion.state==State.IDLE and motion.fall==0. and motion.passage==1.)
  steps[Game.Gait.hips(id,.74)]=true
  gestures[Game.Gait.gesture(id,.35)]=true
  check_stride(id)
  for hz:int in [30,60,120]:
   check_ground_contact(id,hz)
   check_links(foe,id,hz)
   check_pivot(foe,id,hz)
  check_recovery(g,id)
  check_patrol(g,stage,id)
 assert(steps.size()==24 and gestures.size()==24)
 print("Mayor variación de tamaño aparente %.2f%% en %s"%[100.*largest_change,worst])
 assert(largest_change<.08,worst)
 print("PASS Apoyo, avance, retroceso, vuelo y transiciones de 24 rivales a 30, 60 y 120 Hz")
 assert(moves.size()==T.Move.size())
 print("PASS 48 poses, %d rivales, %d ataques y %d combinaciones"%[Game.CREATURES.size(),moves.size(),variants])
 g.free()
 quit()

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const MeshLayer=preload("res://scripts/rival_mesh.gd")
const T=Game.Tactics
const State=Motion.State
const Homunculus=preload("res://scripts/homunculus_motion.gd")
var motion:=Motion.new()

# Muestrear todas las claves del clip incluso si la guardia se prolonga.
func clock_at(i:int,wind:float,id:int=-1)->float:
 # El golpe acelera y frena con su propio ritmo de principio a fin.
 var first:float=0.
 var last:float=1.16
 for step:int in range(24):
  var middle:float=(first+last)*.5
  if Motion.attack_frame(middle,wind,id)<i: first=middle
  else: last=middle
 return last

func check_clip(id:int,state:Motion.State,move:int)->void:
 var clip:=motion.bake(id,state,move)
 assert(clip.core.size()==48 and clip.detail.size()==48)
 assert(clip.core_slope.size()==48 and clip.detail_slope.size()==48)
 if state==State.IDLE:
  var peak:int=0
  var arm_peak:int=0
  for i:int in range(48):
   if clip.core[i].y<clip.core[peak].y: peak=i
   if clip.core[i].z<clip.core[arm_peak].z: arm_peak=i
   var delta:Vector4=clip.core[(i+1)%48]-clip.core[i]
   if id in [1,4,5,8,16,17]:
    assert(absf(clip.core[i].w)<=.0061)
    assert(absf(clip.core[i].x+clip.detail[i].x)<.023)
    assert(absf(delta.z)<.01)
   assert(absf(delta.y)<.005 and absf(delta.z)<.02)
   assert(clip.detail[i].z==0. and clip.detail[i].w==0.)
  assert(peak<24 and arm_peak>peak)
  assert(clip.core[0].y-clip.core[peak].y>.025)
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

# Medir los vértices que recibe el dibujado, incluidos los recortes de
# armas y alas. Las claves del atlas por sí solas no detectan un salto.
func visible_mesh(stage:Stage,id:int)->MeshLayer:
 var rig:Rig=stage.posed_rival(id,motion)
 var layer:MeshLayer=rig.stride if rig.stride!=null else rig.wing
 assert(layer.active and layer.uv.size()==layer.posed.size())
 return layer

# La entrada en ataque con las piernas cruzadas no se reproduce al
# inspeccionar el clip por separado. Conservar la velocidad del patio.
# El Homúnculo descarga el golpe en pocas décimas. Sólo en ese tramo se
# admite un recorrido largo por fotograma, que la estela cubre por completo.
func stride_limit(id:int,usual:float)->float:
 var bursting:bool=motion.state==State.ATTACK and motion.frame>Homunculus.COILED and motion.frame<=Homunculus.RELEASE
 if id==T.HOMUNCULUS and bursting: return .42
 # Los cazadores de la cripta arman y descargan de verdad: la punta del
 # arma recorre como mucho un cuarto de su altura por fotograma.
 if Motion.Repertoire.has(id) and motion.state==Motion.State.ATTACK: return maxf(usual,.27)
 return usual

func check_attack_entry(g:Game,stage:Stage,id:int,move:int,cross_after_hit:bool=false)->void:
 g.foes.clear()
 g.add_minion(id/3,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.form=id%3
 e.arrival=0.
 e.side=1.
 e.cool=10.
 g.x=-10.3
 var previous:=PackedVector2Array()
 var crossed:bool=false
 for tick:int in range(120):
  if tick==22:
   assert(e.motion>.5)
   T.begin(e,id,move,g.x,1.)
  if cross_after_hit and not crossed and e.clock>=Game.CLAW_START:
   e.spent=true
   g.x=e.x-1.
  g.update_enemy(e,1./60.)
  if e.read.crossed: crossed=true
  motion.present(e,id,tick/60.)
  if tick<21: continue
  var mesh:=visible_mesh(stage,id)
  var limit:float=stride_limit(id,.15)
  for j:int in range(previous.size()):
   assert(previous[j].distance_squared_to(mesh.posed[j])<limit*limit,"Frenada brusca %d %d %d"%[id,move,tick])
  previous=mesh.posed.duplicate()
 if cross_after_hit: assert(crossed)

func check_interruption(stage:Stage,e:Dictionary,id:int,after_switch:bool)->void:
 e.erase("_flow")
 e.clock=clock_at(Motion.SWING_START-1,e.wind,id)
 place(stage,e,id,0.)
 # El golpe descendente cambia al dibujo extendido antes de bajar la hoja.
 if id==9:
  e.clock=clock_at(18 if after_switch else 16,e.wind,id)
 else:
  e.clock=clock_at(20 if after_switch else Motion.SWING_START+3,e.wind,id)
 var flow:=place(stage,e,id,.035)
 var hand:Vector4=flow.upper
 var feet:Vector2=flow.feet
 var snapshot:=visible_mesh(stage,id).posed.duplicate()
 var visible:Motion.Cel=motion.drawing
 var part:Rig=stage.rival_parts(id,visible)[0]
 part.pose(motion,flow)
 var before:PackedVector2Array=part.posed.duplicate()
 assert(motion.progress>0. and motion.progress<1.)
 assert((motion.progress>=.5)==after_switch)
 assert((visible==motion.cel)==after_switch)
 Game.Duel.expose(e,Game.STUN_TIME)
 place(stage,e,id,.035)
 assert(hand.is_equal_approx(flow.upper) and feet.is_equal_approx(flow.feet))
 assert(motion.drawing==visible)
 var paused:=visible_mesh(stage,id)
 assert(paused.posed.size()==snapshot.size())
 for i:int in range(snapshot.size()):
  assert(snapshot[i].distance_to(paused.posed[i])<.00001,"Cambio de postura al aturdir %d, punto %d"%[id,i])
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
 var duration:float=Motion.TURN_SECONDS.get(id,.24)
 while t<duration+dt:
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

# Los pivotes pueden coincidir aunque los dos recortes dejen ver el fondo.
# Muestrear sólo la zona de la cadera y comparar tinta del muslo y la cintura.
func hip_covered(mesh:Rig.Stride,mask:BitMap,side:int)->bool:
 var leg:=mesh.boots[side]
 var liner:=mesh.weapons.cloth if mesh.weapons!=null else mesh.lining
 var region:=Rect2i(Vector2i(leg.hip*128.)-Vector2i(14,14),Vector2i(28,28))
 var pixels:=PackedByteArray()
 pixels.resize(region.get_area())
 for i:int in range(0,mesh.indices.size(),3):
  var a:int=mesh.indices[i]
  var thigh:bool=a>=leg.thigh_start and a<leg.shin_start
  if not thigh and (a<mesh.body_start or a>=mesh.clipped_start+mesh.bindings.size()):
   if liner==null or a<liner.start or a>=liner.end: continue
  var b:int=mesh.indices[i+1]
  var c:int=mesh.indices[i+2]
  var p:Vector2=mesh.posed[a]*128.
  var q:Vector2=mesh.posed[b]*128.
  var r:Vector2=mesh.posed[c]*128.
  var lo:=Vector2i(p.min(q).min(r).floor()).max(region.position)
  var hi:=Vector2i(p.max(q).max(r).ceil()).min(region.end)
  if lo.x>=hi.x or lo.y>=hi.y: continue
  var tri:=Transform2D(q-p,r-p,p)
  if is_zero_approx(tri.determinant()): continue
  var inverse:=tri.affine_inverse()
  var layer:int=1 if thigh else 2
  for y:int in range(lo.y,hi.y):
   for x:int in range(lo.x,hi.x):
    var f:Vector2=inverse*Vector2(x+.5,y+.5)
    if f.x<0. or f.y<0. or f.x+f.y>1.: continue
    var uv:Vector2=mesh.uv[a]+f.x*(mesh.uv[b]-mesh.uv[a])+f.y*(mesh.uv[c]-mesh.uv[a])
    var texel:=Vector2i((uv-Vector2(6,0))*mesh.texture_size)
    if not mask.get_bit(texel.x,texel.y): continue
    var k:int=(y-region.position.y)*region.size.x+x-region.position.x
    pixels[k]|=layer
    if pixels[k]==3: return true
 return false

func check_joint(parent:MeshLayer.Part,child:MeshLayer.Part)->void:
 assert((parent.pose*child.pivot).is_equal_approx(child.pose*child.pivot))

func check_scratch(mesh:Rig.Stride,move:int,i:int)->void:
 var claw:Rect2=Rect2(mesh.posed[mesh.claw_start],Vector2.ZERO)
 for j:int in range(mesh.claw_start,mesh.posed.size()):
  claw=claw.expand(mesh.posed[j])
 assert(claw.end.y<0.)
 if i==13 and move in [T.Move.SWEEP,T.Move.POUNCE,T.Move.SLAM]:
  assert(claw.position.y< -1.02)
 if i==Motion.CONTACT:
  assert(claw.end.x>.60)
  if move==T.Move.RISE: assert(claw.position.y<-.78)
 if i==27 and move in [T.Move.LOW,T.Move.SLAM]:
  assert(claw.end.y>-.10)

func check_wolf_claws(mesh:Rig.Stride)->float:
 for j:int in range(mesh.claw_start,mesh.posed.size()):
  assert(mesh.posed[j].is_equal_approx(mesh.claw_pose*mesh.points[j]))
 var reach:float=-INF
 for mark:Vector2 in Rig.Stride.WOLF_TIPS:
  var tip:Vector2=mesh.claw_pose*mesh.local(mark)
  assert(tip.y<0.)
  reach=maxf(reach,tip.x)
 return reach

func check_oracle(mesh:Rig.Stride,move:int,i:int)->void:
 var arm:=mesh.oracle
 if move in [T.Move.SWEEP,T.Move.REAP] or i==0 or i==Motion.FRAMES-1:
  assert(mesh.indices==arm.rest_indices)
  return
 assert(mesh.indices==arm.spell_indices)
 check_joint(arm.sleeve,arm.forearm)
 check_joint(arm.forearm,arm.palm)
 var shoulder:Vector2=arm.sleeve.pose*arm.sleeve.pivot
 var elbow:Vector2=arm.forearm.pose*arm.forearm.pivot
 var wrist:Vector2=arm.palm.pose*arm.palm.pivot
 var bend:float=(elbow-shoulder).angle_to(wrist-elbow)
 assert(bend>deg_to_rad(-155.) and bend<0.)
 if i==13 and move==T.Move.QUAKE: assert(wrist.y<-.78)
 if i==Motion.CONTACT:
  match move:
   T.Move.SIGIL: assert(wrist.y<-.76)
   T.Move.FROST: assert(wrist.x>.14 and wrist.y>-.58)
   T.Move.BOLT: assert(wrist.x>.18 and wrist.y<-.58)
   T.Move.QUAKE,T.Move.WAVE: assert(wrist.y>-.49)
 if i==34 and move==T.Move.WAVE: assert(wrist.y<-.62)

func check_scythe(mesh:Rig.Stride,move:int,i:int)->void:
 var tool:=mesh.scythe
 check_joint(tool.upper,tool.lower)
 check_joint(tool.lower,tool.shaft)
 var hand:Vector2=tool.shaft.pose*tool.shaft.pivot
 var edge:Vector2=tool.shaft.pose*(tool.shaft.pivot+tool.tip)
 assert(edge.y<=.00001)
 for j:int in range(tool.shaft.start,tool.shaft.end):
  assert(mesh.posed[j].is_equal_approx(tool.shaft.pose*mesh.points[j]))
 if i==13 and move==T.Move.REAP: assert(hand.y<-.86 and edge.y< -1.27)
 if i==Motion.CONTACT:
  match move:
   T.Move.REAP,T.Move.SWEEP: assert(edge.x>.73 and edge.y>-.6)
   T.Move.LOW,T.Move.FEINT: assert(edge.y>-.24)
   T.Move.RISE,T.Move.SIGIL: assert(edge.y< -1.)
   T.Move.THRUST: assert(hand.x>.38)

func check_scythe_stun(stage:Stage,e:Dictionary)->void:
 T.begin(e,7,T.Move.REAP,-11.,1.)
 e.bait=0.
 e.erase("_flow")
 e.clock=clock_at(14,e.wind)
 place(stage,e,7,0.)
 var previous:=visible_mesh(stage,7).posed.duplicate()
 Game.Duel.expose(e,Game.STUN_TIME)
 for tick:int in range(1,29):
  e.dazed-=1./60.
  place(stage,e,7,tick/60.)
  var mesh:=visible_mesh(stage,7)
  for j:int in range(previous.size()):
   assert(previous[j].distance_squared_to(mesh.posed[j])<.2*.2,"Salto al soltar la guadaña en %d"%tick)
  previous=mesh.posed.duplicate()
 assert(motion.articulation==Vector4.ZERO)

func check_bat(wing:Rig.Flight,move:int,i:int)->void:
 check_joint(wing.skull,wing.jaw)
 check_joint(wing.skull,wing.ear)
 check_joint(wing.skull,wing.far_ear)
 check_joint(wing.forearm,wing.hand)
 check_joint(wing.haunch,wing.hind_foot)
 var gape:float=wing.jaw.pose.get_rotation()-wing.skull.pose.get_rotation()
 if move in [T.Move.DIVE,T.Move.POUNCE]:
  if i==13: assert(gape>.5)
  if i==Motion.CONTACT: assert(gape<.1)
 elif move==T.Move.BOLT and i==Motion.CONTACT: assert(gape>.5)

# Los dedos del Homúnculo se doblan dentro de la mano. Todo lo demás es rígido.
func hand_radius(mesh:Rig.Stride,j:int)->float:
 var at:Vector2=mesh.near_talons.bent[j-mesh.claw_start] if mesh.near_talons!=null else mesh.points[j]
 return at.distance_to(mesh.wrist)

func check_elbow(mesh:Rig.Stride)->void:
 var arm:=mesh.upper_arm
 if arm==null: return
 var shoulder:Vector2=arm.pose*arm.pivot
 var elbow:Vector2
 var wrist:Vector2
 if mesh.weapons!=null:
  var lower:=mesh.weapons.arm
  var grip:=mesh.weapons.weapon if mesh.weapons.weapon!=null else mesh.weapons.chain
  elbow=arm.pose*lower.pivot
  assert(elbow.is_equal_approx(lower.pose*lower.pivot))
  wrist=grip.pose*grip.pivot
  assert(wrist.is_equal_approx(lower.pose*grip.pivot))
 else:
  elbow=arm.pose*mesh.elbow
  var i:int=mesh.arm_start
  var turn:float=(mesh.points[i]-mesh.elbow).angle_to(mesh.posed[i]-elbow)
  wrist=elbow+(mesh.wrist-mesh.elbow).rotated(turn)
  for j:int in range(mesh.claw_start,mesh.posed.size()):
   assert(absf(mesh.posed[j].distance_to(wrist)-hand_radius(mesh,j))<.00001)
 var bend:float=(elbow-shoulder).angle_to(wrist-elbow)
 assert(bend>deg_to_rad(-155.) and bend<0.,"Codo invertido en rival %d, %.1f grados"%[mesh.rival,rad_to_deg(bend)])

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

# Las piezas independientes tienen que girar sin estirar la textura.
# Medir los vértices finales también detecta solapes entre sus rangos.
func accessories(part:Rig,id:int)->Array[MeshLayer.Part]:
 var pieces:Array[MeshLayer.Part]=[]
 match id:
  5: pieces.assign([part.wing.tail,part.wing.claw,part.wing.ear,part.wing.far_ear,
   part.wing.jaw,part.wing.hand,part.wing.hind_foot])
  9: pieces.assign([part.stride.held[0],part.stride.tabard])
  13,17: pieces.assign(part.stride.held)
  15,16,21: pieces.append(part.stride.train)
  19,23:
   pieces.assign(part.wing.tips)
   assert(pieces.size()==3)
   if id==23: pieces.append(part.wing.blade)
 if id==13: assert(pieces.size()==2)
 if id==17: assert(pieces.size()==1)
 return pieces

func check_accessory(mesh:MeshLayer,piece:MeshLayer.Part)->void:
 assert(piece.end-piece.start>=3 and piece.end<=mesh.body_start)
 var pivot:Vector2=piece.pose*piece.pivot
 for j:int in range(piece.start,piece.end):
  var radius:float=mesh.points[j].distance_to(piece.pivot)
  assert(absf(mesh.posed[j].distance_to(pivot)-radius)<.00001)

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
 var pieces:=accessories(part,id)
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
  var shoulder_range:=Vector2(INF,-INF)
  var flex_range:=Vector2(INF,-INF)
  var angles:Array[Vector2]=[]
  angles.resize(pieces.size())
  angles.fill(Vector2(INF,-INF))
  for k:int in range(48):
   e.stride=TAU*k/48.
   motion.solve(e,id,k/48.)
   part.pose(motion)
   for j:int in range(pieces.size()):
    var piece:=pieces[j]
    check_accessory(part.stride if grounded else part.wing,piece)
    var angle:float=piece.pose.get_rotation()
    angles[j]=Vector2(minf(angles[j].x,angle),maxf(angles[j].y,angle))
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
    if id==15 or id==21: assert(hip_covered(mesh,stage.rival_masks[part.source],1),"Cadera %d, fase %d"%[id,k])
    if mesh.claw_swing>0.:
     assert(mesh.arm_start>=mesh.body_start and mesh.claw_start>mesh.arm_start)
     var elbow:Vector2=mesh.upper_arm.pose*mesh.elbow if mesh.upper_arm!=null else mesh.anchor(part.posed,mesh.elbow)
     if id==T.WOLF:
      check_wolf_claws(mesh)
      var shoulder:float=mesh.upper_arm.pose.get_rotation()
      shoulder_range=Vector2(minf(shoulder_range.x,shoulder),maxf(shoulder_range.y,shoulder))
     var start:int=mesh.arm_start
     var angle:float=(mesh.points[start]-mesh.elbow).angle_to(mesh.posed[start]-elbow)
     var wrist:Vector2=elbow+(mesh.wrist-mesh.elbow).rotated(angle)
     for j:int in range(mesh.claw_start,mesh.posed.size()):
      var radius:float=hand_radius(mesh,j)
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
  if id==T.WOLF: assert(shoulder_range.y-shoulder_range.x>.55)
  for arc:Vector2 in angles:
   assert(arc.y-arc.x>.035,"Pieza inmóvil en rival %d"%id)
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
   # Forzar también el recorrido largo que emplean las embestidas.
   var rate:float=lerpf(speed,1.85*speed,sin(PI*i/(2.*hz)))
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
 var top:float=T.pursuit_speed(id)
 var phases:Dictionary={}
 for tick:int in range(156):
  g.x=Game.PRACTICE_EXIT+(.06 if tick>=42 and tick<86 else -.25)
  var prev:float=e.x
  var before:float=e.velocity
  g.update_enemy(e,1./60.)
  var flow:=place(stage,e,id,tick/60.)
  var part:Rig=stage.rival_parts(id,motion.drawing)[0]
  part.pose(motion,flow)
  var speed:float=60.*(e.x-prev)
  # Los cazadores de la cripta alargan la zancada al perseguir; los demás trotan.
  assert(absf(speed)<=top+.001 and (e.run<.15 or Game.Gait.PACE.has(id)),"Carrera inesperada %d"%id)
  if tick<42: assert(speed-before<top*.04,"Arranque brusco %d"%id)
  if speed<-.32*walk: phases["return"]=true
  if absf(speed)<.65*walk: continue
  if tick<42 and speed<walk: phases["walk"]=true
  if tick<42 and speed>walk and e.run>0.: phases["brisk"]=true
  if tick<42 and absf(speed-top)<.002: phases["limit"]=true
  if speed>walk and tick>=86: phases["restart"]=true
  assert(motion.state==State.WALK and motion.weight>.65,"Deslizamiento %d, instante %d"%[id,tick])
  if id in Game.Gait.GLIDE:
   assert(part.wing.active and not e.has("footfalls"))
  else:
   assert(part.stride.active)
   var legs:=part.stride.boots
   assert(absf(maxf(legs[0].contact.y,legs[1].contact.y))<.00001)
 assert(phases.size()==5,"Fases de persecución %d %s"%[id,phases])

func check_phases()->void:
 assert(Motion.phases.size()==48)
 var previous:=Vector4.ZERO
 for i:int in range(47*8+1):
  var t:float=float(i)/(47*8)
  var phase:Vector4=Motion.phase_at(t)
  if i%8==0: assert(phase.is_equal_approx(Motion.phases[i>>3]))
  for channel:int in range(4):
   assert(phase[channel]>=previous[channel] and phase[channel]<=1.)
  assert(is_equal_approx(phase.w,t))
  previous=phase
 assert(previous==Vector4.ONE)

func run()->void:
 check_phases()
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.test_mode=true
 var stage:Stage=g.get_node("Stage")
 assert(Motion.BODY.size()==Game.CREATURES.size())
 assert(Game.Gait.GLIDE==[5,19,23])
 assert(Motion.PREP.size()==T.Move.size() and Motion.STRIKE.size()==T.Move.size())
 assert(Motion.ARC.size()==T.Move.size())
 for wind:float in [.34,.52,.85,1.4]:
  var previous:float=0.
  for tick:int in range(1,121):
   var pose:float=Motion.attack_frame(Game.CLAW_START*tick/120.,wind)
   assert(pose>previous)
   previous=pose
  assert(is_equal_approx(previous,Motion.CONTACT))
  # A 120 ms del impacto aún debe quedar recorrido para la descarga.
  assert(Motion.attack_frame(Game.CLAW_START*(1.-.12/wind),wind)<19.)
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
   var previous:=PackedVector2Array()
   var velocity:=PackedVector2Array()
   var surface:MeshLayer
   var last_area:=0.
   var idle_area:=0.
   for i:int in range(Motion.FRAMES):
    foe.clock=maxf(.000001,clock_at(i,foe.wind,id))
    var flow:=place(stage,foe,id,i/48.)
    assert(motion.state==State.ATTACK and absf(motion.frame-i)<.001)
    if i==13: assert(motion.stroke.x>.10 and motion.stroke.y<.01)
    if i==16: assert(motion.stroke.y<.23)
    if i==40: assert(motion.stroke==Vector4.ZERO)
    if i==Motion.CONTACT:
     assert(motion.stroke.y>.73)
     assert(motion.drawing in [Motion.Cel.LOW,Motion.Cel.STRIKE] and motion.progress==1.)
    if i==Motion.FRAMES-1: assert(motion.drawing==Motion.Cel.READY)
    if i in [8,Motion.SWING_START-1,38] and id!=9:
     assert(is_equal_approx(motion.progress,1.))
    if id==9 and move==T.PRIMARY[id]:
     if i in [6,10,14,19,38]: assert(is_equal_approx(motion.progress,1.))
     if i==6: assert(motion.drawing==Motion.Cel.READY)
     if i==10: assert(motion.drawing==Motion.Cel.RECOIL)
     if i==14: assert(motion.drawing==Motion.Cel.LOAD)
     if i==19: assert(motion.drawing==Motion.Cel.STRIKE)
     if i==Motion.CONTACT: assert(motion.drawing==Motion.Cel.LOW)
     if i==38: assert(motion.drawing==Motion.Cel.RETURN)
    var mesh:=visible_mesh(stage,id)
    if id==3: check_scratch(mesh,move,i)
    if id==T.WOLF:
     var reach:float=stage.posed_rival(id,motion).wolf_skin.edge.x*Game.wolf_mount(id)
     if i==Motion.CONTACT: assert(absf(reach-T.span(move,id))<.12)
    if id==5: check_bat(mesh,move,i)
    if id==7: check_scythe(mesh,move,i)
    if id==Motion.Oracle.ID: check_oracle(mesh,move,i)
    if mesh is Rig.Stride:
     check_elbow(mesh)
     if i==Motion.CONTACT and id in [3,10,12,13,18]:
      assert(hip_covered(mesh,stage.rival_masks[stage.idle_sheet(id)],0),"Cadera %d en ataque %d"%[id,move])
    if i==0:
     surface=mesh
     velocity.resize(mesh.posed.size())
    else:
     assert(mesh==surface and mesh.posed.size()==previous.size())
     for j:int in range(previous.size()):
      var travel:Vector2=mesh.posed[j]-previous[j]
      # En un paso de 1/47 del ataque hasta el extremo de la cadena
      # debe avanzar menos de un quinto de la altura de la criatura.
      assert(travel.length_squared()<.2*.2,"Salto %d, ataque %d, pose %d, punto %d"%[id,move,i,j])
      if i>=2:
       # Las poses de su descarga no están repartidas por igual en el tiempo.
       # La fluidez real por fotograma se mide en check_attack_entry.
       var bend:float=.125 if stride_limit(id,0.)>0. else .09
       assert(travel.distance_squared_to(velocity[j])<bend*bend,"Cambio brusco %d %d %d %d"%[id,move,i,j])
      velocity[j]=travel
    previous=mesh.posed.duplicate()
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
   if id==Motion.Oracle.ID and Motion.Oracle.SPELLS.has(move):
    check_interruption(stage,foe.duplicate(true),id,true)
  for state:Motion.State in [State.IDLE,State.WALK,State.FENCE,State.BRACE,State.BAIT,State.HIT,State.STUN,State.BREAK,State.ARRIVE,State.DEFEAT]:
   check_clip(id,state,0)
  if id in Game.Gait.GLIDE: check_clip(id,State.FLY,0)
  else:
   check_clip(id,State.TROT,0)
   check_clip(id,State.RUN,0)
  if id==9:
   T.begin(foe,id,T.PRIMARY[id],-11.,1.)
   foe.bait=0.
  if id==7: check_scythe_stun(stage,foe.duplicate(true))
  check_interruption(stage,foe.duplicate(true),id,false)
  check_interruption(stage,foe,id,true)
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
  if id==1: check_attack_entry(g,stage,id,T.Move.POUNCE)
  if id==3:
   check_attack_entry(g,stage,id,T.Move.POUNCE)
   for move:int in kit:
    check_attack_entry(g,stage,id,move,true)
  if id==17: check_attack_entry(g,stage,id,T.Move.FEINT)
  if id==T.WOLF:
   for move:int in kit:
    check_attack_entry(g,stage,id,move)
 assert(steps.size()==Game.CREATURES.size() and gestures.size()==Game.CREATURES.size())
 print("Mayor variación de tamaño aparente %.2f%% en %s"%[100.*largest_change,worst])
 assert(largest_change<.08,worst)
 print("PASS Apoyo, avance, retroceso, vuelo y transiciones de ",Game.CREATURES.size()," rivales a 30, 60 y 120 Hz")
 assert(moves.size()==T.Move.size())
 print("PASS 48 poses, %d rivales, %d ataques y %d combinaciones"%[Game.CREATURES.size(),moves.size(),variants])
 g.free()
 quit()

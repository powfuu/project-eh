extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Procession=preload("res://scripts/procession_skin.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Game.Tactics

func _initialize()->void:
 call_deferred("run")

func check_grip(skin:Procession,seam:int)->void:
 # Los pares de vértices compartidos no se separan ni al cruzar los pies.
 var first:int=0
 for parts:Array in Procession.Atlas.PORTER_LEGS:
  for part:int in range(parts.size()):
   if part>0:
    for k:int in range(2):
     var a:int=first+k
     var b:int=first-1-k
     assert(skin.src[a]==skin.src[b] and skin.vertices[a].is_equal_approx(skin.vertices[b]),"Unión de pierna del Porteador")
   first+=parts[part].size()/2
 var radius:int=skin.porter.radius_start
 for k:int in range(4):
  var upper:int=skin.porter.upper_start if k==0 else radius-k
  assert(skin.vertices[upper].is_equal_approx(skin.vertices[radius+k]),"Codo libre del Porteador")
 # El centro de la venda conecta con los nudillos incluso en la carga alta.
 var cuff:Vector2=skin.vertices[seam].lerp(skin.vertices[seam+1],.34)
 var palm:Vector2=skin.hand-cuff
 assert(skin.vertices[seam].distance_to(skin.vertices[skin.weapon_start])<.0001,"Muñeca del Porteador")
 assert(palm.angle_to(skin.tip-skin.hand)<-.18,"La anilla debe quedar bajo la muñeca")
 for step:int in range(1,10):
  var at:Vector2=cuff+palm*(step*.1)
  var covered:bool=false
  for i:int in range(skin.faces.size()-3,-1,-3):
   var a:int=skin.faces[i]
   if a<skin.weapon_start: break
   var b:int=skin.faces[i+1]
   var c:int=skin.faces[i+2]
   if Geometry2D.point_is_inside_triangle(at,skin.vertices[a],skin.vertices[b],skin.vertices[c]):
    covered=true
    break
  assert(covered,"Hueco en el dorso de la mano del Porteador")

# Reconstruir cada placa desde la malla visible para detectar separación de
# codos, manos fuera del mango y alargamientos al cruzar el visor.
func arm_plate(skin:Procession,i:int)->Transform2D:
 var src:=Transform2D(skin.src[i+1]-skin.src[i],skin.src[i+2]-skin.src[i],skin.src[i])
 var dst:=Transform2D(skin.vertices[i+1]-skin.vertices[i],skin.vertices[i+2]-skin.vertices[i],skin.vertices[i])
 return dst*src.affine_inverse()

func check_maul(skin:Procession,move:int,frame:int)->void:
 var rotation:float=(skin.point-skin.wrist).angle_to(skin.tip-skin.hand)
 var near_arm:=arm_plate(skin,skin.claw_start)
 var near_cuff:=arm_plate(skin,skin.elbow_seam)
 var far_arm:=arm_plate(skin,skin.arm_start)
 var far_cuff:=arm_plate(skin,skin.far_elbow_seam)
 var socket:=Vector2(226,811)
 var elbow:=Vector2(143,892)
 var lower:=skin.hand+Procession.LOWER_GRIP.rotated(rotation)*skin.unit
 var plate:=arm_plate(skin,skin.shoulder_start)
 assert(absf(plate.x.length()-skin.unit)<.00001)
 assert(absf(plate.y.length()-skin.unit)<.00001)
 assert((plate*Vector2(258,786)).distance_to(near_arm*socket)<.08,"Hombrera separada")
 for side:int in range(2):
  var seam:int=skin.elbow_seam if side==0 else skin.far_elbow_seam
  var bone:Transform2D=near_cuff if side==0 else far_cuff
  var grip:Vector2=lower if side==0 else skin.hand
  for i:int in range(seam+3,seam+5):
   var axis:Vector2=bone*skin.src[i]-grip
   var edge:Vector2=skin.vertices[i]-grip
   assert(absf(axis.angle_to(edge))<=.361 and absf(axis.length()-edge.length())<.0001,"Flexión del brazal")
 assert((near_arm*elbow).distance_to(near_cuff*Vector2(151,880))<.0001)
 assert((far_arm*elbow).distance_to(far_cuff*Vector2(355,871))<.0001)
 assert((near_cuff*skin.free_wrist).distance_to(lower)<.0001)
 assert((far_cuff*Vector2(438,856)).distance_to(skin.hand)<.0001)
 assert((near_arm*socket).distance_to(near_arm*elbow)<.275)
 assert((far_arm*socket).distance_to(far_arm*elbow)<.236)
 assert((near_arm*elbow).distance_to(lower)<.274)
 assert((far_arm*elbow).distance_to(skin.hand)<.254)
 var bottom:float=-INF
 for spike:Vector2 in Procession.MACE_SPIKES:
  var offset:Vector2=(spike-skin.wrist).rotated(rotation)*skin.unit*Procession.MACE_SCALE
  bottom=maxf(bottom,skin.hand.y+offset.y)
 assert(bottom<.0001,"Púa bajo la losa")
 assert(T.heavy_contact(T.JAILER,move))
 if move in [T.Move.SLAM,T.Move.CRUSH]:
  if frame==13: assert(skin.hand.y< -1. and skin.tip.y<skin.hand.y)
  if frame==23: assert(bottom>-.015 and skin.hand.y>-.4,"Mazazo sin apoyo")

func check_bell(skin:Procession,foe:Dictionary)->void:
 # El cáliz conserva su tamaño aunque cambie el ángulo de la muñeca.
 var rim:int=skin.porter.bell_start+2
 var width:float=skin.src[rim].distance_to(skin.src[rim+1])*skin.unit*Procession.Porter.BELL_SCALE
 assert(is_equal_approx(skin.vertices[rim].distance_to(skin.vertices[rim+1]),width))
 var support:float=-INF
 for side:int in range(2):
  var leg:Vector4=Procession.Atlas.LEGS[T.PORTER][side]
  var ankle:Vector2=skin.boots[side]*Vector2(leg.z,leg.w)
  support=maxf(support,ankle.y-(leg.w-skin.base.y)*skin.unit)
 assert(absf(support)<.0001,"El Porteador debe mantener un apoyo")
 if foe.clock>=Game.CLAW_START and foe.clock<=Game.CLAW_END:
  var active:float=inverse_lerp(Game.CLAW_START,Game.CLAW_END,foe.clock)
  var edge:float=T.melee_limit(T.PORTER,foe.move,active)-T.contact_margin(T.PORTER,foe.move)
  assert(absf(skin.tip.x*Game.ENEMY_HEIGHT[foe.kind]-edge)<.025,"Borde de la campana")
  if foe.move==T.Move.SLAM:
   # El borde inferior del bronce queda junto a la losa durante el mazazo.
   var lip:Vector2=Procession.Porter.enlarged(Vector2(617,268))-skin.wrist
   var turn:float=(skin.point-skin.wrist).angle_to(skin.tip-skin.hand)
   var floor_y:float=skin.hand.y+lip.rotated(turn).y*skin.unit
   assert(floor_y>=-.035 and floor_y<=.003,"Altura de la campana al golpear el suelo")

func check_porter_step(game:Game,rig:Stage.RivalRig,hz:int,close:bool)->void:
 # Medir el tobillo de la malla visible después de frenar y lanzar el empuje.
 var skin:=rig.guard_skin as Procession
 var m:=Motion.new()
 game.foes.clear()
 game.add_creature(T.PORTER,game.tile,-14.)
 var foe:Dictionary=game.foes[0]
 foe.arrival=0.
 foe.cool=5.
 foe.side=1.
 game.x=-9.62
 game.timers.inv=5.
 var dt:float=1./hz
 var height:float=Game.ENEMY_HEIGHT[foe.kind]
 var last:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
 var slip:float=0.
 var approach:int=roundi(.7*hz)
 for tick:int in range(approach+3*hz):
  if tick==approach:
   var gap:float=Game.body_gap(foe.kind)+.22
   game.x=foe.x+(gap if close else T.reach(T.Move.THRUST,T.PORTER))
   T.begin(foe,T.PORTER,T.Move.THRUST,game.x,gap)
  if tick>0: game.update_enemy(foe,dt)
  m.present(foe,T.PORTER,tick*dt)
  rig.pose(m)
  for i:int in range(2):
   var leg:Vector4=Procession.Atlas.LEGS[T.PORTER][i]
   var ankle:Vector2=skin.boots[i]*Vector2(leg.z,leg.w)
   ankle.x+=foe.x/height
   ankle.y-=(leg.w-skin.base.y)*skin.unit
   if tick>0 and ankle.y>-.0002 and last[i].y>-.0002: slip+=absf(ankle.x-last[i].x)
   last[i]=ankle
  assert(absf(maxf(last[0].y,last[1].y))<.0001,"Apoyo del Porteador")
  if tick>=approach and foe.clock==0.: break
 assert(foe.clock==0. and slip<.01,"Deslizamiento del Porteador a %d Hz de %.4f"%[hz,slip])
 game.timers.clear()

func run()->void:
 var game:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode=true
 game.get_node("RefugeMusic").stop()
 game.spawn()
 game.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=game.get_node("Stage")
 assert(Procession.Atlas.POSES.size()==24)
 stage._lemon_hot_reload()
 stage._lemon_hot_reload()
 var prior:=stage.book_poses[41].rig.stride
 assert(not prior.uv.is_empty())
 for i:int in range(prior.uv.size()):
  assert(prior.uv[i].x>=124. and prior.uv[i].x<=125.)
  assert(is_equal_approx(prior.uv[i].x-prior.floor_uv[i].x,126.))
 for retained:int in [14,41]:
  assert(not Procession.Atlas.POSES.has(retained))
  game.foes.clear()
  game.add_creature(retained,0,-13.)
  assert(game.foes[0].max==(28 if retained==14 else 34))
 var m:=Motion.new()
 var samples:=0
 var total_usec:=0
 for id:int in Procession.Atlas.POSES:
  game.foes.clear()
  game.add_creature(id,0,-13.)
  var foe:Dictionary=game.foes[0]
  foe.arrival=0.
  foe.side=1.
  if id==T.DEVOURER: assert(foe.hp==42 and foe.max==foe.hp and foe.lag==foe.hp)
  var rig:Stage.RivalRig=stage.rival_parts(id,Motion.Cel.REST)[0]
  var skin:Procession=rig.guard_skin as Procession
  assert(skin!=null and skin.art==Procession.Atlas.texture(id))
  assert(T.EDGE_REACH.has(id))
  assert(stage.book_poses[id].rig==rig)
  var cell:Rect2=Procession.Atlas.POSES[id][1]
  assert(Rect2(Vector2.ZERO,skin.art.get_size()).encloses(cell))
  assert(skin.faces.size()%3==0 and skin.vertices.size()==skin.uv.size())
  var seam:int=-1
  if id==T.ACOLYTE:
   assert(skin.art.resource_path=="res://art/conceptos/Acolito29_v3.res")
   assert(is_equal_approx(T.Read.turn_duration(id,0.),.32))
   assert(skin.art.get_image().has_mipmaps())
  if id==T.PORTER:
   assert(is_equal_approx(T.pursuit_speed(id),2.475) and Game.Gait.haste(id,1.5)==0.)
   assert(skin.art.get_image().has_mipmaps())
   for uv:Vector2 in skin.uv: assert(uv.x>=122. and uv.x<=123.)
   seam=skin.src.find(skin.src[skin.weapon_start])
   assert(seam>=0 and seam<skin.body_end)
  for i:int in skin.faces: assert(i>=0 and i<skin.vertices.size())
  for p:Vector2 in skin.src: assert(cell.grow(.5).has_point(p),"%d fuera de atlas %s"%[id,p])
  foe.motion=1.
  if id==5: foe.flight=Game.Gait.FLIGHT[5]
  var motion_range:=Rect2()
  for frame:int in range(60):
   foe.stride=TAU*frame/60.
   m.solve(foe,id,frame/60.)
   rig.pose(m)
   if id==T.PORTER: check_grip(skin,seam)
   var at:Vector2=skin.vertices[skin.near_start] if id==5 else skin.hand
   if frame==0: motion_range=Rect2(at,Vector2.ZERO)
   motion_range=motion_range.expand(at)
  assert(motion_range.size.length()>(.24 if id==5 else .01),"Marcha %d"%id)
  stage.rain_contact.creature(rig,stage.rival_masks[skin.art],Transform2D.IDENTITY,Rect2i(cell))
  assert(stage.rain_contact.surface.size()>=10,"Lluvia %d"%id)
  for point:Vector2 in stage.rain_contact.surface:
   assert(point.is_finite() and point.length()<2.5,"Lluvia fuera de la malla %d"%id)
  foe.motion=0.
  foe.stride=0.
  for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
   T.begin(foe,id,move,-10.,1.3)
   foe.bait=0.
   if id==T.CROSSBOW and not T.ranged(move):
    assert(is_equal_approx(foe.wind,6.*foe.active))
    assert(is_equal_approx(foe.recovery,3.*foe.active))
   if id==T.PORTER:
    assert(T.PORTER_TEMPO.has(move) and foe.wind>=.38 and foe.wind<=.58)
    assert(foe.active>=.05 and foe.active<=.06)
    assert(foe.recovery>=.20 and foe.recovery<=.30)
    assert(is_equal_approx(T.Read.turn_duration(id,0.),.25))
   var physical:bool=not T.ranged(move) and move not in [T.Move.QUAKE,T.Move.FROST]
   var loaded_maul:=Vector2.ZERO
   if physical:
    var span:float=T.span(move,id)+T.contact_margin(id,move)
    for facing:float in [-1.,1.]:
     foe.side=facing
     assert(T.in_arc(foe,foe.x+facing*(span-.01),0.))
     assert(not T.in_arc(foe,foe.x+facing*(span+.01),0.))
     assert(not T.in_arc(foe,foe.x-facing*.1,0.))
     assert(not T.in_arc(foe,foe.x+facing*(span-.01),0.,1.))
   for frame:int in range(48):
    if frame<=23: foe.clock=Game.CLAW_START*frame/23.
    elif frame<=32: foe.clock=lerpf(Game.CLAW_START,Game.CLAW_END,(frame-23.)/9.)
    else: foe.clock=Game.CLAW_END+.26*(frame-32.)/15.
    m.solve(foe,id,frame/60.)
    rig.pose(m)
    var start:=Time.get_ticks_usec()
    skin.position_skin(rig.stride,m)
    total_usec+=Time.get_ticks_usec()-start
    samples+=1
    assert(skin.tip.is_finite() and skin.eye.is_finite() and skin.crown.is_finite())
    if id==T.ACOLYTE:
     var parts:Array[Transform2D]=skin.acolyte.poses
     assert((parts[6]*skin.back_elbow).is_equal_approx(parts[7]*skin.back_elbow))
     assert((parts[7]*skin.free_wrist).is_equal_approx(parts[8]*skin.free_wrist))
     assert((parts[9]*skin.elbow).is_equal_approx(parts[10]*skin.elbow))
     assert((parts[10]*skin.acolyte.CUFF).is_equal_approx(parts[11]*skin.acolyte.CUFF))
     assert((parts[11]*skin.wrist).is_equal_approx(skin.hand))
     for pair:Vector2i in skin.acolyte.seams:
      assert(skin.vertices[pair.x]==skin.vertices[pair.y])
     var shoulder:Vector2=parts[9]*skin.acolyte.SOCKET
     var cuff:Vector2=parts[11]*skin.acolyte.CUFF
     var arm_length:float=skin.acolyte.SOCKET.distance_to(skin.elbow)+skin.elbow.distance_to(skin.acolyte.CUFF)
     assert(shoulder.distance_to(cuff)<=arm_length*skin.unit+.0001,"Extensión del Acólito")
    if id==T.PORTER:
     check_bell(skin,foe)
     check_grip(skin,seam)
    if id==T.JAILER:
     check_maul(skin,move,frame)
     var shaft:Vector2=skin.tip-skin.hand
     if frame==13: loaded_maul=shaft
     if frame==23:
      var arc:float=loaded_maul.angle_to(shaft)
      if move==T.Move.RISE:
       assert(arc< -1.1 and loaded_maul.y>0.,"El ascendente debe arrancar desde abajo")
      else:
       assert(arc>1.55 and loaded_maul.y<0.,"La maza debe barrer un arco, golpe %d"%move)
    var length:float=skin.point.distance_to(skin.wrist)*skin.unit
    assert(absf(skin.hand.distance_to(skin.tip)-length)<.0001,"Arma %d / %d"%[id,move])
    if frame==23:
     assert(skin.tip.y<.02,"%d / %d bajo la losa"%[id,move])
     if id==T.ACOLYTE and T.projectile(move):
      var ember:Vector2=skin.tip*Game.ENEMY_HEIGHT[foe.kind]
      assert(absf(ember.x-T.shot_start(foe))<.001)
      if move==T.Move.BOLT: assert(absf(ember.y+T.shot_height(foe))<.001)
      else: assert(ember.y < -T.shot_height(foe))
     if physical:
      var reach:float=skin.tip.x*Game.ENEMY_HEIGHT[foe.kind]
      if id==T.CROSSBOW: assert(absf(reach-T.span(move,id))<.001)
      assert(absf(reach-T.span(move,id))<.15,"Contacto %d / %d a %.2f"%[id,move,reach])
     if id==T.CROSSBOW and move==T.Move.BOLT:
      assert(not skin.bolt_visible)
      var source:Vector2=skin.tip*Game.ENEMY_HEIGHT[foe.kind]
      assert(source.distance_to(Vector2(T.shot_x(foe,0.)-foe.x,-T.shot_height(foe)))<.001)
    for vertex:Vector2 in skin.vertices: assert(vertex.is_finite())
    if id==T.CROSSBOW:
     m.pivot=.75
     skin.position_skin(rig.stride,m)
     assert(skin.tip.distance_to(skin.bow*skin.point)<.0001)
     m.pivot=0.
 for hz:int in [30,60,120]:
  for close:bool in [true,false]:
   check_porter_step(game,stage.book_poses[T.PORTER].rig,hz,close)
 stage._lemon_hot_reload()
 assert(stage.rain_contact.skins.is_empty())
 game.dev_max_life=false
 for side:float in [-1.,1.]:
  for hz:int in [30,60,120]:
   game.foes.clear()
   game.add_creature(T.CROSSBOW,game.tile,-13.,Vector2(-20.,-6.))
   var foe:Dictionary=game.foes[0]
   foe.arrival=0.
   foe.side=side
   game.x=foe.x+3.75*side
   game.life=game.max_life
   game.timers.clear()
   assert(T.choose(T.CROSSBOW,foe,3.75,false)==T.Move.BOLT)
   assert(T.choose(T.CROSSBOW,foe,1.52,false)!=T.Move.BOLT)
   foe.volley=5
   for distance:float in [2.25,3.85,5.2]:
    assert(T.choose(T.CROSSBOW,foe,distance,false,false,0.,true)==T.Move.BOLT)
   assert(not T.ranged(T.choose(T.CROSSBOW,foe,1.52,false)))
   foe.volley=0
   T.begin(foe,T.CROSSBOW,T.Move.BOLT,game.x,1.3)
   for tick:int in range(2*hz):
    game.update_enemy(foe,1./hz)
    if foe.spent: break
    assert(game.life==game.max_life)
   assert(foe.spent and game.life==game.max_life-Game.ENEMY_POWER[foe.kind])
   assert(foe.clock>Game.CLAW_START)
   game.panel="pause"
   var frozen:float=foe.clock
   game._physics_process(.05)
   assert(foe.clock==frozen)
   game.panel=""
 print("PASS 24 perfiles, 2 diseños conservados, %d poses y virotes a 30/60/120 Hz. Media de piel %.1f μs"%[samples,float(total_usec)/samples])
 game.queue_free()
 await process_frame
 await process_frame
 quit()

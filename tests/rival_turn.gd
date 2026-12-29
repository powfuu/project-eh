extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Rig=preload("res://scripts/rival_rig.gd")
const T=Game.Tactics

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var game:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode=true
 game.spawn()
 game.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=game.get_node("Stage")
 for hz:int in [30,60,120]:
  var crossings:=0
  for id:int in [T.HOMUNCULUS,T.THIEF,T.RODENT,T.WOLF,T.ELDER_WOLF,T.WATCHMAN,T.SENTINEL]:
   game.foes.clear()
   game.add_creature(id,game.tile,-13.)
   var e:Dictionary=game.foes[0]
   e.arrival=0.
   e.side=1.
   var m:=Motion.new()
   var tick:=0
   if id in [T.THIEF,T.HOMUNCULUS]:
    check_resume(e,id)
   m.present(e,id,0.)
   for side:float in [-1.,1.]:
    var frames:Array[int]=[-1]
    var peak:=0.
    var previous:=Vector2.INF
    var eye_height:=INF
    var last_eye:=Vector2.INF
    var last_phase:=0.
    e.side=side
    var duration:float=Motion.TURN_SECONDS[id]
    if id in [T.HOMUNCULUS,T.THIEF]:
     assert(is_equal_approx(duration,.2) and is_equal_approx(T.Read.turn_duration(id),.2))
    for i:int in range(ceili(hz*(duration+.08))):
     tick+=1
     m.present(e,id,float(tick)/hz)
     if (i+1.)/hz<duration-.001: assert(m.pivot>0.,"Giro demasiado corto %d"%id)
     if id in [T.HOMUNCULUS,T.THIEF] and i+1==roundi(.2*hz):
      assert(m.facing==side and m.pivot==0.)
     var rig:=stage.posed_rival(id,m)
     var cell:=-1
     if rig.wolf_skin!=null:
      cell=rig.wolf_skin.views.find(rig.wolf_skin.view)
     elif rig.roedor_skin!=null:
      cell=rig.roedor_skin.views.find(rig.roedor_skin.view)
     elif rig.guard_skin!=null:
      var skin:=rig.guard_skin
      assert(skin.art==skin.texture_for(id))
      var length:=skin.tip.distance_to(skin.hand)
      assert(absf(length-(.655 if id==T.SENTINEL else .505))<.001)
      assert(skin.tip.y<0.)
      # Misma textura, escala y contorno del cráneo y la mandíbula.
      for part:int in [15,16]:
       var first:int=skin.ends[part]
       for j:int in range(first,skin.ends[part+1]):
        var uv:=skin.src[j]/skin.art.get_size()+Vector2(6,0)
        assert(skin.uv[j].is_equal_approx(uv))
        var expected:=skin.src[first].distance_to(skin.src[j])*skin.unit
        assert(absf(skin.vertices[first].distance_to(skin.vertices[j])-expected)<.00001)
      var crown:=skin.crown*Vector2(m.facing,1.)
      if previous.is_finite(): assert(previous.distance_to(crown)<3.8/hz,"Salto de cabeza %d a %d Hz"%[id,hz])
      previous=crown
      peak=maxf(peak,m.swivel.yaw)
     else:
      peak=maxf(peak,m.swivel.yaw)
      var center:=check_profile(rig,m,id)
      # La nuca puede estar bien anclada y aun así el hocico caer al pecho.
      var eye:Vector2=rig.ratero_skin.eye if id==T.THIEF else rig.homunculus_skin.eye
      if rig.turn_view!=null:
       var art:=rig.turn_art
       cell=art.views.find(rig.turn_view)
       eye=art.eye
       # Una vuelta continua debe recorrer los intervalos entre dibujos,
       # incluso si se invierte el sentido de lectura de la lámina.
       var phase:=art.phase
       # A 30 Hz sólo hay seis fotogramas para los dos perfiles y el frente.
       var interval:=INF
       for k:int in range(1,art.KEYS.size()):
        interval=minf(interval,art.KEYS[k-1]-art.KEYS[k])
       var max_step:=2./(duration*hz*interval)
       if last_phase>0.: assert(absf(phase-last_phase)<=max_step+.0001,"Cambio de vista brusco %d a %d Hz"%[id,hz])
       last_phase=phase
       check_mesh(rig,m,id)
       if cell==art.views.size()-1:
        # El dibujo frontal debe conservar su orientación en pantalla.
        var row:=rig.turn_view.posed
        assert((row[1].x-row[0].x)*m.facing>0.)
      eye.x*=m.facing
      if last_eye.is_finite(): assert(eye.distance_to(last_eye)<1.36/(duration*hz),"Salto de mirada %d a %d Hz"%[id,hz])
      last_eye=eye
      if not is_finite(eye_height): eye_height=eye.y
      assert(absf(eye.y-eye_height)<.065,"Cabeceo durante el giro %d a %d Hz"%[id,hz])
      center.x*=m.facing
      if previous.is_finite(): assert(previous.distance_to(center)<1.73/(duration*hz),"Salto en %d a %d Hz"%[id,hz])
      previous=center
     if frames.back()!=cell: frames.append(cell)
    assert(m.facing==side and m.pivot==0.)
    if id not in [T.RODENT,T.WOLF,T.ELDER_WOLF]:
     assert(peak>.95 and m.swivel.yaw==0.)
     if id in [T.WATCHMAN,T.SENTINEL]: continue
    if id in [T.HOMUNCULUS,T.THIEF]:
     var expected:=[-1,0,1,2,3,2,1,0,-1] if hz>=60 else [-1,0,1,3,1,0,-1]
     assert(frames==expected,"Giro %d %s"%[id,frames])
     continue
    assert(frames.has(2) and frames.back()==-1,"Sin frontal %d a %d Hz"%[id,hz])
    if hz>=60: assert(frames==[-1,0,1,2,1,0,-1],"Giro %d %s"%[id,frames])
   for move:int in [T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]:
    for side:float in [-1.,1.]:
     for phase:float in [.05,.35,Game.CLAW_START+.01,Game.CLAW_END+.01]:
      check_cross(game,id,move,side,phase,hz)
      crossings+=1
  for move:int in [T.PRIMARY[T.JAILER],T.SECONDARY[T.JAILER]]+T.EXTRA[T.JAILER]:
   for side:float in [-1.,1.]:
    for phase:float in [.05,.35,Game.CLAW_START+.01,Game.CLAW_END+.01]:
     check_cross(game,T.JAILER,move,side,phase,hz)
     crossings+=1
  print("PASS ",crossings," cruces en preparación, contacto y recuperación a ",hz," Hz")
  print("PASS Giros de las siete criaturas en ambos sentidos a ",hz," Hz")
 game.free()
 quit()

# Cada triángulo debe conservar el sentido y un área positiva. Si se
# pliega, la textura puede desaparecer aunque la mirada no salte.
func check_mesh(rig:Rig,m:Motion,id:int)->void:
 var mesh:=rig.turn_view
 var art:=rig.turn_art
 var sign_x:=m.facing if mesh==art.views[-1] else 1.
 for j:int in range(0,mesh.indices.size(),3):
  var a:=mesh.posed[mesh.indices[j]]
  var b:=mesh.posed[mesh.indices[j+1]]
  var c:=mesh.posed[mesh.indices[j+2]]
  assert((b-a).cross(c-a)*sign_x>.0001,"Pliegue %d fase %.3f en %d"%[id,art.phase,j])

func check_resume(e:Dictionary,id:int)->void:
 var m:=Motion.new()
 m.present(e,id,0.)
 e.read.face(e,id,-1.)
 e.read.pivot_left*=.6
 m.present(e,id,.3)
 assert(m.facing==1. and m.pivot>.8)
 e.read.pivot_left=0.
 e.side=1.
 e.erase("_flow")

func check_profile(rig:Rig,m:Motion,id:int)->Vector2:
 var center:Vector2
 if id==T.THIEF:
  var thief:=rig.ratero_skin
  # El perfil articulado sigue listo para retomar la pose al salir.
  assert(thief.vertices.size()==thief.ends[-1])
  for part:int in [17,18,20,23]:
   check_piece(thief,thief.ends[part],thief.ends[part+1],6.,thief.U)
  assert(absf(thief.hand.distance_to(thief.knife_elbow)-thief.FOREARM)<.00001)
  center=thief.hood
  if m.swivel.yaw>.98:
   assert(absf(thief.gaze.angle_to(Vector2(.009,.004)))<.13)
   assert(thief.free_wrist.distance_to(thief.hand)<.082)
   assert(absf(thief.hand.x)<.018 and absf(thief.tip.x)<.026)
   assert(absf(thief.knees[0].x+thief.knees[1].x)<.02)
 else:
  var beast:=rig.homunculus_skin
  # El hombro lejano se dibuja detrás del perfil al separar los codos.
  assert(beast.pieces.size()==31)
  for part:int in [14,19,20]:
   check_piece(beast,beast.pieces[part].start,beast.pieces[part].end,36.,beast.SKULL_SCALE)
  assert(is_equal_approx(beast.nape.distance_to(beast.neck_base),beast.NECK_LENGTH))
  assert(beast.neck_base.distance_to(beast.chest)<.066)
  center=beast.nape
  if m.swivel.yaw>.98:
   assert(absf(rig.head_pose.get_rotation())<.13)
   # Muñecas y rodillas deben rodear el eje sin intercambiar alturas.
   for pair:Vector2i in [Vector2i(1,23),Vector2i(8,11)]:
    var a:=beast.vertices[beast.pieces[pair.x].start]
    var b:=beast.vertices[beast.pieces[pair.y].start]
    assert(a.x*b.x<0. and absf(a.y-b.y)<.085)
 return center

func check_piece(skin:RefCounted,first:int,end:int,channel:float,unit:float)->void:
 assert(skin.faces.has(first))
 var axis:Vector2=skin.src[first+1]-skin.src[first]
 var angle:=axis.angle_to(skin.vertices[first+1]-skin.vertices[first])
 for i:int in range(first,end):
  var uv:Vector2=skin.src[i]/skin.ART.get_size()+Vector2(channel,0.)
  assert(skin.uv[i].is_equal_approx(uv))
  assert(skin.vertices[i].is_finite())
  var offset:Vector2=skin.src[i]-skin.src[first]
  var expected:Vector2=skin.vertices[first]+offset.rotated(angle)*unit
  assert(expected.distance_to(skin.vertices[i])<.00001)

func check_cross(game:Game,id:int,move:int,side:float,phase:float,hz:int)->void:
 game.foes.clear()
 game.add_creature(id,game.tile,-13.)
 var e:Dictionary=game.foes[0]
 e.arrival=0.
 e.side=side
 e.read.side=side
 game.x=e.x+side*1.55
 T.begin(e,id,move,game.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 e.bait=0.
 var m:=Motion.new()
 var dt:=1./hz
 m.present(e,id,0.)
 var crossed:=false
 var start:=-1
 for tick:int in range(1,5*hz):
  crossed=crossed or e.clock>=phase
  game.x=e.x+side*(-1.55 if crossed else 1.55)
  game.timers.inv=5.
  var locked:bool=e.clock>0. and e.clock<Game.CLAW_END
  game.update_enemy(e,dt)
  m.present(e,id,tick*dt)
  if locked: assert(e.side==side and m.facing==side)
  if id==T.HOMUNCULUS and m.facing!=side and m.pivot<.1 and e.clock>=Game.CLAW_END:
   assert(m.articulation.is_equal_approx(Motion.Homunculus.GUARD) and m.stroke.is_zero_approx(),"Repite el golpe %d al girar"%move)
  if m.pivot>0.:
   assert(e.clock<=0. or e.clock>=Game.CLAW_END)
   if start<0: start=tick
   if id in [T.HOMUNCULUS,T.THIEF] and (m.swivel.yaw>.96 or (phase==.35 and move==T.PRIMARY[id])):
    var stage:Stage=game.get_node("Stage")
    var rig:=stage.posed_rival(id,m)
    check_profile(rig,m,id)
    if m.swivel.yaw>.96: assert(rig.turn_view!=null,"Falta vista de giro tras el golpe %d"%move)
    if rig.turn_view!=null: check_mesh(rig,m,id)
  elif start>=0 and m.facing==-side:
   var elapsed:float=(tick-start+1)*dt
   assert(elapsed+.0001>=T.TURN_SECONDS[id] and elapsed<=T.Read.turn_duration(id)+dt+.001)
   return
 assert(false,"Giro sin completar %d, golpe %d, fase %.2f a %d Hz"%[id,move,phase,hz])

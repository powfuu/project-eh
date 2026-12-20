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
  if i<47 or state in [State.IDLE,State.WALK]:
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
 e.erase("footfall")
 motion.arriving(e,id,t)
 for direction:int in [1,-1,0]:
  for i:int in range(hz):
   Game.Gait.advance(e,id,direction*speed*dt,speed,height,dt)
   t+=dt
   motion.present(e,id,t)
   assert(motion.body.is_finite() and motion.detail.is_finite())
   assert(motion.weight>=0. and motion.weight<=1.)
  if direction!=0: assert(motion.state==State.WALK and motion.weight==1.)
  else: assert(motion.state==State.IDLE and motion.weight==0.)
 assert(e.has("footfall")==(id not in Game.Gait.GLIDE))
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

func run()->void:
 var g:Game=load("res://scenes/Vigilia.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.test_mode=true
 var stage:Stage=g.get_node("Stage")
 assert(Motion.BODY.size()==Game.CREATURES.size())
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
  var kit:Array=[T.PRIMARY[id],T.SECONDARY[id]]+T.EXTRA[id]
  for move:int in kit:
   check_clip(id,State.ATTACK,move)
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
    if i==Motion.FRAMES-1: assert(motion.drawing==Motion.Cel.REST)
    var area:=0.
    for part:Rig in stage.rival_parts(id,motion.drawing):
     part.pose(motion,flow)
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
   check_links(foe,id,hz)
   check_pivot(foe,id,hz)
 assert(steps.size()==24 and gestures.size()==24)
 print("Mayor variación de tamaño aparente %.2f%% en %s"%[100.*largest_change,worst])
 assert(largest_change<.08,worst)
 print("PASS 24 marchas y gestos, transición y pausa a 30, 60 y 120 Hz")
 assert(moves.size()==T.Move.size())
 print("PASS 48 poses, %d rivales, %d ataques y %d combinaciones"%[Game.CREATURES.size(),moves.size(),variants])
 g.free()
 quit()

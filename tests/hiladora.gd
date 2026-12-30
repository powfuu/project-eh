extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Spinner=preload("res://scripts/spinner_skin.gd")
const T=Game.Tactics
const CUTS:=[T.Move.THRUST,T.Move.LOW,T.Move.SWEEP,T.Move.LOW,T.Move.REAP]

var knee_seams:Array[Vector2i]=[]

func _init()->void:
 var atlas:Texture2D=Stage.BESTIARY[Stage.extra_index(T.SPINNER)/12]
 var mask:=BitMap.new()
 mask.create_from_image_alpha(atlas.get_image())
 var rig:=Stage.build_rival_parts(T.SPINNER,Stage.Cel.REST,atlas,mask)[0]
 check_leg_layers(rig.guard_skin as Spinner)
 for side:float in [-1.,1.]:
  check_pose(rig,side)
  check_walk(rig,side)
 for hz:int in [30,60,120]:
  for side:float in [-1.,1.]:
   check_chain(rig,hz,side)
   check_chain(rig,hz,side,true)
 quit()

func check_leg_layers(skin:Spinner)->void:
 # El paño frontal es la pieza 10. Ni la tibia (4) ni el pie (5)
 # pueden quedar debajo al cruzar el vestido.
 var last_cloth:=-1
 var first_shin:=skin.faces.size()
 for i:int in range(0,skin.faces.size(),3):
  var vertex:int=skin.faces[i]
  if vertex>=skin.ends[10] and vertex<skin.ends[11]: last_cloth=i
  if vertex>=skin.ends[4] and vertex<skin.ends[6]: first_shin=mini(i,first_shin)
 assert(last_cloth>=0 and last_cloth<first_shin and first_shin<skin.faces.size())
 # Localizar los puntos del contorno comunes a ambos recortes de cada rodilla.
 for leg:int in 2:
  var start:=leg*3
  var count:=knee_seams.size()
  for a:int in range(skin.ends[start],skin.ends[start+1]):
   if skin.knee_bind[a].z!=1.: continue
   for b:int in range(skin.ends[start+1],skin.ends[start+2]):
    if skin.knee_bind[a]==skin.knee_bind[b]: knee_seams.append(Vector2i(a,b))
  assert(knee_seams.size()-count>=4)

func check_walk(rig:Stage.RivalRig,side:float)->void:
 var skin:=rig.guard_skin as Spinner
 var game:=Game.new()
 game.test_mode=true
 var speed:float=T.TEMPO[T.SPINNER].x
 var dt:=1./60.
 for space:float in [1.,6.,-2.]:
  var motion:=Stage.RivalMotion.new()
  game.foes.clear()
  game.add_creature(T.SPINNER,0,-13.,Vector2(-24.,-2.))
  var foe:Dictionary=game.foes[0]
  foe.arrival=0.
  foe.side=side
  foe.read.side=side
  var knees:=[Vector2.ZERO,Vector2.ZERO]
  for tick:int in 180:
   var dx:=Game.Gait.travel(foe,T.SPINNER,space if tick<143 else 0.,speed,T.pursuit_speed(T.SPINNER),dt)
   foe.x+=dx
   Game.Gait.advance(foe,T.SPINNER,dx*side,speed,Game.ENEMY_HEIGHT[foe.kind],dt)
   motion.present(foe,T.SPINNER,tick*dt)
   rig.pose(motion)
   check_limbs(skin)
   for i:int in 2:
    var knee:Vector2=skin.thighs[i]*Spinner.KNEES[i]
    if tick>0: assert(knee.distance_to(knees[i])<(3.6 if space>1. else 2.5)*dt)
    knees[i]=knee
 game.free()

func check_limbs(skin:Spinner)->void:
 for pair:Vector2i in knee_seams:
  assert(skin.vertices[pair.x].distance_to(skin.vertices[pair.y])<.00001)
 for i:int in range(skin.ends[8],skin.ends[11]):
  assert(skin.vertices[i].y<=0.)
 # La unión puede cerrarse y aun así invertir un triángulo al flexionar.
 # Comprobar las piernas y los tres paños por separado de los brazos.
 for face:int in range(0,skin.faces.size(),3):
  var a:int=skin.faces[face]
  if a>=skin.ends[11] or (a>=skin.ends[6] and a<skin.ends[8]): continue
  var b:int=skin.faces[face+1]
  var c:int=skin.faces[face+2]
  var area:float=(skin.vertices[b]-skin.vertices[a]).cross(skin.vertices[c]-skin.vertices[a])
  var rest:float=(skin.src[b]-skin.src[a]).cross(skin.src[c]-skin.src[a])*skin.unit*skin.unit
  var ratio:=area/rest
  if a<skin.ends[6]: assert(ratio>.1)
  else: assert(ratio>.35 and ratio<1.35)
 for i:int in 2:
  var shoulder:Vector2=skin.arms[i]*Spinner.SHOULDERS[i]
  var elbow:Vector2=skin.arms[i]*Spinner.ELBOWS[i]
  var wrist:Vector2=skin.forearms[i]*Spinner.CUFFS[i]
  assert(elbow.distance_to(skin.forearms[i]*Spinner.ELBOWS[i])<.0001)
  assert(wrist.distance_to(skin.scythe_pose*Spinner.CUFFS[i])<.0001)
  assert(shoulder.distance_to(elbow)<.165 and elbow.distance_to(wrist)<.183)
  var knee:Vector2=skin.thighs[i]*Spinner.KNEES[i]
  var ankle:Vector2=skin.shins[i]*Spinner.ANKLES[i]
  assert(knee.distance_to(skin.shins[i]*Spinner.KNEES[i])<.0001)
  assert(ankle.distance_to(skin.boots[i]*Spinner.ANKLES[i])<.0001)
  assert(absf(knee.distance_to(skin.thighs[i]*Spinner.HIPS[i])-.301)<.005)
  assert(absf(knee.distance_to(ankle)-.277)<.005)

func check_pose(rig:Stage.RivalRig,side:float)->void:
 var skin:=rig.guard_skin as Spinner
 var motion:=Stage.RivalMotion.new()
 var game:=Game.new()
 game.test_mode=true
 game.add_creature(T.SPINNER,0,-13.,Vector2(-24.,-2.))
 var foe:Dictionary=game.foes[0]
 foe.arrival=0.
 foe.side=side
 foe.read.side=side
 game.x=foe.x+side*Game.creature_gap(foe)
 var height:float=Game.ENEMY_HEIGHT[foe.kind]
 for tick:int in 120:
  motion.solve(foe,T.SPINNER,tick/60.)
  rig.pose(motion)
  assert(skin.tip.x*height<Game.creature_gap(foe))
  # El vientre curvo de la hoja sobresale más que la punta en guardia.
  for point:Vector2 in [Vector2(604,185),Vector2(579,119),Vector2(550,85)]:
   var edge:Vector2=skin.scythe_pose*(Spinner.CELL+point)
   assert(edge.x*height<Game.creature_gap(foe)-.23)
  check_limbs(skin)
 var back_leads:=false
 var front_leads:=false
 foe.motion=1.
 for tick:int in 60:
  foe.stride=TAU*tick/60.
  motion.solve(foe,T.SPINNER,tick/60.)
  rig.pose(motion)
  check_limbs(skin)
  var back:Vector2=skin.boots[0]*Spinner.ANKLES[0]
  var front:Vector2=skin.boots[1]*Spinner.ANKLES[1]
  back_leads=back_leads or back.x>front.x+.15
  front_leads=front_leads or front.x>back.x+.15
 assert(back_leads and front_leads)
 foe.motion=0.
 foe.stride=0.
 for move:int in [T.PRIMARY[T.SPINNER],T.SECONDARY[T.SPINNER]]+T.EXTRA[T.SPINNER]:
  T.begin(foe,T.SPINNER,move,game.x,Game.creature_gap(foe))
  foe.bait=0.
  var low:float=-INF
  for tick:int in 97:
   foe.clock=Game.CLAW_START*tick/48. if tick<=48 else lerpf(Game.CLAW_START,1.16,(tick-48.)/48.)
   motion.solve(foe,T.SPINNER,tick/60.)
   rig.pose(motion)
   check_limbs(skin)
   if tick==48 and move!=T.Move.SIGIL:
    assert(absf(skin.tip.x*height-T.span(move,T.SPINNER))<.001)
   if tick>=48: low=maxf(low,skin.tip.y)
  assert(low<=.001)
  if move in [T.Move.THRUST,T.Move.LOW,T.Move.REAP]: assert(low>-.014)
 game.free()

func check_chain(rig:Stage.RivalRig,hz:int,side:float,withdraw:bool=false)->void:
 var skin:=rig.guard_skin as Spinner
 var motion:=Stage.RivalMotion.new()
 var game:=Game.new()
 game.test_mode=true
 game.tile=0
 game.add_creature(T.SPINNER,0,-13.,Vector2(-24.,-2.))
 var foe:Dictionary=game.foes[0]
 foe.arrival=0.
 foe.side=side
 foe.read.side=side
 game.x=foe.x+side*6.
 game.life=999
 game.max_life=999
 var count:=0
 var peak_speed:=0.
 var approach_speed:=0.
 var steps_per_second:=0.
 var retreat_frame:=-1
 var tip:=Vector2.ZERO
 var hip:=Vector2.ZERO
 var knee:=Vector2.ZERO
 for frame:int in range(4*hz):
  if withdraw and retreat_frame<0 and foe.step==3 and foe.clock>=Game.CLAW_END:
   game.x=foe.x+side*5.
   retreat_frame=frame
  var stride:float=foe.stride
  game.update_enemy(foe,1./hz)
  if foe.step==0:
   approach_speed=absf(foe.velocity)
   peak_speed=maxf(peak_speed,approach_speed)
   steps_per_second=absf(angle_difference(stride,foe.stride))*hz/PI
   assert(steps_per_second<3.4)
  elif count==0:
   # Debe haber frenado antes de que el impulso del arma tome el relevo.
   assert(peak_speed>3.5 and peak_speed<=T.pursuit_speed(T.SPINNER))
   assert(approach_speed>1.5 and approach_speed<2.1)
   assert(steps_per_second>1.6 and steps_per_second<2.2)
  motion.present(foe,T.SPINNER,float(frame)/hz)
  rig.pose(motion)
  check_limbs(skin)
  var current:Vector2=skin.thighs[0]*Spinner.HIPS[0]
  var front:Vector2=skin.thighs[1]*Spinner.KNEES[1]
  # El último apoyo de la marcha se conserva al entrar en la carga.
  if count==0 and foe.step==1: assert(knee.distance_to(front)*hz<3.)
  knee=front
  # Velocidades locales en alturas por segundo, independientes de los Hz.
  if frame>0 and foe.step>0:
   assert(hip.distance_to(current)*hz<4.)
   assert(tip.distance_to(skin.tip)*hz<16.)
  hip=current
  tip=skin.tip
  if retreat_frame>=0 and frame-retreat_frame>=.32*hz:
   assert(count==3 and foe.clock==0. and motion.spinner_chain==0)
   assert(skin.tip.y>-.45)
   break
  if count==CUTS.size() and foe.clock==0.: break
  if foe.step==count: continue
  assert(foe.move==CUTS[count])
  assert(is_equal_approx(foe.wind,.36 if count==0 else (.18 if count==4 else .144)))
  assert(is_equal_approx(foe.wind,6.*foe.active))
  assert(is_equal_approx(foe.wind,2.*foe.recovery))
  count+=1
 assert(game.life<999)
 assert(count==3 and retreat_frame>=0 if withdraw else count==5)
 game.free()

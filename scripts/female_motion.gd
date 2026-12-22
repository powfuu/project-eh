extends RefCounted

# Rig space is measured from the ground, with the player facing right.
# Limbs and weapons share a rigid chest frame, independent of clothing width.
const Game=preload("res://scripts/game.gd")
const Lineage=preload("res://scripts/female_lineage.gd")
const Weapon=preload("res://scripts/origin_weapon.gd")
const HEIGHT:=1790.
const TROT_SCALE:=HEIGHT/822.
const PELVIS:=Vector2(448,882)
const SHOULDER:=Vector2(353,408)
const ELBOW:=Vector2(317,641)
const FIST:=Vector2(358,950)
const OPEN:=Vector2(360,957)
# Changes to the front and back ankle in flight (forward, lift), by weapon.
# The body folds around short attacks and counterbalances the long blades.
const AIR_FEET:=[
 Vector4(-72,93,-75,24),Vector4(-96,85,54,94),Vector4(-139,74,37,122),
 Vector4(-39,124,-105,-40),Vector4(-64,67,-52,65),Vector4(-119,120,53,-97),
 Vector4(-85,26,89,-95),Vector4(-137,109,-62,-41),Vector4(-54,67,-61,56),
 Vector4(-97,103,-35,115),Vector4(-176,-98,140,-106),Vector4(-93,45,11,89)]

# Crown displacement in Eva_Idle_24_12fps, measured from the first cel.
const EVA_LIFT:=[0,0,0,1,2,3,5,6,7,8,9,9,9,8,7,7,6,5,4,3,2,1,1,0]
# Eva_Trote_24_1, near leg first. Track sole clearance independently
# from ankle rotation so the toe remains planted through push-off.
const EVA_STEP_X:=[119,86,51,14,-23,-60,-94,-128,-159,-185,-202,-207,-196,-176,-145,-108,-62,-6,45,83,119,148,165,151]
const EVA_SOLE_LIFT:=[0,0,0,0,0,0,0,0,0,0,1,12,39,58,71,77,68,54,38,28,21,17,14,12]
const EVA_FOOT_PITCH:=[-.04,0.,0.,0.,0.,0.,.03,.12,.28,.49,.72,.99,1.15,1.2,1.16,1.04,.91,.76,.62,.48,.31,.16,.02,-.06]
const EVA_DROP:=[1,6,13,21,28,30,27,20,12,5,1,0,2,6,13,21,28,29,26,19,11,4,0,-1]
# Near shoulder and fist centres in the 512 x 864 Eva_Trote cells.
const EVA_SHOULDER_X:=[242,244,245,246,247,247,248,249,251,253,255,257,258,258,258,257,254,251,248,245,243,242,241,241]
const EVA_FIST_X:=[227,224,227,236,251,271,295,319,342,362,377,387,391,391,385,376,362,345,326,306,286,266,249,236]
const EVA_ARM_Y:=[201,202,203,204,204,202,197,189,180,168,156,147,142,140,143,150,157,166,175,183,190,194,197,200]
# Eva_Run_Anime, relative to the hips, starting at heel strike.
const EVA_RUN_X := [362,39,-348,-587,-458,-241,-64,340]
const EVA_RUN_CLEARANCE := [0,0,5,157,285,230,221,204]
const EVA_RUN_PITCH := [-.24,.04,1.08,1.19,1.27,1.17,1.01,.31]
const EVA_RUN_DROP := [0,55,9,-38]
# Angles relative to the leaning torso, starting with the arm behind.
const EVA_RUN_UPPER := [.67,.94,.87,.48,-.04,-.58,-.91,-.36]
const EVA_RUN_FORE := [-.02,-.19,-.37,-.78,-1.58,-1.98,-1.89,-.97]

# The same foot lands at phase zero in both references. Sample continuously,
# including the wrap from the last cell back to the first.
static func sample(track:Array,cycle:float)->float:
 var count:int=track.size()
 var cel:float=fposmod(cycle,1.)*count
 var i:int=floori(cel)%count
 return cubic_interpolate(track[i],track[(i+1)%count],track[(i+count-1)%count],track[(i+2)%count],cel-floorf(cel))

var hip:Vector2
var pitch:float
var head:float
var torso:Transform2D
var roll:Transform2D
var weapon:=Weapon.new()
var ankles:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var knees:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var sockets:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
var foot_angles:Array[float]=[0.,0.]
var upper:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var lower:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var fists:Array[bool]=[false,false]
var drive:float
var run:float
var cycle:float
var tuck:float
var dodge:float
var air:float
var jump:float
var land:float
var brace:float
var pain:float
var sit:float
var lift:float
var sip:float
var sway:float
var rest:float
var inhale:float
var wound:float
var travel_legs:bool
var stride_scale:float
var last_cycle:float=0.
var last_drive:float=0.

func advance(g:Game,dt:float)->void:
 if not g.world_running() or g.remaining("freeze")>0.: return
 if g.gait>0.:
  last_cycle=g.stride
  last_drive=g.gait
 else:
  last_drive=move_toward(last_drive,0.,dt*9.)

func solve(g:Game,look:Array,live:bool,preview:float,travel:bool,seat:float,breath:Vector2,time:float,sole:Array,show_weapon:bool=false)->void:
 travel_legs=travel
 stride_scale=HEIGHT/(2.45*look[13]/175.)
 sit=seat
 var inspecting:bool=preview>=0.
 cycle=preview if inspecting else (g.stride if g.gait>0. else last_cycle)
 run=g.run_blend if live else 0.
 drive=smoothstep(0.,1.,maxf(g.gait,last_drive)) if live else float(inspecting)
 var flying:bool=live and not g.grounded
 dodge=g.roll_progress() if live and g.remaining("dash")>0. else 0.
 tuck=smoothstep(.01,.235,dodge)*(1.-smoothstep(.735,1.,dodge))
 var fall:float=clampf(-g.vy/11.1,0.,1.)
 jump=(.5*clampf(g.air_time/.43,0.,1.) if g.vy>=0 else .5+.5*fall) if flying else 0.
 air=smoothstep(0.,.135,g.air_time)*(1.-smoothstep(.77,1.,jump)) if flying else 0.
 var landing:float=1.-clampf(g.remaining("land")/.18,0.,1.) if live and not flying else 1.
 land=sin(PI*landing)
 var recoil:float=1.-g.remaining("flinch")/.32 if live else 1.
 pain=smoothstep(0.,.17,recoil)*(1.-smoothstep(.23,1.,recoil))
 sip=1.-g.remaining("heal")/.94 if live and g.remaining("heal")>0. else 0.
 lift=smoothstep(.15,.43,sip)*(1.-smoothstep(.63,.86,sip))
 weapon.prepare(g,look[Game.INITIAL_WEAPON_INDEX],live,time,show_weapon)
 brace=maxf(weapon.guard,weapon.load_weight+weapon.follow)
 drive*=1.-maxf(maxf(tuck,brace),maxf(pain,sit))
 var step:float=drive*(1.-air)
 rest=(1.-drive)*(1.-maxf(maxf(air,tuck),maxf(brace,pain)))
 sway=breath.x*rest
 inhale=sample(EVA_LIFT,time*.5)*HEIGHT/839.*rest
 wound=0.
 var pant:float=0.
 if live and g.mfu_wounded() and not flying:
  var severity:float=1.-float(g.life)*4./g.max_life
  wound=(.78+.22*severity)*(1.-sit)*(1.-lift)*(1.-land)*(1.-maxf(maxf(tuck,pain),brace))
  pant=sample(EVA_LIFT,time)/9.
  inhale=lerpf(inhale,48.*pant*rest,wound)
 var bob:float=lerpf(sample(EVA_DROP,cycle)*TROT_SCALE-14.,sample(EVA_RUN_DROP,cycle*2.),run)
 hip=Vector2(5.*sway,(-963. if travel else -935.)+step*bob)
 pitch=.012*sway+lerpf(.105+.016*sin(cycle*TAU*2.),.46+.035*sin(cycle*TAU*2.),run)*step
 # A bent lead knee, trailing heel and a late extension before contact.
 var apex:float=sin(PI*jump)
 hip.y+=air*(37.+46.*apex)+land*104.+pain*68.
 pitch+=air*(.19+.15*apex+.1*drive-.15*fall)+.18*land-.35*pain-.1*lift
 hip.x+=-92.*pain+weapon.shift.x
 hip.y+=weapon.shift.y
 pitch+=weapon.tilt
 var slump:float=wound*(1.-.7*drive)
 pitch+=slump*(.35-.14*pant)
 hip+=Vector2(-42.,70.-28.*pant)*slump
 if weapon.aerial:
  if weapon.shoot:
   pitch-=.18*air*brace
  else:
   pitch+=air*(.2*weapon.follow-.09*weapon.load_weight)
   hip.y+=land*(41. if weapon.power else 17.)*weapon.follow
 # A low, forward stance at rest. Yield to weapon reach and Eva's step.
 if look[26]==Lineage.GOBLIN:
  var crouch:=rest*(1.-sit)*(1.-lift)*(1.-weapon.weight*.55)
  hip+=Vector2(-57.,82.)*crouch
  pitch+=.155*crouch
 hip=hip.lerp(Vector2(0,-183),sit)
 pitch+=.19*sit
 # Fold before the shoulder bears weight. Release the lead foot after a
 # full turn, keeping the centre of rotation inside the tucked silhouette.
 var turn:float=roll_turn(dodge)
 var pivot:=Vector2(54,-491)
 var center:Vector2=pivot.lerp(Vector2(0,-483.-39.*sin(PI*turn)),tuck)
 roll=Transform2D(TAU*turn,center)*Transform2D(0.,-pivot)
 hip=hip.lerp(Vector2(-207,-462),tuck)
 pitch=lerpf(pitch,1.22,tuck)
 head=-.68*pitch+.04*step-.035*air+.13*land-.16*lift+.10*pain
 head+=slump*(.24-.07*pant)
 if weapon.aerial: head+=brace*(.42*weapon.aim if weapon.shoot else .16*air)
 head=lerpf(head,.61,tuck)
 torso=Transform2D(pitch,hip+Vector2(0,-inhale))*Transform2D(0.,-PELVIS)
 weapon.pose(g,pitch,step,cycle,air)
 for i:int in range(2):
  var phase:float=cycle+(.5 if i==0 else 0.)
  solve_leg(i,phase,sole)
  solve_arm(i,phase,g.soul_reach() if live and i==1 else 0.)
 if tuck>0.: ground_roll(sole)

static func roll_turn(t:float)->float:
 return smoothstep(.14,.86,t)

func ground_roll(sole:Array)->void:
 # The ground passes under heel, shoulder, back and heel again. Use
 # the same transformed landmarks as the renderer, including boot pitch.
 var bottom:float=(roll*hip).y+124.
 var neck:Vector2=torso*Vector2(424,326)
 var skull:Vector2=neck+Vector2(-13,-163).rotated(pitch+head)
 bottom=maxf(bottom,(roll*skull).y+146.)
 bottom=maxf(bottom,(roll*(torso*SHOULDER)).y+103.)
 for i:int in range(2):
  bottom=maxf(bottom,(roll*knees[i]).y+71.)
  var boot:float=(roll*ankles[i]).y+depth(roll.get_rotation()+foot_angles[i],sole)
  bottom=maxf(bottom,boot)
 roll.origin.y-=bottom

static func depth(angle:float,sole:Array)->float:
 var normal:=Vector2(sin(angle),cos(angle))
 var result:float=0.
 for point:Vector2 in sole: result=maxf(result,point.dot(normal))
 return result

func solve_leg(i:int,phase:float,sole:Array)->void:
 var side:float=1. if i==1 else -1.
 # During stance the ankle moves opposite the world by the distance
 # travelled. Blend back to Eva's free swing after push-off.
 var t:float=fposmod(phase,1.)
 var trot:float=sample(EVA_STEP_X,phase)*TROT_SCALE
 var sprint:float=sample(EVA_RUN_X,phase)
 var contact:float=t-1. if t>.7 else t
 var pin_heel:float=smoothstep(-.102,0.,contact)
 trot=lerpf(trot,(.158-contact)*Game.CYCLE*stride_scale,pin_heel*(1.-smoothstep(.306,.46,contact)))
 sprint=lerpf(sprint,(.139-contact)*Game.RUN_CYCLE*stride_scale,pin_heel*(1.-smoothstep(.173,.316,contact)))
 var stride:float=lerpf(trot,sprint,run)
 var clearance:float=maxf(0.,lerpf(sample(EVA_SOLE_LIFT,phase)*TROT_SCALE,sample(EVA_RUN_CLEARANCE,phase),run))
 var pitch_foot:float=lerpf(sample(EVA_FOOT_PITCH,phase),sample(EVA_RUN_PITCH,phase),run)
 var plant:float=side*(88.+weapon.spread+land*75.+pain*56.)-20.
 var x:float=lerpf(plant,stride,drive)
 var angle:float=lerpf((.32*weapon.follow if i==0 else .0),pitch_foot,drive)
 var height:float=clearance*drive
 if air>0.:
  var fold:float=1.-smoothstep(.54,.98,jump)
  var knee_drive:float=sin(PI*smoothstep(.0,.9,jump))
  x=lerpf(x,165.+107.*knee_drive if i==1 else -170.-252.*fold,air)
  height=lerpf(height,fold*(117.+237.*knee_drive if i==1 else 253.+61.*knee_drive),air)
  angle=lerpf(angle,.08+.47*fold if i==1 else .27+.84*fold,air)
  if weapon.aerial:
   var stance:Vector4=AIR_FEET[weapon.id]
   var kick:Vector2=Vector2(stance.x,stance.y) if i else Vector2(stance.z,stance.w)
   var tension:float=air*(.48*weapon.load_weight+weapon.follow)
   x+=kick.x*tension
   height=maxf(0.,height+kick.y*tension)
   angle+=tension*(.27 if i else -.22)
 var foot:=Vector2(x,-depth(angle,sole)-height)
 var spread:float=lerpf(45.,15.,drive)
 var start:Vector2=hip+Vector2(side*spread,0.)
 foot=foot.lerp(hip+Vector2(123.+side*83.,295.-side*39.),tuck)
 angle=lerpf(angle,.68+side*.18,tuck)
 foot=foot.lerp(Vector2(516.+side*88.,-depth(0,sole)),sit)
 angle=lerpf(angle,0.,sit)
 var axis:Vector2=foot-start
 var bone:float=405. if travel_legs else 391.
 # Ease into extension to prevent the knee locking for one frame.
 var flex2:float=bone*bone-axis.length_squared()*.25
 var flex:float=sqrt(.5*(flex2+sqrt(flex2*flex2+38000000.)))
 sockets[i]=start
 knees[i]=start.lerp(foot,.5)+Vector2(axis.y,-axis.x).normalized()*flex
 ankles[i]=foot
 foot_angles[i]=angle

func solve_arm(i:int,phase:float,reach:float=0.)->void:
 var near:bool=i==1
 var side:float=1. if near else -1.
 var socket:=Vector2(420.,411.) if near else Vector2(482.,404.)
 var shoulder:float=sample(EVA_SHOULDER_X,phase)
 socket.x+=(shoulder-249.)*TROT_SCALE*drive
 var relaxed:=Vector2(-32.,495.) if near else Vector2(38.,490.)
 var walk:=Vector2(sample(EVA_FIST_X,phase)-shoulder,sample(EVA_ARM_Y,phase)).rotated(-.105)*TROT_SCALE
 var sprint:=Vector2(-36,233).rotated(sample(EVA_RUN_UPPER,phase))+Vector2(39,277).rotated(sample(EVA_RUN_FORE,phase))
 var aim:Vector2=relaxed.lerp(walk.lerp(sprint,run),drive)
 if near and wound>0.:
  aim=aim.lerp(Vector2(102.,302.),minf(1.,wound*1.3)*(1.-.65*drive))
 if air>0.:
  var extend:float=smoothstep(.31,.9,jump)
  var leap:Vector2=Vector2(-263,282).lerp(Vector2(-317,365),extend) if near else Vector2(366,-97).lerp(Vector2(387,198),extend)
  aim=aim.lerp(leap,air)
 aim=aim.lerp(Vector2(-138,438) if near else Vector2(354,288),land*.75)
 aim=aim.lerp(Vector2(-291,354) if near else Vector2(265,286),pain)
 aim=aim.lerp(Vector2(306,333),sit)
 aim=aim.lerp(Vector2(137.+side*62.,-163.+side*55.),tuck)
 if reach>0. and weapon.weight==0. and lift+pain+sit+tuck==0.:
  aim=aim.lerp(Vector2(493,64),reach)
 var target:Vector2=socket+aim
 if weapon.weight>0.:
  var goal:Vector2=weapon.hand(i)
  target=target.lerp(goal,weapon.weight)
 if near and lift>0.:
  target=target.lerp(Vector2(540,221),lift)+Vector2(118,0)*sin(PI*lift)
 fists[i]=drive>.05 or air>.0 or tuck>.0 or lift>.0 or weapon.closed(i)
 if weapon.aerial and weapon.weight>.5: fists[i]=weapon.closed(i)
 var grab:Vector2=FIST if fists[i] else OPEN
 var delta:Vector2=target-socket
 var a:float=232.
 var b:float=269.
 var d:float=clampf(delta.length(),absf(a-b)+1.,a+b-1.)
 var normal:Vector2=delta.normalized()
 # Clavicle travel is only required on the last degrees of extension.
 socket+=delta-normal*d
 var along:float=(a*a+d*d-b*b)/(2.*d)
 var elbow:Vector2=socket+normal*along+Vector2(-normal.y,normal.x)*sqrt(maxf(0.,a*a-along*along))
 upper[i]=link(SHOULDER,ELBOW,socket,elbow)
 lower[i]=link(ELBOW,grab,elbow,target)

static func link(from:Vector2,to:Vector2,start:Vector2,end:Vector2)->Transform2D:
 var source:Vector2=to-from
 var delta:Vector2=end-start
 return Transform2D(delta.angle(),Vector2(delta.length()/source.length(),1.),0.,start)*Transform2D(-source.angle(),-from.rotated(-source.angle()))

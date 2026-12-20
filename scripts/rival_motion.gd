extends RefCounted

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Gait=Game.Gait
const Move=Tactics.Move
const FRAMES:=48
# Los fotogramas 23 y 32 son los dos bordes de la ventana activa.
const CONTACT:=23
const RELEASE:=32
enum State { IDLE, WALK, BRACE, FENCE, BAIT, HIT, STUN, BREAK, ATTACK, ARRIVE, DEFEAT, RECOVER, TROT, RUN, FLY }
const CYCLES:=[State.IDLE,State.WALK,State.TROT,State.RUN,State.FLY]
enum Cel { REST, CROUCH, LOAD, STRIKE, LOW, RECOIL, RETURN, READY }
# Inclinación de reposo, elasticidad de columna, arrastre de capa, altura del hombro.
# Cada terna corresponde a una página del bestiario.
const BODY:Array[Vector4]=[
 Vector4(.04,1.12,.54,.67),Vector4(.06,1.19,.88,.62),Vector4(.025,1.,.84,.71),
 Vector4(.035,1.,.55,.65),Vector4(.052,1.2,.51,.64),Vector4(.03,1.22,1.,.61),
 Vector4(.012,.83,1.,.73),Vector4(.02,.91,1.,.72),Vector4(.017,.87,1.,.7),
 Vector4(.018,.73,.32,.71),Vector4(.024,.68,.39,.69),Vector4(.02,.8,.71,.7),
 Vector4(.04,1.07,.54,.65),Vector4(.028,.71,.29,.68),Vector4(.034,1.11,.63,.66),
 Vector4(.017,.84,1.,.71),Vector4(.038,1.02,1.,.67),Vector4(.026,.85,.82,.7),
 Vector4(.026,1.02,.92,.65),Vector4(.016,1.,1.,.71),Vector4(.02,.86,.93,.73),
 Vector4(.021,.76,1.,.71),Vector4(.041,.91,.72,.67),Vector4(.018,.88,1.,.69)]
# Columna (radianes), flexión de cadera (fracción de altura), giro del brazo,
# desplazamiento de la pelvis. Orden de Tactics.Move.
const PREP:Array[Vector4]=[
 Vector4(-.1,.035,-.16,-.042),Vector4(.12,.081,-.07,-.04),Vector4(-.06,.051,-.13,-.072),
 Vector4(.08,.095,-.17,-.05),Vector4(-.15,.048,-.19,-.061),Vector4(-.17,.017,-.12,-.05),
 Vector4(-.084,-.014,-.15,-.019),Vector4(.065,.065,.09,-.048),Vector4(-.13,.074,-.15,-.05),
 Vector4(-.16,-.009,-.14,-.037),Vector4(-.14,.051,-.16,-.055),Vector4(.13,.079,-.04,-.085),
 Vector4(.15,.097,.14,-.068),Vector4(.016,.073,.06,-.073),Vector4(-.21,.012,-.19,-.046),
 Vector4(-.07,.086,-.13,-.02),Vector4(-.1,.022,-.16,-.043),Vector4(.05,.074,.08,-.034)]
const STRIKE:Array[Vector4]=[
 Vector4(.058,.024,.1,.036),Vector4(.126,.087,.19,.04),Vector4(.04,.023,-.026,.061),
 Vector4(.074,.05,.083,.05),Vector4(.108,.036,.13,.048),Vector4(.154,.092,.28,.044),
 Vector4(.063,.036,.032,.014),Vector4(.13,.083,.21,.03),Vector4(.112,.042,.16,.036),
 Vector4(.148,.082,.19,.028),Vector4(.037,.058,.075,.03),Vector4(.051,.055,-.05,.062),
 Vector4(-.102,-.012,-.24,.037),Vector4(.12,.073,.19,.042),Vector4(.148,.09,.26,.055),
 Vector4(.12,.096,.2,.018),Vector4(.032,.023,-.06,.033),Vector4(.11,.079,.18,.029)]

class Clip:
 var core:=PackedVector4Array()
 var detail:=PackedVector4Array()
 var core_slope:=PackedVector4Array()
 var detail_slope:=PackedVector4Array()

 # Una tangente común a ambos lados de cada clave. La media armónica
 # se anula en los extremos del gesto para no sobrepasar el impacto.
 static func slopes(track:PackedVector4Array,loop:bool)->PackedVector4Array:
  var result:=PackedVector4Array()
  result.resize(FRAMES)
  for i:int in range(0 if loop else 1,FRAMES if loop else FRAMES-1):
   var a:Vector4=track[i]-track[(i+FRAMES-1)%FRAMES]
   var b:Vector4=track[(i+1)%FRAMES]-track[i]
   var tangent:=Vector4.ZERO
   for channel:int in range(4):
    if a[channel]*b[channel]>0.:
     tangent[channel]=2.*a[channel]*b[channel]/(a[channel]+b[channel])
   result[i]=tangent
  return result

var clips:Dictionary[int,Clip]={}
var frame:=0.
var state:=State.IDLE
var cel:=Cel.REST
var body:=Vector4.ZERO
# Cabeza, arrastre del dobladillo, avance del pie delantero y altura de la zancada.
var detail:=Vector4.ZERO
var gait:=0.
var foot_lock:=Vector2.ZERO
var weight:=0.
var landing:=0.
var fall:=0.
var shock:=0.
var passage:=1.
var intensity:=0.
var float_height:=0.
var step:=Vector4.ZERO
var run:=0.
var wing:=0.
var wing_lag:=0.
var air_phase:=0.

static func attack_frame(clock:float)->float:
 if clock<Game.CLAW_START: return CONTACT*clock/Game.CLAW_START
 if clock<Game.CLAW_END: return CONTACT+(RELEASE-CONTACT)*inverse_lerp(Game.CLAW_START,Game.CLAW_END,clock)
 return lerpf(RELEASE,FRAMES-1,clampf((clock-Game.CLAW_END)/.26,0.,1.))

# Pose compartida entre el final del golpe y el primer apoyo de la recuperación.
static func finish(id:int,move:int)->Vector4:
 if Tactics.ranged(move): return Vector4(-.036,.016,.092,-.018)
 if Tactics.charged(move) or move==Move.SLAM: return Vector4(.103,.057,.151,.032)
 if Tactics.closing(move): return Vector4(.093,.037,-.058,.048)
 return STRIKE[move]*.46+Vector4(BODY[id].x,.014,-.068,.011)

# El avance se calcula en física. El movimiento de la pelvis es relativo a los pies.
func bake(id:int,action:State,move:int)->Clip:
 var result:=Clip.new()
 var build:Vector4=BODY[id]
 for i:int in range(FRAMES):
  var t:float=float(i)/(FRAMES-1)
  var cycle:float=TAU*i/FRAMES
  var wave:float=sin(cycle)
  var b:=Vector4.ZERO
  var d:=Vector4.ZERO
  match action:
   State.IDLE:
    b=Vector4(build.x*wave,.009*sin(cycle+.52),-.044*sin(cycle-.74),.009*wave)
    d=Vector4(.026*cos(cycle),.024*sin(cycle-1.1),0.,0.)
   State.WALK,State.TROT,State.RUN:
    b=Gait.hips(id,cycle)
    d=Vector4(-.49*b.x-.028*cos(2.*cycle-.44),-.052+.046*sin(cycle-.9),0.,0.)
    if action!=State.WALK:
     var drive:float=.15 if id in [4,10,14] else .096
     var load:float=sin(2.*cycle-.55)
     var elbow:float=sin(cycle-.36)
     if action==State.TROT:
      b+=Vector4(.46*drive+.017*load,.012*load,-.041-.056*elbow,.011)
      d+=Vector4(-.24*drive,-.051+.019*elbow,0.,0.)
     else:
      b+=Vector4(drive+.031*load,-.01+.022*load,-.063-.125*elbow,.025)
      d+=Vector4(-.57*drive,-.115+.034*elbow,0.,0.)
   State.FLY:
    # Descarga rápida, suspensión y recuperación más larga. Las plumas
    # cambian de dirección después del hombro y antes de elevar el cuerpo.
    var beat:float=cycle+(.34 if id==5 else .22)*sin(cycle)
    if id==19: beat+=.11*sin(2.*cycle-.7)
    var stroke:float=cos(beat)
    var rise:float=sin(beat-.52)
    var winged:bool=id in Gait.WINGED
    var pitch:float=.116 if id==5 else (.077 if winged else .044)
    b=Vector4(pitch-.046*rise,.012*stroke,-.112+.089*sin(cycle-.81),.016*wave)
    d=Vector4(-pitch*.65+.027*rise,-.132+.075*sin(cycle-1.08),stroke,.084+.067*rise)
   State.BRACE,State.FENCE:
    var hold:float=smoothstep(.0,.32,t)*(1.-smoothstep(.72,1.,t))
    var flick:float=sin(PI*smoothstep(.32,.68,t)) if action==State.FENCE else 0.
    b=Vector4(-.052+.11*flick,.055,-.16+.31*flick,-.026+.047*flick)*hold
    d=Vector4(.06,-.044,.031,.0)*hold
   State.BAIT:
    var fake:float=sin(PI*t)
    b=Vector4(.17*fake,.054*fake,-.14*wave,.066*wave)
    d=Vector4(-.061*fake,-.05*wave,.066*fake,0.)
   State.HIT:
    var kick:float=(.59+.69*sin(PI*minf(1.,t*2.7)))*(1.-smoothstep(.19,1.,t))
    b=Vector4(-.106,.037,-.102,-.038)*kick
    d=Vector4(-.061*kick,.049*kick,0.,0.)
   State.ARRIVE,State.DEFEAT:
    # La ceniza converge en los pies y sale despedida al caer.
    var forming:bool=action==State.ARRIVE
    var ash:float=1.-t if forming else t
    var drift:float=smoothstep(.0,.68,ash)
    var kick:float=sin(PI*smoothstep(.0,.31,ash))
    b=Vector4(0.,-.16*drift-.041*kick,0.,(-.12*drift-.067*kick) if not forming else 0.)
    d=Vector4(0.,0.,ash*1.5,sin(PI*ash))
   State.STUN,State.BREAK:
    var snap:float=(1.-smoothstep(.032,.23,t))*(.53+.47*sin(PI*minf(1.,t*8.)))
    var drop:float=smoothstep(.07,.31,t)*(1.-smoothstep(.69,1.,t))
    var heave:float=sin((t-.18)*PI*6.)*drop
    var sink:float=1.18 if action==State.BREAK else .91
    b=Vector4(-.191,.025,-.18,-.034)*snap+Vector4(.18,.091,.143,-.016)*drop*sink
    b+=Vector4(.045,.018,.036,.019)*heave
    d=Vector4(.112*drop-.088*snap,.084*snap-.049*heave,-.033*drop,.025*snap)
   State.RECOVER:
    # La pelvis frena primero. La muñeca vuelve más tarde y la tela
    # completa una oscilación mientras el pie toma el siguiente apoyo.
    var heavy:bool=Tactics.charged(move) or move==Move.SLAM
    var catch:float=smoothstep(.0,.82 if heavy else .68,t)
    var shift:float=sin(PI*smoothstep(.04,.91,t))
    var hand:float=smoothstep(.16,1.,t)
    var end:Vector4=finish(id,move)
    b=end.lerp(Vector4(build.x,.012,-.072,.008),catch)
    b.x-=(.08 if heavy else .047)*shift
    b.w-=.022*shift
    b.z=lerpf(end.z,-.072,hand)-.059*sin(PI*hand)
    d=Vector4(-.48*end.x*(1.-catch),.081*sin(TAU*hand),.044*shift,.036*shift)
   State.ATTACK:
    var load_up:float=smoothstep(.0,14.+id%4,i)
    var swing:float=smoothstep(18.,CONTACT,i)
    var active:float=smoothstep(CONTACT,RELEASE,i)
    var reset:float=smoothstep(RELEASE-1,FRAMES-1,i)
    var push:float=sin(PI*smoothstep(20.,31.,i))
    var cast:bool=Tactics.projectile(move) or Tactics.marked(move)
    # Recoger primero el peso del golpe. Al pasar de la extensión a la
    # guardia el centro de gravedad ya está volviendo sobre los talones.
    var settle:float=smoothstep(26.,38.,i) if cast else smoothstep(29.,42.,i)
    var pull:Vector4=PREP[move]*load_up
    if move==Move.POUNCE or move==Move.DIVE or move==Move.QUAKE:
     pull.y-=.088*sin(PI*smoothstep(6.,22.,i))
    # El empuje nace en el apoyo, cruza el pecho y alcanza el puño al contacto.
    var drive:float=smoothstep(16.4,CONTACT,i)
    var reach:float=smoothstep(18.65,CONTACT,i)
    b=pull.lerp(STRIKE[move],swing)
    b.w=lerpf(pull.w,STRIKE[move].w,drive)
    b.z=lerpf(pull.z,STRIKE[move].z,reach)
    if move==Move.THRUST and id in [15,21]:
     # Nivelar la punta desde la guardia y extender el codo al final.
     b.z+=.39*smoothstep(7.,19.,i)*(1.-reach)
    b*=1.-settle
    # La ilustración del golpe ya lleva las piernas flexionadas. Evitar
    # sumar una segunda sentadilla al entrar y al retirar el arma.
    b.y*=.54+.46*sin(PI*smoothstep(20.,34.,i))
    b.z+=(.126 if move!=Move.RISE else -.16)*push
    b.x+=.052*push
    b.y+=.025*sin(PI*active)
    b.x-=.032*sin(PI*reset)
    d.x=-.48*b.x+.032*sin(cycle*2.)
    d.y=.038*load_up*(1.-swing)-.112*sin(PI*smoothstep(17.,37.,i))+.039*sin(PI*reset)
    d.z=.031*load_up*(1.-settle)
    d.w=.053*sin(PI*smoothstep(11.,CONTACT,i))
    # El antebrazo y la capa terminan de oscilar después de recoger el pie.
    var recoil:float=sin(TAU*reset)*(1.-reset)
    var heavy:float=1.35 if Tactics.charged(move) or move==Move.SLAM else .85
    b+=Vector4(-.036,.009,-.092,-.023)*recoil*heavy
    if id==20 and not cast:
     # El pontífice se apoya en el báculo y se incorpora antes de
     # recoger las mangas. La túnica sigue cubriendo los tobillos.
     b.y-=minf(.037,STRIKE[move].y*.4)*sin(PI*smoothstep(30.,42.,i))
    d.y+=.053*sin(PI*reset)*heavy
    d.w+=.029*sin(PI*smoothstep(33.,44.,i))
    b+=finish(id,move)*smoothstep(33.,47.,i)
    d.x=lerpf(d.x,-.48*b.x,smoothstep(38.,47.,i))
  # El pulso del agarre continúa durante la pausa del amago y de la guardia.
  if action not in CYCLES:
   d.x+=.014*sin(TAU*t)*sin(PI*t)
   d.y+=.016*sin(TAU*t*1.7)*sin(PI*t)
  b.x*=build.y
  d.y*=build.z
  result.core.append(b)
  result.detail.append(d)
 var loop:bool=action in CYCLES
 result.core_slope=Clip.slopes(result.core,loop)
 result.detail_slope=Clip.slopes(result.detail,loop)
 return result

func sample(id:int,action:State,move:int,at:float)->void:
 var key:int=(id*16+action)*32+(move if action in [State.ATTACK,State.RECOVER] else 0)
 if not clips.has(key): clips[key]=bake(id,action,move)
 var clip:Clip=clips[key]
 state=action
 frame=clampf(at,0.,FRAMES-.0001)
 var index:int=int(frame)
 var next:int=(index+1)%FRAMES if action in CYCLES else mini(index+1,FRAMES-1)
 var t:float=frame-index
 var blend:float=t*t*(3.-2.*t)
 var start:float=t*(1.-t)*(1.-t)
 var end:float=t*t*(t-1.)
 body=clip.core[index].lerp(clip.core[next],blend)+clip.core_slope[index]*start+clip.core_slope[next]*end
 detail=clip.detail[index].lerp(clip.detail[next],blend)+clip.detail_slope[index]*start+clip.detail_slope[next]*end

func locomotion(id:int)->void:
 var at:float=fposmod(gait/TAU,1.)*FRAMES
 var fast:bool=run>.5
 sample(id,State.TROT if fast else State.WALK,0,at)
 if run>0.:
  var core:Vector4=body
  var train:Vector4=detail
  var fraction:float=smoothstep(.5 if fast else 0.,1. if fast else .5,run)
  sample(id,State.RUN if fast else State.TROT,0,at)
  body=core.lerp(body,fraction)
  detail=train.lerp(detail,fraction)
 # El cambio de ritmo conserva el apoyo y no reinicia la transición.
 state=State.WALK

func solve(e:Dictionary,id:int,time:float)->void:
 var move:int=e.move
 var read:Tactics.Read=e.read
 cel=Cel.REST
 weight=0.
 fall=0.
 landing=0.
 passage=1.
 intensity=0.
 shock=0.
 gait=e.stride
 foot_lock=e.get("foot_lock",Vector2.ZERO)
 run=e.get("run",0.)
 wing=0.
 wing_lag=0.
 step=Gait.stride(id,run)
 float_height=0.
 # La batida sigue el reloj de juego al retroceder y durante la frenada
 # de un ataque. Interrumpir el avance no congela el ala en pleno vuelo.
 var gliding:bool=id in Gait.GLIDE
 var air_body:=Vector4.ZERO
 var air_detail:=Vector4.ZERO
 var air_frame:=0.
 if gliding:
  air_phase=fposmod(time*Gait.HOVER[id]+id*.173,1.)
  air_frame=air_phase*FRAMES
  sample(id,State.FLY,0,air_frame)
  air_body=body
  air_body.x+=.069*run
  air_detail=Vector4(detail.x,detail.y,0.,0.)
  var glide:float=clampf(e.flight/Gait.FLIGHT[id],0.,1.)
  var rest_open:float=.12 if id==5 else .078
  var opening:float=lerpf(rest_open,1.,.29*smoothstep(0.,1.,e.motion)+.71*glide)
  if e.dazed>0.: opening=0.
  if e.clock>0. and e.bait<=0.: opening*=1.-smoothstep(0.,9.,attack_frame(e.clock))
  wing=detail.z*opening
  float_height=detail.w*glide
  var delay:float=4.5 if id==5 else (6. if id==19 else 8.)
  sample(id,State.FLY,0,fposmod(air_frame-delay,FRAMES))
  wing_lag=detail.z*opening
 var rhythm:float=time*Gait.BREATH[id]+id*.381966
 var rest_frame:float=fposmod(rhythm,1.)*FRAMES
 sample(id,State.IDLE,move,rest_frame)
 var gesture:Vector4=Gait.gesture(id,rhythm/(2.1+.13*(id%5)))
 body+=Vector4(gesture.x,gesture.y,gesture.z,.29*gesture.x)
 detail+=Vector4(gesture.w,-.38*gesture.x,0.,0.)
 var rest:Vector4=body
 var cloth:Vector4=detail
 var dazed:bool=e.dazed>0.
 if dazed:
  var total:float=maxf(e.get("exposure",e.dazed),.001)
  var age:float=total-e.dazed
  var t:float=clampf(age/total,0.,1.)
  sample(id,State.BREAK if is_equal_approx(total,Game.Duel.OPEN_TIME) else State.STUN,move,t*(FRAMES-1))
  intensity=1.-smoothstep(.76,1.,t)
  fall=e.get("interrupted_lift",0.)*(1.-smoothstep(.0,.16,age))
  landing=sin(PI*smoothstep(.14,.43,t))
  if t<.162: cel=Cel.RECOIL
  elif t<.85: cel=Cel.CROUCH
  elif t<.95: cel=Cel.RETURN
 elif e.fence>0.:
  sample(id,State.FENCE,move,(1.-e.fence/Tactics.FENCE_DURATION)*(FRAMES-1))
  if frame>8. and frame<37.: cel=Cel.READY
 elif e.bait>0.:
  sample(id,State.BAIT,move,(1.-e.bait/Tactics.BAIT_TIME)*(FRAMES-1))
  weight=e.motion
  if frame>9. and frame<29.: cel=Cel.READY
 elif e.clock>0.:
  sample(id,State.ATTACK,move,attack_frame(e.clock))
  if move==Move.RUSH: weight=e.motion*(1.-smoothstep(14.,18.,frame))
  elif e.plant>0.: weight=e.motion*(1.-smoothstep(3.,8.,frame))
  if gliding and move==Move.DIVE:
   weight=maxf(weight,e.climb*(1.-smoothstep(6.,11.,frame)))
  var low:bool=move in [Move.LOW,Move.SLAM,Move.FROST,Move.FEINT,Move.QUAKE,Move.WAVE]
  var cast:bool=Tactics.projectile(move) or Tactics.marked(move)
  # El reloj del golpe determina el recorrido, incluso durante el hitstop.
  # La mano arranca antes del cambio de dibujo y llega a tiempo al contacto.
  var withdraw:float=28. if cast else 32.
  if frame<3.:
   cel=Cel.READY if e.step>1 or read.rear>0. else Cel.REST
  elif frame<9.:
   cel=Cel.CROUCH if move==Move.RISE else Cel.READY
   passage=clampf((frame-3.)/5.,0.,1.)
  elif frame<18.:
   # Reservar el armado alto para cortes y golpes descendentes.
   var direct:bool=move==Move.RISE or move==Move.RUSH
   if move in [Move.THRUST,Move.LOW,Move.FEINT] and id in [0,1,2,9,15,16,21]:
    direct=true
   cel=Cel.LOAD
   if direct: cel=Cel.CROUCH if move==Move.RISE else Cel.READY
   passage=clampf((frame-9.)/6.,0.,1.)
  elif frame<withdraw:
   cel=Cel.LOW if low else Cel.STRIKE
   passage=clampf((frame-18.)/(CONTACT-18.),0.,1.)
  elif frame<39.:
   cel=Cel.READY if id in [3,12,18] else Cel.RETURN
   passage=clampf((frame-withdraw)/(4.5 if read.crossed else 6.5),0.,1.)
  else:
   cel=Cel.READY
   passage=clampf((frame-39.)/6.,0.,1.)
  landing=sin(PI*smoothstep(23.,34.,frame))*minf(1.,Tactics.SHAPE[move].z*2.5)
 elif e.brace>0.:
  sample(id,State.BRACE,move,(1.-e.brace/.66)*(FRAMES-1))
  weight=e.motion
  if frame>8. and frame<38.: cel=Cel.READY
 elif read.settle>0. and e.stun<=0.:
  var t:float=1.-read.settle/read.duration
  sample(id,State.RECOVER,move,t*(FRAMES-1))
  cel=Cel.READY
  var step_in:float=sin(PI*t)*read.follow
  body+=Vector4(.083,.012,-.047,.048)*step_in
  detail.x-=.056*step_in+.063*read.aim*smoothstep(.0,.46,t)
  weight=smoothstep(.0,.46,t)*e.motion
 else:
  weight=smoothstep(0.,1.,e.motion)
  if weight>0.:
   if gliding:
    state=State.WALK
    frame=air_frame
    body=air_body
    detail=air_detail
   else:
    locomotion(id)
   var retreat:float=maxf(0.,-e.get("drive",1.))
   body.x-=retreat*(.046+Gait.SWAY[id].x*.72)
   body.z-=retreat*.066
   detail.y+=retreat*.103*BODY[id].z
   body+=rest*.28
   detail+=cloth*.37
   body=rest.lerp(body,weight)
   detail=cloth.lerp(detail,weight)
  if id==19: float_height+=.033+.02*sin(TAU*rhythm)
  if e.step>0 and e.stun<=0.:
   var guard:float=1.-smoothstep(.0,1.3,-e.cool)
   body+=Vector4(BODY[id].x,.012,-.072,.008)*guard
   detail.x-=.063*read.aim
   if guard>.52 and run<.32: cel=Cel.READY
 if weight>.001 and cel==Cel.READY: cel=Cel.REST
 if e.flash>0.:
  var t:float=clampf(1.-e.flash/.16,0.,1.)
  var saved_body:Vector4=body
  var saved_detail:Vector4=detail
  var active_state:State=state
  var before:float=frame
  sample(id,State.HIT,move,t*(FRAMES-1))
  var direction:float=e.get("hit_side",-e.side)*-e.side
  var force:float=e.get("hit_power",1.)*(.46 if dazed or e.clock>0. else 1.)
  body.x*=direction
  body.w*=direction
  body=saved_body+body*force
  detail=saved_detail+detail*force
  shock=1.-smoothstep(.04,.74,t)
  if dazed or e.clock>0.:
   state=active_state
   frame=before
  elif t<.61: cel=Cel.RECOIL

# El atlas y las pistas se comparten. El enlace entre poses guarda sólo el
# último apoyo de cada criatura, incluso si hay dos ejemplares iguales.
class Flow:
 var id:int
 var time:float
 var state:State
 var cel:Cel
 var drawing:Cel
 var progress:=1.
 # Puntos del dibujo en alturas del personaje. Guardar la trayectoria realmente
 # alcanzada para poder interrumpir una recogida a mitad de camino.
 var registered:=false
 var upper:=Vector4.ZERO
 var feet:=Vector2.ZERO
 var start_upper:=Vector4.ZERO
 var start_feet:=Vector2.ZERO
 var weapon_angle:=0.
 var start_angle:=0.
 var travel:=0.
 var start_travel:=0.
 var wrist_turn:=0.
 var start_turn:=0.
 var span:=.12
 var core:=Vector4.ZERO
 var cloth:=Vector4.ZERO
 var weight:=0.
 var air:=0.
 var velocity:=Vector4.ZERO
 var carry:=Vector4.ZERO
 var cloth_velocity:=Vector4.ZERO
 var cloth_carry:=Vector4.ZERO
 var origin:=Vector4.ZERO
 var fabric:=Vector4.ZERO
 var contact:=0.
 var lift:=0.
 var duration:=.18
 var age:=1.
 var heading:=1.
 var momentum:=0.
 var run:=0.
 var wing:=0.
 var wing_lag:=0.

var drawing:=Cel.REST
var progress:=1.
var facing:=1.
var pivot:=0.

# Al invertir el rumbo se recoge el brazo, se carga la rodilla de apoyo
# y se abre el paso hacia el otro lado. El giro se puede deshacer a medias.
func turn_pose(heading:float)->void:
 var extent:float=absf(heading)
 pivot=1.-smoothstep(0.,1.,extent)
 facing=-1. if heading<0. else 1.
 if pivot<=0.: return
 body+=Vector4(-.088,.042,-.13,-.033)*pivot
 detail+=Vector4(-.048,.062,-.018,.034)*pivot

func present(e:Dictionary,id:int,time:float)->void:
 solve(e,id,time)
 var flow:Flow=e.get("_flow")
 if flow==null or flow.id!=id or time<flow.time or time-flow.time>.25:
  flow=Flow.new()
  flow.id=id
  flow.time=time
  flow.state=state
  flow.cel=cel
  flow.drawing=cel
  flow.heading=e.side
  flow.momentum=e.get("drive",0.)
  flow.core=body
  flow.cloth=detail
  e["_flow"]=flow
 var dt:float=time-flow.time
 var changed:bool=flow.state!=state
 var walking:bool=state in [State.WALK,State.IDLE]
 var hit:bool=state in [State.HIT,State.STUN,State.BREAK]
 var drive:float=e.get("drive",0.)
 flow.momentum=lerpf(flow.momentum,drive,1.-exp(-dt/(.042+.084*step.z)))
 if walking:
  # El torso continúa unos centímetros al frenar. La suela no se desplaza.
  var brake:float=flow.momentum-drive
  var load:float=brake*brake
  body+=Vector4(.083*brake,.054*load,-.106*brake,.063*brake)
  detail+=Vector4(-.052*brake,-.092*brake*BODY[id].z,0.,0.)
 if changed and not (walking and flow.state in [State.WALK,State.IDLE]):
  flow.duration=.13+step.z*.11
  if hit: flow.duration=.064 if state==State.HIT else .093
  elif state==State.RECOVER and flow.state==State.ATTACK: flow.duration=.052
  elif state==State.ATTACK: flow.duration=minf(flow.duration,e.wind*.34)
  flow.age=0.
  flow.origin=flow.core
  flow.fabric=flow.cloth
  flow.contact=flow.weight
  flow.lift=flow.air
  flow.carry=flow.velocity*(1.7/maxf(1.7,flow.velocity.length()))
  flow.cloth_carry=flow.cloth_velocity*(1.4/maxf(1.4,flow.cloth_velocity.length()))
 flow.age+=dt
 if flow.age<flow.duration:
  var s:float=flow.age/flow.duration
  var settle:float=smoothstep(0.,1.,s)
  # La tangente de salida da continuidad a la pelvis sin filtrar el contacto.
  var momentum:Vector4=flow.carry*flow.age*(1.-s)*(1.-s)
  body=flow.origin.lerp(body,settle)+momentum
  detail=flow.fabric.lerp(detail,smoothstep(.0,1.,s*s*.32+s*.68))
  detail+=flow.cloth_carry*flow.age*(1.-s)*(1.-s)
  weight=lerpf(flow.contact,weight,settle)
  float_height=lerpf(flow.lift,float_height,settle)
 if flow.cel!=cel:
  flow.start_upper=flow.upper
  flow.start_feet=flow.feet
  flow.start_angle=flow.weapon_angle
  flow.start_travel=flow.travel
  flow.start_turn=flow.wrist_turn
  flow.cel=cel
  flow.progress=0.
  flow.span=.085+.079*step.z
  if cel==Cel.RECOIL: flow.span=.065
  elif cel==Cel.RETURN: flow.span=.145
 if state==State.ATTACK and frame>=3.:
  flow.progress=maxf(flow.progress,passage)
 else:
  flow.progress=minf(1.,flow.progress+dt/flow.span)
 # Un solo dibujo en pantalla. El relevo ocurre al pasar por la máxima velocidad.
 if flow.progress>=.5: flow.drawing=cel
 drawing=flow.drawing
 progress=flow.progress
 if dt>.00001:
  var response:float=1.-exp(-22.*dt)
  flow.velocity=flow.velocity.lerp((body-flow.core)/dt,response)
  flow.cloth_velocity=flow.cloth_velocity.lerp((detail-flow.cloth)/dt,response)
 flow.core=body
 flow.cloth=detail
 flow.run=run
 flow.wing=wing
 flow.wing_lag=wing_lag
 flow.weight=weight
 flow.air=float_height
 flow.state=state
 flow.time=time
 # Guardar la base sin el giro para no aplicarlo dos veces al cambiar de estado.
 var turn:float=.044+.04*step.z if e.read.rear>0. else .096+.148*step.z
 if state==State.ATTACK and frame>=CONTACT and flow.heading*e.side<0.:
  # El fotograma de contacto ya debe mirar hacia el lado de la colisión.
  turn=minf(turn,dt*1.8) if dt>0. else turn
 flow.heading=move_toward(flow.heading,e.side,2.*dt/turn)
 turn_pose(flow.heading)

func arriving(e:Dictionary,id:int,time:float)->void:
 var flow:Flow=e.get("_flow")
 if flow==null or flow.id!=id or flow.state!=State.ARRIVE:
  flow=Flow.new()
  flow.id=id
  flow.heading=e.side
  flow.state=State.ARRIVE
  e["_flow"]=flow
 flow.time=time

func last_pose(flow:Flow,stride:float,id:int,t:float)->void:
 var recoil:float=sin(PI*smoothstep(0.,.29,t))
 cel=flow.drawing
 drawing=cel
 body=flow.core+Vector4(-.096,.027,-.121,-.029)*recoil
 detail=flow.cloth+Vector4(-.074,.039,0.,0.)*recoil
 gait=stride
 foot_lock=Vector2.ZERO
 weight=flow.weight
 run=flow.run
 wing=flow.wing
 wing_lag=flow.wing_lag
 step=Gait.stride(id,run)
 turn_pose(flow.heading)

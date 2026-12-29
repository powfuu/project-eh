extends RefCounted

# La pose, el desplazamiento y la colisión comparten este reloj normalizado.
enum Cut { FIRST, RISE, THIRD, HEAVY, LUNGE, SUNDER, REPLY, ECLIPSE }
const SECONDS:=[.43,.39,.54,.74,.53,.67,.34,.54]
const POWER:=[2,2,3,4,4,6,2,5]
const POSTURE:=[1.6,1.8,3.,4.6,3.8,5.6,1.6,4.]
const REACH:=[1.98,2.06,2.22,2.36,2.18,2.46,2.2,2.5]
const ADVANCE:=[.26,.32,.38,.43,.98,.46,2.55,2.55]
const POISE:=[7.5,9.5,11.5,13.5,15.,17.,19.,22.,
 8., 9., 10., 13., 16., 15., 18., 17.5, 20., 23., 14.5]
const BREAK_FLASH:=.36
const BEAT:=.115
const PRECISION:=.067
const WARNING:=.21
const OPEN_TIME:=1.22
const REPLY_TIME:=.93

# Índices de Game.ARMS. Duración relativa, alcance de los cortes, presión y alcance del disparo.
const STYLE:Array[Vector4]=[
 Vector4(.79,-.35,.9,0.),Vector4(1.,0.,1.,0.),Vector4(1.13,.37,1.2,0.),
 Vector4(.82,-.24,.78,0.),Vector4(.94,.07,1.,0.),Vector4(1.19,0.,.65,4.85),
 Vector4(1.28,0.,.92,4.17),Vector4(1.02,-.08,1.08,0.),Vector4(.92,-.22,.81,4.02),
 Vector4(.89,.15,.86,0.),Vector4(1.13,0.,.76,4.56),Vector4(1.04,0.,1.04,3.35)]

var cut:Cut=Cut.FIRST
var connected:bool=false
var on_beat:bool=false
var queued_beat:bool=false
var precise:bool=false
var target:Dictionary={}
var drive:float=0.
var duration:float=SECONDS[Cut.FIRST]
var reach:float=REACH[Cut.FIRST]
var force:float=POSTURE[Cut.FIRST]
var weapon:int=-1
var ranged:bool=false
var released:bool=false
var endpoint:=Vector2.ZERO
# Keep the chosen swing through touchdown, including a late release.
var aerial:bool=false
var aim:float=0.
var low_cut:float=0.
var contact_phase:float=0.

static func impact(heavy:bool)->float:
 return .43 if heavy else .345

func magic_shot()->bool:
 return weapon==6 or weapon==10 or weapon==11

func magic_flight(age:float)->float:
 return clampf(1.+age/.18,0.,1.) if magic_shot() else 0.

func begin(heavy:bool,chain:int,counter:bool,perfect:bool,timed:bool,arm:int,in_air:bool=false)->void:
 aerial=in_air
 aim=0.
 low_cut=0.
 contact_phase=0.
 if counter:
  cut=Cut.ECLIPSE if heavy else Cut.REPLY
 elif heavy:
  cut=[Cut.HEAVY,Cut.LUNGE,Cut.SUNDER][chain]
 else:
  cut=[Cut.FIRST,Cut.RISE,Cut.THIRD][chain]
 connected=false
 on_beat=timed
 precise=counter and perfect
 queued_beat=false
 drive=0.
 weapon=arm
 var style:Vector4=STYLE[arm] if arm>=0 else Vector4(1.,0.,1.,0.)
 # El revólver abre la cadena. El revés y los fuertes usan la daga.
 ranged=style.w>0. and (arm!=8 or (not heavy and chain!=1))
 released=false
 duration=SECONDS[cut]*style.x
 reach=style.w if ranged else REACH[cut]+style.y
 force=POSTURE[cut]*style.z
 if arm==9 and timed: force+=1.

# Vertical extension below the feet at the bottom of each aerial cut.
# The heavy pistol attack uses the dagger in the other hand.
const DROP:=[.08,.46,.64,.15,.35,0.,0.,.32,.15,.41,0.,0.]

func aerial_drop(heavy:bool)->float:
 return (DROP[weapon] if weapon>=0 else 0.)+(.14 if heavy else 0.)

func in_melee_arc(ahead:float,feet:float,height:float,heavy:bool)->bool:
 if ahead<=-.36 or absf(ahead)>=reach: return false
 if not aerial: return absf(feet)<=1.65
 var drop:=aerial_drop(heavy)
 # A high pass over a short opponent can miss. Long weapons reach lower,
 # but the downward arc must stay inside the horizontal reach as well.
 var below:float=maxf(0.,feet-height)
 return feet>=-1.65 and below<=drop and ahead*ahead+below*below<reach*reach

func bonus_damage()->int:
 if weapon==3 and countering(): return 2
 if weapon==9 and on_beat: return 1
 return 0

func countering()->bool:
 return cut==Cut.REPLY or cut==Cut.ECLIPSE

func advance(progress:float,dt:float,heavy:bool)->float:
 var hit:float=impact(heavy)
 var before:float=progress-dt/duration
 return drive*(smoothstep(.06,hit,progress)-smoothstep(.06,hit,before))

static func interrupt(e:Dictionary,seconds:float)->void:
 e.interrupted_lift=e.lift
 e.flight=0.
 e.climb=0.
 e.velocity=0.
 e.stun=maxf(e.stun,seconds)
 e.clock=0.
 e.lift=0.
 e.bait=0.
 e.fence=0.
 e.brace=0.
 e.retort=false
 e.evaded=false
 e.missed=true

static func expose(e:Dictionary,seconds:float)->void:
 interrupt(e,seconds)
 e.dazed=seconds
 e.opened=seconds
 e.exposure=seconds
 e.guard=0.

static func pressure(e:Dictionary,amount:float)->bool:
 e.guard+=amount
 e.rest=.9
 if e.guard<POISE[e.kind]: return false
 expose(e,OPEN_TIME)
 e.break_flash=BREAK_FLASH
 return true

# Los rivales acorazados se cubren tras dos cortes consecutivos.
static func can_brace(e:Dictionary)->bool:
 return (e.kind in [3,4,5,6,7] or e.kind>=11) and e.stun<=.18 and e.clock==0. and e.opened<=0. and e.hp>0

static func tick(e:Dictionary,dt:float)->void:
 e.break_flash=maxf(0.,e.break_flash-dt)
 e.brace=maxf(0.,e.brace-dt)
 e.rest=maxf(0.,e.rest-dt)
 if e.rest<=0.: e.guard=maxf(0.,e.guard-dt*1.65)
 var push:float=e.recoil*(1.-exp(-22.*dt))
 e.x+=push
 e.recoil-=push

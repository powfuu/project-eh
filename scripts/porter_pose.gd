extends RefCounted

# Piezas del Porteador, en los mismos píxeles de la ilustración que el atlas.
const Guard=preload("res://scripts/guard_skin.gd")
const Motion=Guard.Motion
const Move=Motion.Tactics.Move
const SOCKET:=Vector2(350,236)
const CUFF:=Vector2(416,297)
const BELL_ROOT:=Vector2(501,266)
const BELL_SCALE:=1.04
const SHOULDER:=Vector2(330,200)
const LOOP:=Vector2(170,288)
const DARK:=Vector2(125,157)

# Ángulos de brazo, antebrazo y campana en radianes. La cuarta
# componente desplaza la cadera en la dirección del golpe.
const PREPARE:={
 Move.SWEEP:Vector4(.12,.19,-.37,-.054),
 Move.THRUST:Vector4(.69,.46,-.42,-.086),
 Move.SLAM:Vector4(-1.39,-.10,-.72,-.024),
 Move.LOW:Vector4(.47,.79,.53,-.061),
 Move.RISE:Vector4(.29,1.06,.92,-.055)}
const CONTACT:={
 Move.SWEEP:Vector4(-1.02,.33,.28,.056),
 Move.THRUST:Vector4(-1.28,.32,.22,.052),
 Move.SLAM:Vector4(-.53,1.14,1.135,.181),
 Move.LOW:Vector4(-.72,.78,.67,.107),
 Move.RISE:Vector4(-1.27,-.19,-.33,.085)}
const FINISH:={
 Move.SWEEP:Vector4(-.88,.68,.51,.016),
 Move.THRUST:Vector4(-1.03,.42,.31,-.004),
 Move.SLAM:Vector4(-.47,1.18,1.17,.136),
 Move.LOW:Vector4(-.61,.85,.75,.070),
 Move.RISE:Vector4(-1.34,-.32,-.45,.058)}

var arm_start:int
var forearm_start:int
var arm_end:int
var pendant_cut:PackedVector2Array
var upper_cut:PackedVector2Array
var radius_cut:PackedVector2Array
var chime_start:int
var upper_start:int
var radius_start:int
var palm_start:int
var bell_start:int
var lean:float
var drift:Vector2
var pose:Vector4
var sway:float
var shoulder:float
var free_swing:float
var chime:float
var nod:float

func cut_arm(s:Guard,cuts:Array[PackedVector2Array])->void:
 # El húmero entra por detrás de la manga. El borde del radio en la venda
 # es también el borde del puño, incluso con la campana sobre la cabeza.
 var upper:=s.polygon([354,276,359,273,360,264,365,262,366,267,369,267,373,278,379,290,382,296,374,305,367,306,363,315,351,315])
 var lower:=s.polygon([416,278,416,316,385,326,362,326,363,315,367,306,374,305,382,296,398,288])
 arm_start=s.src.size()
 s.piece(s.polygon([343,238,358,234,371,286,353,291]),Color.WHITE,DARK)
 s.piece(s.polygon([346,239,356,237,368,284,356,287]),Color(.78,.74,.72),Vector2(390,301))
 cuts.append(upper)
 cuts.append(lower)
 s.piece(upper,Color.WHITE)
 forearm_start=s.src.size()
 s.piece(lower,Color.WHITE)
 arm_end=s.src.size()
 # Fondo que queda al descubierto entre el brazo y el bastidor.
 s.piece(s.polygon([199,279,208,250,307,196,309,219,219,283,201,313]),Color.WHITE,DARK)
 s.piece(s.polygon([155,284,183,284,184,319,153,328]),Color.WHITE,DARK)
 pendant_cut=s.polygon([148,341,150,317,161,311,161,288,179,288,179,307,190,327,190,342])
 cuts.append(pendant_cut)
 upper_cut=s.polygon([203,263,209,252,229,247,258,230,282,217,305,204,310,219,280,236,254,250,236,274,225,273,213,265])
 cuts.append(upper_cut)
 radius_cut=s.polygon([203,263,213,265,225,273,236,274,225,292,210,327,208,357,204,372,208,394,165,395,168,363,181,345,193,307,198,284])
 cuts.append(radius_cut)

func counterweight(s:Guard,claw:PackedVector2Array)->void:
 chime_start=s.src.size()
 s.piece(pendant_cut,Color.WHITE)
 upper_start=s.src.size()
 s.piece(upper_cut,Color.WHITE)
 radius_start=s.src.size()
 s.piece(radius_cut,Color.WHITE)
 palm_start=s.src.size()
 s.piece(claw,Color.WHITE)

func bell(s:Guard)->void:
 s.piece(s.polygon([416,278,416,316,420,336,466,336,495,310,511,296,485,239,445,257]),Color.WHITE)
 bell_start=s.src.size()
 s.piece(s.polygon([484,239,518,177,625,177,625,307,510,296]),Color.WHITE)

static func enlarged(p:Vector2)->Vector2:
 return BELL_ROOT+(p-BELL_ROOT)*BELL_SCALE

func sample(m:Motion)->void:
 var load:float=m.stroke.x
 var hit:float=m.stroke.y
 var rest:float=m.stroke.w
 var effort:float=load+hit+rest
 var gait:float=m.gait
 var weight:float=m.weight
 var breath:float=sin(1.72*m.seconds)
 var step:float=cos(gait-.35)*weight
 var dip:float=cos(2.*gait-.92)*weight
 var trailing:float=cos(gait-1.08)*weight
 pose=Vector4(.06+.095*step,.42+.12*trailing,.19+.087*trailing+.031*breath,0.)
 var move:int=m.hunt_move
 if effort>0. and PREPARE.has(move):
  var up:Vector4=PREPARE[move]
  var strike:Vector4=CONTACT[move]
  var down:Vector4=FINISH[move]
  pose=pose*(1.-effort)+up*load+strike*hit+down*rest
  # El codo inicia la descarga. El metal conserva un instante el ángulo
  # de la carga y alcanza el puño al entrar en la ventana de contacto.
  pose.x+=.55*(strike.x-up.x)*load*hit
  # Al subir, el pomo pasa bajo el vendaje y limita el retraso del cáliz.
  var lag:float=.18 if move==Move.RISE else .62
  pose.z-=lag*(strike.z-up.z)*load*hit
 if m.pivot>0.:
  # Al girar, recoger la campana hacia la vertical junto a la rodilla.
  pose=pose.lerp(Vector4(.84,1.78,1.81,-.038),m.swivel.yaw)
 var slam:bool=move==Move.SLAM
 var low:bool=move==Move.LOW
 var rise:bool=move==Move.RISE
 var push:float=hit+.76*rest
 var bend:float=(.068 if low else (-.032 if rise else .008))*push
 # En el mazazo las rodillas siguen flexionadas mientras el borde
 # de la campana recorre la losa. La cadera se alza al recoger el arma.
 if slam:
  push=hit+.958*rest
  bend=.14*push
 bend+=(-.044 if slam else (.062 if rise or low else .022))*load
 var recoil:float=1.-clampf(effort+weight,0.,1.)
 var pitch:float=.24 if slam else (.048 if rise else .15)
 lean=.034*step+.014*breath-.105*load+pitch*push+m.body.x*recoil
 drift=Vector2(pose.w+.013*step,.014*dip+.006*breath+.014*weight+bend)
 drift+=Vector2(m.body.w,m.body.y)*recoil
 if m.swivel.yaw>0.:
  lean=lerpf(lean,-.6,m.swivel.yaw)
  drift=drift.lerp(Vector2(-.124,-.004),m.swivel.yaw)
 # La cabeza sigue el apoyo con retraso y termina de bajar al recoger la campana.
 var foot_nod:float=.029*cos(2.*gait-1.54)*weight
 var strike_nod:float=-.056 if rise else (.066 if slam or low else .041)
 nod=.34*lean-.032*trailing+foot_nod+.012*sin(1.72*m.seconds-.6)*recoil
 nod+=.014*load+strike_nod*hit+(.028 if rise else .094)*rest+.38*m.detail.x*recoil
 shoulder=-.028-.14*step+.019*breath-.048*load+.102*hit+.042*rest
 free_swing=-.046-.084*cos(gait-1.48)*weight-.023*breath-.14*load+.015*hit+.061*rest
 chime=-.82*lean+.047*trailing+.023*sin(m.seconds*1.72-.8)+.12*load-.16*hit+.11*rest
 sway=.007*sin(1.72*m.seconds-.95)+.022*trailing-.042*hit+.021*rest

func weapon(s:Guard,body:Transform2D,elbow:Vector2)->Transform2D:
 var upper:Transform2D=s.pin(SOCKET,body*SOCKET,pose.x)
 var joint:Vector2=upper*elbow
 var forearm:Transform2D=s.pin(elbow,joint,pose.y)
 var grip:Transform2D=s.pin(CUFF,forearm*CUFF,pose.z)
 var seam:Transform2D=s.pin(elbow,joint,(pose.x+pose.y)*.5)
 for i:int in range(arm_start,arm_end):
  var p:Vector2=s.src[i]
  if p.x==CUFF.x: s.vertices[i]=grip*p
  elif i>=forearm_start-5 and i<forearm_start-1: s.vertices[i]=seam*p
  elif i>=forearm_start+4 and i<forearm_start+8: s.vertices[i]=seam*p
  elif i<forearm_start: s.vertices[i]=upper*p
  else: s.vertices[i]=forearm*p
 return grip

func free_arm(s:Guard,body:Transform2D,elbow:Vector2,wrist:Vector2,fold:float,end:int)->void:
 var pendant:=s.pin(LOOP,body*LOOP,lean+chime)
 var upper:=s.pin(SHOULDER,body*SHOULDER,lean+shoulder)
 var lower:=s.pin(elbow,upper*elbow,lean+free_swing)
 var palm:=s.pin(wrist,lower*wrist,lean+free_swing+.4*fold)
 var knuckle:=wrist+Vector2(-6,24)
 var fingers:=s.pin(knuckle,palm*knuckle,palm.get_rotation()+fold)
 for i:int in range(chime_start,upper_start): s.vertices[i]=pendant*s.src[i]
 for i:int in range(upper_start,radius_start):
  var p:Vector2=s.src[i]
  s.vertices[i]=(upper*p).lerp(body*p,smoothstep(263.,305.,p.x))
 for i:int in range(radius_start,palm_start):
  var p:Vector2=s.src[i]
  s.vertices[i]=upper*p if i<radius_start+4 else lower*p
 for i:int in range(palm_start,end):
  var p:Vector2=s.src[i]
  s.vertices[i]=(palm*p).lerp(fingers*p,smoothstep(0.,36.,p.y-knuckle.y))

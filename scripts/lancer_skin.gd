extends "res://scripts/guard_skin.gd"

const T=Motion.Tactics
const ROOT:=Vector2(504,476)
const GRIP:=Vector2(858,526)
const POINT:=Vector2(1495,520)
const SHOULDER:=Vector2(646,303)
const ELBOW:=Vector2(699,444)
const WRIST:=Vector2(831,502)
const REAR_SHOULDER:=Vector2(465,270)
const REAR_ELBOW:=Vector2(345,351)
const REAR_WRIST:=Vector2(284,481)

func segment(coords:Array)->void:
 piece(polygon(coords),Color.WHITE)
 ends.append(src.size())

func sentry()->void:
 art=texture_for(T.LANCER)
 unit=scale_for(T.LANCER)
 origin=-base_for(T.LANCER)*unit
 size=art.get_size()*unit
 center_x=origin.x+size.x*.5
 # Muslo, tibia y pie de cada apoyo.
 segment([562,551,655,548,785,666,742,705,684,685,588,616])
 segment([695,666,754,649,773,706,705,816,700,924,624,938,612,848])
 segment([622,916,693,906,850,951,841,1002,587,1003,586,957])
 segment([275,721,369,602,409,600,378,670,405,645,472,609,413,698,331,762])
 segment([101,911,265,685,346,703,318,771,200,934])
 segment([75,915,178,897,275,965,279,1007,65,1007])
 # Completar la tela detrás del asta.
 piece(polygon([367,500,569,494,611,568,337,571]),Color.WHITE,Vector2(490,619))
 piece(polygon([389,489,557,484,600,512,361,515]),Color.WHITE)
 segment([325,546,606,542,705,633,651,596,626,583,620,622,685,712,597,656,554,879,502,792,380,909,369,821,277,825,361,677,411,639,371,663,412,587,309,619])
 segment([397,406,554,431,578,498,386,505])
 segment([61,404,222,141,552,157,441,293,384,305,360,301,293,331,200,451])
 segment([410,412,449,312,553,152,641,174,763,224,729,402,620,354,550,450,535,462])
 segment([563,146,606,0,755,0,858,146,779,255,696,243,645,181])
 segment([637,335,687,363,732,435,686,458,659,416])
 segment([674,450,702,408,850,489,813,514])
 segment([308,335,414,268,457,308,358,375])
 segment([250,474,320,322,377,348,297,490])
 segment([383,300,466,138,596,155,551,272,477,330])
 segment([185,508,244,509,266,475,318,483,337,515,808,513,833,487,899,478,921,510,1211,498,1310,469,1511,517,1304,571,1212,545,905,541,886,577,814,562,806,540,329,545,319,581,242,566,183,563])

func support(boot:Stride.Boot,hip:Vector2,front:bool,spin:Motion.Turn)->void:
 var sole:=Vector2(667,985) if front else Vector2(151,990)
 var ankle:=Vector2(667,921) if front else Vector2(151,918)
 var contact:=spin.plant(boot.contact,front,.165)
 var pitch:float=(boot.sole-boot.ankle).angle_to(contact-boot.hinge)
 var foot:=pin(sole,contact,clampf(pitch,-atan2(maxf(0.,-contact.y),.08),atan2(maxf(0.,-contact.y),.16)))
 if front: rigid_pair(Vector2(607,582),Vector2(727,683),ankle,hip+Vector2(.084,.093),foot*ankle,1.)
 else: rigid_pair(Vector2(423,614),Vector2(306,727),ankle,hip+Vector2(-.085,.129),foot*ankle,1.)
 put(foot)

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var t:float=m.seconds
 var spin:=m.swivel
 var busy:float=smoothstep(0.,.55,absf(m.stroke.x)+absf(m.stroke.y))
 var rest:float=(1.-m.weight)*(1.-busy)
 var beat:float=sin(t*2.35)*rest
 var check:float=Motion.Homunculus.pulse(t,5.6,.7,.32)*rest
 # Dos apoyos por ciclo. Los brazos siguen al torso con un pequeño retraso.
 var walk:float=m.weight*(1.-spin.yaw)*(1.-busy)
 var step:float=walk*tanh(3.2*(s.boots[1].contact.x-s.boots[0].contact.x))
 var settle:float=walk*cos(2.*m.gait-.25)
 var swing:float=walk*sin(m.gait-.55)
 var follow:float=walk*cos(2.*m.gait-1.05)
 var low:bool=m.hunt_move==T.Move.LOW
 var cut:bool=m.hunt_move==T.Move.CUT
 var pull:float=m.stroke.x
 var hit:float=0.
 var strength:float=m.strike_weight()
 var key:float=m.strike_key()
 if key>0.:
  hit=smoothstep(13.,Motion.CONTACT,key)*(1.-smoothstep(Motion.RELEASE,40.,key))*strength
 var slam:bool=m.hunt_move==T.Move.SLAM
 var feint:bool=m.hunt_move==T.Move.FEINT
 # En el corte, el apoyo trasero absorbe la palanca del agarre ancho.
 var advance:float=.22 if slam else (.165 if m.hunt_move==T.Move.THRUST else (.055 if low or feint else -.10))
 var shift:float=.014*beat+.009*step+.045*m.balance.y+.09*m.body.w+advance*hit-.04*pull
 var drop:float=.007*settle+.009*beat+.6*m.balance.z+.32*m.body.y+.036*m.landing+.04*m.intensity
 var hip:=spin.socket(Vector2(shift,-.527+drop+(.075 if low else .033)*hit),.012)
 var lean:float=.022*beat-.017*step+.23*m.body.x+.13*m.balance.x+.06*hit-.08*pull
 lean=lerpf(lean,-.51,spin.yaw)
 var chest:=pin(ROOT,hip,lean)
 support(s.boots[1],hip,true,spin)
 support(s.boots[0],hip,false,spin)
 var trail:float=walk*sin(m.gait-1.05)
 var recoil:float=.0
 if key>0.:
  recoil=smoothstep(18.,26.,key)*(1.-smoothstep(28.,42.,key))*strength
 var drag:float=.18*spin.transfer-.09*pull+.16*hit-.11*recoil
 fabric(pin(ROOT,hip,.36*lean),ROOT,395.,.115*trail+.55*drag,.052,t*3.1)
 put(chest)
 fabric(chest,Vector2(513,207),390.,.13*walk+.068*trail+drag-.42*lean,.083+.035*walk,t*4.1-.7)
 put(chest)
 var neck:=Vector2(646,178)
 var focus:float=.057*hit if low else -.028*hit
 var head:=pin(neck,chest*neck,lean*.18+.03*rest*sin(t*2.35-.7)+focus-.12*check+.21*spin.lead)
 put(head)
 crown=head*Vector2(694,16)
 eye=head*Vector2(746,162)
 var angle:float=.046*sin(t*2.35-.65)*rest+.018*swing-.006*follow-.1*check-.52*spin.yaw
 angle+=pull*(.19 if low else (-.48 if cut else .08))
 if slam: angle-=.68*pull
 if feint: angle-=.22*pull*sin((key if key>0. else m.frame)*.33)
 var target:float=.44 if low else (.15 if cut else -.055)
 if slam: target=.21
 if feint: target=-.14
 angle=lerpf(angle,target,hit)
 hand=hip+Vector2(.35-.105*pull-.18*spin.yaw,.055+.016*beat-.045*check)
 hand+=Vector2(-.018*swing,.009*swing+.006*follow-.004*settle)
 if slam: hand.y-=.088*pull
 if hit>0.:
  hand.x=lerpf(hand.x,T.span(m.hunt_move,T.LANCER)/1.86+.018-(POINT-GRIP).rotated(angle).x*unit,hit)
  hand.y=lerpf(hand.y,-.46 if low else (-.41 if cut else -.535),hit)
 # Al cambiar de perfil el asta pasa por la vertical del apoyo.
 var cross:float=spin.yaw
 angle=lerpf(angle,-PI*.5-(POINT-GRIP).angle(),cross)
 hand=hand.lerp(Vector2(0.,-.82),cross)
 var lance:=pin(GRIP,hand,angle)
 var socket:Vector2=chest*SHOULDER
 var forward:Vector2=(lance*WRIST)-socket
 var length:float=(SHOULDER.distance_to(ELBOW)+ELBOW.distance_to(WRIST))*unit
 var target_wrist:Vector2=socket+forward.limit_length(length-.004)
 lance.origin+=(target_wrist-lance*WRIST)*(1.-cross)
 # El regatón roza la losa al recoger la lanza sin hundirse en ella.
 var heel:float=(lance*Vector2(183,563)).y+.006
 lance.origin.y-=.5*(heel+sqrt(heel*heel+.00016))
 # Los dos puños conservan sus puntos de apoyo en la misma asta.
 var back:Vector2=chest*REAR_SHOULDER
 var radius:float=(REAR_SHOULDER.distance_to(REAR_ELBOW)+REAR_ELBOW.distance_to(REAR_WRIST))*unit-.008
 var delta:Vector2=lance*REAR_WRIST-back
 lance.origin+=(delta.limit_length(radius)-delta)*(1.-cross)
 hand=lance*GRIP
 tip=lance*POINT
 rigid_pair(SHOULDER,ELBOW,WRIST,socket,lance*WRIST,-1.)
 rigid_pair(REAR_SHOULDER,REAR_ELBOW,REAR_WRIST,back,lance*REAR_WRIST,1.)
 put(chest)
 put(lance)
 # Las instancias previas a la recarga aún tienen el puño separado.
 if cursor+1<ends.size(): put(lance)
 flare=m.flare
 assert(cursor+1==ends.size())

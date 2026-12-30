extends "res://scripts/guard_skin.gd"

const T=Motion.Tactics
const ROOT:=Vector2(589,569)
const FIST:=Vector2(987,549)
const POINT:=Vector2(1229,345)
const SHOULDER:=Vector2(768,369)
const ELBOW:=Vector2(786,514)
const WRIST:=Vector2(948,548)

func segment(coords:Array)->void:
 piece(polygon(coords),Color.WHITE)
 ends.append(src.size())

func sentry()->void:
 art=texture_for(T.SOLDIER)
 unit=scale_for(T.SOLDIER)
 origin=-base_for(T.SOLDIER)*unit
 size=art.get_size()*unit
 center_x=origin.x+size.x*.5
 # Apoyos. El faldón cubre el extremo superior de ambos fémures.
 segment([740,635,797,626,938,732,884,792,736,684])
 segment([797,948,838,764,889,726,938,752,856,956])
 segment([789,933,856,935,895,1033,1014,1087,1009,1138,749,1134])
 segment([389,824,454,748,532,680,471,831,411,874])
 segment([267,953,408,793,463,841,319,979])
 segment([174,1077,256,937,323,967,288,1040,397,1105,391,1156,165,1151])
 # Pañuelo, caja torácica, faldones y cinturón.
 segment([70,491,191,298,396,136,675,175,680,269,627,300,579,328,523,356,468,376,433,397,381,449,309,508,173,636])
 segment([542,472,601,357,687,278,719,209,805,202,847,229,903,331,819,487,804,404,727,485,637,537,562,513])
 segment([348,818,457,695,478,601,679,565,790,611,821,671,756,644,744,680,815,727,792,888,750,843,492,1057,376,927,419,867,519,691])
 segment([432,650,513,473,694,510,701,606,565,624,543,688])
 segment([695,228,756,39,949,30,1044,189,949,318,857,249,815,254,777,222])
 # Brazo libre, antebrazo y dedos.
 segment([444,423,461,381,558,352,633,303,682,277,714,292,727,332,694,350,569,397,508,455,474,448])
 segment([297,616,348,525,428,435,440,412,482,411,495,442,413,553,376,632,346,615])
 segment([278,668,305,619,323,607,353,603,380,626,398,635,394,651,359,656,345,680,314,678,291,691])
 # Los dos dedos del fondo se solapan en la ilustración.
 segment([239,692,298,654,320,668,298,706,331,777,272,761])
 segment([318,676,331,651,357,655,345,712,373,760,337,757,317,725])
 segment([375,655,384,633,425,654,421,697,389,724,397,674])
 # La mano armada y el acero comparten una transformación.
 segment([746,511,775,411,817,462,808,485,832,500,784,556])
 segment([767,534,793,479,963,509,947,581,839,565])
 segment([903,604,939,521,997,475,989,453,1239,330,1247,356,1066,508,1088,543,982,617])

func support(boot:Stride.Boot,hip:Vector2,front:bool,spin:Motion.Turn,step:float)->void:
 var sole:=Vector2(824,1118) if front else Vector2(247,1135)
 var ankle:=Vector2(826,947) if front else Vector2(291,958)
 var contact:=spin.plant(boot.contact,front,.16)
 # En la zancada larga el pie delantero recibe el peso y el trasero
 # despega al agotarse la extensión. Se mantiene la inclinación del zapato.
 var pitch:float=(boot.sole-boot.ankle).angle_to(contact-boot.hinge)
 if front:
  contact.x+=step
 else:
  var draw_in:float=maxf(0.,hip.x-.295-contact.x)
  contact.x+=draw_in
  contact.y-=.042*sin(PI*clampf(draw_in/.42,0.,1.))
 var foot:=pin(sole,contact,clampf(pitch,-atan2(maxf(0.,-contact.y),.08),atan2(maxf(0.,-contact.y),.16)))
 if front: rigid_pair(Vector2(753,660),Vector2(879,759),ankle,hip+Vector2(.134,.084),foot*ankle,1.)
 else: rigid_pair(Vector2(491,718),Vector2(428,833),ankle,hip+Vector2(-.084,.126),foot*ankle,1.)
 put(foot)

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var spin:=m.swivel
 var t:float=m.seconds
 var wind:float=m.stroke.x
 var hit:float=0.
 var follow:float=0.
 var strength:float=m.strike_weight()
 var key:float=m.strike_key()
 if key>0.:
  var start:float=9.5 if m.hunt_move==T.Move.SLAM else 11.
  hit=smoothstep(start,Motion.CONTACT,key)*(1.-smoothstep(Motion.RELEASE,45.,key))*strength
  follow=smoothstep(Motion.CONTACT,Motion.RELEASE,key)
 var walk:float=m.weight*(1.-spin.yaw)*(1.-clampf(hit+wind,0.,1.))
 var sway:float=walk*sin(m.gait-.5)
 var rest:float=(1.-walk)*(1.-hit)
 var pulse:float=sin(t*2.15)*rest
 var halt:float=Motion.Homunculus.pulse(t,5.3,.68,.32)*rest
 var angle:float=-.69+.095*sin(t*2.15-.7)*rest+.09*sway-.17*halt
 var strike:float=.24
 var level:float=-.46
 var load:float=-.88
 match m.hunt_move:
  T.Move.LOW:
   strike=.35
   level=-.235
   load=.42
  T.Move.THRUST:
   strike=-.04
   level=-.55
   load=.25
  T.Move.RISE:
   strike=-.74
   level=-.86
   load=1.12
  T.Move.SLAM:
   strike=.34
   level=-.32
   load=-1.38
 # La muñeca sigue el arco después del contacto sin alargar la hoja.
 if m.hunt_move==T.Move.RISE: strike-=.14*follow
 elif m.hunt_move!=T.Move.THRUST: strike+=.16*follow
 angle=lerp_angle(angle,strike,hit)+load*wind*(1.-smoothstep(.65,1.,hit))
 var blade:float=POINT.distance_to(FIST)*unit
 var reach:float=T.span(m.hunt_move,T.SOLDIER)/1.86+.012 if key>0. else 0.
 # Mantener la hoja por delante de la visera durante la carga.
 angle=maxf(angle,-1.48)
 # La cadera y el paso aportan la distancia que falta al brazo armado.
 var push:float=clampf(reach-blade*cos(strike)-.48,.05,.55)
 var drop:float=clampf(level+.51,-.04,.094)
 var transfer:float=smoothstep(5.,Motion.CONTACT,key)*(1.-smoothstep(30.,45.,key))*strength
 var hip:=spin.socket(Vector2(.013*pulse+.012*sway-.055*wind+push*transfer,-.53+.01*pulse+.009*walk*cos(2.*m.gait)+drop*hit+.04*m.intensity+.03*m.landing),.01)
 var lean:float=.031*pulse+.028*sway-.12*wind+(.22+1.65*drop)*hit+.19*m.body.x
 lean=lerpf(lean,-.746,spin.yaw)
 var chest:=pin(ROOT,hip,lean)
 var step:float=maxf(0.,push-.12)*transfer*(1.-spin.yaw)
 support(s.boots[1],hip,true,spin,step)
 support(s.boots[0],hip,false,spin,0.)
 var drag:float=.13*walk+.08*walk*sin(m.gait-1.)+.18*spin.transfer+.19*hit-.11*wind
 fabric(chest,Vector2(686,256),550.,drag-.56*lean,.09+.035*walk,t*4.)
 put(chest)
 fabric(pin(ROOT,hip,.5*lean),ROOT,422.,drag*.48+.21*hit,.055,t*3.)
 put(chest)
 var neck:=Vector2(827,234)
 var head:=pin(neck,chest*neck,.18*lean+.035*sin(t*2.15-.8)*rest-.11*halt+.21*spin.lead+.19*drop*hit)
 put(head)
 crown=head*Vector2(861,62)
 eye=head*Vector2(941,208)
 var shoulder:=Vector2(689,310)
 var elbow:=Vector2(470,420)
 var wrist:=Vector2(341,619)
 # Soltar el balanceo antes de que los pies reinicien el ciclo al frenar.
 var pace:float=walk*smoothstep(.28,.92,walk)
 var stride:float=pace*cos(m.gait-.08)
 var trailing:float=pace*cos(m.gait-.67)
 # El contrapeso empieza antes del corte y vuelve sin un segundo tirón.
 var lift:float=0.
 if key>0.:
  lift=smoothstep(6.,Motion.CONTACT+2.,key)*(1.-smoothstep(27.,45.,key))*strength
 # Cuando el brazo avanza, el antebrazo se recoge. Al volver, cae por su peso.
 var upper_angle:float=-.095+.16*lean+.015*pace-.060*stride+.025*pulse-.055*wind-.10*spin.lead
 var bend:float=1.04-.10*pace+.133*trailing+.038*pulse+.07*halt-.096*wind
 var low:bool=m.hunt_move in [T.Move.LOW,T.Move.SLAM]
 upper_angle=lerpf(upper_angle,.28 if low else .16,lift)
 bend=lerpf(bend,1.29,lift)
 var arm:=pin(shoulder,chest*shoulder,upper_angle)
 var lower_angle:float=upper_angle+(elbow-shoulder).angle()-(wrist-elbow).angle()-bend
 var fore:=pin(elbow,arm*elbow,lower_angle)
 var palm_angle:float=.34*lower_angle+.025*trailing+.032*sin(t*2.15-.95)*rest-.05*wind
 put(arm)
 put(fore)
 var palm:=pin(wrist,fore*wrist,palm_angle)
 put(palm)
 # Una instancia anterior a la recarga en caliente aún tiene la mano entera.
 if ends.size()-cursor>4:
  var grip:float=.07+.085*trailing+.055*sin(2.15*t-1.3)*rest+.29*wind-.15*lift+.12*halt
  var knuckle:=Vector2(298,676)
  put(pin(knuckle,palm*knuckle,palm_angle-.73*grip))
  knuckle=Vector2(337,667)
  put(pin(knuckle,palm*knuckle,palm_angle-grip-.046*sin(2.15*t-1.8)))
  knuckle=Vector2(388,646)
  put(pin(knuckle,palm*knuckle,palm_angle+.72*grip))
 hand=hip+Vector2(.37-.052*sway-.105*wind,.008+.028*sin(t*2.15-.65)*rest-.068*halt+.02*sway+.074*load*wind)
 hand=hand.lerp(Vector2(reach,level)-Vector2.from_angle(strike)*blade,hit)
 if m.hunt_move in [T.Move.SLAM,T.Move.CUT]:
  # Mantener el filo delante de la cara al levantar la muñeca.
  var margin:float=eye.x+.095-hand.x-blade*cos(angle)
  hand.x+=.5*(margin+sqrt(margin*margin+.0004))
 # Incluso en la salida de un mazazo, pasar el filo por el eje del giro.
 var fold:float=spin.yaw
 hand=hand.lerp(Vector2(0.,-.56),fold)
 angle=lerp_angle(angle,-PI*.5,fold)
 var knife:=pin(FIST,hand,angle-(POINT-FIST).angle())
 var socket:Vector2=chest*SHOULDER
 var reach_arm:float=(SHOULDER.distance_to(ELBOW)+ELBOW.distance_to(WRIST))*unit
 var wrist_goal:Vector2=wrist_target(socket,knife*WRIST,reach_arm)
 knife.origin+=wrist_goal-knife*WRIST
 hand=knife*FIST
 tip=knife*POINT
 rigid_pair(SHOULDER,ELBOW,WRIST,socket,wrist_goal,-1.)
 put(knife)
 flare=m.flare
 assert(cursor+1==ends.size())

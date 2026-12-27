extends RefCounted

const ART=preload("res://art/conceptos/Ratero_de_la_Cripta_Enemigo_v5.png")
const BaseSkin=preload("res://scripts/homunculus_skin.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const Stride=preload("res://scripts/rival_stride.gd")
const Knife=Motion.Ratero
const U:=1./1040.
const HIP:=Vector2(520,675)
const NECK:=Vector2(763,373)
const ARM:=.216
const FOREARM:=.246
const FIST:=Vector2(333,769)
const TIP:=Vector2(94,781)
var src:=PackedVector2Array()
var uv:=PackedVector2Array()
var shade:=PackedVector2Array()
var vertices:=PackedVector2Array()
var faces:=PackedInt32Array()
var masks:=PackedColorArray()
var colors:=PackedColorArray()
var ends:=PackedInt32Array([0])
var cursor:int
var hood:Vector2
const EAR:=Vector2(925,331)
const JAW:=Vector2(985,437)
var ear_tip:Vector2
var chin:Vector2
var eye:Vector2
var lid:float
var gaze:Vector2
var tip:Vector2
var hand:Vector2
var gleam:float
var glint:float
var trail:=PackedVector2Array()
var flash:float
var free_wrist:Vector2
var knife_elbow:Vector2
var knees:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO])

func cut(coords:Array,depth:float=1.)->void:
 var poly:=PackedVector2Array()
 for i:int in range(0,coords.size(),2):
  var v:=Vector2(coords[i],coords[i+1])
  poly.append(v)
  uv.append(v/ART.get_size()+Vector2(6,0))
  shade.append(v/ART.get_size()-Vector2(2,0))
  masks.append(Color(depth,depth,depth))
 var indices:=Geometry2D.triangulate_polygon(poly)
 assert(not indices.is_empty())
 for index:int in indices: faces.append(src.size()+index)
 src.append_array(poly)
 ends.append(src.size())

func patch(coords:Array,depth:float)->void:
 var first:=src.size()
 cut(coords,depth)
 for i:int in range(first,src.size()):
  var v:Vector2=Vector2(663,341)+(src[i]-Vector2(450,550))*.145
  uv[i]=v/ART.get_size()+Vector2(6,0)
  shade[i]=v/ART.get_size()-Vector2(2,0)

func _init()->void:
 # El interior oculto usa la misma tela de la espalda. Los UV del
 # pliegue se toman de una zona opaca para no arrastrar la daga original.
 patch([230,608,377,363,570,304,662,514,612,661,425,721,332,823,356,746,263,865,278,792,183,909,226,740,151,783],.76)
 cut([110,713,222,475,436,304,631,261,530,360,382,407,310,490,287,600,246,708,175,778,112,767])
 cut([416,505,499,467,420,753,353,871,306,938,211,990,56,1037,155,822,247,814,282,821,351,828,398,788,409,724,379,691],.86)
 # Mano libre lejana, en tres tramos.
 cut([790,471,879,473,948,655,936,716,885,691,822,608],.81)
 cut([893,637,941,660,1075,857,1113,930,1038,970,979,839,913,714],.86)
 cut([1004,876,1075,864,1133,977,1197,1040,1153,1178,986,1161,972,1025,1033,945],.93)
 # Pierna adelantada.
 cut([563,688,688,658,817,683,903,732,923,768,876,790,824,765,687,773,588,803],.9)
 cut([856,733,913,735,945,772,876,914,877,938,836,1031,837,1121,745,1136,741,1068,787,976,777,915,814,914,835,784],.93)
 cut([738,1081,822,1077,851,1128,885,1146,1031,1183,1034,1227,730,1231,719,1109])
 # Pierna trasera.
 cut([435,802,480,820,441,906,417,950,352,987,328,955,384,867,403,829])
 cut([364,916,417,945,360,991,263,1024,215,1072,122,1166,63,1131,157,1018,212,965,235,993,289,965])
 cut([69,1109,152,1122,132,1153,198,1226,21,1236,27,1131])
 # Torso, cinturón y extremo móvil de la faja.
 patch([462,419,589,340,731,428,681,542,665,696,541,733,439,609],.92)
 cut([416,610,493,458,579,411,574,358,353,393,486,267,692,173,837,230,826,476,887,530,881,608,755,590,686,535,592,596,640,649,759,657,728,810,589,889,558,829,478,850,405,811])
 cut([459,572,647,598,652,661,558,727,525,850,405,842,408,732])
 cut([485,744,550,711,592,745,562,829,616,1006,552,1111,390,1184,461,948])
 # El hueco oscuro de la boca queda detrás de los dientes.
 patch([977,428,1044,437,1040,451,1022,462,975,451],.24)
 cut([646,240,811,180,1005,155,1174,356,1100,480,1053,437,1046,444,1026,442,1009,444,990,431,952,424,937,459,910,486,897,576,724,454,703,339])
 cut([940,420,982,419,1009,443,1024,442,1046,444,1040,466,1037,490,1012,492,971,465,939,459])
 # Cubrir la oreja en la capucha con tela de la propia capucha.
 patch([736,295,779,279,815,281,906,293,943,321,934,356,901,351,891,361,878,357,880,337,795,299,755,300],.32)
 cut([741,294,768,282,798,282,897,294,921,309,942,333,934,356,903,352,889,361,881,353,882,337,797,299,755,296])
 # Brazo cercano y puño solidario al mango.
 cut([338,459,433,410,573,361,657,340,603,409,505,457,422,481,374,516,337,513])
 cut([351,442,413,468,386,544,358,637,391,714,305,741,277,669,305,566])
 cut([72,771,200,784,265,762,272,730,294,726,301,697,370,689,385,730,421,730,420,786,359,822,279,812,211,815,111,801])
 vertices.resize(src.size())
 colors.resize(src.size())

func put(matrix:Transform2D)->void:
 for i:int in range(ends[cursor],ends[cursor+1]): vertices[i]=matrix*src[i]
 cursor+=1

func pin(source:Vector2,target:Vector2,angle:float)->Transform2D:
 return BaseSkin.pin(source,target,angle,U)

func limb(a:Vector2,b:Vector2,p:Vector2,q:Vector2)->void:
 put(BaseSkin.bone(a,b,p,q,U))

func leg(boot:Stride.Boot,hip:Vector2,front:bool,air:float,spin:Motion.Turn)->void:
 var pitch:float=(boot.sole-boot.ankle).angle_to(boot.contact-boot.hinge)
 var contact:=spin.plant(boot.contact,front,.179,true)
 # El talón de atrás se recoge bajo el muslo y la rodilla delantera
 # protege el vientre en el aire. En el suelo manda el apoyo del juego.
 contact+=(Vector2(.046,-.062)*air if front else Vector2(.093,-.126))*air
 pitch+=(-.15 if front else .47)*air
 var sole:=Vector2(796,1207) if front else Vector2(102,1214)
 var ankle:=Vector2(790,1106) if front else Vector2(110,1137)
 # Limitar el giro por la puntera y el talón reales de la V5.
 pitch=clampf(pitch,-atan2(-contact.y,.055),atan2(-contact.y,.213 if front else .06))
 # Las dos botas tienen punteras de distinto largo. Centrar las plantas,
 # no los tobillos, justo cuando la bota de atrás toma el peso.
 contact.x-=(.078 if front else .002)*spin.yaw
 var foot:=pin(sole,contact,pitch)
 var hinge:=foot*ankle
 # La bota sigue la tibia hasta el tobillo. Al estirar la rodilla,
 # amortiguar el límite geométrico para que no salte entre dos cuadros.
 var axis:=hinge-hip
 var distance:=axis.length()
 var half:=.302 if front else .287
 var surplus:=half*half-distance*distance*.25
 var bend:=sqrt(.5*(surplus+sqrt(surplus*surplus+.00009)))
 var forward:=Vector2(axis.x,maxf(.13,axis.y)).orthogonal().normalized()
 var joint:=hip.lerp(hinge,.48)+forward*bend*(1. if front else .81)
 # La rodilla absorbe la caída antes de llegar al suelo.
 joint=joint.lerp(Vector2(.153 if front else -.153,-.288+spin.transfer*.034),spin.yaw)
 if joint.y>-.11: joint.y=-.11+.056*tanh((joint.y+.11)/.056)
 knees[int(front)]=joint
 if front:
  limb(Vector2(577,707),Vector2(888,753),hip,joint)
  limb(Vector2(888,753),ankle,joint,hinge)
 else:
  limb(Vector2(455,829),Vector2(375,948),hip,joint)
  limb(Vector2(375,948),ankle,joint,hinge)
 put(foot)

func grip(shoulder:Vector2,angles:Vector4)->Transform2D:
 var elbow:=shoulder+Vector2.from_angle(deg_to_rad(angles.x))*ARM
 var flex:=clampf(angles.x-angles.y,10.,146.)
 var angle:=deg_to_rad(angles.z-177.)
 # Limitar el descenso por rotación del antebrazo. Corregir sólo la
 # posición del puño encogía el brazo al pasar el filo junto al suelo.
 var clearance:=maxf(.05,.024+(TIP-FIST).rotated(angle).y*U)
 var limit:=asin(clampf((-clearance-elbow.y)/FOREARM,-1.,1.))
 var pitch:=deg_to_rad(angles.x-flex)
 if pitch>limit and pitch<PI-limit: pitch=limit
 var fist:=elbow+Vector2.from_angle(pitch)*FOREARM
 return pin(FIST,fist,angle)

func face(collar:Transform2D,tilt:float,m:Motion,breath:float,quiet:float,listen:float)->void:
 var t:=m.seconds
 var strain:=clampf(m.stroke.x*1.35+m.stroke.y,0.,1.)
 var tired:=m.live.fatigue if m.live!=null else 0.
 var pant:=Knife.Curves.pant(t)*tired
 var flinch:=clampf(m.intensity+m.effort.y,0.,1.)
 var check:=Knife.Curves.pulse(t,5.63,.18,.24)*quiet
 var nod:=.46*tilt+.48*m.detail.x-.018*breath-.085*check+.054*m.stroke.x-.058*flinch
 nod=lerp_angle(nod,-.035,m.swivel.lead)-.012*m.swivel.transfer
 var skull:=pin(NECK,collar*NECK,nod)
 hood=skull*Vector2(905,340)
 put(skull)
 put(skull)
 # Respirar por la boca entre golpes y apretar los dientes al armar.
 var gape:=clampf(.065+.052*breath+.055*pant+.06*tired+.23*m.stroke.y+.19*flinch-.08*strain,0.,.32)
 var jaw:=pin(JAW,skull*JAW,nod+gape)
 put(jaw)
 chin=jaw*Vector2(1027,479)
 put(skull)
 # Primero orienta la oreja. El hocico sigue el ruido con retraso.
 var twitch:=Knife.Curves.pulse(t,5.63,.125,.067)-.44*Knife.Curves.pulse(t,5.63,.195,.054)
 var flick:=Knife.Curves.pulse(t,3.83,.69,.083)
 var ear_angle:=.28*listen+.19*twitch*quiet+.18*flick-.18*strain-.12*flinch
 ear_angle+=.034*sin(t*3.1-.6)-.12*m.weight+.065*m.weight*sin(m.gait*2.-1.1)
 ear_angle-=.18*m.swivel.transfer
 var ear:=pin(EAR,skull*EAR,nod+ear_angle)
 put(ear)
 ear_tip=ear*Vector2(746,293)
 eye=skull*Vector2(1045,385)
 gaze=Vector2(.009,.004).rotated(nod)
 lid=quiet*Knife.Curves.pulse(t,4.27,.47,.045)
 glint=(.55+.10*breath+.18*listen+.36*m.flare)*(1.-lid)

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var t:=m.seconds
 var breath:=sin(3.1*t+.36*sin(1.48*t))
 var quiet:=(1.-m.weight)*(1.-smoothstep(.0,.32,m.stroke.x+m.stroke.y))*(1.-m.intensity)
 var listen:=Knife.Curves.pulse(t,5.63,.13,.21)*quiet
 # El hombro contrario sigue al pie que llega delante. La posición
 # efectiva incluye la frenada y también sirve al caminar hacia atrás.
 var lead:=s.boots[1].contact.x-s.boots[0].contact.x
 var swing:=m.weight*tanh(lead/(.236+.12*m.run))
 var stride:=m.weight*sin(m.gait-.45)
 var lag:=m.weight*sin(m.gait-1.09)
 var back:=m.weight*maxf(0.,-m.live.momentum) if m.live!=null else 0.
 var arm:=smoothstep(.0,.68,m.stroke.y)
 var coil:=clampf(m.stroke.x*1.35,0.,1.)
 var lift:=m.effort.x
 var test_blade:=Knife.Curves.pulse(t,7.4,.18,.27)*quiet
 var sense:=Knife.Curves.pulse(t,5.63,.18,.24)*quiet
 var hip:Vector2=s.boots[0].hip.lerp(s.boots[1].hip,.5)+Vector2(0,-.11)
 # El peso cae en el apoyo, cruza la pelvis y sólo después llega al hombro.
 hip+=Vector2(.009*swing-.024*back-.025*coil+.042*arm+.012*sense,
  .005*m.weight*cos(2.*m.gait-.78)+.012*coil+.026*m.landing-.009*listen)
 # Alcanzar el borde del golpe desde la cadera sin alargar la daga ni
 # separar el hombro. La mano vuelve con la recuperación de la guardia.
 if m.state==Motion.State.ATTACK:
  hip.x+=.057*smoothstep(14.,23.,m.frame)*(1.-smoothstep(27.,36.,m.frame))
 # Elevar el centro de gravedad al pasar sobre el apoyo y absorber
 # la siguiente pisada sin despegar la planta que sostiene el peso.
 var walk:=m.weight*(1.-m.run)
 hip.y-=walk*(.029+.009*cos(2.*m.gait-.45))
 var tilt:=.62*(m.balance.x-.07)+.46*m.body.x+.012*breath
 tilt+=-.042*walk+.032*m.run*m.weight-.056*back-.034*listen+.03*coil-.024*lift
 var spin:=m.swivel
 # Preparar el apoyo que enlaza el perfil con las vistas de giro.
 hip=spin.paired(hip,-.014)
 hip.y+=.043*spin.yaw+.013*spin.transfer
 var gaze_tilt:=tilt
 tilt=lerpf(tilt,-.77,spin.yaw)
 var body:=pin(HIP,hip+Vector2(0,.007*breath),tilt)
 var collar:=body
 # El cuello viaja con la costura, con el centro de la capucha entre
 # ambos hombros en el cambio de apoyo.
 collar.origin.x-=.089*spin.yaw
 # Compensar el arco ascendente del cuello al pasar sobre cada pie.
 # La misma corrección llega a la costura bajo la capucha.
 collar.origin.y+=.038*spin.transfer*spin.transfer+.008*spin.yaw
 var flutter:=.045*sin(m.seconds*3.7)+.095*stride+.21*m.weight+.22*m.effort.x+.13*m.stroke.y
 var clasp_at:=body*Vector2(538,343)+Vector2(.169,.009)*spin.yaw
 var cape:=pin(Vector2(538,343),clasp_at,lerp_angle(tilt+flutter*.64,-.78,spin.yaw))
 # El extremo del manto conserva el impulso después del paso.
 var tail:=.04*spin.yaw+.095*lag+.061*sin(t*3.7-.85)+.13*lift-.14*back
 for part:int in range(3):
  for i:int in range(ends[cursor],ends[cursor+1]):
   var v:=src[i]
   # Guardar el forro detrás del costado cuando el manto se recoge.
   v.x=lerpf(v.x,538.+(v.x-538.)*.69,spin.yaw)
   var anchor:=Vector2(538,343)
   var fold:=smoothstep(83.,685.,v.y-anchor.y)
   var point:=cape*(anchor+(v-anchor).rotated(tail*fold))
   point.x=lerpf(point.x,hip.x,spin.yaw*fold*.68)
   vertices[i]=point
  cursor+=1
 # Dar alcance con el hombro y una transferencia de peso. La
 # longitud de los dos segmentos se conserva desde la guardia.
 var shoulder:=body*Vector2(566,398)+Vector2(.092*arm-.018*coil+.012*swing,.006*lag-.011*lift)
 # Hombro, codo y muñeca cambian de sentido en instantes distintos.
 var carry:=Vector4(-13.*swing,-9.*swing-4.*lag,-7.*lag,0.)
 carry+=Vector4(-5.,-29.,-17.,0.)*m.weight
 carry+=Vector4(3.6*breath,-6.*sin(t*3.1-.57),7.*sin(t*3.1-1.03),0.)
 carry+=Vector4(8.,-23.,-43.,0.)*test_blade+Vector4(-7.,-4.,12.,0.)*listen
 carry+=Vector4(-6.,-9.,-21.,0.)*back+Vector4(6.,-5.,-4.,0.)*m.run*m.weight
 carry+=Vector4(.55,-.92,1.3,0.)*sin(t*36.)*coil
 carry+=Vector4(17.,-55.,-39.,0.)*(m.tuck+m.effort.z)+Vector4(12.,17.,22.,0.)*m.intensity
 # Amortiguar el braceo en el contacto. La carrera no debe cambiar
 # la altura del filo en función del pie que estuviera en apoyo.
 carry*=(1.-arm)*(1.-.8*coil)
 var angles:=Knife.REST+m.knife+carry
 shoulder=spin.paired(shoulder,-.126)
 angles=angles.lerp(Vector4(101.+5.*spin.transfer,47.+4.*spin.transfer,90.,0.),spin.yaw)
 var blade:=grip(shoulder,angles)
 # El codo cierra el recorrido del puño sin alargar el antebrazo.
 var near:=shoulder+Vector2.from_angle(deg_to_rad(angles.x))*ARM
 var target:=blade*FIST
 if spin.yaw>0.:
  var dx:=clampf(-near.x/FOREARM,-1.,1.)
  var forearm:=lerp_angle((target-near).angle(),acos(dx),spin.yaw*spin.yaw)
  blade.origin+=near+Vector2.from_angle(forearm)*FOREARM-target
 hand=blade*FIST
 tip=blade*TIP
 knife_elbow=near
 # El codo cuelga cerca de las costillas. La mano se adelanta
 # doblando el brazo y se repliega al descargar la daga.
 var brace:=clampf(.76*m.weight+.88*arm+.49*coil+.53*lift,0.,1.)
 var counter:=deg_to_rad(m.knife.w)+.24*swing-.21*m.tuck-.14*lift
 counter+=.10*back-.12*sense-.043*breath+.08*m.intensity
 var far:=spin.paired(body*Vector2(792,505),.12)
 far.y=lerpf(far.y,shoulder.y,spin.yaw)
 var elbow:=far+Vector2.from_angle(lerpf(1.34+.42*brace+counter,1.39,spin.yaw))*lerpf(.165,.201,spin.yaw)
 var fold:=.085*lag-.16*back-.12*m.run*m.weight-.22*test_blade
 var pitch:=.52-1.05*brace+.63*counter+.055*sin(t*3.1-.55)+fold
 pitch=lerpf(pitch,2.39-.14*spin.transfer,spin.yaw)
 var wrist:=elbow+Vector2.from_angle(pitch)*.211
 # La mano libre recoge el pomo al cruzar el eje y lo suelta al abrir
 # la guardia. El puño que sostiene la daga permanece por delante.
 var clasp:=smoothstep(.22,.96,spin.yaw)
 wrist=wrist.lerp(hand+Vector2(.022,-.073),clasp)
 free_wrist=wrist
 limb(Vector2(816,527),Vector2(917,680),far,elbow)
 limb(Vector2(917,680),Vector2(1056,914),elbow,wrist)
 # Al cargar, los dedos de la mano libre se cierran sobre la palma.
 var palm_angle:=lerp_angle(.46*pitch-.41-.39*brace+.09*sin(t*3.1-.93),.4,clasp)
 var palm:=BaseSkin.pin(Vector2(1056,914),wrist,palm_angle,U*.86)
 var curl:=.12+.17*brace+.07*sin(3.1*m.seconds-1.2)+.4*coil+.11*lift+.18*listen
 for i:int in range(ends[cursor],ends[cursor+1]):
  var v:=src[i]
  v.x=lerpf(v.x,1071.,curl*smoothstep(990.,1130.,v.y))
  v.y-=clasp*.66*maxf(0.,v.y-995.)
  vertices[i]=palm*v
 cursor+=1
 leg(s.boots[1],spin.paired(body*Vector2(581,705),.054),true,m.effort.x,spin)
 leg(s.boots[0],spin.paired(body*Vector2(477,763),-.054),false,m.effort.x,spin)
 for part:int in range(2):
  for i:int in range(ends[cursor],ends[cursor+1]):
   var v:=src[i]
   # El borde del cuello acompaña la capucha. La tela que cubre el
   # hombro libre sigue el brazo al recoger el puño contra la faja.
   var seam:=1.-smoothstep(NECK.y,HIP.y,v.y)
   var sleeve:=smoothstep(715.,841.,v.x)*smoothstep(423.,525.,v.y)
   vertices[i]=body*v+(collar.origin-body.origin)*seam+Vector2(-.151,.06)*sleeve*spin.yaw
  cursor+=1
 put(body)
 var knot:=body*Vector2(524,764)
 knot.x*=1.-spin.yaw
 var flap:=tilt+.07*sin(3.*m.seconds-.8)+.3*stride+.28*m.weight+.19*m.effort.x
 flap=lerp_angle(flap,-.045,spin.yaw)
 put(BaseSkin.pin(Vector2(524,764),knot,flap,U*clampf(-knot.y/.4,.58,1.)))
 # La inclinación que recoge los hombros no arrastra el rostro.
 face(collar,gaze_tilt,m,breath,quiet,listen)
 limb(Vector2(566,398),Vector2(375,480),shoulder,near)
 limb(Vector2(375,480),FIST,near,hand)
 put(blade)
 assert(cursor+1==ends.size())
 gleam=m.flare
 trail.clear()
 flash=0.
 if m.state==Motion.State.ATTACK and m.frame>16. and m.frame<32.:
  flash=smoothstep(16.,22.,m.frame)*(1.-smoothstep(26.,32.,m.frame))
  for j:int in range(10):
   var at:=m.frame-.51*j
   var past:=grip(shoulder,Knife.at(m.hunt_move,at)+carry)
   trail.append(past*TIP)

func palette(tint:Color,shadow:=false)->PackedColorArray:
 for i:int in range(vertices.size()):
  colors[i]=Color(clampf(.25-.5*vertices[i].y,0.,1.),0,0,tint.a) if shadow else tint*masks[i]*Color(1.13,1.15,1.19)
 return colors

func draw(c:Node2D,tint:Color,shadow:=false)->void:
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),faces,vertices,palette(tint,shadow),
  shade if shadow else uv,PackedInt32Array(),PackedFloat32Array(),ART.get_rid())
 if shadow: return
 # El resplandor conserva la forma oblicua bajo la capucha.
 for band:int in range(1,5):
  var rim:=gaze*(1.+band*.23)
  c.draw_line(eye-rim,eye+rim,Color(1.,.34,.04,.074*glint),.004+.003*band)
 if lid>.01: c.draw_line(eye-gaze*1.2,eye+gaze*1.2,Color(.045,.037,.051,lid),.01)
 var arc:=gaze.orthogonal()*.33
 c.draw_colored_polygon(PackedVector2Array([eye-gaze,eye+arc,eye+gaze,eye-arc]),Color(1.,.84,.39,glint))
 c.draw_line(hand.lerp(tip,.32)-(tip-hand).orthogonal()*.05,tip,Color(.78,.87,1.,.51*tint.a),.004)
 if gleam>.01:
  var spark:=tip.lerp(hand,.14)
  for axis:Vector2 in [Vector2(.091,-.031),Vector2(.013,.05)]:
   c.draw_line(spark-axis*gleam,spark+axis*gleam,Color(1.,.93,.7,gleam),.006)
  c.draw_circle(spark,.016*gleam,Color.WHITE)
 if flash>.001:
  for i:int in range(1,trail.size()):
   var u:=1.-float(i)/trail.size()
   c.draw_line(trail[i-1],trail[i],Color(.62,.76,.96,.42*u*flash),.055*u*flash)
   c.draw_line(trail[i-1],trail[i],Color(.94,.97,1.,u*flash),.014*u)
  c.draw_line(hand.lerp(tip,.29),tip,Color(1.,.96,.89,flash),.009)

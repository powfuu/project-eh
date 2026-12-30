extends "res://scripts/procession_skin.gd"

# El atlas de Luto dibuja las cuatro extremidades cruzadas con el vestido.
# Las piezas se recortan una vez, en coordenadas locales de la ilustración.
const CELL:=Vector2(5,621)
const BELT:=CELL+Vector2(232,286)
const CREASE:=CELL+Vector2(326,396)
const NECK:=CELL+Vector2(274,167)
const HIPS:=[CELL+Vector2(197,311),CELL+Vector2(255,309)]
const KNEES:=[CELL+Vector2(136,482),CELL+Vector2(388,424)]
const ANKLES:=[CELL+Vector2(40,572),CELL+Vector2(395,569)]
const SHOULDERS:=[CELL+Vector2(267,192),CELL+Vector2(202,194)]
const ELBOWS:=[CELL+Vector2(295,257),CELL+Vector2(150,247)]
const GRIPS:=[CELL+Vector2(389,193),CELL+Vector2(199,354)]
const CUFFS:=[CELL+Vector2(373,208),CELL+Vector2(183,336)]
const BLADE_TIP:=CELL+Vector2(610,254)
const LINING:=Vector2(219,386)
const BONE_DARK:=Vector2(373,462)
const REST:=Vector3(-.226,-.437,.585)
# El último apoyo de un corte es la entrada del siguiente. Conservar
# el filo bajo entre el segundo corte y el revés, alto al salir de él.
const TRANSITIONS:=[REST,Vector3(-.146,-.421,-.135),Vector3(-.112,-.421,.79),
 Vector3(-.079,-.528,-.709),Vector3(-.062,-.477,-.121)]
# Desplazamiento de cintura y giro del pecho compartidos al enlazar.
# El revés conserva el apoyo bajo y entrega el peso al otro costado.
const LINK_STANCE:=[Vector3.ZERO,Vector3(.048,.038,.06),Vector3(.077,.078,.115),
 Vector3(.081,-.006,.116),Vector3(.045,.054,.041)]

var arms:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var forearms:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var scythe_pose:Transform2D
var lining_end:int
var seam_start:int
var knee_bind:=PackedVector3Array()
var ribbon:=PackedVector2Array()
var bands:=PackedInt32Array()
var mist:=PackedColorArray([Color.WHITE])
var filament:=PackedVector2Array()
var gleam:float
var magic:float

func _init()->void:
 super(Motion.Tactics.SPINNER)
 ribbon.resize(26)
 filament.resize(13)
 for i:int in 12:
  bands.append_array(PackedInt32Array([i,i+1,25-i,25-i,i+1,24-i]))

func layer(coords:Array,fill:=Vector2.ZERO,ink:=Color.WHITE)->void:
 var outline:=polygon(coords)
 for i:int in outline.size(): outline[i]+=CELL
 piece(outline,ink,fill+CELL if fill!=Vector2.ZERO else Vector2.ZERO)

func finish_layer()->void:
 ends.append(src.size())

# Continuar los pliegues que quedaban bajo el mango desde el paño vecino.
func lining(coords:Array)->void:
 var first:=src.size()
 layer(coords,Vector2.ZERO,Color(.71,.68,.74))
 for i:int in range(first,src.size()):
  var d:=src[i]-BELT
  var texel:=CELL+Vector2(238,412)+Vector2(.62*d.x+.15*d.y,.42*d.y-.28*d.x)
  uv[i]=texel/art.get_size()+Vector2(6,0)
  shade[i]=texel/art.get_size()-Vector2(2,0)

# Conservar el contorno común en coordenadas de la ilustración antes
# de orientar el muslo y la tibia de atrás por separado.
func bind_knee(first:int)->void:
 knee_bind.resize(src.size())
 for i:int in range(first,src.size()):
  var offset:Vector2=src[i]-KNEES[1]
  knee_bind[i]=Vector3(offset.x,offset.y,1.-smoothstep(21.,46.,offset.length()))

func sentry()->void:
 art=Atlas.texture(rival)
 base=CELL+Vector2(217,615)
 unit=1./567.
 origin=(CELL-base)*unit
 size=Vector2(624,623)*unit
 center_x=origin.x+size.x*.5
 wrist=GRIPS[0]
 free_wrist=GRIPS[1]
 point=BLADE_TIP
 pupil=CELL+Vector2(342,123)
 two_grips=true
 # La pierna posterior queda en sombra. Se prolonga el pantalón por
 # debajo de los jirones para cubrir la rodilla durante el paso.
 layer([169,296,227,310,175,439,150,494,122,493,112,473,135,381],LINING,Color(.62,.61,.68))
 layer([149,440,167,395,147,456,128,484],LINING,Color(1.38,1.31,1.45))
 # La ilustración tapa la rodilla de atrás. Reutilizar el perfil del
 # otro fémur, en sombra, cuando esa pierna adelanta a la falda.
 # Iniciar el recorte en el exterior de la rótula evita triángulos finos en el pliegue.
 var knee_start:=src.size()
 var knee_faces:=faces.size()
 var far_ink:=Color(.76,.73,.79)
 layer([408,412,408,424,398,431,382,433,375,431,346,424,325,416,304,406,303,373,338,376,369,390,392,402],Vector2.ZERO,far_ink)
 bind_knee(knee_start)
 var turn:float=(KNEES[1]-HIPS[1]).angle_to(KNEES[0]-HIPS[0])
 for i:int in range(knee_start,src.size()):
  src[i]=KNEES[0]+(src[i]-KNEES[1]).rotated(turn)
 var kneecap:=faces.slice(knee_faces)
 faces.resize(knee_faces)
 finish_layer()
 # La tela oculta media tibia trasera en el atlas. Alinear la tibia
 # completa con la rodilla y el tobillo de atrás, conservando su sombra.
 var shin_start:=src.size()
 var calf:=[380,580,358,510,359,470,375,431,382,433,398,431,408,424,410,445,410,465,416,572]
 var calf_shadow:=[371,433,380,431,394,432,396,454,396,501,407,528,408,561,386,571,371,514,368,468]
 layer(calf_shadow,LINING,Color(.51,.42,.49))
 layer(calf,Vector2.ZERO,far_ink)
 bind_knee(shin_start)
 var align:=Base.bone(KNEES[1],ANKLES[1],KNEES[0],ANKLES[0],1.)
 for i:int in range(shin_start,src.size()): src[i]=align*src[i]
 faces.append_array(kneecap)
 finish_layer()
 layer([1,619,1,577,19,552,65,568,58,583,93,596,99,619],Vector2.ZERO,far_ink)
 finish_layer()
 var rear_faces:=faces.size()
 var rear_end:=src.size()
 # Muslo de primer plano y borde granate, juntos hasta la rodilla.
 lining([230,327,269,305,365,405,360,419,310,407,271,399])
 layer([327,403,345,388,389,416,392,430,379,432],BONE_DARK)
 var cap_start:=faces.size()
 layer([408,412,408,424,398,431,382,433,375,431,346,424,323,406,310,402,299,364,346,375,369,390,392,402])
 finish_layer()
 var shin_faces:=faces.size()
 layer(calf_shadow,LINING,Color(.51,.42,.49))
 layer(calf)
 bind_knee(rear_end)
 finish_layer()
 layer([368,568,412,553,429,576,496,602,496,618,366,618])
 finish_layer()
 var front_faces:=faces.size()
 # Mangas y radio del brazo que guía. El codo se solapa con la manga.
 layer([259,200,269,192,286,195,306,218,313,259,291,272,268,237],LINING,Color(.55,.54,.67))
 layer([260,199,269,189,282,186,296,195,315,226,307,258,283,278,266,244])
 finish_layer()
 layer([289,247,370,198,382,212,301,267,289,267],LINING,Color(.56,.49,.5))
 layer([289,245,368,196,379,209,374,221,298,267,287,263])
 finish_layer()
 # El brazo pasa por delante de la melena al levantar el asta. Conservar
 # la manga junto al antebrazo para que se lea la unión en el codo.
 var guide:=faces.slice(front_faces)
 faces.resize(front_faces)
 # Paños independientes del arma y de ambas piernas. El forro cubre la
 # diagonal que ocultaba el asta en la pose de la ilustración.
 lining([145,305,189,266,239,268,290,344,202,451,154,457,169,415,112,427,126,393,147,354])
 layer([143,298,158,328,174,352,106,398,48,436,19,457,36,345,99,293])
 finish_layer()
 lining([144,322,205,284,239,278,314,366,312,404,269,468,256,505,224,486,178,548,185,481,147,474,158,440,113,459])
 lining_end=src.size()
 layer([93,487,109,453,159,418,249,347,282,324,304,352,289,393,266,464,253,541,236,591,204,617,144,617,165,532,152,485,134,470])
 finish_layer()
 # La rodilla tapa la unión con la bota. Ambas pasan por delante del
 # faldón durante todo el cruce, sin cambiar de capa al invertir el paso.
 var near_shin:=faces.slice(shin_faces,front_faces)+faces.slice(cap_start,shin_faces)
 faces=faces.slice(0,rear_faces)+faces.slice(front_faces)+faces.slice(rear_faces,cap_start)
 # La tira granate cuelga del borde de la abertura.
 layer([247,433,285,371,322,363,352,390,339,421,326,460,315,515,280,581,242,604,207,599,221,541,194,548,212,470])
 seam_start=src.size()
 layer([261,364,285,324,333,352,368,392,351,398,335,410,315,411,288,434,276,392])
 finish_layer()
 var behind_knee:=faces.size()
 faces.append_array(near_shin)
 # Espalda, pecho y cinturón. La mano y el mango salen en otra capa.
 layer([195,185,257,148,291,193,245,277,257,313,182,311,182,289],LINING,Color(.6,.56,.63))
 layer([176,181,209,148,264,139,305,190,307,229,274,260,244,276,258,304,220,326,194,333,179,285,178,260,194,225])
 layer([184,263,247,245,252,282,209,311,182,293])
 finish_layer()
 # Brazo cercano y manga exterior.
 layer([213,176,228,203,159,257,134,246,138,220,165,190],LINING)
 layer([127,248,112,219,171,170,206,168,228,202,192,226,181,252,168,260,154,250])
 finish_layer()
 layer([139,247,157,241,191,337,179,345,163,310,143,271],BONE_DARK)
 layer([129,250,160,241,177,278,192,330,180,344,156,306,140,274])
 finish_layer()
 layer([139,203,180,163,245,141,276,136,281,180,256,216,195,226,169,215])
 finish_layer()
 # La cabeza y la melena conservan el trazo y las sombras de la misma celda.
 layer([0,31,309,31,365,79,372,151,354,190,310,168,280,192,250,157,194,160,146,190,112,237,42,315,0,292])
 finish_layer()
 faces.append_array(guide)
 body_end=src.size()
 weapon_start=body_end
 # Las dos manos y el metal viajan sobre una única pieza rígida.
 layer([45,507,55,469,93,425,136,386,178,361,174,338,189,328,212,338,272,301,321,264,365,205,376,175,397,164,418,126,429,49,388,43,325,63,321,1,623,1,623,266,584,208,545,135,467,74,450,86,436,140,409,202,397,222,381,227,366,276,345,271,338,280,293,316,222,358,210,377,183,376,108,430,74,473])
 # El jirón que cuelga del asta conserva su giro y pasa detrás de la rodilla.
 var fringe_start:=faces.size()
 layer([366,276,386,327,365,365,334,338,328,316,338,280,345,271])
 faces=faces.slice(0,behind_knee)+faces.slice(fringe_start)+faces.slice(behind_knee,fringe_start)
 finish_layer()
 for i:int in uv.size(): uv[i]+=Vector2(128,128)

# Cada clave combina posición de la mano trasera y ángulo del asta.
# El contacto se calcula una sola vez en la curva. El filo sigue el giro,
# sin fijar la punta a una vertical durante la ventana activa.
func weapon_key(move:int,key:float,ready:Vector3,link:int)->Vector3:
 var wind:=Vector3(-.146,-.537,-.845)
 var angle:=.325
 var height:=.42
 var end:=Vector3(.069,-.398,.789)
 match move:
  Move.REAP:
   wind=Vector3(-.139,-.536,-.94)
   height=.346
   angle=.422
   end=Vector3(.021,-.436,.851)
  Move.LOW:
   wind=Vector3(-.184,-.424,-.27)
   angle=.55
   height=.183
   end=Vector3(.034,-.406,.80)
  Move.SWEEP:
   wind=Vector3(-.163,-.424,.818)
   height=.45
   angle=.218
   end=Vector3(-.056,-.536,-.756)
  Move.RISE:
   wind=Vector3(-.163,-.424,.785)
   angle=-.408
   height=.944
   end=Vector3(-.006,-.483,-.812)
  Move.SIGIL:
   var charge:=smoothstep(0.,15.,key)
   var strike:=smoothstep(16.,24.,key)
   var seal:=ready.lerp(Vector3(-.095,-.551,-.821),charge)
   seal=seal.lerp(Vector3(-.071,-.404,.77),strike)
   return seal.lerp(ready,smoothstep(32.,47.,key))
  Move.FEINT:
   wind=Vector3(-.179,-.48,-.193)
   angle=.49
   height=.287
   end=Vector3(.067,-.425,.74)
 var edge:=Vector2(Motion.Tactics.span(move,rival)/Motion.Game.ENEMY_HEIGHT[rival/3],-height)
 var rear:=edge-(point-free_wrist).rotated(angle)*unit
 var impact:=Vector3(rear.x,rear.y,angle)
 var lift:=clampf(key/13.,0.,1.)
 var lift_weight:=smoothstep(0.,1.,lift)
 if link==4 and move==Move.REAP: lift_weight=lift*(1.+lift*(1.-lift))
 var pose:=ready.lerp(wind,lift_weight)
 # Acelerar antes de tocar. El remate continúa hacia el suelo mientras
 # el puño trasero tira hacia el costado y la rodilla absorbe el peso.
 var turn:=clampf((key-13.)/10.,0.,1.)
 var pass_through:=clampf((key-23.)/7.,0.,1.)
 pose=pose.lerp(impact,turn*(.33+turn*(1.59-.92*turn)))
 # En el revés el codo se abre antes para redondear el cambio de dirección.
 if move==Move.SWEEP: pose.x+=.18*turn*turn*(1.-turn)
 pose=pose.lerp(end,pass_through*(1.65-.65*pass_through))
 # La guía mantiene el hierro por delante del pie hasta cerrar el contacto.
 # La mano trasera lo lleva hacia dentro en la última parte de la caída.
 pose.x+=sin(PI*pass_through)*(.098 if move==Move.SWEEP else (.091 if move==Move.RISE else .055))
 # El cuarto corte ya levanta el mango al salir. La siega continúa
 # ese mismo arco al otro lado de la transición, sin parar en guardia.
 if link==4 and move==Move.LOW and key>30.:
  return pose.lerp(ready,clampf((key-30.)/17.,0.,1.))
 return pose.lerp(ready,smoothstep(30.,47.,key))

func weapon_at(pose:Vector3)->Transform2D:
 return pin(free_wrist,Vector2(pose.x,pose.y),pose.z)

func joint_at(a:Vector2,b:Vector2,upper:float,lower:float,side:float)->Vector2:
 var axis:=a.direction_to(b)
 var span:=maxf(.001,a.distance_to(b))
 var along:=clampf((span*span+upper*upper-lower*lower)/(2.*span),0.,span)
 var square:=upper*upper-along*along
 var bend:=sqrt(.5*(square+sqrt(square*square+.00000036)))
 return a+axis*along+axis.orthogonal()*bend*side

func position_skin(s:Stride,m:Motion)->void:
 cursor=0
 var key:=m.strike_pose()
 var move:=m.hunt_move
 # El pie conserva la distancia recorrida. Solo en carrera se inclinan
 # del todo el pecho y el asta y se recoge más el talón.
 var walk:=m.weight*lerpf(.52,1.,m.run)
 var swing:=walk*cos(m.gait-.33)
 var lag:=walk*cos(m.gait-.97)
 var breath:=sin(m.seconds*2.7)
 var heavy:=move==Move.REAP
 var rising:=move==Move.RISE or move==Move.SWEEP
 var link:=clampi(m.spinner_chain,0,4)
 var guard:Vector3=TRANSITIONS[link]
 var load:=smoothstep(0.,11.,key)*(1.-smoothstep(11.,20.,key))
 var drive:=smoothstep(11.,21.,key)*(1.-smoothstep(30.,46.,key))
 var torque:=smoothstep(14.,23.,key)*(1.-smoothstep(32.,46.,key))
 var sink:=smoothstep(23.,30.,key)*(1.-smoothstep(30.,45.,key))
 if move==Move.SIGIL:
  drive*=.48
  torque*=.52
  sink*=.3
 # La pelvis se impulsa al entrar y se recoge una vez, al terminar.
 # En medio del combo las manos invierten el filo sobre esa misma base.
 var stance:=Vector3(.128 if heavy else .106,-.028 if rising else (.045 if move==Move.LOW else .018),.23 if heavy else .161)
 var crouch:=.062 if move==Move.LOW or heavy else .036
 var shift:=Vector3(stance.x*drive,stance.y*drive+crouch*sink,stance.z*torque)
 shift+=Vector3(-.069,.068 if rising else .024,-.164)*load
 if link>0 and key<23.:
  drive=smoothstep(3.,22.,key)
  torque=smoothstep(7.,23.,key)
  load*=.28
  shift=LINK_STANCE[link].lerp(stance,drive)
  shift.z=lerpf(LINK_STANCE[link].z,stance.z,torque)
  shift+=Vector3(-.069,.024,-.164)*load
 elif link>0 and key>=27.:
  var transfer:=smoothstep(27.,47.,key)
  stance.y+=crouch*smoothstep(23.,30.,key)
  shift=stance.lerp(LINK_STANCE[link],transfer)
 if key==0. and link==0 and m.state!=Motion.State.BAIT:
  shift=Vector3(.6*m.body.w,.44*m.body.y,.52*m.body.x)
  if m.live!=null and m.live.spinner_return>0.:
   var hold:=smoothstep(0.,1.,m.live.spinner_return)
   shift=shift.lerp(LINK_STANCE[m.live.spinner_link],hold)
   guard=guard.lerp(TRANSITIONS[m.live.spinner_link],hold)
 var lean:=.082*walk+.025*swing+.009*breath+shift.z
 var waist:Vector2=(BELT-base)*unit
 waist+=Vector2(.016*swing+shift.x,shift.y)
 waist.y+=.004*breath+.010*walk*cos(2.*m.gait-.53)-.011*walk
 var body:=pin(BELT,waist,lean)
 # La planta viene del paso físico de cada criatura, incluso durante la
 # frenada y la embestida. El tobillo gira sobre la puntera al despegar.
 for side:int in 2:
  var boot:Stride.Boot=s.boots[side]
  var sole:=boot.contact
  var lift:=clampf(-sole.y/.046,0.,1.)
  var push_off:=smoothstep(.08,.27,-sole.x)
  var roll:=lerpf(lift*(.22+.24*cos(m.gait+PI*side)),.31*push_off+lift*(.35-.74*smoothstep(-.17,.23,sole.x)),m.weight)
  sole.y*=1.+.42*walk
  var floor_anchor:=Vector2(ANKLES[side].x,base.y)
  # Los pies del atlas tienen distinto escorzo. Apoyar cada uno en sus dedos.
  var toe:=Vector2(47. if side==0 else 81.,0.)
  var pivot:=toe*push_off*m.weight
  var shoe:=pin(floor_anchor+pivot,sole+pivot*unit,roll)
  shoe.origin.y-=maxf(0.,(shoe*(floor_anchor+toe)).y)
  var heel:Vector2=shoe*ANKLES[side]
  var root:Vector2=waist+(HIPS[side]-BELT)*unit
  # La cadera acompaña la zancada sin arrastrar el pie de apoyo.
  var swing_hip:=waist.x+.024*(side-.5)+.11*(heel.x-waist.x)
  root.x=lerpf(root.x,swing_hip,m.weight)
  root.y-=m.weight*(.065-.021*m.run)
  # Reservar flexión antes de la extensión total para que la rodilla
  # no se bloquee al pasar del último apoyo a la carga.
  var span:=root.distance_to(heel)
  if span>.545: root=heel+heel.direction_to(root)*(.545+.018*tanh((span-.545)/.018))
  var knee:=joint_at(root,heel,.301,.277,1.)
  thighs[side]=Base.bone(HIPS[side],KNEES[side],root,knee,unit)
  shins[side]=Base.bone(KNEES[side],ANKLES[side],knee,heel,unit)
  boots[side]=shoe
  put(thighs[side])
  put(shins[side])
  # Los dos bordes de la rótula comparten el mismo giro, incluso en la carga baja.
  var upper:float=(KNEES[1]-HIPS[1]).angle_to(knee-root)
  var lower:float=(ANKLES[1]-KNEES[1]).angle_to(heel-knee)
  var cap:=Transform2D(lerp_angle(upper,lower,.35),Vector2.ONE*unit,0.,knee)
  for i:int in range(ends[cursor-2],ends[cursor]):
   var bind:=knee_bind[i]
   if bind.z>0.:
    vertices[i]=vertices[i].lerp(cap*Vector2(bind.x,bind.y),bind.z)
  put(boots[side])
 var ready:=guard+Vector3(.021*lag,.014*swing+.004*breath,.038*lag+.012*breath)
 ready.z+=.083*walk
 ready+=Vector3(.046,-.06,-.81)*m.tuck
 if m.state==Motion.State.BAIT:
  ready+=Vector3(-.074,-.028,-.48)*sin(PI*m.frame/47.)
 scythe_pose=weapon_at(weapon_key(move,key,ready,link))
 hand=scythe_pose*wrist
 tip=scythe_pose*point
 for i:int in 2:
  var socket:Vector2=body*SHOULDERS[i]
  var cuff:Vector2=scythe_pose*CUFFS[i]
  # El omóplato sale con el puño al extender. Conservar el largo del
  # radio incluso en el corte que termina rozando el suelo.
  var reach:=cuff-socket
  socket+=reach-reach.limit_length(.339)
  var hinge:=joint_at(socket,cuff,.163,.181,-1.)
  arms[i]=Base.bone(SHOULDERS[i],ELBOWS[i],socket,hinge,unit)
  forearms[i]=Base.bone(ELBOWS[i],CUFFS[i],hinge,cuff,unit)
 put(arms[0])
 put(forearms[0])
 var trail:=.12*walk+.074*lag+.171*drive-.064*load
 var skirt:=pin(BELT,waist,trail)
 put(skirt)
 var cloth_angle:=.13*walk+.053*lag+.10*drive-.064*load
 var cloth:=pin(BELT,waist,cloth_angle)
 var thigh_angle:=thighs[1].get_rotation()
 # Recoger el forro desde el cinturón sin invertir los triángulos del bajo.
 var fold:=.061*m.weight*smoothstep(.04,.55,thigh_angle)
 # Al cargar, la esquina más baja depende del giro de la falda.
 var corner:=Vector2(144. if cloth.x.y<0. else 204.,617.)
 var pickup:=maxf(maxf(0.,waist.y+.574)+.065*walk,(cloth*(CELL+corner)).y+.008)
 var sway:=.016*sin(m.seconds*4.1-.6)
 for i:int in range(ends[cursor],ends[cursor+1]):
  var p:Vector2=src[i]
  var at:=cloth*p
  if i<lining_end: at.x-=fold*(p.x-BELT.x)/112.
  var drop:float=(p.y-BELT.y)/330.
  vertices[i]=at+drop*Vector2(sway,-pickup)
 cursor+=1
 # Sólo el borde sigue al muslo. El bajo pivota en el pliegue de la abertura.
 var joint:Vector2=thighs[1]*CREASE
 var angle:=.135*walk+.065*lag+.28*drive-.045*load-.20*thigh_angle
 var front:=pin(CREASE,joint,angle)
 var excess:=maxf(0.,(front*(CELL+Vector2(225,604))).y+.038)
 for i:int in range(ends[cursor],seam_start):
  var at:=front*src[i]
  at.y-=excess*(src[i].y-CREASE.y)/208.
  vertices[i]=at
 for i:int in range(seam_start,ends[cursor+1]):
  vertices[i]=thighs[1]*src[i]
 cursor+=1
 put(body)
 put(arms[1])
 put(forearms[1])
 put(body)
 var head:=pin(NECK,body*NECK,.39*lean+.018*lag+.013*breath+.25*m.detail.x)
 eye=head*pupil
 crown=head*(CELL+Vector2(278,48))
 # La frente y la mandíbula son rígidas. Las puntas toman el giro
 # amortiguado de la nuca, sin alterar los rasgos ni la raíz.
 var hair_lag:=.035*lag+.065*load-.091*torque+.054*sink+.013*breath
 fabric(head,pupil,327.,hair_lag,.008,m.seconds*3.1)
 put(scythe_pose)
 assert(cursor+1==ends.size())
 magic=smoothstep(1.,16.,key)*(1.-smoothstep(24.,41.,key)) if move==Move.SIGIL else 0.
 gleam=smoothstep(14.,21.,key)*(1.-smoothstep(27.,35.,key)) if move!=Move.SIGIL else 0.
 if gleam>0.:
  for i:int in 13:
   var t:=i/12.
   var old:=weapon_at(weapon_key(move,maxf(13.,key-6.5*t),ready,link))
   var edge:Vector2=old*point
   filament[i]=edge
   ribbon[i]=edge
   ribbon[25-i]=edge.lerp(old*free_wrist,.115*sin(PI*t)*gleam)

func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 if not shadow and gleam>.01:
  mist[0]=Color(.109,.041,.19,.82*gleam)*tint
  RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),bands,ribbon,mist)
  canvas.draw_polyline(filament,Color(.55,.21,.85,.39*gleam)*tint,.029,true)
  canvas.draw_polyline(filament,Color(.91,.73,1.,.92*gleam)*tint,.006,true)
 super(canvas,tint,shadow)
 if shadow: return
 var light:=maxf(magic,gleam)
 if light>.01:
  var socket:=scythe_pose*(CELL+Vector2(442,40))
  canvas.draw_circle(socket,.022,Color(.57,.16,.91,.51*light)*tint)
  canvas.draw_circle(socket,.009,Color(.98,.75,1.,light)*tint)
  canvas.draw_circle(tip,.012,Color(1.,.88,1.,light)*tint)

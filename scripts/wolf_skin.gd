extends "res://scripts/rival_mesh.gd"

const MeshLayer=preload("res://scripts/rival_mesh.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Motion.Tactics
const Move=T.Move
const ART=preload("res://art/conceptos/Lobo_del_Alba_Enemigo_v1.png")
const TURN_ART=preload("res://art/conceptos/Lobo_giro.png")
const CELL:=Rect2(0,104,1536,792)
const BASE:=Vector2(780,892)
const SCALE:=780.*T.WOLF_MOUNT/T.WOLF_BASE_HEIGHT
const UNIT:=SCALE/T.WOLF_MOUNT
const Axe=preload("res://scripts/patriarch_axe.gd")
var axe:Axe
var breed:int
var proportion:float
const HIP:=Vector2(481,389)
const NECK:=Vector2(1124,412)
const JAW:=Vector2(1354,564)
const AXE_BITE:=Vector2(1400,600)
const EAR:=Vector2(1300,397)
# Par lejano y par cercano. Cada planta se resuelve en su propio plano.
const ROOTS:Array[Vector2]=[Vector2(539,427),Vector2(1045,469),HIP,Vector2(958,412)]
const JOINTS:Array[Vector2]=[Vector2(601,559),Vector2(1122,667),Vector2(463,527),Vector2(936,604)]
const HOCKS:Array[Vector2]=[Vector2(550,712),Vector2(1206,768),Vector2(303,694),Vector2(984,754)]
const ANKLES:Array[Vector2]=[Vector2(617,823),Vector2(1263,825),Vector2(254,831),Vector2(1042,839)]
const SOLES:Array[Vector2]=[Vector2(685,870),Vector2(1310,872),Vector2(283,879),Vector2(1096,892)]
const CELLS:=[Rect2(10,65,1024,601),Rect2(1011,38,690,631),Rect2(1738,27,434,641)]
var views:Array[MeshLayer]=[]
var view:MeshLayer
var ends:=PackedInt32Array([0])
var src:=PackedVector2Array()
var paws:=PackedVector2Array(SOLES)
var eye:Vector2
var crown:Vector2
var tooth:Vector2
var lower:Vector2
var edge:Vector2
var hinge:Vector2
var shine:float
var blink:float
var flash:float
var arc:=PackedVector2Array()
var cursor:int
var fore_indices:=PackedInt32Array()
var attack_order:=PackedInt32Array()
var behind_axe:PackedInt32Array=PackedInt32Array()
var above_axe:PackedInt32Array=PackedInt32Array()
var raised_paw:=false

func cut(coords:Array)->void:
 var path:=PackedVector2Array()
 for i:int in range(0,coords.size(),2):
  var v:=Vector2(coords[i],coords[i+1])
  src.append(v)
  path.append((v-CELL.position)*100./CELL.size)
 var count:=indices.size()
 polygon(path)
 assert(indices.size()>count,"Recorte del lobo %d"%ends.size())
 ends.append(points.size())

# Cada fila recorre la pata de izquierda a derecha. Las dos caras de
# cada articulación comparten los mismos vértices, también en la sombra.
func limb(rows:Array,elbow:int,hock:int,ankle:int)->void:
 for i:int in range(rows.size()):
  var row:Vector3=rows[i]
  var start:=points.size()
  for x:float in [row.x,(row.x+row.y)*.5,row.y]:
   var pt:=Vector2(x,row.z)
   src.append(pt)
   vertex((pt-CELL.position)*100./CELL.size)
  if i>0:
   for j:int in range(start,start+2):
    indices.append_array(PackedInt32Array([j-3,j-2,j,j,j-2,j+1]))
  if i in [elbow,hock,ankle]: ends.append(start)
 ends.append(points.size())

func _init(id:int=T.WOLF)->void:
 breed=id
 if breed==T.ELDER_WOLF: axe=Axe.new()
 proportion=T.wolf_scale(id)
 super(CELL,BASE-CELL.position,SCALE,ART,0,0)
 # Cola, patas lejanas, tronco, patas cercanas y cabeza.
 cut([9,926,0,332,322,212,481,231,395,418,335,515,248,606,202,743,133,905])
 limb([Vector3(476,585,382),Vector3(511,640,453),Vector3(540,665,508),
  Vector3(535,686,559),Vector3(503,685,607),Vector3(508,667,651),
  Vector3(491,625,685),Vector3(487,612,712),Vector3(501,628,745),
  Vector3(534,657,784),Vector3(548,696,806),Vector3(558,740,823),
  Vector3(558,751,843),Vector3(557,751,887)],3,7,11)
 limb([Vector3(973,1090,440),Vector3(1010,1131,524),Vector3(1020,1153,594),
  Vector3(1054,1171,635),Vector3(1050,1186,667),Vector3(1078,1218,701),
  Vector3(1110,1244,738),Vector3(1142,1274,768),Vector3(1152,1310,796),
  Vector3(1163,1387,808),Vector3(1176,1396,825),Vector3(1203,1396,881)],4,7,10)
 # Caja torácica y crin dorsal.
 cut([334,410,385,220,682,183,688,339,769,406,857,395,980,318,1135,396,1251,363,1287,331,1177,547,1108,596,1050,637,1060,605,1009,629,1021,596,968,621,979,588,923,603,881,593,850,631,724,647,671,538,638,510,612,523,619,504,564,521,518,526,421,513])
 cut([688,339,682,183,845,138,1013,98,1180,104,1321,314,1287,331,1251,363,1135,396,980,318,857,395,769,406])
 # Pata posterior cercana.
 limb([Vector3(419,507,241),Vector3(378,549,293),Vector3(348,579,353),
  Vector3(338,580,403),Vector3(324,575,465),Vector3(314,560,527),
  Vector3(318,535,576),Vector3(300,508,608),Vector3(264,419,654),
  Vector3(247,363,694),Vector3(220,340,730),Vector3(190,316,786),
  Vector3(184,338,815),Vector3(180,362,831),Vector3(179,367,895)],5,9,13)
 limb([Vector3(954,993,289),Vector3(854,1060,342),Vector3(792,1086,422),
  Vector3(782,1041,484),Vector3(832,1000,537),Vector3(838,1005,576),
  Vector3(844,1009,604),Vector3(851,1015,643),Vector3(867,1030,692),
  Vector3(912,1055,754),Vector3(937,1102,795),Vector3(968,1180,821),
  Vector3(972,1190,839),Vector3(982,1190,905)],6,9,12)
 # Gola, cabeza, mandíbula inferior y oreja más próxima.
 cut([987,466,1098,357,1230,380,1345,529,1260,616,1200,644,1219,620,1166,645,1154,628,1113,660,1116,636,1067,669,1076,637,1028,676,1031,649,998,593])
 var muzzle_start:int=0
 if axe!=null:
  # El hocico y el cráneo comparten el mismo movimiento.
  cut([1045,464,1150,335,1293,293,1453,262,1535,540,1380,540,1375,583,1360,570,1343,596,1290,609,1216,642,1147,605,1103,513])
  muzzle_start=ends[-1]
  ends.resize(ends.size()-1)
  cut([1380,540,1535,540,1535,642,1474,622,1446,615,1443,607,1419,617,1433,585,1428,590,1426,579,1407,586,1413,568,1391,571,1388,558,1371,566,1361,579,1350,549])
  cut([1310,578,1350,572,1364,579,1381,579,1385,578,1398,580,1410,588,1426,600,1440,615,1475,625,1471,654,1373,661,1310,610])
 else:
  cut([1045,464,1150,335,1293,293,1453,262,1535,540,1535,642,1474,618,1420,589,1360,570,1343,596,1290,609,1216,642,1147,605,1103,513])
  cut([1271,554,1346,548,1390,577,1426,593,1478,615,1471,654,1373,661,1293,622])
 cut([1222,368,1381,262,1382,311,1354,345,1351,414,1283,415])
 # La garra próxima pasa delante del hocico al cortar, sin copiar el hombro.
 for i:int in range(0,indices.size(),3):
  var front:=indices[i]>=ends[16]-3 and indices[i]<ends[19]
  for j:int in range(i,i+3):
   if front: fore_indices.append(indices[j])
   else: attack_order.append(indices[j])
 attack_order.append_array(fore_indices)
 if axe!=null:
  # El asta se apoya en la mandíbula y los caninos superiores la sujetan.
  for index:int in indices:
   if index>=muzzle_start and index<ends[-3]:
    above_axe.append(index)
   else:
    behind_axe.append(index)
 posed=points.duplicate()
 for rect:Rect2 in CELLS:
  var layer:=MeshLayer.new(rect,Vector2(rect.size.x*.5,rect.size.y-3.),rect.size.y*SCALE/780.,TURN_ART,12,8)
  for row:int in range(9):
   for col:int in range(13):
    var pct:=Vector2(col/12.,row/8.)*100.
    # Separar el extremo de la cola del hocico de la vista vecina.
    if rect==CELLS[1] and col==0 and row<6: pct.x=4.5
    if rect==CELLS[0] and col==12 and row>=5: pct.x=96.5
    layer.vertex(pct)
    if row==8 or col==12: continue
    var a:=row*13+col
    layer.indices.append_array(PackedInt32Array([a,a+1,a+14,a,a+14,a+13]))
  layer.posed=layer.points.duplicate()
  views.append(layer)
 if breed==T.ELDER_WOLF:
  # Banda U=38. El mismo material sigue al perfil y las tres vistas.
  for mesh:MeshLayer in [self]+views:
   for j:int in range(mesh.uv.size()): mesh.uv[j].x+=32.
  # Marcar las dos patas lejanas por pieza, sin cruzar el pelaje de primer plano.
  for j:int in range(ends[1],ends[9]): uv[j].y+=2.
 for mesh:MeshLayer in [self]+views:
  for j:int in mesh.uv.size(): mesh.uv[j].y+=128.

func put(transform:Transform2D)->void:
 for i:int in range(ends[cursor],ends[cursor+1]):
  posed[i]=(transform*src[i]-BASE)/SCALE
 cursor+=1

static func pivot_at(p:Vector2,q:Vector2,angle:float)->Transform2D:
 return Transform2D(angle,q-p.rotated(angle))

static func bone(a:Vector2,b:Vector2,p:Vector2,q:Vector2)->Transform2D:
 var axis:Vector2=(q-p)/(b-a).length()
 var map:=Transform2D(axis,-axis.orthogonal().normalized(),Vector2.ZERO)*Transform2D(-(b-a).angle(),Vector2.ZERO)
 map.origin=p-map*a
 return map

# Dos eslabones y un carpo orientado independientemente. La rodilla
# posterior avanza y el codo anterior se recoge debajo del pecho.
func leg(index:int,body:Transform2D,target:Vector2,roll:float)->void:
 var fore:=index%2==1
 var root:=body*ROOTS[index]
 var ankle:=target+(ANKLES[index]-SOLES[index]).rotated(roll)
 var direction:=(ankle-root).normalized()
 var a:=ROOTS[index].distance_to(JOINTS[index])
 var b:=JOINTS[index].distance_to(HOCKS[index])
 var c:=HOCKS[index].distance_to(ANKLES[index])
 # La escápula acompaña la extensión antes de que el codo llegue a bloquearse.
 # El borde superior del pelaje permanece unido al tronco.
 var span:=a+b+c
 var excess:=maxf(0.,root.distance_to(ankle)-.91*span)
 var travel:=.08*span
 root+=direction*(excess-travel*(1.-exp(-excess/travel)))
 var d:=maxf(.001,root.distance_to(ankle))
 var tuck:=smoothstep(.0,.32,1.-d/span)
 var rest:=(ANKLES[index]-ROOTS[index]).angle_to(ANKLES[index]-HOCKS[index])
 var desired:=rest+.32*roll-tuck*(.53 if fore else 1.08)
 # El carpo y el corvejón sólo giran dentro del arco alcanzable por ambos huesos.
 var limit:=acos(clampf((d*d+c*c-(a+b-1.)*(a+b-1.))/(2.*d*c),-1.,1.))
 # Al recoger la pata, el corvejón no debe cruzar la rodilla.
 var folded:=absf(a-b)+.34*minf(a,b)
 var minimum:=acos(clampf((d*d+c*c-folded*folded)/(2.*d*c),-1.,1.))
 var angle:=limit*tanh(desired/maxf(.001,limit))
 if minimum>0.: angle=signf(desired)*maxf(minimum,absf(angle))
 var hock:=ankle-direction.rotated(angle)*c
 var line:=hock-root
 var length:=maxf(absf(a-b)+1.,line.length())
 var bend:=acos(clampf((a*a+length*length-b*b)/(2.*a*length),-1.,1.))
 var joint:=root+line.normalized().rotated(bend if fore else -bend)*a
 var thigh:=bone(ROOTS[index],JOINTS[index],root,joint)
 var shin:=bone(JOINTS[index],HOCKS[index],joint,hock)
 var wrist:=bone(HOCKS[index],ANKLES[index],hock,ankle)
 var foot:=pivot_at(SOLES[index],target,roll)
 for j:int in range(ends[cursor],ends[cursor+4]):
  var p:=src[j]
  var at:Vector2=(body*p).lerp(thigh*p,smoothstep(-42.,110.,p.y-ROOTS[index].y))
  at=at.lerp(shin*p,smoothstep(-65.,66.,p.y-JOINTS[index].y))
  at=at.lerp(wrist*p,smoothstep(-48.,48.,p.y-HOCKS[index].y))
  at=at.lerp(foot*p,smoothstep(-34.,8.,p.y-ANKLES[index].y))
  posed[j]=(at-BASE)/SCALE
 cursor+=4
 paws[index]=(target-BASE)/SCALE

static func step_path(phase:float,stride:float,run:float,hold:float)->Vector2:
 if phase<hold: return Vector2((.5*hold-phase)*stride,0.)
 var u:float=(phase-hold)/(1.-hold)
 var sweep:=u-sin(TAU*u)/TAU
 return Vector2((sweep-.5*hold-(1.-hold)*u)*stride,-pow(sin(PI*u),2.)*(64.+57.*run))

# La pata plantada compensa el recorrido físico al acelerar o frenar.
# El ajuste sale por las uñas al levantar la pata para el apoyo siguiente.
func support(m:Motion,i:int,target:Vector2,rest:float)->float:
 var flow:=m.live
 if flow==null: return target.x
 var raised:float=SOLES[i].y-target.y
 if rest>0. or m.paw_weight==0.:
  flow.paw_mark[i]=INF
  if rest>=1. or m.paw_weight==0.: flow.paw_adjust[i]=0.
  return target.x+flow.paw_adjust[i]*(1.-rest)
 if raised>.001:
  flow.paw_mark[i]=INF
  var dt:float=maxf(0.,flow.time-flow.paw_time)
  flow.paw_adjust[i]=move_toward(flow.paw_adjust[i],0.,dt*SCALE*5.2)
  return target.x+flow.paw_adjust[i]
 var distance:float=flow.paw_travel*m.facing*UNIT/proportion
 if is_inf(flow.paw_mark[i]): flow.paw_mark[i]=target.x+distance
 var planted:float=flow.paw_mark[i]-distance
 flow.paw_adjust[i]=planted-target.x
 return planted

func position_skin(m:Motion)->void:
 cursor=0
 view=null
 var t:=m.seconds
 var f:float=m.strike_pose()
 var attack:bool=f>0. or m.state==Motion.State.ATTACK
 var move:=m.hunt_move
 var leap:=move==Move.POUNCE
 var bite:=leap or move==Move.RUSH
 var spell:=axe!=null and move==Move.FEINT and attack
 var rise:=move==Move.RISE
 var low:=move==Move.LOW or move==Move.FEINT
 var fake:=sin(PI*smoothstep(0.,47.,m.frame)) if m.state==Motion.State.BAIT else 0.
 var air:=m.effort.x if attack and leap else 0.
 var progress:=m.bite_progress if attack else 0.
 var dash:=move==Move.RUSH and attack
 # Tras el contacto el arco ya se retira. Si se corta antes, soltar
 # también la mandíbula y el impulso desde la posición alcanzada.
 var push_weight:float=m.strike_weight() if bite and m.strike_key()<Motion.CONTACT else 1.
 var launch:=smoothstep(.0,.8,progress)*push_weight if bite else smoothstep(13.,23.,f)
 raised_paw=axe==null and attack and not bite and move!=Move.FEINT and f>4. and f<41.
 var coil:=smoothstep(0.,11.,f)*(1.-launch)
 var reach:=launch*(1.-smoothstep(31.,44.,f))
 var close:=smoothstep(.76,1.,progress)*push_weight if bite else smoothstep(19.,23.,f)
 var hit:=close*(1.-smoothstep(32.,43.,f))
 var crush:=sin(PI*smoothstep(22.,35.,f))
 var pivot:=m.pivot
 var shift:=m.swivel.transfer
 var run:=m.run
 var walk:=m.paw_weight*(1.-pivot)*(1.-smoothstep(0.,11.,f))
 # Dos apoyos agrupados por tren en el galope. El posterior despega primero.
 var gallop:=smoothstep(.6,.95,run)
 var cycle:=m.paw_phase
 if dash:
  var sprint:=sin(PI*progress)*push_weight
  # Gait.advance ya cuenta el recorrido de la embestida en paw_phase.
  walk=maxf(walk,maxf(0.,sprint))
  gallop=lerpf(gallop,1.,walk)
  run=maxf(run,walk)
 var beat:=TAU*cycle
 var pulse:=2.17 if breed==T.ELDER_WOLF else 2.71
 var breath:=sin(pulse*t+.19*sin(1.7*t))
 var listen:=Motion.Homunculus.pulse(t,5.23,.25,.32)*(1.-walk)*(1.-coil-hit)
 var growl:=Motion.Repertoire.growl(t)*(1.-walk)
 var lift:=lerpf(.5-.5*cos(2.*beat),.5+.5*cos(beat+.04),gallop)
 # En el galope corto las patas absorben parte del apoyo. La nuca sigue
 # unida al cuerpo y el paso conserva su longitud y su fase originales.
 var sway:float=walk
 if breed==T.WOLF and not dash: sway*=1.-.46*smoothstep(.25,.68,run)
 var roll:=.013*breath+(.024+.048*gallop)*sway*sin(beat-.4)+(.107 if bite or rise else .042)*coil-.08*m.intensity
 roll+=reach*(-.195 if rise else (.082 if low else .006))-.103*air+.04*fake
 roll+=crush*(.056 if leap else .028)
 if move==Move.CUT: roll-=.135*coil
 var shove:float=reach*(142. if bite else (143. if low else 116.))-68.*coil-81.*m.intensity-34.*fake
 shove-=42.*sin(PI*smoothstep(29.,45.,f))
 var dip:=7.*breath+walk*19.-(32.+34.*gallop)*(.5*walk+sway*(lift-.5))+42.*coil+32.*crush+23.*pivot+28.*m.landing
 if spell:
  var fault:=m.spell_style==T.Magic.Art.FAULT
  var load_axe:=smoothstep(1.,11.,f)*(1.-smoothstep(15.,23.,f))
  var drive:=smoothstep(16.,23.,f)*(1.-smoothstep(25.,40.,f))
  roll=(-.16 if fault else -.095)*load_axe+(.104 if fault else .037)*drive
  shove=(-60. if fault else -34.)*load_axe+(52. if fault else 9.)*drive
  dip=12.*load_axe+(47. if fault else 14.)*drive
 var body:=pivot_at(HIP,HIP+Vector2(shove,dip),roll)
 var hold:=lerpf(.54,.30,run)
 var release:float=maxf(smoothstep(.17,.5,pivot),smoothstep(0.,10.,f))
 const LEG_PHASE:=[-.014,.514,.486,1.014]
 const BOUND_PHASE:=[.05,.51,.19,.65]
 const STANCE:=[-118.,-174.,174.,-35.]
 var alert:=.0 if m.live==null else m.live.alert
 var tail:=.095*sin(t*2.35-.41)+.053*sin(t*4.1)+.14*alert+.26*walk+.12*walk*sin(beat-.95)
 tail+=.28*reach+.18*air-.13*coil+.17*shift
 var base:=Vector2(411,313)
 for i:int in range(ends[1]):
  var p:=src[i]
  var along:=smoothstep(47.,680.,base.distance_to(p))
  posed[i]=(body*(base+(p-base).rotated(along*(tail+.044*sin(t*4.-along*2.))))-BASE)/SCALE
 cursor=1
 var strike:int=1 if move==Move.FEINT else 3
 var reach_px:=T.span(move,breed)*UNIT/proportion if attack else 0.
 var chest_start:int=0
 var mane_end:int=0
 for i:int in range(4):
  if i==2:
   chest_start=ends[cursor]
   put(body)
   # Solo las puntas se retrasan. La raíz comparte el borde exacto del tronco.
   var mane:=Vector2(1030,358)
   var mane_transform:Transform2D=pivot_at(mane,body*mane,roll+.018*breath+.045*coil-.034*reach+.027*walk*sin(beat-.3))
   for j:int in range(ends[cursor],ends[cursor+1]):
    var p:Vector2=src[j]
    var tip:float=smoothstep(682.,850.,p.x)*(1.-smoothstep(145.,310.,p.y))
    posed[j]=((body*p).lerp(mane_transform*p,tip)-BASE)/SCALE
   cursor+=1
   mane_end=ends[cursor]
  var fore:=i%2==1
  # Mezclar posiciones y no adelantar la fase al cambiar de marcha.
  var trot:=fposmod(cycle+LEG_PHASE[i],1.)
  var bound:=fposmod(cycle+BOUND_PHASE[i],1.)
  var stride:float=(1.74 if dash else m.paw_stride/proportion)*UNIT
  var step:=step_path(trot,stride,run,hold).lerp(step_path(bound,stride,run,hold),gallop)
  # Al salir o frenar, recoger los pares en diagonal. Cada pata levanta
  # las uñas antes de pasar de la postura de guardia a la de trote.
  var weight:float=walk
  var transfer:float=0.
  if not attack and pivot==0. and walk>0. and walk<1.:
   const SUPPORT:float=.42
   var offset:float=0. if i==0 or i==3 else SUPPORT
   var phase:float=clampf((walk-offset)/SUPPORT,0.,1.)
   weight=lerpf(phase,smoothstep(0.,1.,phase),.5)
   transfer=sin(PI*phase)
   step.y*=smoothstep(2.*SUPPORT,1.,walk)
  step*=weight
  var target:=SOLES[i]+step
  target.x+=STANCE[i]*weight
  target.y-=55.*transfer
  target.x+=shift*(49. if fore else -37.)
  target.y-=maxf(0.,shift*(1. if i<2 else -1.))*52.
  # Dejar caer las uñas al despegar, extenderlas antes del siguiente apoyo.
  var swing:=lerpf(sin(TAU*inverse_lerp(hold,1.,trot)),sin(TAU*inverse_lerp(hold,1.,bound)),gallop)
  var toe:=-step.y*(.0042*swing-.0007)
  var delay:=.08 if i<2 else 0.
  # El apoyo libre avanza al cargar el peso. Recuperar por diagonales para
  # conservar al menos una pata en tierra al recoger las garras.
  var lag:=8. if i==1 or i==2 else 0.
  var back:=smoothstep(28.+lag,36.+lag,f)
  var plant:=launch*(1.-back)
  var lift_back:=sin(PI*back)*launch
  if fore:
   # Recoger primero los carpos y llevar las patas al frente antes de tocar tierra.
   var catch:=smoothstep(.30+delay,.91+delay,progress)
   target+=Vector2(lerpf(-95.,144.,catch),-119.+49.*catch)*air
   target.x+=plant*(113. if i==3 else 67.)
   toe+=air*lerpf(.61,-.22,catch)
   target.y-=reach*(96. if rise else 0.)
   if i==3: target+=Vector2(-46.,-126.)*fake
   if i==strike and not bite and attack and axe==null:
    # La muñeca dibuja un arco inverso en el ascendente y barre la losa en el bajo.
    var ready:=smoothstep(2.,14.,f)*(1.-smoothstep(15.,23.,f))
    var sweep:=smoothstep(14.,23.,f)
    var recovery:=smoothstep(31.,44.,f)
    var aim:=Vector2(BASE.x+reach_px-61.,BASE.y-(485. if rise else (84. if low else 285.)))
    var raised:=Vector2(1186. if low else 1250.,832. if rise else (717. if low else 491.))
    target=target.lerp(raised,ready)
    target=target.lerp(aim,sweep*(1.-recovery))
    target.x+=sin(PI*sweep)*(86. if rise else 44.)
    target.y-=sin(PI*sweep)*(14. if low else 69.)
    target.x-=79.*sin(PI*recovery)
    target.y+=sin(PI*smoothstep(23.,42.,f))*(44. if low else ( -64. if rise else 104.))
    toe+=(-.58 if rise else .18)*hit-.56*ready
   else:
    target.y-=42.*lift_back
    if not bite: target.y-=37.*sin(PI*launch)
    if leap: target.x+=45.*air*catch
  else:
   var gather:=smoothstep(.24+delay,.89+delay,progress)
   target+=Vector2(lerpf(-119.,174.,gather),-102.-44.*sin(PI*gather))*air
   toe+=air*lerpf(.48,-.17,gather)
   # Impulsar con la pata cercana y dar el paso de alcance con la lejana.
   var push:=launch if bite else smoothstep(13.+lag,21.+lag,f)
   target.x+=push*(1.-back)*(106. if i==2 else 65.)
   target.y-=lift_back*56.
   if not bite: target.y-=sin(PI*push)*36.
  target.x=support(m,i,target,release)
  leg(i,body,target,toe)
 if m.live!=null: m.live.paw_time=m.live.time
 var head_angle:=.018*breath-.075*listen+.025*walk*sin(beat-.65)+.097*coil-.12*air
 head_angle-=.135*coil+.04*walk*sin(beat-.96)
 head_angle+=.061*shift-.08*m.intensity+reach*(.11 if low else (-.19 if rise else .014))
 var socket:=body*NECK+Vector2(12.*growl,-12.*listen+7.*sin(pulse*t-.5))
 var swing:=smoothstep(13.,23.,f)*(1.-smoothstep(29.,44.,f))
 var axe_angle:float=.24+.03*breath+.039*walk*sin(beat-1.25)
 if axe!=null:
  # El cuello sostiene el peso durante la carga y acelera en el último tercio.
  var prepare:=smoothstep(0.,14.,f)*(1.-smoothstep(17.,23.,f))
  swing=smoothstep(16.,23.,f)*(1.-smoothstep(29.,44.,f))
  var windup:=.74 if rise else (-.84 if dash else (-1.24 if leap else -1.19))
  var strike_angle:float=-.39 if rise else (.39 if leap else (.49 if low else .24))
  if spell:
   windup=[-.62,-.23,-.81,-.56,-.92][m.spell_style]
   strike_angle=[.15,.42,-.31,.04,.47][m.spell_style]
   prepare=smoothstep(.6,11.8,f)*(1.-smoothstep(17.,23.,f))
   swing=smoothstep(15.,23.,f)*(1.-smoothstep(26.,43.,f))
  if not spell:
   socket+=Vector2(-51.,-4. if rise else -32.)*prepare
  axe_angle=lerpf(lerpf(axe_angle,windup,prepare),strike_angle,swing)
  head_angle-=.25
  head_angle=lerpf(head_angle,.03 if rise else -.31,prepare)
  head_angle=lerpf(head_angle,-.21 if rise else (-.14 if low or leap else -.08),swing)
  if spell:
   head_angle=lerpf(head_angle,windup*.54,prepare)
   head_angle=lerpf(head_angle,strike_angle*.31,swing)
  if leap and attack:
   # La nuca dirige el golpe un instante antes que el filo. Al apoyar,
   # absorber el peso con la mandíbula cerrada y recuperar sin rebote.
   var lift_head:=smoothstep(4.,15.,f)*(1.-smoothstep(15.,22.,f))
   var nod:=smoothstep(15.,22.,f)*(1.-smoothstep(26.,42.,f))
   head_angle=lerpf(head_angle,-.58,lift_head)
   head_angle=lerpf(head_angle,.18,nod)
   socket+=Vector2(-13.,-23.)*lift_head+Vector2(7.,13.)*nod
 var head:=pivot_at(NECK,socket,head_angle)
 if axe!=null and attack and not spell:
  # Ajustar la nuca antes de cerrar las fauces. El filo marca el alcance.
  var stop:=reach_px+BASE.x-Axe.LIP.x*cos(axe_angle)
  head.origin.x+=(stop-(head*AXE_BITE).x)*swing
 elif spell and m.spell_style==T.Magic.Art.FAULT:
  var plant:=smoothstep(17.,23.,f)*(1.-smoothstep(25.,36.,f))
  var contact:=Vector2(BASE.x+T.Magic.BITE*UNIT/proportion,BASE.y-3.)
  head.origin+=(contact-Vector2.from_angle(axe_angle)*Axe.LIP.x-head*AXE_BITE)*plant
 elif bite and attack and axe==null:
  head.origin.x+=(BASE.x+reach_px-(head*Vector2(1430,599)).x)*hit
 var open:=.026+.026*breath+.092*growl+.047*walk+.22*fake
 open+=(.79 if bite else .29)*smoothstep(3.,15.,f)*(1.-close)+.12*m.intensity
 if axe!=null:
  axe.clench=3.*coil+2.*swing
  if leap and attack:
   axe.clench+=5.*smoothstep(12.,20.,f)*(1.-smoothstep(26.,38.,f))
  open=-.075+.003*breath-axe.clench/250.
  # El borde inferior del hacha nunca atraviesa el suelo.
  var floor_y:=BASE.y-(3. if spell and m.spell_style==T.Magic.Art.FAULT else 10.)-maxf(Axe.LIP.x*sin(axe_angle),110.)
  head.origin.y-=maxf(0.,(head*AXE_BITE).y-floor_y)
 var jaw:=pivot_at(JAW,head*JAW,head_angle+open)
 if axe!=null:
  # Prolongar el mentón hacia el hocico sin desplazar la articulación.
  var extension:Vector2=head.x*.045
  jaw.x+=extension
  jaw.origin-=extension*JAW.x
 var ear:=.082*sin(3.9*t)+.21*Motion.Homunculus.pulse(t,3.8,.12,.08)-.128*listen
 ear-=.22*coil+.11*walk+.15*shift
 # Repartir el tirón del hacha entre la cruz y la nuca, sin mover las patas.
 var tension:float=0.
 if axe!=null:
  tension=smoothstep(24.,104.,(head*NECK).distance_to(body*NECK))
  if tension>0.:
   for j:int in range(chest_start,mane_end):
    var p:=src[j]
    if p.x<=820.: continue
    var weight:float=smoothstep(820.,1280.,p.x)*tension*(1.-smoothstep(410.,585.,p.y))
    posed[j]=posed[j].lerp((head*p-BASE)/SCALE,weight)
 # La gola comparte la transición de la crin hasta la base del cráneo.
 for j:int in range(ends[cursor],ends[cursor+2]):
  var p:=src[j]
  var follow:=lerpf(smoothstep(1005.,1265.,p.x),smoothstep(820.,1280.,p.x),tension*(1.-smoothstep(410.,585.,p.y)))
  posed[j]=((body*p).lerp(head*p,follow)-BASE)/SCALE
 cursor+=2
 put(jaw)
 put(head if axe!=null else pivot_at(EAR,head*EAR,head_angle+ear))
 assert(cursor+1==ends.size())
 crown=(body*Vector2(1045,121)-BASE)/SCALE
 eye=(head*Vector2(1406,502)-BASE)/SCALE
 hinge=(head*JAW-BASE)/SCALE
 tooth=(head*Vector2(1430,599)-BASE)/SCALE
 lower=(jaw*Vector2(1430,608)-BASE)/SCALE
 edge=tooth if bite else paws[strike]+Vector2(.073,0)
 shine=clampf(m.flare+.26*growl+.44*coil,0.,1.)
 blink=Motion.Homunculus.pulse(t,4.7,.67,.035)*(1.-attack_weight(f))
 flash=smoothstep(16.,22.,f)*(1.-smoothstep(24.,31.,f)) if not bite else 0.
 arc.clear()
 if axe!=null:
  shine=minf(1.,.76+.12*breath+.38*coil+.22*reach)*(1.-blink)
  flash=0. if spell else smoothstep(16.,22.,f)*(1.-smoothstep(24.,36.,f))
 if m.state!=Motion.State.ATTACK: flash=0.
 if flash>0. and axe==null:
  for j:int in range(9):
   var u:=j/8.
   arc.append(edge+Vector2(-.46*u*u,(.48 if rise else (-.18 if low else -.47))*sin(u*1.52)))
 if m.live!=null and absf(m.live.heading)<.74 and pivot>.13:
  pose_turn(m,absf(m.live.heading))
 if axe!=null:
  axe.in_profile=view==null
  var grip:Vector2=(head*AXE_BITE-BASE)/SCALE
  var yaw:=0.
  if view!=null:
   var idx:=views.find(view)
   var uv:Vector2=[Vector2(964,415),Vector2(1613,416),Vector2(1983,421)][idx]
   var cell_rect:Rect2=CELLS[idx]
   var q:Vector2=(uv-cell_rect.position)/cell_rect.size
   grip=view.posed[0]+(view.posed[12]-view.posed[0])*q.x+(view.posed[104]-view.posed[0])*q.y
   if not attack: yaw=1.-smoothstep(.0,.8,absf(m.live.heading))
  axe.magic=prepare_magic(f) if spell and m.state==Motion.State.ATTACK else 0.
  edge=axe.pose(grip,axe_angle,SCALE,t,maxf(walk,swing),flash,yaw)
  if flash>.01:
   var sweep:=1.16 if rise else (-1.35 if dash else -1.81)
   for j:int in range(25):
    var u:=j/24.
    arc.append(grip+Vector2.from_angle(axe_angle+u*sweep*minf(1.,(f-16.)*.18))*Axe.LIP.x/SCALE)

# La estela termina exactamente en el filo. Las bandas se estrechan hacia la carga.
func blood_arc(canvas:Node2D,tint:Color)->void:
 var center:=axe.grip
 for layer:int in range(4):
  var width:float=[.22,.112,.035,.009][layer]
  var ink:Color=[Color("b30027"),Color("fa0928"),Color("ff693e"),Color("fff0bc")][layer]
  var outer:=PackedVector2Array()
  var inner:=PackedVector2Array()
  var colors:=PackedColorArray()
  var wash:=PackedColorArray()
  for i:int in range(arc.size()):
   var t:=float(i)/(arc.size()-1)
   var ray:Vector2=(arc[i]-center).normalized()
   var at:=arc[i]+ray*(.021*sin(PI*t)+(.007 if layer==3 else 0.))
   var size:=width*(1.-t)*(.74+.56*sin(PI*t))
   var a:=flash*tint.a*(1.-t*t*t)
   outer.append(at)
   colors.append(Color(ink,a))
   if i<arc.size()-1:
    inner.append(at-ray*size)
    wash.append(Color(ink,a*(.12 if layer==0 else .44)))
   if layer==1 and i%3==1:
    var spark:=at+ray*(.016+.056*absf(sin(i*57.)))
    canvas.draw_line(spark,spark+(arc[i-1]-arc[i])*.86,Color("ff472a",a),.007,true)

  inner.reverse()
  wash.reverse()
  outer.append_array(inner)
  colors.append_array(wash)
  canvas.draw_polygon(outer,colors)

static func attack_weight(f:float)->float:
 return smoothstep(0.,4.,f)*(1.-smoothstep(37.,46.,f))

func pose_turn(m:Motion,angle:float)->void:
 var index:=2 if angle<.18 else (1 if angle<.46 else 0)
 view=views[index]
 var width:=(.64+1.58*angle)*835./SCALE
 var mirror:=m.facing if index==2 else 1.
 var transfer:=m.swivel.transfer
 for i:int in range(view.points.size()):
  var pt:=view.points[i]
  var x:=pt.x/view.size.x
  var foot:=smoothstep(-.35,0.,pt.y)
  var body:=1.-foot
  var bend:=body*(.043*m.pivot+.024*transfer)
  var step:=foot*maxf(0.,x*transfer*mirror)*.14
  view.posed[i]=Vector2(x*width*mirror+.054*angle+body*.05*transfer,pt.y+bend-step)
 crown=Vector2(0.,-.89)
 eye=Vector2(angle*.79,-.47)

func visible_mesh()->MeshLayer:
 return self if view==null else view

func visible_sheet()->Texture2D:
 return ART if view==null else TURN_ART

func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 var mesh:=visible_mesh()
 if view==null and not shadow and tooth.distance_to(lower)>.02:
  canvas.draw_colored_polygon(PackedVector2Array([hinge-Vector2(.04,.023),tooth,lower,hinge+Vector2(-.02,.04)]),Color(.14,.035,.058)*tint)
 var pigment:=PackedColorArray([tint])
 if shadow:
  for i:int in range(mesh.posed.size()):
   mesh.colors[i]=Color(clampf(.25-.5*mesh.posed[i].y,0.,1.),0.,0.,tint.a)
  pigment=mesh.colors
 var order:=attack_order if raised_paw and view==null else mesh.indices
 var profile_axe:bool=axe!=null and view==null and not shadow
 if profile_axe: order=behind_axe
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),order,mesh.posed,pigment,
  mesh.floor_uv if shadow else mesh.uv,PackedInt32Array(),PackedFloat32Array(),visible_sheet().get_rid())
 if axe!=null:
  axe.draw(canvas,tint,shadow)
  if profile_axe:
   RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),above_axe,posed,pigment,
    uv,PackedInt32Array(),PackedFloat32Array(),ART.get_rid())
  if not shadow and not arc.is_empty(): blood_arc(canvas,tint)
 if shadow or view!=null: return
 if blink>.1: canvas.draw_line(eye-Vector2(.013,.009),eye+Vector2(.012,.009),Color(.05,.024,.048,blink),.017)
 if shine>.01:
  if axe!=null: canvas.draw_circle(eye,.012,Color("ffb849",shine))
  for j:int in range(1,5):
   canvas.draw_circle(eye,.009*j,Color(1.,.63,.105,.15*shine) if axe!=null else Color(1.,.04,.012,.12*shine))
  canvas.draw_line(eye-Vector2(.009,.005),eye+Vector2(.009,.005),Color("ffebaa",shine) if axe!=null else Color(1.,.69,.42,shine),.007)
 if axe!=null: return
 for i:int in range(1,arc.size()):
  for n:int in range(3):
   var offset:=Vector2(.016,-.024)*n
   var fade:=flash*(1.-float(i)/arc.size())
   canvas.draw_line(arc[i-1]+offset,arc[i]+offset,Color(.65,.78,1.,fade*.79),.016*fade)
   canvas.draw_line(arc[i-1]+offset,arc[i]+offset,Color(1.,.97,.94,fade),.005*fade)

# Encender el rubí durante la carga sin activar el arco del ataque físico.
func prepare_magic(frame:float)->float:
 return smoothstep(0.,9.,frame)*(1.-smoothstep(31.,42.,frame))

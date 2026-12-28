extends "res://scripts/guard_skin.gd"

const Atlas=preload("res://scripts/procession_atlas.gd")
const Acolyte=preload("res://scripts/acolyte_pose.gd")
const Porter=preload("res://scripts/porter_pose.gd")
const Move=Motion.Tactics.Move
const NEAR_WING:=[0,0,355,0,355,169,320,158,340,207,388,251,354,295,302,260,201,321,0,321]
const FAR_WING:=[357,25,542,25,542,159,469,227,404,159,414,218,360,198,327,192,358,161]
# Alzado, recorrido del brazo, contrapeso y retraso del paño.
const STYLE:={
 25:Vector4(.93,.120,.20,.63),29:Vector4(.33,.072,.16,1.1),
 28:Vector4(1.02,.105,.15,.57),27:Vector4(.65,.139,.29,1.2),
 5:Vector4(.47,.118,.25,.71),6:Vector4(.29,.067,.13,1.45),
 7:Vector4(.43,.103,.15,1.19),8:Vector4(.31,.059,.14,1.04),
 30:Vector4(.54,.118,.17,.89),31:Vector4(.98,.145,.32,1.08),
 32:Vector4(.25,.084,.13,.86),33:Vector4(.91,.132,.25,.83),
 9:Vector4(.48,.121,.19,.61),10:Vector4(.38,.115,.22,.71),
 11:Vector4(1.22,.103,.16,.55),34:Vector4(.51,.146,.22,1.44),
 35:Vector4(.65,.095,.15,1.12),12:Vector4(.85,.136,.37,.64),
 13:Vector4(.51,.132,.21,.23),36:Vector4(.68,.109,.18,.38),
 37:Vector4(.96,.116,.23,1.18),38:Vector4(.47,.149,.16,.39),
 39:Vector4(.48,.096,.21,1.55),40:Vector4(.84,.141,.32,1.3)}

var rival:int
var porter:Porter
var base:Vector2
var acolyte:Acolyte
var pupil:Vector2
var hip:Vector2
var back_elbow:Vector2
var free_wrist:Vector2
var elbow:Vector2
var wrist:Vector2
var point:Vector2
var style:Vector4
var weights:=PackedVector4Array()
var leg_weights:=PackedVector4Array()
var thighs:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var shins:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var boots:Array[Transform2D]=[Transform2D.IDENTITY,Transform2D.IDENTITY]
var hems:=PackedVector4Array()
var body_end:int
var sleeves:=PackedInt32Array()
var tail_start:int
var claw_start:int
var weapon_start:int
var far_start:int
var near_start:int
var two_grips:bool
var bow:Transform2D
var drawstring:float
var bolt_visible:bool
var bolt_center:Vector2

func _init(id:int)->void:
 rival=id
 super(false)

func sentry()->void:
 var spec:Array=Atlas.POSES[rival]
 var cell:Rect2=spec[1]
 art=Atlas.texture(rival)
 base=spec[2]
 unit=1./spec[3]
 origin=(cell.position-base)*unit
 size=cell.size*unit
 center_x=origin.x+size.x*.5
 pupil=spec[4]
 hip=spec[5]
 back_elbow=spec[6]
 free_wrist=spec[7]
 elbow=spec[8]
 wrist=spec[9]
 point=spec[10]
 style=STYLE[rival]
 two_grips=Atlas.CUFFS.has(rival)
 if Atlas.FOLDS.has(rival) or Atlas.CALVES.has(rival):
  var patch:Array=Atlas.CALVES[rival] if Atlas.CALVES.has(rival) else Atlas.FOLDS[rival]
  var source:Rect2=patch[0]
  piece(polygon(patch[1]),Color(.68,.65,.65))
  for i:int in range(4):
   var sample:=source.position+Vector2(1. if i in [1,2] else 0.,float(i/2))*source.size
   uv[i]=sample/art.get_size()+Vector2(6,0)
   shade[i]=sample/art.get_size()-Vector2(2,0)
 elif Atlas.LINING.has(rival):
  var lining:Array=Atlas.LINING[rival]
  var a:Vector2=lining[0]
  var b:Vector2=lining[1]
  var n:Vector2=(a-b).normalized().orthogonal()*lining[2]
  piece(PackedVector2Array([a-n,b-n,b+n,a+n]),Color(.78,.76,.76),lining[3])
 if rival==35:
  # La parte de la vara que pasa por detrás de la rodilla.
  piece(polygon([442,374,457,379,376,591,363,590]),Color(.87,.86,.81),Vector2(502,238))
 var blade:=polygon(Atlas.GRIP[rival])
 var cuts:Array[PackedVector2Array]=[blade]
 if rival==Motion.Tactics.ACOLYTE:
  acolyte=Acolyte.new()
  acolyte.cut(self,cuts)
 if rival==5:
  cuts.append(polygon(NEAR_WING))
  cuts.append(polygon(FAR_WING))
 if Atlas.CLAWS.has(rival): cuts.append(polygon(Atlas.CLAWS[rival]))
 if rival==25:
  # Las dos piernas pasan detrás del faldón al recoger el pie.
  porter=Porter.new()
  for side:int in range(2):
   for part:int in range(3):
    var leg:=polygon(Atlas.PORTER_LEGS[side][part])
    cuts.append(leg)
    piece(leg,Color.WHITE)
    for k:int in range(leg.size()):
     var joint:float=part
     if part>0 and k<2: joint-=.5
     if part<2 and k>=leg.size()-2: joint+=.5
     leg_weights.append(Vector4(side,minf(joint,1.),maxf(0.,joint-1.),1.))
     weights.append(Vector4.ZERO)
     hems.append(Vector4.ZERO)
  porter.cut_arm(self,cuts)
  point=Porter.enlarged(point)
 if rival==28: cuts.append(polygon([566,1090,641,1090,641,1244,566,1244]))
 if rival==27:
  cuts.append(polygon([579,708,646,708,646,1091,579,1091]))
  cuts.append(polygon(Atlas.TAIL))
 if rival==35:
  cuts.append(polygon([363,598,383,598,439,434,455,425,443,402,423,408]))
 if Atlas.SLEEVES.has(rival):
  for outline:Array in Atlas.SLEEVES[rival]: cuts.append(polygon(outline))
 if rival==32:
  cuts.append(polygon([553,799,607,799,607,851,553,851]))
  cuts.append(polygon([336,844,479,919,479,928,333,850]))
 var lookup:Dictionary[Vector2,int]={}
 # Cortar una vez en la carga. Los vértices contiguos comparten índice,
 # pesos y posición, también en las costuras de las dos manos.
 var count:=Vector2i(19,20)
 var delta:Vector2=cell.size/Vector2(count)
 for row:int in range(count.y):
  for col:int in range(count.x):
   var at:=cell.position+Vector2(col,row)*delta
   var parts:Array[PackedVector2Array]=[PackedVector2Array([at,at+Vector2(delta.x,0),at+delta,at+Vector2(0,delta.y)])]
   for cutout:PackedVector2Array in cuts:
    var outside:Array[PackedVector2Array]=[]
    for region:PackedVector2Array in parts:
     outside.append_array(Geometry2D.clip_polygons(region,cutout))
    parts=outside
   for region:PackedVector2Array in parts:
    for k:int in Geometry2D.triangulate_polygon(region):
     var p:Vector2=region[k]
     if not lookup.has(p):
      lookup[p]=src.size()
      src.append(p)
      masks.append(Color.WHITE)
      uv.append(p/art.get_size()+Vector2(6,0))
      shade.append(p/art.get_size()-Vector2(2,0))
     faces.append(lookup[p])
 body_end=src.size()
 if acolyte!=null:
  weights.resize(acolyte.ends[-1])
  leg_weights.resize(acolyte.ends[-1])
  hems.resize(acolyte.ends[-1])
 for i:int in range(weights.size(),body_end): bind_vertex(src[i])
 if Atlas.SLEEVES.has(rival):
  sleeves.append(body_end)
  for outline:Array in Atlas.SLEEVES[rival]:
   for arm:PackedVector2Array in Geometry2D.clip_polygons(polygon(outline),blade):
    piece(arm,Color.WHITE)
   sleeves.append(src.size())
 tail_start=src.size()
 if rival==27:
  var torso_faces:=faces.size()
  piece(polygon(Atlas.TAIL),Color.WHITE)
  faces=faces.slice(torso_faces)+faces.slice(0,torso_faces)
 claw_start=src.size()
 if porter!=null: porter.counterweight(self,cuts[1])
 elif Atlas.CLAWS.has(rival): piece(polygon(Atlas.CLAWS[rival]),Color.WHITE)
 weapon_start=src.size()
 if rival==32:
  # Extraer las dos diagonales impresas para que sólo quede la cuerda móvil.
  var parts:Array[PackedVector2Array]=[blade]
  for diagonal:Array in [[321,819,448,757,454,766,344,820],[340,831,481,917,477,930,328,843]]:
   var pieces:Array[PackedVector2Array]=[]
   for region:PackedVector2Array in parts: pieces.append_array(Geometry2D.clip_polygons(region,polygon(diagonal)))
   parts=pieces
  for region:PackedVector2Array in parts: piece(region,Color.WHITE)
 elif porter!=null: porter.bell(self)
 else: piece(blade,Color.WHITE)
 far_start=src.size()
 if rival==5:
  # Pintar el ala lejana detrás de la oreja incluso al cerrar el vuelo.
  var body_faces:=faces.size()
  piece(cuts[2],Color(.83,.82,.86))
  faces=faces.slice(body_faces)+faces.slice(0,body_faces)
 near_start=src.size()
 if rival==5: piece(cuts[1],Color.WHITE)
 if rival==25:
  # Reservar U=122 para la tinta del Porteador. La sombra conserva sus UV.
  for i:int in range(uv.size()): uv[i].x+=116.
 ends.append(src.size())

func bind_vertex(p:Vector2)->void:
 if acolyte!=null:
  weights.append(Vector4.ZERO)
  leg_weights.append(Vector4.ZERO)
  var stole:float=smoothstep(316.,506.,p.y)
  var mantle:float=1.-smoothstep(222.,382.,p.x)
  hems.append(Vector4(0.,0.,maxf(stole,mantle),0.))
  return
 var below:float=inverse_lerp(hip.y,base.y,p.y)
 if Atlas.FOLDS.has(rival) and weights.size()<4:
  leg_weights.append(Vector4.ZERO)
  weights.append(Vector4.ZERO)
  hems.append(Vector4.ZERO)
  return
 var shoulder_mix:float=0.
 var toe:float=0.
 var hem:float=(1.-smoothstep(32.,99.,absf(p.x-base.x)))*smoothstep(.15,.55,below)
 if rival==25: hem*=smoothstep(198.,242.,p.x)
 if rival in [12,13,31,36,38,40]: hem*=.18
 var loose:float=smoothstep(77.,252.,hip.x-p.x)*(1.-smoothstep(-.13,.22,below))
 var skull:float=(1.-smoothstep(48.,156.,p.distance_to(pupil)))*(1.-smoothstep(15.,102.,p.y-pupil.y))
 var lead:float=1.-smoothstep(25.,83.,p.distance_to(Geometry2D.get_closest_point_to_segment(p,elbow,wrist)))
 var guard:float=1.-smoothstep(22.,69.,p.distance_to(Geometry2D.get_closest_point_to_segment(p,back_elbow,free_wrist)))
 var wrist_mix:float=1.-smoothstep(47.,maxf(74.,elbow.distance_to(wrist)+12.),p.distance_to(wrist))
 var finger:float=1.-smoothstep(33.,maxf(68.,free_wrist.distance_to(back_elbow)+12.),p.distance_to(free_wrist))
 if rival==32: guard*=smoothstep(792.,842.,p.y)
 if Atlas.CLAWS.has(rival):
  guard*=1.-smoothstep(0.,35.,p.y-free_wrist.y)
  if weights.size()<4 and Atlas.CALVES.has(rival): guard=0.
 elif rival in [36,38,40]:
  var knuckles:float=1.-smoothstep(45.,85.,p.distance_to(free_wrist+Vector2(-1,53)))
  guard=maxf(guard,knuckles)
  finger=maxf(finger,knuckles)
 if rival==5:
  toe=smoothstep(.0,.68,below)*(1.-smoothstep(216.,338.,p.x))
  hem=0.
 var leg:=Vector4.ZERO
 if porter!=null:
  # La boca del faldón gira con el muslo, pero no se estira hasta el tobillo.
  var seam:float=smoothstep(310.,386.,p.x)*smoothstep(309.,371.,p.y)
  leg=Vector4(1.,0.,0.,seam)
  guard=0.
  loose=smoothstep(208.,365.,p.y)*(1.-smoothstep(116.,166.,p.x))
 elif rival!=5 and below>0.:
  var nearest:float=INF
  for side:int in range(2):
   var points:Vector4=Atlas.LEGS[rival][side]
   var knee:=Vector2(points.x,points.y)
   var ankle:=Vector2(points.z,points.w)
   var thigh:=Geometry2D.get_closest_point_to_segment(p,hip,knee)
   var shin:=Geometry2D.get_closest_point_to_segment(p,knee,ankle)
   var distance:=minf(thigh.distance_to(p),shin.distance_to(p))
   if p.y>ankle.y-14. and p.x>ankle.x: distance=minf(distance,maxf(0.,p.x-ankle.x-105.))
   if distance>=nearest: continue
   nearest=distance
   var shin_mix:=smoothstep(-47.,45.,p.y-knee.y)
   var sole:=smoothstep(-28.,14.,p.y-ankle.y)
   var inside:=1.-smoothstep(58.,133.,distance)
   leg=Vector4(side,shin_mix,sole,inside*smoothstep(.0,.41,below)*(1.-hem))
 if rival==27 and p.x<815. and p.y>1040.:
  leg.w*=smoothstep(1066.,1111.,p.y)
 leg_weights.append(leg)
 weights.append(Vector4(0. if porter!=null else lead,wrist_mix,guard,finger))
 if two_grips:
  var socket:Vector2=Atlas.SHOULDERS[rival][0]
  var distance:float=p.distance_to(Geometry2D.get_closest_point_to_segment(p,socket,elbow))
  shoulder_mix=(1.-smoothstep(20.,51.,distance))*smoothstep(0.,socket.distance_to(elbow),p.distance_to(socket))
 hems.append(Vector4(shoulder_mix,toe*(1.-hem),maxf(hem,loose),skull))

func place_leg(side:int,boot:Stride.Boot,m:Motion,body:Transform2D)->void:
 var points:Vector4=Atlas.LEGS[rival][side]
 var knee:=Vector2(points.x,points.y)
 var ankle:=Vector2(points.z,points.w)
 var depth:float=-1. if side==0 else 1.
 var anchor:=hip+Vector2(22.*depth,11.)
 var root:Vector2=body*anchor
 var at_rest:Vector2=(ankle-base)*unit
 var transfer:Vector2=boot.contact-boot.rest
 # Un paso de guardia conserva la separación entre las dos piernas.
 # La fase y el relevo de apoyo siguen la distancia real recorrida.
 if acolyte!=null:
  at_rest.x+=.119 if side==0 else -.013
 elif porter==null:
  var width:float=clampf(absf(at_rest.x)*.59,.135,.194)
  transfer.x+=m.weight*(boot.rest.x+width*depth-at_rest.x)
 else:
  # Mantener el mismo desplazamiento en reposo y en marcha para que el
  # pie de apoyo no resbale durante la frenada.
  at_rest.x+=.056 if side==0 else -.039
 if porter!=null and m.footwork==null and m.state==Motion.State.ATTACK:
  # Las poses sueltas del bestiario no tienen un historial de apoyos.
  var support:Vector4=m.porter_support()
  transfer=Vector2(support.x,support.y) if side==0 else Vector2(support.z,support.w)
 var heel:Vector2=at_rest+transfer
 var upper:float=knee.distance_to(anchor)*unit
 var lower:float=knee.distance_to(ankle)*unit
 var axis:Vector2=heel-root
 var t:float=clampf(.5+.5*(upper*upper-lower*lower)/maxf(.001,axis.length_squared()),.24,.79)
 var r:float=upper*upper-axis.length_squared()*t*t
 var bend:float=sqrt(.5*(r+sqrt(r*r+.000002)))
 var joint:Vector2=root+axis*t+axis.orthogonal().normalized()*bend
 thighs[side]=Base.bone(anchor,knee,root,joint,unit)
 shins[side]=Base.bone(knee,ankle,joint,heel,unit)
 var roll:float=clampf((boot.hinge-boot.contact).angle()-(boot.ankle-boot.sole).angle(),-.15,.18)
 boots[side]=pin(ankle,heel,roll*smoothstep(.0,.04,-boot.contact.y))

# Los codos se resuelven desde el hombro hasta la mano. Cerca de la
# extensión la flexión se agota suavemente antes de alcanzar el límite.
func sleeve(index:int,body:Transform2D,weapon:Transform2D)->Vector2:
 var socket:Vector2=Atlas.SHOULDERS[rival][index]
 var joint:Vector2=elbow if index==0 else back_elbow
 var grip:Vector2=Atlas.CUFFS[rival][index] if two_grips else wrist
 var a:Vector2=body*socket
 var b:Vector2=weapon*grip
 var upper:float=socket.distance_to(joint)*unit
 var lower:float=joint.distance_to(grip)*unit
 var axis:Vector2=b-a
 var t:float=clampf(.5+.5*(upper*upper-lower*lower)/maxf(.001,axis.length_squared()),.19,.81)
 var reach:float=upper*upper-axis.length_squared()*t*t
 var flex:float=sqrt(.5*(reach+sqrt(reach*reach+.000006)))
 var branch:float=signf((joint-socket).dot((grip-socket).orthogonal()))
 var hinge:Vector2=a+t*axis+axis.orthogonal().normalized()*flex*branch
 var arm:Transform2D=Base.bone(joint,grip,hinge,b,unit)
 var offset:Vector2=hinge-body*joint
 for i:int in range(sleeves[index],sleeves[index+1]):
  var p:Vector2=src[i]
  var seam:float=1.-smoothstep(18.,42.,p.distance_to(grip))
  var socket_mix:float=1.-smoothstep(10.,34.,p.distance_to(joint))
  vertices[i]=(arm*p).lerp(body*p+offset,socket_mix).lerp(weapon*p,seam)
 return offset

# Las manos siguen la guarda. En las armas largas el segundo brazo recoge
# el extremo del mango y el filo nunca se escala con la extensión.
func position_skin(s:Stride,m:Motion)->void:
 var move:int=m.hunt_move
 var attack:bool=m.state==Motion.State.ATTACK
 var frame:float=m.frame if attack else 0.
 var brace:float=clampf(m.stroke.x,0.,1.)
 var action:float=clampf(m.stroke.y,0.,1.)
 var follow:float=m.stroke.w
 var charge:float=brace+action
 var swing:float=m.weight*cos(m.gait-.26)
 var lag:float=m.weight*cos(m.gait-.81)
 var lean:float=m.body.x+.034*swing+.026*m.vital.x
 lean=clampf(lean,-.17,.155)
 var drift:=Vector2(m.body.w,clampf(m.body.y,-.038,.052)+.008*m.vital.x)
 var low:bool=move in [Move.LOW,Move.FEINT,Move.SLAM,Move.QUAKE,Move.FROST]
 var cast:bool=Motion.Tactics.marked(move) or Motion.Tactics.projectile(move)
 var thrust:bool=move in [Move.THRUST,Move.RUSH,Move.POUNCE]
 var raised:bool=move==Move.RISE
 var launch:=Vector2(-.037,-.047)*brace+Vector2(style.y,.021)*action
 var pitch:float=.042*lag+.027*m.vital.y
 var rest:float=(point-wrist).angle()
 var drop:float=.25 if low else (-.63 if raised else .02)
 if move==Move.SLAM: drop=.62
 if move==Move.REAP: drop=.32
 if thrust: drop=-.07
 if raised: launch.y+=.12*brace-.125*action
 elif low: launch.y+=.113*action
 elif cast: launch.y-=.088*brace+.048*action
 if rival in [6,8,29]:
  # El farol y los amuletos cuelgan del puño por gravedad.
  pitch+=.15*brace-.21*action+.09*follow
  if rival==Motion.Tactics.ACOLYTE:
   # El puño inicia el arco y la cadena se tensa al descargar.
   var tuck:float=m.pivot
   var arc:float=.68 if raised else (.36 if low else .49)
   pitch=.11*m.weight*cos(m.gait-1.24)+.045*m.vital.y+.38*brace-arc*action+.16*follow
   pitch=lerpf(pitch,-.18,tuck)
   launch+=Vector2(-.045*tuck,-.035*tuck)
   if move==Move.SIGIL:
    launch.y-=.024*brace
    pitch+=.13*brace-.09*action
   elif move==Move.WAVE:
    launch.y+=.113*brace+.069*action
    pitch-=.22*brace
   elif move==Move.BOLT:
    launch.x-=.046*brace
    launch.y-=.081*action
    pitch-=.21*action
   elif raised:
    launch.y+=.083*brace
   elif low:
    launch.y-=.065*brace
   # La invocación se sostiene sobre el pie trasero, el barrido traslada
   # la cadera al delantero y deja que la cadena recobre la vertical.
   if cast:
    lean+=.036*brace-.052*action
    drift.y+=.018*brace-.013*action
    launch.x-=.056*action
   else:
    drift.x+=.028*action
    drift.y+=(.036 if raised else .013)*brace+(.031 if low else .0)*action
    pitch+=.48*brace*action
 elif rival==32:
  var aim:=smoothstep(1.,16.,frame)*(1.-smoothstep(25.,33.,frame))
  var recoil:=smoothstep(23.,23.95,frame)*(1.-smoothstep(24.,28.,frame))
  var reload:=smoothstep(28.,35.,frame)*(1.-smoothstep(37.,46.,frame))
  pitch+=.18*(1.-aim)+.32*reload-.14*recoil
  launch=Vector2(.025*aim-.053*recoil,-.018*aim+.061*reload)
  drawstring=smoothstep(23.,23.7,frame)*(1.-smoothstep(32.,40.,frame))
  bolt_visible=frame<23. or frame>=40.
  if not Motion.Tactics.projectile(move):
   pitch+=.24*brace-.32*action
   launch.x+=.103*action
   drawstring=0.
   bolt_visible=true
 elif two_grips:
  pitch+=style.x*(.45 if raised else -.77)*brace+(.24 if raised else .73)*action+.09*follow
  if rival==7: pitch-=.54*action
  if rival==10: pitch-=.34*action
  if rival==30: pitch+=.041*action
  if rival==7 or rival==30:
   # El torso acompaña el golpe y la mano atrasada tira del asta.
   lean+=.067*action
   drift.x+=.064*action
   launch.x-=.056*action
   if rival==30: launch.y+=.047*action
  launch.y-=.032*brace
 else:
  pitch+=style.x*(.43 if raised else (-.34 if thrust else -1.))*brace
  pitch+=wrapf(drop-rest,-PI,PI)*action+.17*follow
  if rival==35: pitch=clampf(pitch,-.38,1.2)
 if rival==12:
  # El Devorador se aplasta antes de saltar. En la descarga helada
  # las dos garras caen a la vez y el cráneo queda entre los hombros.
  lean+=.115*brace+.083*action
  drift.y+=.066*brace
  launch.y+=.098*action if move==Move.FROST else -.072*action
 if rival==31:
  lean+=.07*action-.09*brace
  launch.y-=.106*action if raised else .043*brace
 if rival==5:
  lean=.046*m.wing+.08*brace+.145*action
  launch.y-=.036*action
 if rival in [13,36,38]: lean*=.72
 if porter!=null:
  porter.sample(m)
  lean=porter.lean
  drift=porter.drift
 var waist:Vector2=(hip-base)*unit+drift
 var body:=pin(hip,waist,lean)
 var neck:Vector2=pupil+Vector2(-47,51)
 var head:=pin(neck,body*neck,porter.nod if porter!=null else .44*lean+.59*m.detail.x)
 if rival==Motion.Tactics.ACOLYTE:
  var nod:float=.027*m.weight*cos(2.*m.gait-1.32)+.054*brace-.043*action+.033*follow
  head=pin(Acolyte.NECK,body*Acolyte.NECK,head.get_rotation()+nod)
 eye=head*pupil
 crown=head*(pupil-Vector2(31,64))
 var shoulder:Vector2=body*wrist
 var lead:Vector2=launch+Vector2(-.019*swing,.011*lag+.008*m.vital.y)
 var handle:Vector2=wrist.lerp(free_wrist,.51) if two_grips else wrist
 var weapon:=pin(handle,body*handle+lead,pitch+.51*lean)
 if acolyte!=null:
  weapon=acolyte.limit_reach(self,body,weapon,m)
 if rival==Motion.Tactics.ACOLYTE and Motion.Tactics.projectile(move):
  # La onda cae hasta el suelo. El proyectil alto nace en la brasa.
  var release:float=smoothstep(12.,23.,frame)*(1.-smoothstep(26.,42.,frame))
  var source:Vector2=Vector2(Motion.Tactics.CENSER_START,-1.08 if move==Move.BOLT else -.41)/Motion.Game.ENEMY_HEIGHT[rival/3]
  var angle:float=.23 if move==Move.BOLT else -.08
  weapon=weapon.interpolate_with(pin(point,source,angle),release)
 if rival==32:
  var target:=Vector2(Motion.Tactics.BOW_START,-Motion.Tactics.BOW_HEIGHT)/Motion.Game.ENEMY_HEIGHT[10]
  var lock:float=smoothstep(6.,19.,frame)*(1.-smoothstep(23.,24.6,frame)) if Motion.Tactics.projectile(move) else 0.
  var level:=pin(point,target,.0)
  weapon=weapon.interpolate_with(level,lock)
  if Motion.Tactics.projectile(move):
   # El tirador baja el hombro al encarar la culata.
   body.origin.y+=.051*lock
   head.origin.y+=.051*lock
   eye.y+=.051*lock
   crown.y+=.051*lock
 # Mantener el extremo más bajo del arma sobre la losa.
 var bottom:float=-INF
 for i:int in range(weapon_start,far_start): bottom=maxf(bottom,(weapon*src[i]).y)
 weapon.origin.y-=maxf(0.,bottom-.012)
 hand=weapon*wrist
 tip=weapon*point
 var wrist_delta:Vector2=hand-shoulder
 var elbow_delta:=wrist_delta*.49+Vector2(-.017*brace,.024*action+.011*lag)
 var guard_angle:=style.z*(-.56*lag+.55*action-.41*brace)+.035*m.vital.y
 var free:=pin(back_elbow,body*back_elbow+Vector2(.024*swing-.024*action,-.01*lag),lean+guard_angle)
 var guard_delta:Vector2=free*back_elbow-body*back_elbow
 var palm_delta:Vector2=weapon*free_wrist-body*free_wrist if two_grips else free*free_wrist-body*free_wrist
 if rival==12: palm_delta+=Vector2(.085*action,-.108*brace+.061*action)
 if rival==31: palm_delta+=Vector2(-.081*action,.037*brace)
 if not sleeves.is_empty():
  elbow_delta=sleeve(0,body,weapon)
  if two_grips: guard_delta=sleeve(1,body,weapon)
 var tucked:=Vector2(-.031*m.wing_lag-.092*action,.037*m.wing+.075*brace)
 if s!=null:
  for side:int in range(2): place_leg(side,s.boots[side],m,body)
 var cloth:float=style.w*(.018*sin(m.seconds*3.1)+.022*lag-.039*action+.013*brace)
 if porter!=null: cloth=porter.sway
 var first:int=0
 if acolyte!=null:
  acolyte.articulate(self,m,body,head,hand,thighs,shins,boots)
  first=acolyte.ends[-1]
 for i:int in range(first,body_end):
  if porter!=null and i>=porter.arm_start and i<porter.arm_end: continue
  var p:Vector2=src[i]
  var w:Vector4=weights[i]
  var h:Vector4=hems[i]
  var at:Vector2=body*p
  if h.w>0.: at=at.lerp(head*p,h.w)
  var leg:Vector4=leg_weights[i]
  if leg.w>0.:
   var side:int=int(leg.x)
   var lower:Vector2=(shins[side]*p).lerp(boots[side]*p,leg.z)
   at=at.lerp((thighs[side]*p).lerp(lower,leg.y),leg.w)
  if h.y>0.: at=at.lerp((p-base)*unit+tucked,h.y)
  if h.z>0.: at+=Vector2(cloth,.52*cloth+.008*m.vital.y)*h.z
  if two_grips:
   at=at.lerp(body*p+elbow_delta,h.x)
  elif w.x>0.:
   if sleeves.is_empty(): at=at.lerp(body*p+elbow_delta.lerp(wrist_delta,w.y),w.x)
   else: at=at.lerp(body*p+elbow_delta,w.x*(1.-w.y))
  if w.z>0.:
   if two_grips: at=at.lerp(body*p+guard_delta,w.z*(1.-w.w))
   else: at=at.lerp(body*p+guard_delta.lerp(palm_delta,w.w),w.z)
  vertices[i]=at
 if porter!=null:
  weapon=porter.weapon(self,body,elbow)
  hand=weapon*wrist
  tip=weapon*point
 if rival==27:
  # La onda viaja desde la pelvis. La punta queda libre de la zancada.
  var root:=Vector2(787,1056)
  var anchor:Vector2=body*root
  for i:int in range(tail_start,claw_start):
   var p:Vector2=src[i]
   var phase:float=clampf((root.x-p.x)/197.,0.,1.)
   var trail:float=(.024+.041*m.weight)*sin(m.seconds*4.4-3.1*phase)-.091*action
   var at:Vector2=anchor+(p-root)*unit
   at.y=minf(-.014,at.y+phase*trail)
   vertices[i]=at
 if porter!=null:
  porter.free_arm(self,body,back_elbow,free_wrist,.15*brace-.17*action+.076*lag,weapon_start)
 elif claw_start<weapon_start:
  var fold:float=(.19*brace-.17*action+.076*lag) if rival==12 else (-.18*brace+.24*action-.09*lag)
  if rival in [27,28]: fold*=.51
  var palm:=pin(free_wrist,body*free_wrist+palm_delta,lean+guard_angle)
  var knuckle:=free_wrist+Vector2(10,55)
  var talons:=pin(knuckle,palm*knuckle,palm.get_rotation()+fold)
  for i:int in range(claw_start,weapon_start):
   var p:Vector2=src[i]
   vertices[i]=(palm*p).lerp(talons*p,smoothstep(0.,63.,p.y-knuckle.y))
 var handle_end:int=porter.bell_start if porter!=null else far_start
 for i:int in range(weapon_start,handle_end): vertices[i]=weapon*src[i]
 if porter!=null:
  for i:int in range(porter.bell_start,far_start): vertices[i]=weapon*Porter.enlarged(src[i])
 if rival==5: wings(body,m,charge)
 if m.pivot>0.:
  var turn:float=1.-.39*m.pivot
  for i:int in range(vertices.size()): vertices[i].x*=turn
  tip.x*=turn
  eye.x*=turn
  crown.x*=turn
  hand.x*=turn
 if rival==32:
  bow=weapon.scaled(Vector2(1.-.39*m.pivot,1.))
  bolt_center=bow*Vector2(337+156*drawstring,831)
 flare=0.
 var intensity:float=m.flare if rival!=32 else smoothstep(13.,19.,frame)*(1.-smoothstep(21.,23.,frame))
 sweep=clampf(intensity,0.,1.)

func wings(body:Transform2D,m:Motion,fold:float)->void:
 # Húmero, carpo y radios de la membrana. La punta remata la batida
 # después del carpo, mientras el ala del fondo queda en escorzo.
 for side:int in range(2):
  var far:bool=side==0
  var root:=Vector2(407,239) if far else Vector2(365,258)
  var joint:=Vector2(504,127) if far else Vector2(317,110)
  var beat:float=m.wing*.52+m.wing_lag*.13
  var bend:float=.29*m.wing-.44*m.wing_lag
  if not far: beat+=.21*maxf(0.,m.wing)
  var sign_wing:float=1. if far else -1.
  var arm:=pin(root,body*root,body.get_rotation()+sign_wing*(beat+.36*fold))
  var fan:=pin(joint,arm*joint,arm.get_rotation()+bend-.31*fold)
  for i:int in range(far_start if far else near_start,near_start if far else src.size()):
   var p:Vector2=src[i]
   var at:Vector2=(arm*p).lerp(fan*p,smoothstep(0.,111.,joint.x-p.x))
   vertices[i]=(body*p).lerp(at,smoothstep(15.,115.,p.distance_to(root)))

func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 super(canvas,tint,shadow)
 if shadow: return
 if sweep>.01 and porter==null:
  canvas.draw_circle(tip,.012*sweep,Color(.94,.77,.57,tint.a*.77*sweep))
 if rival!=32: return
 var string:=Color(.67,.57,.45,tint.a)
 canvas.draw_line(bow*Vector2(446,764),bolt_center,string,.005)
 canvas.draw_line(bow*Vector2(478,926),bolt_center,string,.005)
 if bolt_visible:
  canvas.draw_line(bow*Vector2(338,827),bow*Vector2(572,829),Color(.74,.67,.53,tint.a),.007)
  canvas.draw_line(bow*Vector2(565,831),bow*point,Color(.86,.82,.73,tint.a),.014)

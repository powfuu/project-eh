extends "res://scripts/rival_mesh.gd"

const Motion=preload("res://scripts/rival_motion.gd")
const Sleeve=preload("res://scripts/rival_sleeve.gd")
const Stride=preload("res://scripts/rival_stride.gd")
# Uñas más bajas de cada mano en la celda de reposo.
const PAW:=Vector2(90.,97.)
const NAIL:=Vector2(70.,99.)

# Hombro y silueta del ala. La raíz queda debajo del cabello y la coraza.
const PROFILES:={
 23:[55,43, 0,34,36,34,43,35,55,29,58,43,53,53,44,63,37,74,30,80,24,83,16,91,0,96],
 5:[55,36, 0,0,62,0,62,9,51,10,49,19,51,28,60,35,54,37,46.5,40.5,37,49,34,56,30,49,25,58,20,60,13,60,0,66],
 19:[49,27, 0,0,54,0,54,11,48,19,49,26,42,33,37,44,32,51,29,69,23,78,21,96,0,96]}
const TALONS:={
 5:[[41.8,71.9,16.3,100,20.6,89.5,24.5,86.1,26.8,82,31.4,80.1,34.6,73.8,38.2,71.2,40.2,67.4,44.4,68.5,47.7,71.5,48.4,73.8,47.1,76.8,41.5,79.8,36.3,82,33.7,84.3,33.7,88.4,43.1,89.9,44.4,100]],
 19:[[62,69, 54,100,58,87,58,72,62,65,67,68,66.6,81.7,66.8,87.4,75,96,75,100]]}
# Muñeca y dirección del pliegue hacia el hueco entre rémiges.
const FOLD:={5:Vector4(43,20,33,50),19:Vector4(36,24,30,55),23:Vector4(33,59,39,81)}
const BACK:={
 23:[0,34,36,34,43,35,50,31,53,43,51,53,42,63,35,74,29,79,25,84,17,93,0,96],
 5:[57.8,33,51.3,34.5,49.3,37.1,46.1,40.4,36.6,52.1,34.3,54.3,27.1,60.3,24.5,64.8,25.8,67,23.5,71.5,28.4,70.4,32.7,67.4,30.4,73.4,34,73.8,38.2,73.4,40.8,71.2,44.4,71.2,45.8,75.3,43.5,80.9,39.5,84.3,47.7,83.9,52.6,79,54.6,73.8,54.6,70.8,52,69.7,48.7,66.7,46.7,63.3,51.6,61.4,53.6,59.6,59.5,53.6,62.7,53.9],
 19:[54,0,54,11,45,19,42,26,39,33,37,44,32,51,29,69,23,78,21,96,0,96]}
# Rémiges y jirones del propio atlas. Los extremos se abren en abanico
# desde sus inserciones y vuelven a ocultarse al plegar el ala o el manto.
const TIPS:={
 19:[[28,25, 32,14,30,28,13,44,0,67,0,39,12,24],
     [26,30, 22,24,31,20,22,44,16,63,14,93,4,91,5,57,9,40],
     [29,33, 25,21,35,18,31,38,29,54,26,80,20,80,18,60,19,43]],
 23:[[39,42, 44,36,41,46,25,51,18,49,11,53,0,62,0,38,30,34],
     [40,51, 42,44,38,60,20,72,8,73,0,84,0,60,18,57],
     [37,62, 43,54,42,70,23,88,7,93,0,96,0,80,16,75]]}
const TAIL:=[31,71.9,7.8,61.4,22.2,60.7,26.8,61,26.5,63.7,22.5,66.7,21.2,72.7,26.5,73.8,30.7,70.8,33.7,67,34,73.8,27.8,80.9,19.9,86.9,7.2,87.3]
const CLAW:=[67,63, 64,59,67,57,71,58,99,69,100,99,77,99,77,79,73,73,64,65]
const ELBOW:=[65,64.8,67.6,64.4,70.6,62.9,70.3,58.1,91.2,58.1,84.3,53.6,73.5,46.8,73.5,42.7,75.5,38.2,71.9,33.3,64.4,33.7]
# En reposo el brazo oculta la pierna lejana. La segunda viñeta del
# mismo atlas deja a la vista las dos articulaciones y todos los dedos.
const HIND_OFFSET:=Vector2(422,2)
const HAUNCH:=[46.7,63.3,45.4,57.3,49.3,58.1,52.9,59.2,58.8,62.2,66.3,65.9,66.3,71.9,62.7,73,58.5,72.7,55.9,70.8,46.7,70.4]
const HIND_FOOT:=[60.1,68.9,53.6,70.4,55.9,69.3,60.8,67.8,64.4,67.4,66.3,70.8,58.8,82.4,61.4,85.8,77.1,85.8,78.4,99.3,49.7,99.3,47.4,85.4,50,80.1,50.3,74.5]
const FOREARM:=[49.3,61.8,45.4,63.3,47.1,59.9,49,58.1,52.6,59.9,55.2,62.9,58.5,68.9,63.4,74.5,64.1,76.8,62.1,79,59.5,79,58.2,75.3,54.6,72.3,49.7,67.8]
const HAND:=[61.8,76.8,57.8,74.2,60.1,71.5,63.7,74.5,66.7,78.3,73.2,82.4,75.5,88.4,76.1,100,63.1,100,62.7,94.8,60.1,96.3,56.9,94.8,56.9,91.8,58.5,93.3,59.8,92.9,60.8,91.4,61.8,87.3,59.2,83.1]
# La mandíbula incluye los dientes inferiores. La fila superior sigue al hocico.
const FAR_EAR:=[78.8,25.5,62.1,6.4,85,6.4,86.3,27.7,84.6,28.5,83,27,79.7,26.2,75.8,25.8,71.6,21.3,69,16.9,66.7,16.5]
const EAR:=[71.2,31.8,50.3,10.9,60.8,10.9,66.7,17.2,70.9,20.2,75.5,24.3,78.8,29.2,75.2,27,76.1,31.8,75.2,33.7,72.2,34.5,65.4,36.3,59.2,31.8,56.2,29.2,56.5,25.5]
const SKULL:=[70.6,37.5,64.1,32.2,69.6,24,76.1,24.3,80.7,25.5,84.3,27.3,90.2,28.1,91.2,43.8,86.9,43.8,85,43.4,82.7,42.3,81,41.2,79.7,40.8,78.4,41.6,75.8,42.3,72.5,38.2,66,36.7]
const JAW:=[77.1,38.6,75.2,39,76.8,37.8,79.1,39,79.7,40.4,81,40.8,82.4,41.9,84.6,43.4,87.3,44.2,87.3,49.8,81.7,50.2,79.4,44.9,76.1,41.6]
const THROAT:=[77.1,38.6,77.1,38.6,83,40.4,84,44.6,79.1,41.2]
const BLADE:=[85,43, 82,43,90,43,91,50,100,50,100,100,77,100,77,58,75,57,75,54,81,50]
const GRIP:=[77,100,77,58,75.5,56,75.5,52,79.7,43,79.3,39.4,81,37,93,37,100,50]
# El asta pasa por detrás de los dedos. La contera y la punta comparten
# una sola rotación para que no se doble el arma al apuntar.
const SPEAR:=[84,48, 77,28,88,28,89,51,99,68,99,100,83,100,76,77,76,68,82,57,82,45]
const FIST:=[76,100,76,67,77,55,75.4,48.5,74,46.6,73.6,43.6,73.3,40.5,76,39,76,28,100,28]
const BRACER:=[74.1,43.9, 72.7,40.6,73.5,39.7,77.2,42.8,81.7,45.6,82.8,47,82.4,50,78,48.5,74,47]
const FINGERS:=[79.2,39, 77.3,39,79.2,37.3,86.9,39.6,89.8,41.1,88.6,45,84,45.5,78.8,41.4]
var rival:int
var tips:Array[Part]=[]
var tail:Part
var claw:Part
var forearm:Part
var hand:Part
var haunch:Part
var hind_foot:Part
var skull:Part
var jaw:Part
var throat:Part
var ear:Part
var far_ear:Part
var blade:Part
var guard_arm:Part
var lining:Part
var legs_start:int
var cloak:=false
var pivot:Vector2
var wrist:Vector2
var split:int
var flex:float
var sweep:float
var count:int
var angle:float
var knees:=PackedVector2Array()
var ends:=PackedInt32Array()
var ink:=PackedColorArray()

func _init(id:int,src:Rect2,foot:Vector2,height:float,tex:Texture2D,cols:int,rows:int)->void:
 super(src,foot,height,tex,cols,rows)
 rival=id
 var row:Array=PROFILES[id]
 pivot=local(Vector2(row[0],row[1]))
 cloak=id==23
 sweep=.216 if cloak else .62
 var path:=PackedVector2Array()
 for i:int in range(2,row.size(),2): path.append(Vector2(row[i],row[i+1]))
 var fold:Vector4=FOLD[id]
 var center:=Vector2(fold.x,fold.y)
 wrist=local(center)
 var edge:Vector2=(Vector2(fold.z,fold.w)-center).normalized()
 for layer:int in range(1 if cloak else 2):
  # Solape en la base de las plumas. Cada sección conserva su dibujo
  # al cerrarse, incluso cuando la mano invierte el sentido de la batida.
  section(path,center,edge,1.)
  if layer==0: split=points.size()
  section(path,center,edge,-1.)
  if layer==0: count=points.size()
 var behind:int=indices.size()
 for tip:Array in TIPS.get(id,[]): tips.append(part(tip))
 if id==5:
  tail=part(TAIL)
  claw=part(CLAW)
  haunch=part(HAUNCH)
  hind_foot=part(HIND_FOOT)
  var delta_uv:Vector2=HIND_OFFSET/texture_size
  for i:int in range(haunch.start,hind_foot.end):
   uv[i]+=delta_uv
   floor_uv[i]+=delta_uv
 # Orden de pintura independiente del orden de articulación.
 indices=indices.slice(behind)+indices.slice(0,behind)
 if cloak: blade=part(BLADE)
 elif id==19: blade=part(SPEAR)
 if blade!=null: guard_arm=part(FINGERS if cloak else BRACER)
 legs_start=points.size()
 var back:Array=BACK[id]
 path.clear()
 for i:int in range(0,back.size(),2): path.append(Vector2(back[i],back[i+1]))
 if id!=5 and path[-1].y<100.: path.append(Vector2(0,100))
 for leg:Array in TALONS.get(id,[]):
  knees.append(local(Vector2(leg[0],leg[1])))
  var boot:=PackedVector2Array()
  for i:int in range(2,leg.size(),2):
   var point:=Vector2(leg[i],leg[i+1])
   boot.append(point)
   # Las escamas y las rodilleras se superponen a la pata plegada.
   if id!=5:
    var seam:float=1.-smoothstep(3.,11.,point.y-leg[1])
    path.append(point+Vector2.DOWN*seam*5.)
  polygon(boot)
  ends.append(points.size())
 var seam:Array=GRIP if cloak else (ELBOW if id==5 else FIST)
 for i:int in range(0,seam.size(),2): path.append(Vector2(seam[i],seam[i+1]))
 if id!=5: path.append(Vector2(100,0))
 if cloak: path.append(Vector2.ZERO)
 var face_start:int=indices.size()
 if id==5:
  far_ear=part(FAR_EAR)
  throat=part(THROAT)
  # Muestrear el interior oscuro tras el colmillo al abrir la boca.
  var inner:Vector2=(cell.position+Vector2(244.5,105.5))/texture_size
  for i:int in range(throat.start,throat.end):
   uv[i]=inner+Vector2(6,0)
   floor_uv[i]=inner-Vector2(2,0)
  jaw=part(JAW)
  skull=part(SKULL)
  ear=part(EAR)
  forearm=part(FOREARM)
  hand=part(HAND)
 var torso_start:int=indices.size()
 cut_body(path,Rect2(0,0,100,100))
 if id==5:
  indices=indices.slice(0,face_start)+indices.slice(torso_start)+indices.slice(face_start,torso_start)
 else:
  var arm:Array=Sleeve.CUTS[id]
  lining=Sleeve.lining(self,id)
  forearm=part(arm.slice(0,2)+arm[4])
  hand=part(arm.slice(2,4)+arm[5])
  posed.resize(points.size())
 ink.resize(points.size())

func section(path:PackedVector2Array,center:Vector2,edge:Vector2,side:float)->void:
 var normal:Vector2=edge.orthogonal()*side
 var clip:=PackedVector2Array([center-edge*150.+normal*150.,center+edge*150.+normal*150.,
  center+edge*150.-normal*8.,center-normal*6.,center-edge*150.-normal*8.])
 for piece:PackedVector2Array in Geometry2D.intersect_polygons(path,clip): polygon(piece)

func update(skin:PackedVector2Array,cloth:PackedVector2Array,m:Motion)->void:
 active=true
 var beat:float=m.wing
 var lag:float=m.wing_lag
 var weight:float=m.weight
 var stroke:Vector4=m.stroke
 var bat:Vector4=m.articulation
 var root:Vector2=anchor(skin,pivot)
 var base:float=(anchor(skin,pivot+Vector2(.08,0))-root).angle()
 # Abrir las alas al cargar y recogerlas al golpear. El manto sigue
 # el desplazamiento del torso en sentido contrario durante la estocada.
 var brace:float=stroke.x
 var hit:float=stroke.y
 var thrust:float=stroke.z
 var low:float=stroke.w
 angle=base+sweep*(.78*weight+.48*beat if cloak else beat)
 angle+=.39*hit-.15*brace if cloak else .57*brace-.39*hit
 flex=(lag-beat)*(.22 if cloak else .43)+.13*hit-.09*brace
 var spread:float=.32*weight+.14*lag+.18*brace+.08*hit
 if tail!=null:
  # Un picado recoge las alas, el chillido las despliega y el gancho
  # se sirve de una batida ascendente desde el suelo.
  angle+=.13*brace-.17*hit+bat.dot(Vector4(-.18*hit,.39*hit,.46*hit-.56,.14*hit))
  flex+=.11*brace-.19*hit+.14*low
  spread+=.18*brace+.18*bat.y-.062*lag
 else:
  angle+=.24*m.effort.x-.16*m.effort.y+deg_to_rad(m.articulation.w)
  flex+=.038*m.vital.y-.13*m.effort.x
 for layer:int in range(1 if cloak else 2):
  var far:bool=not cloak and layer==0
  var turn:float=angle+(spread if far else 0.)
  var hinge:Vector2=root+(wrist-pivot).rotated(turn)
  var fold:float=flex*(.82 if far else 1.)
  var offset:int=count*layer
  for i:int in range(offset,offset+split):
   posed[i]=root+(points[i]-pivot).rotated(turn)
  for i:int in range(offset+split,offset+count):
   posed[i]=hinge+(points[i]-wrist).rotated(turn+fold)
 var joint:Vector2=root+(wrist-pivot).rotated(angle)
 var bend:float=angle+flex
 for i:int in range(tips.size()):
  var plume:Part=tips[i]
  var fan:float=(.29-.067*i)*weight+(.14-.032*i)*lag-.074*beat
  # El borde inferior llega el último. Mantener el retardo de la
  # bisagra al sumar el giro local de cada jirón.
  if cloak: fan=(.23-.082*i)*weight+(.14-.092*i)*beat+(.054-.073*i)*lag
  fan+=(.108-.041*i)*(hit-brace)
  pin(plume,joint+(plume.pivot-wrist).rotated(bend),bend+fan)
 if blade!=null:
  var aim:float=base-.16*weight+.066*lag if cloak else base
  aim-=2.17*brace+1.26*hit+.37*thrust-.35*low
  aim-=deg_to_rad(m.articulation.z)+.037*m.vital.y+.14*m.effort.z
  aim+=m.tuck*(.52 if cloak else .59)
  # El codo conduce el arma. En la otra manga manda la inercia
  # de la batida, con la palma un poco por detrás del antebrazo.
  var drive:float=.36*brace+.24*hit+.42*thrust-.39*low+deg_to_rad(m.articulation.y)
  drive*=.64 if cloak else 1.
  pin(guard_arm,anchor(cloth,guard_arm.pivot),base-drive+.084*lag-.041*weight+.17*m.tuck)
  pin(blade,guard_arm.pose*blade.pivot,aim)
  for j:int in range(lining.start,lining.end): posed[j]=anchor(cloth,points[j])
  var lift:float=base+.25*weight-.32*m.effort.z+.11*m.effort.y-.31*m.tuck
  var lead:float=lift+.11*lag-.07*beat-.06*m.vital.y+m.balance.x
  var trail:float=lift+.16*lag-.17*beat-.09*m.vital.x+m.balance.y
  pin(forearm,anchor(cloth,forearm.pivot),lead)
  pin(hand,forearm.pose*hand.pivot,trail)
 if tail!=null:
  bat_head(skin,m)
  var tuck:float=.105+base*.32-.37*weight-.21*hit+.12*lag
  pin(haunch,anchor(skin,haunch.pivot),tuck)
  pin(hind_foot,haunch.pose*hind_foot.pivot,tuck+.69*weight+.24*hit-.09*beat)
  pin(tail,anchor(skin,tail.pivot),base+.51*weight+.16*lag-.09*beat+.39*hit-.12*brace)
  var guard:float=1.14-bat.dot(Vector4(.38,.13,1.06,.52))
  var rake:float=.73+bat.dot(Vector4(-.08,.12,.43,-.25))
  # Las garras se posan en la losa, nunca la atraviesan.
  var room:float=m.clearance-Stride.FLOOR_GAP
  var shoulder:Vector2=anchor(skin,claw.pivot)
  var paw:float=base-.17*weight+.16*lag-.065*beat-guard*brace-rake*hit-.18*thrust+.31*low
  pin(claw,shoulder,Stride.clear_floor(paw,local(PAW)-claw.pivot,room-shoulder.y))
  # El zarpazo barre en diagonal. En la embestida las dos manos se
  # proyectan juntas, mientras en el picado la primera sirve de freno.
  var lead:float=-.54*brace-.74*hit+.14*low+.33*bat.x-.21*bat.z-.18*bat.y
  lead+=bat.x*(.97*low-1.09*thrust)+.31*bat.w*hit
  var reach:float=base+lead-.28*weight+.17*lag-.052*beat
  reach+=.36*m.tuck
  var elbow:Vector2=anchor(skin,forearm.pivot)
  var palm:float=reach+.17*weight-.18*beat+.29*brace-.21*hit+.42*m.tuck
  var drop:float=maxf(0.,(local(NAIL)-hand.pivot).rotated(palm).y)
  reach=Stride.clear_floor(reach,hand.pivot-forearm.pivot,room-elbow.y-.6*drop)
  pin(forearm,elbow,reach)
  var joint_at:Vector2=forearm.pose*hand.pivot
  pin(hand,joint_at,Stride.clear_floor(palm,local(NAIL)-hand.pivot,room-joint_at.y))
 var start:int=legs_start
 for i:int in range(knees.size()):
  var knee:Vector2=knees[i]
  var curl:float=(.42-.21*i)*weight-.135*lag
  curl+=(.42-.17*i)*m.effort.x
  if tail!=null:
   curl=.45*weight-.13*lag+.055*beat
  var at:Vector2=anchor(skin,knee)
  for j:int in range(start,ends[i]): posed[j]=at+(points[j]-knee).rotated(curl+base)
  start=ends[i]

func bat_head(skin:PackedVector2Array,m:Motion)->void:
 var beat:float=m.wing
 var lag:float=m.wing_lag
 var weight:float=m.weight
 var bat:Vector4=m.articulation
 var neck:Vector2=anchor(skin,skull.pivot)
 var pitch:float=(anchor(skin,skull.pivot+Vector2(.077,0))-neck).angle()*.46
 var wind:float=m.stroke.x
 var strike:float=m.stroke.y
 var bite:float=bat.x
 var scream:float=bat.y
 var twitch:float=tanh(4.*(lag-beat))
 pitch+=.053*lag-.081*weight-.15*wind-.22*scream+.13*bite*strike-.24*bat.z*strike
 pitch+=.028*m.vital.y-.11*m.vital.z+.049*m.effort.y
 pin(skull,neck,pitch)
 # Las orejas se abaten al ganar velocidad y vuelven con distinto retardo.
 var fold:float=.20*weight+.27*strike+.18*bite-.13*wind
 pin(far_ear,skull.pose*far_ear.pivot,pitch-.83*fold+.16*lag-.08*twitch)
 pin(ear,skull.pose*ear.pivot,pitch-fold+.095*beat+.14*twitch)
 # El mordisco cierra al contacto. En el chillido mantiene la abertura.
 var gape:float=.09+.11*tanh(4.*lag)+.095*weight+.17*wind+.22*strike
 gape+=bite*(.45-.85*strike)+scream*(.21+.20*strike)
 pin(jaw,skull.pose*jaw.pivot,pitch+maxf(-.055,gape))
 for i:int in range(throat.start,throat.end):
  posed[i]=(skull.pose if i<throat.start+2 else jaw.pose)*points[i]

func palette(tint:Color)->PackedColorArray:
 ink.fill(tint)
 if not cloak:
  for i:int in range(count): ink[i]=tint.darkened(.41)
 var shade:=tint.darkened(.18 if cloak else .24)
 for plume:Part in tips:
  for j:int in range(plume.start,plume.end): ink[j]=shade
 return ink

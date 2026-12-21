extends RefCounted

const Motion=preload("res://scripts/rival_motion.gd")
const Layer=preload("res://scripts/rival_mesh.gd")

var chain:Layer.Part
var tail:Layer.Part
var lower:Layer.Part
var upper:Layer.Part
var feelers:Layer.Part
var lure:Layer.Part
var near_arm:Layer.Part
var lining:Layer.Part
var plume:Layer.Part
var dial:Layer.Part
var minute:Layer.Part
var hour:Layer.Part
var kind:int
var legs:Array[Layer.Part]=[]
var tendrils:Array[Layer.Part]=[]
var spines:Array[Layer.Part]=[]

func _init(id:int,mesh:Layer)->void:
 kind=id
 match id:
  1:
   tail=mesh.part([19,86, 0,52,22,52,25,61,13,61,9,65,8,79,14,85,22,82,20,91,5,92,0,85])
  4:
   tail=mesh.part([26,44, 1,86,0,58,18,38,28,38,31,42,25,50,21,62,20,72,10,78])
  7:
   # Cada púa se articula bajo la rodilla roja que le corresponde.
   legs.append(mesh.part([6,62, 1,61,4,59,8,59,11,63,8,71,10,85,5,83,2,72]))
   legs.append(mesh.part([15,69, 11,67,15,64,18,67,19,70,17,76,21,88,16,87,12,78]))
   legs.append(mesh.part([24,69, 20,70,23,65,27,66,29,69,27,76,27,83,21,80]))
   legs.append(mesh.part([35,62, 30,72,32,61,36,59,38,61,34,72,34,77,31,76]))
  8:
   tendrils.append(mesh.part([79,24, 78,21,83,24,95,24,95,35,90,35,88,31,82,30,78,27]))
   tendrils.append(mesh.part([78,27, 77,23,81,26,86,30,91,31,93,44,89,47,85,42,85,36,79,32]))
   tendrils.append(mesh.part([76,28, 75,24,79,26,84,34,84,39,86,47,81,47,78,38,78,33,74,30]))
  25:
   chain=mesh.part([79.5,52.4, 76,52,83,52,84,72,76,72])
  27:
   tail=mesh.part([23,71, 0,38,25,38,27,45,11,45,7,56,9,66,13,70,23,70,24,71,19,75,18,77,6,79,0,66])
  34:
   lower=mesh.part([44,39, 0,96,0,67,13,59,28,51,43,37,48,37,41.1,42.4,39,47.2,39,55.8,36.1,60.6,28,74,14,90,3,96])
   upper=mesh.part([48,34, 0,67,0,54,20,36,39,29,53,28,49,38,35,52,24,59,12,61,1,67])
   feelers=mesh.part([73,24, 32,0,79,0,79,28,75,29,70,21,60,17,37,13])
  40:
   lure=mesh.part([68.8,18, 67,20,63,5,85,2,98,12,98,28,86,28,84,17,76,15,71,20])
  43:
   lower=mesh.part([50,28, 1,34,3,22,32,20,52,26,49,32,39,39,21,36,26,33])
   upper=mesh.part([51,27, 16,7,33,7,50,21,55,26,46,29,25,24])
  45:
   tail=mesh.part([39,50, 0,58,0,47,19,34,32,34,39,40,35.5,45,32,54,27.4,61.2,20.1,66.7,13,75,15,88,0,86])
  46:
   plume=mesh.part([46,21, 0,51,0,34,17,21,28,16,43,17,51,20,41,48,29,50,31,45,15,55,21,43,5,49])
   lower=mesh.part([40,32, 0,54,10,38,47,24,42,38,28,49,25,56,17,62,7,89,0,92])
  52:
   # Los arranques de las púas quedan debajo de las placas del dorso.
   spines.append(mesh.part([55,18, 44,9.5,49,7,55.6,12.6,58.7,18.7,54,20,50,13]))
   spines.append(mesh.part([48.8,19, 30,14,36,9,44,10,49.5,14,51.4,19.6,46.6,21,42,14]))
   spines.append(mesh.part([41.3,21.8, 21,23,25,18,34,15,40,16.3,44.5,20.7,38.6,25,34,22]))
   spines.append(mesh.part([33.7,27.4, 14,31.5,21,25,31,23,36.6,26,32.7,31.2,25,29]))
   spines.append(mesh.part([27.8,35.2, 8,40.2,14,33,23,31,29.8,33.4,27.3,38.4,20,37]))
   spines.append(mesh.part([22.3,43.5, 2.8,52.4,7,46,15,40,24.5,40.9,21.6,47.3,14,46.5]))
   spines.append(mesh.part([18,53.6, 0,66.1,1,59,10,51.6,20,49.9,18,56.9,10.3,56.8,5.9,60.2]))
   spines.append(mesh.part([15.7,64.4, 0,75,0,70.2,6,64.1,17.4,60.2,16.5,66.9,9,67]))
   spines.append(mesh.part([14,73.2, 0,82.6,0,77.5,7.3,71.4,16,69.6,14.9,75.8,9,75.3]))
   spines.append(mesh.part([13.5,81, 0,91.7,0,85.6,5.3,80.9,15.3,78,14.7,83.5,8,83.5]))

func sleeve(mesh:Layer)->void:
 # El asta del Prior descubre la cintura y el forro al separarse.
 # Volver a usar la tela que asoma por debajo de la misma mano.
 lining=mesh.part([39,71, 29,67,38,65,47,62,54,70,50,73,44,77,34,79,28,75])
 var waist:Vector2=mesh.local(Vector2(38,57))
 for j:int in range(lining.start,lining.end):
  mesh.points[j]=waist+1.24*(mesh.points[j]-lining.pivot)
 lining.pivot=waist
 near_arm=mesh.part([37,59, 28,42,30,39,36,39,36,46,39,55,42,57,42,64,35,64,33,57])

func clock_face(mesh:Layer)->void:
 # Conservar los numerales fijos. El esmalte sin tinta situado a la
 # izquierda del eje cubre la huella original de las dos agujas.
 dial=mesh.part([61,22.8, 56.8,19.1,59,20.2,60.9,21.4,61.3,20,62.2,18.3,64.4,16.4,
  64.7,17,63.7,19.6,62.2,22.7,65.9,24.9,65.5,25.4,61.1,25.1,58.4,27.7,58.1,27.1,59.7,23.1,56.8,19.9])
 var blank:Vector2=(mesh.cell.position+mesh.cell.size*Vector2(.576,.233))/mesh.texture_size
 for i:int in range(dial.start,dial.end):
  var sample:Vector2=blank+(mesh.points[i]-dial.pivot)*mesh.cell.size/mesh.size*.145/mesh.texture_size
  mesh.uv[i]=sample+Vector2(6,0)
  mesh.floor_uv[i]=sample-Vector2(2,0)
 hour=mesh.part([61,22.8, 56.9,19.3,58.8,20.3,60.8,21.9,62,23,65.8,25,
  64.8,25.1,62.3,24.4,60.1,24.2,59.9,22.9,58.4,21.6,58.4,20.9,56.9,19.8])
 minute=mesh.part([61,22.8, 58.2,27.3,59.1,25.6,60.1,24.2,59.8,22.5,60.6,21.7,
  61.5,21.6,61.4,20.2,62.2,19.7,62.1,18.9,64.4,16.6,63.5,18.8,63.6,19.7,
  62.7,20.4,62.7,21.5,61.9,22.4,62.2,23.4,61.5,24.25,60.8,24.4,58.6,27.5])

func turn_hand(mesh:Layer,skin:PackedVector2Array,hand:Layer.Part,angle:float)->void:
 # Proyectar el giro en la elipse de la esfera vista de tres cuartos.
 var aspect:=Vector2(.78,1.)
 for i:int in range(hand.start,hand.end):
  var ray:Vector2=(mesh.points[i]-hand.pivot)/aspect
  mesh.posed[i]=mesh.anchor(skin,hand.pivot+ray.rotated(angle)*aspect)

func pose(mesh:Layer,skin:PackedVector2Array,m:Motion,hand:Layer.Part)->void:
 if dial!=null:
  for i:int in range(dial.start,dial.end): mesh.posed[i]=mesh.anchor(skin,mesh.points[i])
  var tick:float=floorf(m.seconds)+smoothstep(.64,.94,fposmod(m.seconds,1.))
  var angle:float=TAU*tick/60.+.27*m.stroke.y-.11*m.stroke.x
  turn_hand(mesh,skin,hour,angle/12.)
  turn_hand(mesh,skin,minute,angle)
 if chain!=null:
  # El primer eslabón viaja con el grillete. Los demás cuelgan
  # de él y oscilan en sentido contrario a la aceleración del puño.
  var pendulum:float=.071*sin(4.3*m.seconds)+.39*m.weight*cos(m.gait-1.42)
  pendulum+=m.stroke.dot(Vector4(-.44,.69,.32,-.44))+.23*m.effort.y
  mesh.pin(chain,hand.pose*chain.pivot,pendulum)
 if tail!=null:
  var curl:float=.089*m.vital.y+.17*sin(m.gait-1.33)*m.weight
  curl+=.19*m.effort.x-.24*m.effort.w-.28*m.effort.y
  if kind==45: curl=.11+.78*curl+.047*m.vital.x
  var root:Vector2=tail.pivot
  if kind==27: root=mesh.local(Vector2(33,58))
  elif kind==1:
   root=mesh.local(Vector2(25,75))
   curl+=.14*m.weight+.047*sin(5.2*m.seconds)
  elif kind==4:
   curl=.081+.76*curl+.14*m.weight+.13*m.stroke.y
  mesh.pin(tail,mesh.anchor(skin,root),curl)
 for i:int in range(legs.size()):
  var limb:Layer.Part=legs[i]
  var step:float=.29*sin(m.gait-.78*i)*m.weight
  var twitch:float=.12*sin(m.seconds*3.1-i*.71)
  var hook:float=(.13*i-.17)*m.stroke.x+(.33-.064*i)*m.stroke.y
  mesh.pin(limb,mesh.anchor(skin,limb.pivot),step+twitch+hook+.19*m.effort.y)
 for i:int in range(tendrils.size()):
  var tip:Layer.Part=tendrils[i]
  var wave:float=.147*sin(m.seconds*3.7-.85*i)+.074*m.weight*cos(m.gait-.94*i)
  var spread:float=(i-1)*.16*m.stroke.x-.18*m.stroke.y+.09*m.effort.y
  mesh.pin(tip,mesh.anchor(skin,tip.pivot),wave+spread)
 for i:int in range(spines.size()):
  var spine:Layer.Part=spines[i]
  var wave:float=.047*sin(3.1*m.seconds-.64*i)+.092*m.weight*cos(m.gait-.5*i)
  var raise:float=(.14-.008*i)*m.stroke.x-(.086-.006*i)*m.stroke.y
  var shock:float=.12*m.effort.y-.06*m.effort.x
  mesh.pin(spine,mesh.anchor(skin,spine.pivot),wave+raise+shock)
 if feelers!=null:
  # La polilla abanica primero el ala anterior y recoge la inferior
  # un instante después. Las antenas flexionan al frenar la cabeza.
  var phase:float=TAU*1.67*m.seconds
  var opening:float=.15+.11*m.weight+.21*m.effort.x-.07*m.effort.y
  var beat:float=.18+.089*m.weight-.095*m.effort.y
  var fan:float=.16*m.stroke.y-.088*m.stroke.x
  mesh.pin(upper,mesh.anchor(skin,upper.pivot),opening+fan+beat*sin(phase))
  mesh.pin(lower,mesh.anchor(skin,lower.pivot),opening*.74+fan*.56+beat*.64*sin(phase-.83))
  mesh.pin(feelers,mesh.anchor(skin,feelers.pivot),.071*sin(phase-.44)+.12*m.effort.w)
 elif kind==43:
  # Alas cortas y tensas. La raíz sigue el tórax, sin arrastrar
  # la bufanda en la inversión de la batida.
  var phase:float=TAU*3.86*m.seconds
  var beat:float=.157+.089*m.weight-.114*m.effort.y
  var opening:float=.13+.22*m.effort.x+.12*m.stroke.y
  mesh.pin(upper,mesh.anchor(skin,upper.pivot),opening+beat*sin(phase))
  mesh.pin(lower,mesh.anchor(skin,lower.pivot),opening*.64+beat*.88*sin(phase-.67))
 elif plume!=null:
  var wave:float=.12*m.weight*sin(m.gait-1.32)+.078*m.vital.y
  var spread:float=.21*m.effort.x+.16*m.stroke.y-.068*m.effort.y
  mesh.pin(plume,mesh.anchor(skin,plume.pivot),.19+wave+spread)
  mesh.pin(lower,mesh.anchor(skin,lower.pivot),.048+.74*wave+.73*spread)
 if lure!=null:
  var bob:float=.18*m.vital.y+.21*cos(m.gait-1.4)*m.weight
  bob+=.27*m.effort.w-.26*m.effort.y-.31*m.effort.x
  mesh.pin(lure,mesh.anchor(skin,lure.pivot),bob)
 if near_arm!=null:
  var target:Vector2=hand.pose*near_arm.pivot
  var elbow:Vector2=mesh.local(Vector2(33,44))
  var angle:float=(elbow-near_arm.pivot).angle_to(mesh.anchor(skin,elbow)-target)
  mesh.pin(lining,mesh.anchor(skin,lining.pivot),.35*angle)
  mesh.pin(near_arm,target,angle)

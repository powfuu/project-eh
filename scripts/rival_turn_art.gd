extends RefCounted

# Vistas completas sobre el mismo eje que los perfiles articulados.
# Los anclajes se miden en píxeles de la lámina, entre las plantas y
# en el centro de la mirada. El paso se puede recorrer en ambos sentidos.
const Motion=preload("res://scripts/rival_motion.gd")
const Layer=preload("res://scripts/rival_mesh.gd")
const THIEF=preload("res://art/conceptos/Ratero_giro.png")
const THIEF_FRONT=preload("res://art/conceptos/Ratero_giro_frente.png")
const BEAST=preload("res://art/conceptos/Homunculo_giro.png")
const FRONT=preload("res://art/conceptos/Homunculo_giro_frente.png")
# Ángulo de cada dibujo, desde la guardia articulada hasta el frente.
const KEYS:=[.88,.65,.44,.22,0.]
# Hombros, manos, rodillas, plantas.
# Coordenadas en píxeles de cada lámina. La cara se registra por la mirada.
const GOBLIN:=[
 [429,183,580,305,225,414,708,579,270,515,605,408,82,680,554,680],
 [1173,186,1341,280,1095,458,1447,576,1024,487,1334,409,808,680,1285,680],
 [1770,242,1996,242,1814,503,2103,582,1736,483,2020,412,1546,680,2004,680],
 [451,403,809,403,554,880,754,947,254,743,995,743,174,1210,1080,1210]]
const MONSTER:=[
 [382,180,469,220,328,482,540,477,324,483,465,497,263,700,449,700],
 [1039,182,1172,221,975,481,1253,476,996,487,1173,495,944,700,1155,700],
 [1005,175,1210,188,934,477,1252,477,986,489,1186,494,976,700,1190,700],
 [1661,174,1886,174,1610,472,1931,472,1662,490,1877,490,1649,700,1890,700]]
const GRID:=Vector2i(16,16)

class Cel extends Layer:
 var art:Texture2D
 var gaze:Vector2
 var pins:=PackedVector2Array()
 var front:=PackedVector2Array()
 var side:=PackedVector2Array()

var views:Array[Cel]=[]
var view:Cel
var phase:=0.
var thief:bool
var eye:Vector2
var bell:Vector2

func _init(is_thief:bool,widow:Texture2D=null)->void:
 thief=is_thief
 if widow!=null:
  add(widow,Rect2(1,1,594,885),Vector2(289,845),Vector2(443,167),820.,true)
  add(widow,Rect2(596,1,588,885),Vector2(887,848),Vector2(887,171),820.,true)
  add(widow,Rect2(1185,1,588,885),Vector2(1482,845),Vector2(1331,167),820.,true)
  return
 if thief:
  add(THIEF,Rect2(32,0,732,724),Vector2(314,688),Vector2(691,173),670.)
  add(THIEF,Rect2(764,0,731,724),Vector2(1060,688),Vector2(1362,173),670.)
  add(THIEF,Rect2(1495,0,666,724),Vector2(1785,688),Vector2(1890,175),670.)
  add(THIEF_FRONT,Rect2(Vector2.ZERO,THIEF_FRONT.get_size()),Vector2(627,1225),Vector2(627,267),1240.)
 else:
  add(BEAST,Rect2(0,0,724,724),Vector2(365,710),Vector2(572,147),724.)
  add(BEAST,Rect2(724,0,724,724),Vector2(1060,710),Vector2(1212,146),724.)
  add(FRONT,Rect2(724,0,724,724),Vector2(1090,710),Vector2(1132,139),724.)
  add(FRONT,Rect2(1448,0,724,724),Vector2(1770,710),Vector2(1770,140),724.)

# La postura pertenece al enemigo. Cada dibujo sólo cambia el ángulo
# desde el que se ve. Los extremos del paso comparten la misma guardia.
# Pares de hombros, manos, rodillas y apoyos en alturas de personaje.
const THIEF_STANCE:=[
 [Vector2(-.15,-.67),Vector2(.15,-.67),Vector2(-.07,-.35),Vector2(.23,-.30),
  Vector2(-.248,-.325),Vector2(.248,-.325),Vector2(-.284,0),Vector2(.284,0)],
 [Vector2(.09,-.76),Vector2(.356,-.61),Vector2(-.126,-.39),Vector2(.516,-.295),
  Vector2(-.079,-.234),Vector2(.365,-.417),Vector2(-.33,0),Vector2(.275,0)]]
const BEAST_STANCE:=[
 [Vector2(-.126,-.721),Vector2(.126,-.721),Vector2(-.173,-.38),Vector2(.173,-.38),
  Vector2(-.104,-.30),Vector2(.104,-.30),Vector2(-.12,0),Vector2(.12,0)],
 [Vector2(.006,-.732),Vector2(.149,-.69),Vector2(.058,-.394),Vector2(.256,-.404),
  Vector2(-.045,-.312),Vector2(.147,-.32),Vector2(-.108,0),Vector2(.121,0)]]

func bind_stance(cel:Cel,targets:Array)->PackedVector2Array:
 var result:=PackedVector2Array()
 for pt:Vector2 in cel.points:
  var total:=0.
  var delta:=Vector2.ZERO
  for j:int in range(targets.size()):
   var d:=pt.distance_squared_to(cel.pins[j])+.053
   var weight:=1./(d*d)
   delta+=(targets[j]-cel.pins[j])*weight
   total+=weight
  var move:=(delta/total).limit_length(.122)
  move.y*=smoothstep(.015,.145,-pt.y)
  result.append(move)
 return result

func add(sheet:Texture2D,rect:Rect2,base:Vector2,eyes:Vector2,unit:float,widow:=false)->void:
 var cel:=Cel.new(rect,base-rect.position,unit,sheet,GRID.x,GRID.y)
 cel.art=sheet
 if not widow:
  var markers:Array=(GOBLIN if thief else MONSTER)[views.size()]
  for i:int in range(0,16,2):
   cel.pins.append((Vector2(markers[i],markers[i+1])-base)/unit)

 cel.gaze=(eyes-base)/unit
 for y:int in range(GRID.y+1):
  for x:int in range(GRID.x+1):
   cel.vertex(Vector2(x,y)*100./Vector2(GRID))
   if not widow: cel.uv[-1].x+=28. if thief else 30.
   cel.uv[-1].y+=128.
   if x==GRID.x or y==GRID.y: continue
   var a:=y*(GRID.x+1)+x
   var b:=a+GRID.x+1
   cel.indices.append_array(PackedInt32Array([a,a+1,b+1,a,b+1,b]))
 if not widow:
  var stance:=THIEF_STANCE if thief else BEAST_STANCE
  cel.front=bind_stance(cel,stance[0])
  cel.side=bind_stance(cel,stance[1])
 cel.posed=cel.points.duplicate()
 views.append(cel)

func widow_pose(m:Motion,tip:Vector2)->void:
 view=null
 if m.live==null or m.pivot<=0.: return
 var heading:float=m.live.heading
 if absf(heading)>.73: return
 # El frente mantiene la misma mano al cruzar el eje del montaje.
 var origin:float=signf(m.live.turn_origin)
 if origin==0.: origin=1.
 var angle:float=heading*origin
 var index:int=1 if absf(angle)<.235 else (0 if angle>0. else 2)
 view=views[index]
 var mirror:float=origin*m.facing
 var weight:float=1.-smoothstep(.0,.78,absf(angle))
 var shift:=Vector2(.065*angle,.034*weight)
 eye=(view.gaze+shift)*Vector2(mirror,1.)
 var direction:float=signf(angle)
 var carry:float=smoothstep(.22,.74,absf(angle))
 var crystal:=Vector2(.303*direction,-.424) if index!=1 else Vector2(.016,-.424)
 var pull:Vector2=(tip*Vector2(mirror,1.)-crystal-shift).limit_length(.054)*carry
 bell=(crystal+shift+pull)*Vector2(mirror,1.)
 for i:int in range(view.points.size()):
  var pt:Vector2=view.points[i]
  var torso:float=smoothstep(.03,.46,-pt.y)
  var step:float=maxf(0.,-pt.x*angle*14.)*(1.-torso)
  var grip:float=smoothstep(.16,.27,pt.x*direction)*smoothstep(.32,.40,-pt.y)*(1.-smoothstep(.66,.83,-pt.y))
  pt+=pull*grip
  pt.x+=direction*.062*carry*(1.-torso)*smoothstep(.0,.19,pt.x*direction)
  pt+=shift*torso
  pt.y-=.036*minf(1.,step)*weight
  pt.x*=mirror
  view.posed[i]=pt

func pose(m:Motion,profile_eye:Vector2,rear:Vector2,lead:Vector2)->void:
 view=null
 if m.live==null or m.pivot<=0.: return
 var angle:=absf(m.live.heading)
 if angle>=KEYS[0]: return
 var index:=0
 while index<3 and angle<KEYS[index+1]: index+=1
 var t:=inverse_lerp(KEYS[index],KEYS[index+1],angle)
 phase=index+t
 if phase<.5: return
 view=views[roundi(phase)-1]
 var reach:=.45 if thief else .25
 var progress:=angle/.74
 eye=Vector2(lerpf(reach*progress,profile_eye.x,smoothstep(.62,KEYS[0],angle)),profile_eye.y)
 # El apoyo no se reinicia al cambiar la lámina. La cara conserva el
 # ángulo de acecho y la cresta queda solidaria con la nuca.
 var mirror:=m.facing if view==views[-1] else 1.
 var transfer:=m.swivel.transfer
 # Como el lobo, cargar el apoyo antes del cruce y soltarlo al salir.
 # El torso acompaña el paso y la mirada se mantiene nivelada.
 var weight:=1.-smoothstep(.38,.76,angle)
 var push:=Vector2(.027*transfer,.021*m.pivot+.011*transfer)*weight
 var arc:=smoothstep(0.,.82,angle)
 if not thief:
  # Mantener la nuca sobre los hombros aunque el ataque termine agachado.
  eye.y=clampf(eye.y,view.gaze.y-.07,view.gaze.y+.07)
 eye+=push*.55
 var shift:=eye-view.gaze*Vector2(mirror,1.)
 # Entrar y salir desde la zancada que realmente lleva el personaje.
 # Si se cruza a mitad de paso los pies aún están juntos o en el aire.
 var carry:=smoothstep(.42,.79,angle)
 var span:=.29 if thief else .115
 var back:=Vector2(clampf(rear.x+span,-.09,.55*span),clampf(rear.y,-.072,0.))
 var forward:=Vector2(clampf(lead.x-span,-.55*span,.09),clampf(lead.y,-.072,0.))
 for i:int in range(view.points.size()):
  var pt:=view.points[i]
  var pos:=pt+view.front[i].lerp(view.side[i],arc)
  pos.x*=mirror
  var body:=smoothstep(.06,.48,-pt.y)
  var foot:=1.-smoothstep(.04,.23,-pt.y)
  var side:=clampf(pos.x*6.,-1.,1.)
  pos.y-=.036*maxf(0.,transfer*side)*foot
  var step:=back.lerp(forward,clampf(.5+.5*pos.x/span,0.,1.))
  pos+=step*carry*(1.-smoothstep(.045,.375,-pt.y))
  pos+=(Vector2(.014,.009)*transfer+push)*body
  var head:=smoothstep(.405,.731,-pt.y)
  if thief: head*=smoothstep(-.50,.12,pt.x)
  view.posed[i]=pos.lerp(pt*Vector2(mirror,1.)+shift,head)

# El cuerpo y la proyección usan una sola malla. El ángulo nunca toca el alfa.
func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 var ink:=tint*Color(1.13,1.15,1.19) if thief else tint
 var pigment:=PackedColorArray([ink])
 if shadow:
  for i:int in range(view.posed.size()):
   view.colors[i]=Color(clampf(.25-.5*view.posed[i].y,0.,1.),0.,0.,tint.a)
  pigment=view.colors
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),view.indices,view.posed,pigment,
  view.floor_uv if shadow else view.uv,PackedInt32Array(),PackedFloat32Array(),view.art.get_rid())

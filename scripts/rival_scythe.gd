extends RefCounted

const Layer=preload("res://scripts/rival_mesh.gd")
const Move=preload("res://scripts/rival_tactics.gd").Move

# Hombro, antebrazo y filo en grados desde la guardia, y contrapeso del
# torso. La muñeca sigue al codo en la carga y lo rebasa en la descarga.
# Cada fila marca la preparación, el final del corte y la recogida.
const CUTS:={
 Move.REAP:[Vector4(182,220,134,-.08),Vector4(74,92,3,.14),Vector4(52,68,6,.04)],
 Move.LOW:[Vector4(-18,53,60,.04),Vector4(52,66,2,.22),Vector4(20,59,15,.07)],
 Move.SWEEP:[Vector4(64,163,112,-.16),Vector4(98,107,14,.12),Vector4(34,90,44,-.06)],
 Move.RISE:[Vector4(1,20,7,.13),Vector4(144,178,103,-.24),Vector4(112,154,66,-.08)],
 Move.SIGIL:[Vector4(101,143,109,-.09),Vector4(171,183,123,-.13),Vector4(89,101,28,.12)],
 Move.THRUST:[Vector4(-24,92,34,-.11),Vector4(107,112,23,.19),Vector4(38,113,26,.06)],
 Move.FEINT:[Vector4(119,163,97,-.07),Vector4(53,78,-1,.18),Vector4(24,92,29,.08)]}

static func swing(move:int,frame:float)->Vector4:
 var keys:Array=CUTS.get(move,CUTS[Move.SWEEP])
 var raised:Vector4=keys[0]
 var cut:Vector4=keys[1]
 var back:Vector4=keys[2]
 var arm:Vector4
 if move==Move.REAP:
  # El codo se cierra al subir y tira de la hoja antes de abrirse.
  var up:float=arc(frame/14.)
  var down:float=arc((frame-14.)/14.)
  arm=(raised*up).lerp(cut,down)
  arm.x-=15.*sin(PI*up)+27.*sin(PI*down)
  arm.z=lerpf(raised.z*arc(frame/12.5),cut.z,arc((frame-12.5)/15.5))
 else:
  var start:float=11. if move==Move.RISE else (16. if move==Move.THRUST else 14.)
  var load:float=smoothstep(0.,12.,frame)
  arm=(raised*load).lerp(cut,smoothstep(start,24.,frame))
  arm.z=lerpf(raised.z*smoothstep(1.,13.,frame),cut.z,smoothstep(start+1.,27.,frame))
 var spring:float=smoothstep(25.,36.,frame)
 arm=arm.lerp(back,spring)
 return arm*(1.-smoothstep(34.,47.,frame))

# Velocidad constante en la parte central del arco largo, con frenada
# en ambos extremos para no concentrar el giro en dos fotogramas.
static func arc(t:float)->float:
 const RAMP:=.165
 t=clampf(t,0.,1.)
 if t<RAMP: return t*t/(2.*RAMP*(1.-RAMP))
 if t>1.-RAMP: return 1.-(1.-t)*(1.-t)/(2.*RAMP*(1.-RAMP))
 return (t-.5*RAMP)/(1.-RAMP)

var upper:Layer.Part
var lower:Layer.Part
var shaft:Layer.Part
var lining_start:int
var lining_end:int
var tip:Vector2

# Recortes del propio atlas en píxeles de la celda de 264 × 309.
static func cover(mesh:Layer,src:Array,dest:Array)->void:
 var st:=PackedVector2Array()
 var start:int=mesh.points.size()
 for i:int in range(0,src.size(),2):
  st.append(Vector2(src[i],src[i+1])*100./mesh.cell.size)
 mesh.polygon(st)
 for i:int in range(st.size()):
  mesh.points[start+i]=mesh.origin+Vector2(dest[2*i],dest[2*i+1])*mesh.size/mesh.cell.size

func _init(mesh:Layer)->void:
 # Las patas se pierden bajo el guante en reposo. Prolongar sus bases
 # hasta la cintura y completar el pliegue que queda detrás del mango.
 lining_start=mesh.points.size()
 cover(mesh,[136,174,144,167,136,188,128,187],[121,175,139,170,134,207,115,212])
 cover(mesh,[92,132,107,153,102,162,86,142],[93,134,135,177,128,189,86,145])
 cover(mesh,[58,148,90,166,88,176,54,157],[61,150,138,182,135,195,58,162])
 cover(mesh,[63,167,99,179,97,190,61,177],[71,170,134,185,136,198,69,181])
 cover(mesh,[128,184,142,189,142,194,128,188],[124,186,142,188,144,214,118,206])
 cover(mesh,[142,189,165,189,165,195,142,194],[142,188,165,188,160,219,144,214])
 cover(mesh,[165,189,174,205,174,210,165,195],[165,188,174,205,174,225,160,219])
 cover(mesh,[174,205,194,214,194,217,174,210],[174,205,194,216,194,234,174,225])
 cover(mesh,[63,110,85,97,74,122,74,147,65,144,56,121],
  [112,95,144,82,131,117,118,147,111,137,107,116])
 cover(mesh,[63,110,85,97,74,122,74,147,65,144,56,121],
  [125,99,164,92,149,121,134,144,125,133,122,118])
 cover(mesh,[139,84,156,78,162,90,138,91],[134,97,163,89,162,114,139,112])
 lining_end=mesh.points.size()

func build(mesh:Layer)->void:
 # El puño y la hoja comparten transformación. Los solapes del brazal y
 # del guante cubren las dos bisagras incluso con el codo recogido.
 upper=mesh.part([58,34, 46,46,49,42,52,38,53,34,55,31,59,29.7,62.5,31,62,35,
  57.5,39,55,43,52,47,50,48,47,48])
 lower=mesh.part([49,46, 42.5,56,44,51,45.5,44,47,44,49,42.5,52,43,52.5,47,49,51,
  47,56,48,59,46,62,42,62,40.5,59])
 shaft=mesh.part([44.3,61.2, 40,62,41,58,43,56.5,46,56.5,48.5,59,48,61.95,
  76,72.55,85,72,87,62,97,68,99,83,93,94,83,100,76.8,100,78.5,97,77,82,74,74,
  47.5,63.9,46,66,42,65,40,64])
 tip=mesh.local(Vector2(77.3,99.7))-shaft.pivot
 mesh.posed.resize(mesh.points.size())

func pose(mesh:Layer,skin:PackedVector2Array,angles:Vector4)->void:
 var root:Vector2=mesh.anchor(skin,upper.pivot)
 var base:float=(mesh.anchor(skin,upper.pivot+Vector2(.065,0))-root).angle()
 for i:int in range(lining_start,lining_end):
  mesh.posed[i]=mesh.anchor(skin,mesh.points[i])
 mesh.pin(upper,root,base-deg_to_rad(angles.x))
 mesh.pin(lower,upper.pose*lower.pivot,base-deg_to_rad(angles.y))
 var hand:Vector2=lower.pose*shaft.pivot
 var angle:float=minf(0.,base)-deg_to_rad(angles.z)
 var limit:float=asin(clampf(-hand.y/tip.length(),0.,1.))-tip.angle()
 mesh.pin(shaft,hand,minf(angle,limit))

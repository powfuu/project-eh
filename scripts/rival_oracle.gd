extends RefCounted

const Layer=preload("res://scripts/rival_mesh.gd")
const Move=preload("res://scripts/rival_tactics.gd").Move
const ID:=preload("res://scripts/rival_tactics.gd").ORACLE

# Hombro, antebrazo, mano y brazo del fondo en grados desde el reposo.
# Cada conjuro tiene su propia preparación, descarga y recogida.
const SPELLS:={
 Move.SIGIL:[Vector4(104,151,162,72),Vector4(182,175,145,111),Vector4(74,95,76,28)],
 Move.FROST:[Vector4(26,79,119,78),Vector4(61,38,21,-4),Vector4(39,53,35,23)],
 Move.BOLT:[Vector4(-39,46,74,100),Vector4(79,54,51,43),Vector4(31,71,63,45)],
 Move.QUAKE:[Vector4(171,170,155,95),Vector4(7,5,-12,-16),Vector4(17,34,8,7)],
 Move.WAVE:[Vector4(-44,-12,-9,59),Vector4(6,-16,-24,-25),Vector4(88,77,66,34)]}

static func gesture(move:int,frame:float,poses:Dictionary=SPELLS)->Vector4:
 var keys:Array=poses[move]
 var lift:Vector4=keys[0]
 var release:Vector4=keys[1]
 var retreat:Vector4=keys[2]
 var start:float=12. if move==Move.QUAKE else 14.
 var end:float=25. if move==Move.QUAKE else 23.
 if move==Move.SIGIL:
  start=10.
  end=19.
 # La muñeca sigue al codo y se abre al soltar la magia.
 var angles:Vector4=(lift*smoothstep(0.,13.,frame)).lerp(release,smoothstep(start,end,frame))
 angles.z=lerpf(lift.z*smoothstep(1.,14.,frame),release.z,smoothstep(start+1.,end+1.,frame))
 angles.w=lerpf(lift.w*smoothstep(0.,11.,frame),release.w,smoothstep(15.,24.,frame))
 angles=angles.lerp(retreat,smoothstep(22. if move==Move.WAVE else 24.,35.,frame))
 return angles*(1.-smoothstep(34.,47.,frame))

var sleeve:Layer.Part
var forearm:Layer.Part
var palm:Layer.Part
var fingers:Array[Layer.Part]=[]
const SPREAD:=Vector4(1.,.34,-.42,-.96)
var lining:int
var rest_indices:PackedInt32Array
var spell_indices:PackedInt32Array

# Coordenadas en píxeles de la celda original de 235 × 296.
static func piece(mesh:Layer,pixels:Array)->Layer.Part:
 var row:Array[float]=[]
 for i:int in range(0,pixels.size(),2):
  row.append(100.*pixels[i]/mesh.cell.size.x)
  row.append(100.*pixels[i+1]/mesh.cell.size.y)
 return mesh.part(row)

func _init(mesh:Layer)->void:
 # Prolongar los pliegues de la propia túnica detrás de los dedos.
 lining=mesh.points.size()
 var cloth:Layer.Part=piece(mesh,[0,0, 55,205,61,191,74,190,88,203,102,211,109,225,
  109,256,105,268,97,273,79,269,64,256,66,247,72,232,63,218])
 for i:int in range(cloth.start,cloth.end):
  mesh.points[i]+=Vector2(43,-54)*mesh.size/mesh.cell.size
 var trim:Layer.Part=piece(mesh,[149,206, 145,206,151,205,158,209,161,214,158,222,144,222,145,213])
 var edge:Vector2=mesh.local(Vector2(150,165)*100./mesh.cell.size)
 for i:int in range(trim.start,trim.end):
  mesh.points[i]=edge+(mesh.points[i]-trim.pivot)*Vector2(1.03,2.58)
 sleeve=piece(mesh,[106,109, 83,145,86,123,93,108,101,98,111,96,120,101,123,111,
  117,124,122,139,122,146,115,153,104,155,98,163,96,156,87,162,89,148])
 forearm=piece(mesh,[111,148, 101,154,103,148,109,141,114,139,119,141,124,150,
  132,157,135,163,130,171,124,169,116,163])
 # La palma relajada y la abierta comparten el contorno exterior.
 # Durante el conjuro cada uña gira desde su propio nudillo.
 var wrist:int=mesh.indices.size()
 palm=piece(mesh,[128,164, 121,165,124,159,130,155,141,165,151,171,159,181,
  159,191,156,199,156,184,146,177,152,187,152,198,149,207,141,213,145,204,
  145,190,139,180,143,191,141,202,134,210,128,212,123,209,129,208,136,201,
  136,186,133,179,131,192,126,200,121,203,117,201,115,196,121,199,127,193,127,179])
 rest_indices=mesh.indices
 mesh.indices=rest_indices.slice(0,wrist)
 var knuckles:Layer.Part=piece(mesh,[128,164,121,165,124,159,130,155,141,165,145,167.4,
  142,174.8,137,176.1,127,179,124,173])
 palm.end=knuckles.end
 fingers.append(piece(mesh,[129,176,124.4,173.7,128,171.3,132,174.1,133,179,131,192,
  126,200,121,203,117,201,115,196,121,199,127,193,127,179]))
 fingers.append(piece(mesh,[134,175,129,174,132,170,136.7,171.4,139,180,143,191,
  141,202,134,210,128,212,123,209,129,208,136,201,136,186,133,179]))
 fingers.append(piece(mesh,[139,173,134,171,137,168,141,169,146,177,152,187,152,198,
  149,207,141,213,145,204,145,190,139,180]))
 fingers.append(piece(mesh,[144,171,139,170,141,165,151,171,159,181,159,191,156,199,156,184,146,177]))
 spell_indices=mesh.indices
 mesh.posed.resize(mesh.points.size())

func pose(mesh:Layer,skin:PackedVector2Array,angles:Vector4,carry:Vector3)->void:
 mesh.indices=rest_indices if angles.is_zero_approx() else spell_indices
 var root:Vector2=mesh.anchor(skin,sleeve.pivot)
 var base:float=(mesh.anchor(skin,sleeve.pivot+Vector2(.065,0))-root).angle()
 for i:int in range(lining,sleeve.start):
  mesh.posed[i]=mesh.anchor(skin,mesh.points[i])
 carry*=1.-smoothstep(0.,38.,maxf(absf(angles.x),absf(angles.y)))
 mesh.pin(sleeve,root,base+carry.x-deg_to_rad(angles.x))
 mesh.pin(forearm,sleeve.pose*forearm.pivot,base+carry.y-deg_to_rad(angles.y))
 var tilt:float=base+carry.z-deg_to_rad(angles.z)
 mesh.pin(palm,forearm.pose*palm.pivot,tilt)
 var fan:float=.15*tanh((angles.x-.74*angles.z)/66.)
 if fan<0.: fan*=.39
 for i:int in range(fingers.size()):
  var digit:Layer.Part=fingers[i]
  mesh.pin(digit,palm.pose*digit.pivot,tilt+SPREAD[i]*fan)

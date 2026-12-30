extends "res://scripts/guard_skin.gd"

const Atlas=preload("res://scripts/procession_atlas.gd")
const Acolyte=preload("res://scripts/acolyte_pose.gd")
const Porter=preload("res://scripts/porter_pose.gd")
const Move=Motion.Tactics.Move
const WIDOW:=Motion.Tactics.WIDOW
# Desplazamiento de la mano y giro de la campana en carga y descarga.
const WIDOW_KEYS:={
 Move.SIGIL:[Vector3(-.052,-.066,.18),Vector3(-.031,-.154,-.12)],
 Move.BOLT:[Vector3(-.106,.013,.32),Vector3(.022,-.038,-.32)],
 Move.WAVE:[Vector3(-.055,-.086,.16),Vector3(-.054,.185,.21)],
 Move.SWEEP:[Vector3(-.076,.042,.46),Vector3(.022,-.023,-.71)],
 Move.REAP:[Vector3(-.039,-.108,.29),Vector3(.016,.071,-.64)],
 Move.LOW:[Vector3(-.082,.031,.31),Vector3(-.012,.154,-.52)],
 Move.FEINT:[Vector3(-.105,-.027,.21),Vector3(.014,.024,-.78)]}
# Costuras compartidas en rodilla y tobillo, detrás de la tela.
const RAIDER_LEGS:=[
 [[784,1086,803,1031,838,994,867,1010,853,1121],
  [853,1121,796,1139,751,1173,707,1146,766,1091,784,1086],
  [707,1146,751,1173,736,1198,792,1219,797,1243,671,1243,669,1201]],
 [[980,1071,951,1050,930,996,940,978,1018,1025,1048,1057],
  [1048,1057,1044,1087,1009,1156,968,1156,968,1105,980,1071],
  [968,1156,1009,1156,1038,1195,1109,1215,1110,1243,963,1243,956,1188]]]
const RAIDER_SHOULDER:=Vector2(951,855)
const RAIDER_ARM:=[941,880,966,852,1002,898,1036,891,1088,896,1083,943,975,948,956,905]
const RAIDER_FOREARM:=[978,900,1004,892,1078,890,1083,937,981,945]
const NEAR_WING:=[0,0,358,0,358,160,322,151,341,208,377,239,331,255,296,259,228,295,219,311,211,313,214,297,181,292,0,344]
const FAR_WING:=[360,26,544,26,544,161,466,212,410,156,415,215,373,193,328,192,358,161]
const BAT_ARM:=[249,334,309,296,326,279,324,288,351,281,341,294,355,296,296,337,317,370,365,405,360,450,324,475,294,474,286,451,306,442,317,419,303,397,277,366,264,357,252,367]
const BAT_UPPER:=[253,337,309,296,326,279,324,288,351,281,341,294,355,296,296,324,284,336,270,350,253,343]
const BAT_FORE:=[253,338,267,334,295,344,317,370,357,407,350,418,336,420,303,391,275,367,261,350,253,345]
const BAT_SOCKET:=Vector2(341,288)
const BAT_PALM:=Vector2(344,414)
const JAW:=[450,307,472,305,493,317,510,330,510,359,449,359]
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
const MACE_SCALE:=1.66
const LOWER_GRIP:=Vector2(-45,68)
const JAILER_ARM:=[185,812,233,834,213,878,200,888,190,907,163,928,149,963,158,978,80,988,93,927,111,897,127,851,155,822]
const JAILER_PAULDRON:=[184,831,201,813,199,795,222,778,244,752,273,743,294,747,314,764,321,790,316,820,295,838,272,849,257,852,241,857,222,839,199,835]
const JAILER_FAR:=[333,882,369,832,410,838,445,826,444,890,380,916,352,908]
const JAILER_UPPER:=[147,834,189,812,223,836,192,886,171,909,116,885]
var far_elbow_seam:int
var elbow_seam:int
var mace:=PackedVector2Array()
var weapon_start:int
var far_start:int
const GHOUL_ARM:=[940,264,969,235,972,211,1006,207,1014,261,1030,294,1005,315,978,307]
var shoulder_start:int
var arm_start:int
var jaw_start:int
var near_start:int
var two_grips:bool
var bow:Transform2D
var drawstring:float
const FLETCHING:=[280,58,289,58,301,84,299,108,294,109,286,84]
var feather_start:int
var trigger_start:int
var carried_bolt:Transform2D
var extracted:float
var bolt_visible:bool
var bolt_center:Vector2
var heart_shard:Vector2
var hunger:float
var widow_arm_start:int
var widow_arm_end:int

func cut_widow(cuts:Array[PackedVector2Array])->void:
 # El faldón queda encima de las dos piernas. Continuar el tejido oscuro
 # bajo la abertura para que la rodilla pueda salir del perfil de reposo.
 for side:int in range(2):
  var leg:=polygon([98,628,98,578,122,537,151,505,177,489,212,463,201,510,178,541,191,565,191,628] if side==0 else [413,355,432,352,459,354,526,398,526,431,524,510,580,608,580,631,443,631,448,513,448,433,430,396,412,387])
  cuts.append(leg)
  var first:int=src.size()
  if side==0:
   piece(polygon([363,290,389,328,221,482,163,547,145,551,184,478]),Color.WHITE,Vector2(456,379))
  else:
   piece(polygon([382,302,418,290,478,373,451,398,388,365]),Color.WHITE,Vector2(456,379))
  var points:Vector4=Atlas.LEGS[rival][side]
  # Las diagonales de la triangulación no deben atravesar rodilla y tobillo.
  var top:float=0.
  for bottom:float in [points.y-16.,points.y+13.,points.w-51.,points.w-20.,645.]:
   var band:=PackedVector2Array([Vector2(1,top),Vector2(608,top),Vector2(608,bottom),Vector2(1,bottom)])
   for section:PackedVector2Array in Geometry2D.intersect_polygons(leg,band):
    piece(section,Color.WHITE)
   top=bottom
  for i:int in range(first,src.size()):
   var y:float=src[i].y
   leg_weights.append(Vector4(side,smoothstep(points.y-32.,points.y+27.,y),smoothstep(points.w-44.,points.w-15.,y),1.))
   weights.append(Vector4.ZERO)
   hems.append(Vector4.ZERO)
 widow_arm_start=src.size()
 var sleeve:=polygon([437,191,453,200,502,146,529,146,572,147,574,183,532,183,514,203,482,234,457,254,435,232])
 cuts.append(sleeve)
 piece(polygon([416,185,445,199,466,224,455,242,418,218]),Color.WHITE,Vector2(466,220))
 piece(sleeve,Color.WHITE)
 widow_arm_end=src.size()
 weights.resize(widow_arm_end)
 hems.resize(widow_arm_end)
 leg_weights.resize(widow_arm_end)

func _init(id:int)->void:
 rival=id
 super(false)
 if rival==Motion.Tactics.ORACLE:
  # Banda exclusiva del Oráculo. La sombra conserva las coordenadas originales.
  for i:int in uv.size(): uv[i]+=Vector2(126.,128.)

const PLAGUE_ATLAS:=preload("res://art/conceptos/Fosero30_tinta.res")
var collar_start:int
var mantle_start:int
var pick_pose:Transform2D
var pick_arc:PackedVector2Array
var pick_flash:float
var pick_steel:int
var pick_charge:float
var pick_phase:float
var pick_glove:int
var rear_glove:int

func sentry()->void:
 var spec:Array=Atlas.POSES[rival]
 var cell:Rect2=spec[1]
 if rival==Motion.Tactics.GRAVEDIGGER:
  art=PLAGUE_ATLAS
 else:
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
 if rival==WIDOW: cut_widow(cuts)
 if rival==Motion.Tactics.ACOLYTE:
  acolyte=Acolyte.new()
  acolyte.cut(self,cuts)
 if rival==5:
  cuts.append(polygon(NEAR_WING))
  cuts.append(polygon(FAR_WING))
  cuts.append(polygon(JAW))
  cuts.append(polygon(BAT_ARM))
  cuts.append(polygon([378,337,408,325,448,364,510,357,510,427,380,428]))
  # Pelaje que queda a la vista al levantar el brazo cercano.
  piece(polygon([243,330,312,290,344,270,367,288,337,351,281,376,245,371]),Color(.82,.83,.88))
  for i:int in range(src.size()):
   var sample:=Vector2(317,310)+(src[i]-Vector2(243,270))*Vector2(.58,.42)
   uv[i]=sample/art.get_size()+Vector2(6,0)
   shade[i]=sample/art.get_size()-Vector2(2,0)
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
 if rival==Motion.Tactics.JAILER:
  cuts.append(polygon([566,1090,641,1090,641,1244,566,1244]))
  cuts.append(polygon(JAILER_ARM))
  cuts.append(polygon(JAILER_PAULDRON))
  cuts.append(polygon([328,887,366,818,460,810,455,930,374,930,338,915]))
  # Separar las placas antes de recortar el faldón. Cada pareja de
  # secciones comparte los vértices del eje de rodilla o tobillo.
  jailer_legs(cuts)
  # Retirar del fondo los bordes que antes quedaban bajo la greba.
  cuts.append(polygon([374,974,491,974,527,1243,351,1243,351,1121]))
  var leg_faces:int=faces.size()
  piece(polygon(JAILER_PAULDRON),Color.WHITE,Vector2(145,932))
  # Paño bajo la hombrera, antes oculto por el guante abierto.
  piece(polygon([176,795,255,831,223,993,172,1035,117,1071,124,1045,77,1079,84,1047,53,1060,61,970,111,844]),Color.WHITE,Vector2(145,932))
  piece(polygon([151,943,294,952,361,966,404,1037,342,1015,357,1058,262,1019,183,1090,174,1063,100,1118]),Color.WHITE,Vector2(145,932))
  faces=faces.slice(leg_faces)+faces.slice(0,leg_faces)
 if rival==27:
  cuts.append(polygon([579,708,646,708,646,1091,579,1091]))
  cuts.append(polygon(Atlas.TAIL))
  cuts.append(polygon(RAIDER_ARM))
  for side:int in range(2):
   for j:int in range(3):
    var leg:=polygon(RAIDER_LEGS[side][j])
    cuts.append(leg)
    piece(leg,Color.WHITE)
    for k:int in range(leg.size()):
     var mix:float=j
     if j>0 and (k==0 or (k==1 if j==2 else k==leg.size()-1)): mix-=.5
     if j==0 and (k==0 or k==leg.size()-1): mix=.5
     if j==1 and k in [2,3]: mix=1.5
     var influence:float=0. if j==0 and k in [2,3] else 1.
     leg_weights.append(Vector4(side,minf(mix,1.),maxf(0.,mix-1.),influence))
     weights.append(Vector4.ZERO)
     hems.append(Vector4.ZERO)
  # Los faldones originales cubren el giro de las dos caderas.
  for cloth:Array in [[790,1022,842,974,876,989,858,1027,838,1046,844,1029,811,1067,817,1042,790,1066],[886,975,935,972,991,1017,966,1014,986,1038,956,1022,968,1058,943,1045,925,1086,893,1057]]:
   var panel:=polygon(cloth)
   piece(panel,Color.WHITE)
   for i:int in range(panel.size()):
    leg_weights.append(Vector4.ZERO)
    weights.append(Vector4.ZERO)
    hems.append(Vector4.ZERO)
 if rival==35:
  cuts.append(polygon([363,598,383,598,439,434,455,425,443,402,423,408]))
 if rival==Motion.Tactics.GHOUL:
  # Faldón y muslo antes ocultos por la mano del atlas.
  var tint:=Vector2(901,240)
  piece(polygon([785,317,831,300,868,329,839,379,831,410,829,444,820,458,796,466,779,447,790,355]),Color(.13,.13,.16),tint)
  piece(polygon([802,336,839,341,830,380,826,439,816,451,797,450,789,419]),Color(.43,.43,.5),tint)
  piece(polygon([811,358,828,370,819,392,814,430,797,443,807,415]),Color(.68,.69,.78),tint)
  piece(polygon([769,330,804,288,846,305,879,324,870,362,856,345,844,386,831,351,816,375,804,348,776,367]),Color(.17,.15,.16),tint)
  piece(polygon([775,329,803,300,844,317,860,315,845,338,843,369,834,341,817,361,820,339,797,324]),Color(.39,.31,.26),tint)
  piece(polygon([799,308,831,321,854,320,837,329]),Color(.58,.47,.38),tint)
  cuts.append(polygon([756,238,835,193,852,211,825,256,839,297,863,339,818,375,741,291]))
  cuts.append(polygon([940,264,969,235,972,211,1010,204,1017,258,1040,270,1056,346,978,326,937,281]))
 if Atlas.SLEEVES.has(rival):
  for outline:Array in Atlas.SLEEVES[rival]: cuts.append(polygon(outline))
 if rival==32:
  cuts.append(polygon(FLETCHING))
  # Húmero oculto bajo la culata, con solape en las dos articulaciones.
  piece(polygon([398,239,412,235,425,258,423,273,405,276,398,266]),Color(.78,.76,.75))
  piece(polygon([274,184,282,191,254,222,238,230,232,218]),Color(.86,.84,.83))
  cuts.append(polygon([394,199,473,177,550,194,548,283,390,287]))
  cuts.append(polygon([402,200,516,138,516,149,423,204]))
  cuts.append(polygon([596,196,635,196,635,221,596,221]))
  cuts.append(polygon([422,210,518,282,512,291,411,217]))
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
  var torso_faces:int=faces.size()
  sleeves.append(body_end)
  for outline:Array in Atlas.SLEEVES[rival]:
   var sleeve_shape:=polygon(outline)
   if rival==Motion.Tactics.GHOUL:
    # Redondear el borde del codo que queda expuesto sobre la cresta.
    sleeve_shape.insert(1,Vector2(986,291))
    sleeve_shape.insert(2,Vector2(993,281))
    sleeve_shape[3]=Vector2(1007,278)
   for arm:PackedVector2Array in Geometry2D.clip_polygons(sleeve_shape,blade):
    piece(arm,Color.WHITE)
   sleeves.append(src.size())
  if rival==Motion.Tactics.GHOUL:
   # El brazo lejano rota detrás de la cara, sin arrastrar la mandíbula.
   shoulder_start=src.size()
   var sleeve_end:int=faces.size()
   piece(polygon(GHOUL_ARM),Color.WHITE)
   faces=faces.slice(sleeve_end)+faces.slice(torso_faces,sleeve_end)+faces.slice(0,torso_faces)
 if rival==27:
  # El brazo del cuchillo pasa detrás de la gorguera.
  var torso_end:int=faces.size()
  piece(polygon([943,871,969,852,1009,917,991,938,978,921]),Color.WHITE)
  piece(polygon(RAIDER_FOREARM),Color.WHITE)
  faces=faces.slice(torso_end)+faces.slice(0,torso_end)
 tail_start=src.size()
 if rival==27:
  var torso_faces:=faces.size()
  piece(polygon(Atlas.TAIL),Color.WHITE)
  faces=faces.slice(torso_faces)+faces.slice(0,torso_faces)
 claw_start=src.size()
 if porter!=null: porter.counterweight(self,cuts[1])
 elif rival==Motion.Tactics.JAILER:
  piece(polygon(JAILER_UPPER),Color.WHITE)
  elbow_seam=src.size()
  piece(polygon([124,864,178,895,139,958,147,973,83,979,101,921]),Color.WHITE)
  arm_start=src.size()
  var before_arm:int=faces.size()
  piece(polygon(JAILER_UPPER),Color(.76,.76,.8))
  far_elbow_seam=src.size()
  piece(polygon(JAILER_FAR),Color(.86,.86,.89))
  faces=faces.slice(before_arm)+faces.slice(0,before_arm)
  shoulder_start=src.size()
  piece(polygon(JAILER_PAULDRON),Color.WHITE)
 elif rival==Motion.Tactics.GRAVEDIGGER:
  plague_gear()
 elif rival==Motion.Tactics.GHOUL:
  broken_arm()
 elif Atlas.CLAWS.has(rival): piece(polygon(Atlas.CLAWS[rival]),Color.WHITE)
 weapon_start=src.size()
 if rival==32:
  # Extraer las dos diagonales impresas para que sólo quede la cuerda móvil.
  var parts:Array[PackedVector2Array]=[blade]
  for diagonal:Array in [[402,200,514,138,514,149,423,204],[414,212,510,281,509,292,409,220],[428,189,557,189,557,205,428,205]]:
   var pieces:Array[PackedVector2Array]=[]
   for region:PackedVector2Array in parts: pieces.append_array(Geometry2D.clip_polygons(region,polygon(diagonal)))
   parts=pieces
  # Separar el guante de la culata, conservando el dibujo del atlas.
  var glove:=polygon([332,207,351,197,378,197,385,201,383,207,376,208,393,221,389,228,378,222,358,240,331,233])
  for region:PackedVector2Array in parts:
   for stock:PackedVector2Array in Geometry2D.clip_polygons(region,glove): piece(stock,Color.WHITE)
  var stock_start:=src.size()
  piece(polygon([350,207,397,205,397,225,349,228]),Color(.83,.79,.74))
  for i:int in range(stock_start,src.size()):
   uv[i]=(src[i]+Vector2(85,0))/art.get_size()+Vector2(6,0)
   shade[i]=uv[i]-Vector2(8,0)
  feather_start=src.size()
  piece(polygon(FLETCHING),Color.WHITE)
  trigger_start=src.size()
  for region:PackedVector2Array in Geometry2D.intersect_polygons(blade,glove): piece(region,Color.WHITE)
 elif rival==5:
  var torso_end:int=faces.size()
  bat_limb(Color(.81,.8,.86))
  faces=faces.slice(torso_end)+faces.slice(0,torso_end)
 elif rival==Motion.Tactics.JAILER:
  # Dos costuras sobre el mango aíslan la cabeza del guante.
  var crossbar:=Vector2(24,16)
  var neck:=Vector2(515,783)
  var grip:=Vector2(501,804)
  piece(PackedVector2Array([blade[0],blade[1],grip-crossbar,grip+crossbar,blade[4],blade[5],blade[6],blade[7]]),Color.WHITE)
  piece(PackedVector2Array([grip-crossbar,neck-crossbar,neck+crossbar,grip+crossbar]),Color.WHITE)
  piece(PackedVector2Array([neck-crossbar,blade[2],blade[3],Vector2(634,790),neck+crossbar]),Color.WHITE)
  # El segundo guante y el pomo comparten el eje de la maza.
  var second:int=src.size()-weapon_start
  piece(polygon([431,840,457,823,480,822,505,841,491,879,464,891,444,943,408,940,409,913,436,880]),Color.WHITE)
  mace=src.slice(weapon_start)
  for i:int in range(mace.size()):
   if i>=second: mace[i]+=LOWER_GRIP
   elif (mace[i]-grip).dot(crossbar.orthogonal())>0.:
    mace[i]=wrist+(mace[i]-wrist)*MACE_SCALE
  point=wrist+(point-wrist)*MACE_SCALE
 elif rival==Motion.Tactics.GRAVEDIGGER:
  plague_pick()
 elif porter!=null: porter.bell(self)
 else: piece(blade,Color.WHITE)
 far_start=src.size()
 if rival==5:
  # Pintar el ala lejana detrás de la oreja incluso al cerrar el vuelo.
  var body_faces:=faces.size()
  wing_mesh(cuts[2],Color(.83,.82,.86))
  faces=faces.slice(body_faces)+faces.slice(0,body_faces)
 near_start=src.size()
 if rival==5:
  wing_mesh(cuts[1],Color.WHITE)
  jaw_start=src.size()
  piece(cuts[3],Color.WHITE)
  arm_start=src.size()
  bat_limb(Color.WHITE)
  shoulder_start=src.size()
  piece(polygon([299,280,333,258,375,250,398,278,373,290,380,301,357,294,363,305,340,297,326,306,330,293,310,299,320,286]),Color.WHITE)
 if rival==25:
  # Reservar U=122 para la tinta del Porteador. La sombra conserva sus UV.
  for i:int in range(uv.size()): uv[i].x+=116.
 elif rival==Motion.Tactics.JAILER:
  for i:int in range(uv.size()): uv[i].x+=120.
 ends.append(src.size())

const JAILER_PLATES:=[
 [[219,898,243,909,213,955,218,988,190,1039,108,1079,130,1035,158,1008,181,970],
  [108,1079,190,1039,185,1091,148,1122,104,1168,63,1174,93,1126],
  [63,1174,104,1168,110,1209,153,1232,153,1241,36,1241,39,1206]],
 [[313,922,384,955,427,987,475,1045,389,1068,326,1033],
  [389,1068,475,1045,445,1103,414,1149,425,1185,352,1196,370,1161,365,1090],
  [352,1196,425,1185,453,1206,506,1227,506,1241,351,1241]]]

func plague_part(coords:Array,pivot:Vector2,anchor:Vector2,scale_factor:float,angle:float,tone:Color)->void:
 var shape:=polygon(coords)
 var start:=src.size()
 piece(shape,tone)
 for i:int in range(shape.size()):
  var v:Vector2=shape[i]
  src[start+i]=anchor+(v-pivot).rotated(angle)*scale_factor
  var sample:Vector2=(v+Vector2(640,0))/art.get_size()
  uv[start+i]=sample+Vector2(6,0)
  shade[start+i]=sample-Vector2(2,0)


func plague_pick()->void:
 var glove:=polygon([193,384,222,359,244,369,256,389,256,400,249,423,214,437,204,426,199,409])
 # Un asta continua bajo ambos guantes, solapada con el casquillo.
 var angle:float=.81
 var scale_factor:float=.411
 var pivot:=Vector2(588,1070)
 var joint:Vector2=point+(Vector2(308,961)-pivot).rotated(angle)*scale_factor
 var end:=Vector2(158,445)
 var normal:Vector2=(end-joint).orthogonal().normalized()*9.
 var shaft_start:int=src.size()
 plague_part([305,853,305,790,317,790,317,853],Vector2.ZERO,Vector2.ZERO,1.,0.,Color(.28,.32,.45))
 src[shaft_start]=joint-normal
 src[shaft_start+1]=joint+normal
 src[shaft_start+2]=end+normal
 src[shaft_start+3]=end-normal
 pick_arc.resize(13)
 pick_steel=src.size()
 plague_part([16,1032,16,946,63,845,122,831,180,802,251,778,272,731,350,731,370,778,470,806,549,855,590,935,599,1010,599,1080,575,1080,524,967,463,905,399,878,364,923,364,976,255,976,255,905,227,877,146,904,66,982,42,1032],pivot,point,scale_factor,angle,Color(.39,.42,.57))
 # Acero pavonado con reflejos fríos en los biseles y latón en el casquillo.
 for edge:int in [0,2,9,10,13,14,25]:
  masks[pick_steel+edge]=Color(.79,.89,1.)
 for fitting:int in [6,7,18,19,20,21]:
  masks[pick_steel+fitting]=Color(.33,.51,.69)
 pick_glove=src.size()
 piece(polygon([420,218,429,204,437,188,451,185,472,205,466,220,450,243,430,237,433,228]),Color(.52,.54,.59))
 rear_glove=src.size()
 piece(glove,Color(.52,.54,.59))


func plague_gear()->void:
 for i:int in range(claw_start):
  var panel:Vector2=src[i]
  var sash:bool=panel.y>330. and panel.x>210. and panel.x<340.
  masks[i]*=Color(.24,.33,.40) if sash else Color(.43,.47,.56) if i<body_end else Color(.37,.40,.48)
 var leather:=Color(.75,.83,.98)
 plague_part([628,646,1249,646,1249,1245,628,1245],Vector2(1010,690),Vector2(265,307),.39,0.,leather)
 mantle_start=src.size()
 # La capucha comparte el tinte de la capa. El pico se separa bajo la lente.
 var pivot:=Vector2(370,274)
 var anchor:=Vector2(374,161)
 var horn:=Color(.245,.24,.335)
 plague_part([4,270,318,270,339,313,311,316,329,421,604,534,604,598,4,598],pivot,anchor,.305,0.,leather)
 collar_start=src.size()
 plague_part([631,65,1238,65,1238,558,631,558],Vector2(1072,161),Vector2(310,169),.345,0.,leather)
 elbow_seam=src.size()
 plague_part([4,32,604,32,604,270,427,270,402,313,339,313,318,270,4,270],pivot,anchor,.305,0.,leather)
 var beak:int=src.size()
 plague_part([339,313,402,313,427,270,604,270,604,534,329,421,311,316],pivot,anchor,.305,0.,horn)
 masks[beak+1]=Color(.36,.35,.46)
 masks[beak+2]=Color(.45,.44,.55)
 masks[beak+4]=Color(.09,.075,.13)
 masks[beak+5]=Color(.15,.13,.20)


func broken_arm()->void:
 # Marfil de las costillas. El cúbito sobresale de la fractura del radio.
 var ivory:=Vector2(901,240)
 var edge:=Color(.16,.15,.18)
 var shadow:=Color(.46,.43,.43)
 var bone:=Color(.83,.82,.8)
 piece(polygon([846,196,858,211,817,252,818,264,808,275,791,268,786,255,797,246,812,241]),edge,ivory)
 piece(polygon([846,201,853,211,812,252,815,262,808,271,794,266,790,256,801,248,814,244]),shadow,ivory)
 piece(polygon([843,205,848,210,809,251,801,254,796,263,791,256,800,249,811,242]),bone,ivory)
 piece(polygon([837,215,813,245,803,248,817,239]),Color.WHITE,ivory)
 piece(polygon([799,265,806,255,813,257,813,263,807,269]),bone,ivory)
 elbow_seam=src.size()
 piece(polygon([790,260,802,259,807,270,806,287,818,345,804,333,800,349,796,303,786,272]),edge,ivory)
 piece(polygon([792,262,800,261,804,272,803,288,814,338,805,327,801,337,799,302,789,272]),shadow,ivory)
 piece(polygon([792,263,799,263,794,274,802,305,802,329,798,295,789,271]),bone,ivory)
 piece(polygon([790,268,793,265,793,277,799,304]),Color.WHITE,ivory)
 piece(polygon([798,301,804,310,801,315,808,324,800,316,802,311]),edge,ivory)
 piece(polygon([809,262,819,264,819,278,827,324,818,316,815,327,810,291,803,272]),edge,ivory)
 piece(polygon([810,265,817,266,816,278,824,318,818,312,816,318,813,290,806,272]),shadow,ivory)
 piece(polygon([811,265,816,268,813,275,819,311,807,272]),bone,ivory)
 piece(polygon([808,271,811,266,814,267,811,270,812,280]),Color.WHITE,ivory)


func jailer_legs(cuts:Array[PackedVector2Array])->void:
 for side:int in range(2):
  for part:int in range(3):
   var plate:=polygon(JAILER_PLATES[side][part])
   cuts.append(plate)
   piece(plate,Color.WHITE)
   for p:Vector2 in plate:
    var shin:float=smoothstep(1030.,1105.,p.y)
    var boot:float=smoothstep(1145.,1205.,p.y)
    leg_weights.append(Vector4(side,shin,boot,smoothstep(935.,1005.,p.y)))
    weights.append(Vector4.ZERO)
    hems.append(Vector4.ZERO)

func bind_vertex(p:Vector2)->void:
 if rival==WIDOW:
  var veil:float=(1.-smoothstep(80.,315.,p.x))*(1.-smoothstep(306.,391.,p.y))
  var skirt:float=smoothstep(324.,580.,p.y)
  var sleeve:float=smoothstep(203.,329.,p.y)*(1.-smoothstep(304.,363.,p.x))*(1.-smoothstep(333.,389.,p.y))
  var mask:float=1.-smoothstep(126.,171.,p.y)
  leg_weights.append(Vector4.ZERO)
  weights.append(Vector4(0.,0.,sleeve,smoothstep(260.,330.,p.y)))
  hems.append(Vector4(0.,0.,maxf(veil,skirt),mask))
  return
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
 if rival==Motion.Tactics.JAILER:
  # El yelmo es rígido. Sólo la unión con la gola admite torsión.
  skull=smoothstep(316.,347.,p.x)*(1.-smoothstep(775.,821.,p.y))
 var lead:float=1.-smoothstep(25.,83.,p.distance_to(Geometry2D.get_closest_point_to_segment(p,elbow,wrist)))
 var guard:float=1.-smoothstep(22.,69.,p.distance_to(Geometry2D.get_closest_point_to_segment(p,back_elbow,free_wrist)))
 var wrist_mix:float=1.-smoothstep(47.,maxf(74.,elbow.distance_to(wrist)+12.),p.distance_to(wrist))
 var finger:float=1.-smoothstep(33.,maxf(68.,free_wrist.distance_to(back_elbow)+12.),p.distance_to(free_wrist))
 if rival==32:
  guard*=smoothstep(178.,217.,p.y)*(1.-smoothstep(252.,290.,p.x))
  loose=0.
  skull=smoothstep(361.,409.,p.x)*(1.-smoothstep(112.,144.,p.y))
 if Atlas.CLAWS.has(rival):
  guard*=1.-smoothstep(0.,35.,p.y-free_wrist.y)
  if weights.size()<4 and Atlas.CALVES.has(rival): guard=0.
 elif rival in [36,38,40]:
  var knuckles:float=1.-smoothstep(45.,85.,p.distance_to(free_wrist+Vector2(-1,53)))
  guard=maxf(guard,knuckles)
  finger=maxf(finger,knuckles)
 if rival==5:
  skull=maxf(skull,smoothstep(380.,450.,p.x)*(1.-smoothstep(348.,371.,p.y)))
  lead=0.
  # Separar el antebrazo del corvejón que cruza por detrás.
  guard=0.
  toe=smoothstep(.0,.68,below)*(1.-smoothstep(216.,338.,p.x))
  hem=0.
 var leg:=Vector4.ZERO
 if porter!=null:
  # La boca del faldón gira con el muslo, pero no se estira hasta el tobillo.
  var seam:float=smoothstep(310.,386.,p.x)*smoothstep(309.,371.,p.y)
  leg=Vector4(1.,0.,0.,seam)
  guard=0.
  loose=smoothstep(208.,365.,p.y)*(1.-smoothstep(116.,166.,p.x))
 elif rival not in [5,27,Motion.Tactics.JAILER] and below>0.:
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
 if rival==27:
  lead=0.
  loose=0.
  hem=smoothstep(1010.,1180.,p.y)
  if p.y>1040.: hem*=1.-smoothstep(47.,95.,absf(p.x-893.))
  if p.y>978.: skull=0.
  if p.y>975. and p.x<765.:
   guard=1.-smoothstep(979.,1020.,p.y)
   finger=1.
 leg_weights.append(leg)
 if rival==Motion.Tactics.GHOUL: lead=0.
 if rival==Motion.Tactics.JAILER:
  lead=0.
  guard=0.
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
  # Despejar la puntera al pasar la pierna sin mover la planta de apoyo.
  transfer.y-=.024*m.weight*smoothstep(.005,.068,-transfer.y)
 elif rival==27:
  # Mantener una guardia baja sin estirar la rodilla hasta bloquearla.
  transfer.x+=m.weight*(boot.rest.x+.19*depth-at_rest.x)
  transfer.y-=.024*m.weight*smoothstep(.005,.065,-transfer.y)
  var plant:float=m.stroke.z
  transfer.x+=depth*(.038*plant-.021*m.stroke.x)
  transfer.y-=.036*(m.stroke.x if side==1 else plant)*(1.-m.stroke.w)
  var limit:float=.052+.19*m.weight
  transfer.x=clampf(transfer.x,-limit,limit)
  transfer.y=clampf(transfer.y,-.068,0.)
 elif rival==Motion.Tactics.JAILER:
  # Mantener la distancia entre talones al frenar y al cambiar de apoyo.
  at_rest.x+=.057 if side==0 else -.043
  # Al caminar, centrar el recorrido de cada bota bajo su cadera.
  # La corrección es constante durante el apoyo a velocidad estable.
  transfer.x+=m.weight*(boot.rest.x-at_rest.x+.017*depth)
  transfer.y-=.009*m.weight*smoothstep(.005,.045,-transfer.y)
 elif rival==WIDOW:
  transfer.x+=m.weight*(boot.rest.x+.035*depth-at_rest.x+.101)
  transfer.y-=.014*m.weight*smoothstep(.008,.045,-transfer.y)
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
 if rival==Motion.Tactics.GRAVEDIGGER and roll_tuck>0.:
  heel=heel.lerp(Vector2(-.105+.08*depth,-.105+.022*depth),roll_tuck)
 var upper:float=knee.distance_to(anchor)*unit
 var lower:float=knee.distance_to(ankle)*unit
 var axis:Vector2=heel-root
 var t:float=clampf(.5+.5*(upper*upper-lower*lower)/maxf(.001,axis.length_squared()),.24,.79)
 var r:float=upper*upper-axis.length_squared()*t*t
 var bend:float=sqrt(.5*(r+sqrt(r*r+.000002)))
 var joint:Vector2=root+axis*t+axis.orthogonal().normalized()*bend
 if rival in [WIDOW,Motion.Tactics.CROSSBOW]:
  var guide:Vector2=(knee-base)*unit+.51*transfer+.49*(root-(anchor-base)*unit)
  joint=guide+(joint-guide).limit_length(.025+.05*m.weight)
 if rival in [27,Motion.Tactics.JAILER]:
  # Respetar el corvejón del perfil incluso en la máxima compresión.
  var rest_joint:Vector2=(knee-base)*unit
  var offset:Vector2=root-(anchor-base)*unit
  var guide:Vector2=rest_joint+.44*offset+.56*transfer
  var freedom:float=.048
  if rival==Motion.Tactics.JAILER: freedom+=(.153 if side==0 else .089)*m.weight
  joint=guide+(joint-guide).limit_length(freedom)
 thighs[side]=Base.bone(anchor,knee,root,joint,unit)
 shins[side]=Base.bone(knee,ankle,joint,heel,unit)
 var roll:float=clampf((boot.hinge-boot.contact).angle()-(boot.ankle-boot.sole).angle(),-.15,.18)
 boots[side]=pin(ankle,heel,roll*smoothstep(.0,.04,-boot.contact.y))

# Los codos se resuelven desde el hombro hasta la mano. Cerca de la
# extensión la flexión se agota suavemente antes de alcanzar el límite.
func sleeve(index:int,body:Transform2D,weapon:Transform2D,reload_frame:float=0.)->Vector2:
 var socket:Vector2=Atlas.SHOULDERS[rival][index]
 var joint:Vector2=elbow if index==0 else back_elbow
 var grip:Vector2=Atlas.CUFFS[rival][index] if two_grips else wrist
 # El corte de la garra está en el puño, antes del centro de la palma.
 if rival==Motion.Tactics.GHOUL: grip=Vector2(1096,322)
 var a:Vector2=body*socket
 var b:Vector2=weapon*grip
 if rival==Motion.Tactics.GRAVEDIGGER:
  # El manguito acaba dentro del guante aunque cambie el ángulo de la muñeca.
  b=weapon*(wrist if index==0 else free_wrist)
 var upper:float=socket.distance_to(joint)*unit
 var lower:float=joint.distance_to(grip)*unit
 var axis:Vector2=b-a
 var t:float=clampf(.5+.5*(upper*upper-lower*lower)/maxf(.001,axis.length_squared()),.19,.81)
 var reach:float=upper*upper-axis.length_squared()*t*t
 var flex:float=sqrt(.5*(reach+sqrt(reach*reach+.000006)))
 var branch:float=signf((joint-socket).dot((grip-socket).orthogonal()))
 var hinge:Vector2=a+t*axis+axis.orthogonal().normalized()*flex*branch
 if rival==Motion.Tactics.GHOUL:
  # Con la mano en alto, abrir el codo delante de las costillas.
  # El antebrazo pasa por fuera de la mandíbula al lanzar el arañazo.
  var raised:float=smoothstep(.55,.74,-b.y)
  var overhead:float=smoothstep(.72,.99,-b.y)
  var elbow_lift:=Vector2(.231,.109).lerp(Vector2(.305,-.052),overhead)
  # Al recoger la mano sobre la nuca, el codo queda detrás del puño.
  var fold:float=smoothstep(.86,1.04,-b.y)*(1.-smoothstep(.31,.60,b.x))
  var cocked:=Vector2(maxf(.012,b.x-.204),-1.035)-a
  elbow_lift=elbow_lift.lerp(cocked,fold)
  elbow_lift.y-=.107*sin(PI*fold)
  hinge=hinge.lerp(a+elbow_lift,raised)
 if rival==Motion.Tactics.CROSSBOW:
  var guide:Vector2=body*joint+.45*(b-body*grip)
  hinge=guide+(hinge-guide).limit_length(.028)
  if reload_frame>31. and reload_frame<45.:
   var extension:=smoothstep(31.,35.,reload_frame)
   var lift:=smoothstep(35.,37.5,reload_frame)
   var set_down:=smoothstep(37.,42.,reload_frame)
   var raised:Vector2=body*Vector2(208,183).lerp(Vector2(214,124),lift)
   var load_elbow:=b+Vector2(-.146,.035)
   hinge=hinge.lerp(raised.lerp(load_elbow,set_down),extension*(1.-smoothstep(42.,45.,reload_frame)))
 var arm:Transform2D=Base.bone(joint,grip,hinge,b,unit)
 var offset:Vector2=hinge-body*joint
 for i:int in range(sleeves[index],sleeves[index+1]):
  var p:Vector2=src[i]
  var seam:float=1.-smoothstep(18.,42.,p.distance_to(grip))
  var socket_mix:float=1.-smoothstep(10.,34.,p.distance_to(joint))
  var posed:Vector2=(arm*p).lerp(body*p+offset,socket_mix).lerp(weapon*p,seam)
  if rival==Motion.Tactics.GRAVEDIGGER:
   posed=arm*p
  if rival==Motion.Tactics.GHOUL:
   # Solapar los cortes sin afilar el antebrazo al rotar la muñeca.
   var high:float=smoothstep(.55,.74,-b.y)
   var end:Vector2=b+(weapon*wrist-b)*.68
   var along:float=smoothstep(joint.x,grip.x,p.x)
   var joined:Vector2=arm*p+(end-b)*along
   joined+=Vector2(.005,-.011)*(1.-along)
   posed=posed.lerp(joined,high)
  if reload_frame>31. and reload_frame<45.:
   var free:float=smoothstep(31.,33.,reload_frame)*(1.-smoothstep(43.,45.,reload_frame))
   posed=posed.lerp(arm*p,free)
  vertices[i]=posed
 return offset

# Las manos siguen la guarda. En las armas largas el segundo brazo recoge
# el extremo del mango y el filo nunca se escala con la extensión.
func reload_hand(body:Transform2D,weapon:Transform2D,frame:float)->Transform2D:
 var reach:=smoothstep(31.,35.,frame)
 var lift:=smoothstep(35.,37.5,frame)
 var place:=smoothstep(37.,42.,frame)
 var release:=smoothstep(42.,45.,frame)
 var grip:=Vector2(373,212)
 var feathers:=body*Vector2(289,86)
 var raised:=body*Vector2(283,30)
 var seat:=weapon*Vector2(435,202)
 var palm:Vector2=(weapon*grip).lerp(feathers,reach).lerp(raised,lift).lerp(seat,place)
 palm+=Vector2(-.049*sin(PI*reach),-.072*sin(PI*place))
 palm=palm.lerp(weapon*grip,release)
 var angle:=lerp_angle(weapon.get_rotation(),body.get_rotation()-1.2,reach)
 angle=lerp_angle(angle,weapon.get_rotation()-.38,place)
 angle=lerp_angle(angle,weapon.get_rotation(),release)
 extracted=smoothstep(35.,39.,frame)
 carried_bolt=pin(Vector2(435,202),palm,lerp_angle(body.get_rotation()+1.24,weapon.get_rotation(),smoothstep(35.,41.,frame)))
 if frame>=42.: carried_bolt=weapon
 return pin(grip,palm,angle)

# Altura de apoyo medida en la silueta, en unidades de cuerpo, cada 5 % del giro.
const ROLL_SUPPORT:=[0.,.012,.063,.055,.045,.072,.036,.035,.038,-.039,-.042,.016,.097,.054,.076,.073,.043,.033,.02,.004,0.]
var roll_tuck:float

func position_skin(s:Stride,m:Motion)->void:
 var phase_roll:float=absf(m.tumble) if rival==Motion.Tactics.GRAVEDIGGER else 0.
 roll_tuck=smoothstep(.04,.31,phase_roll)*(1.-smoothstep(.68,.96,phase_roll))
 var spin:=Transform2D.IDENTITY
 var move:int=m.hunt_move
 var attack:bool=m.state==Motion.State.ATTACK
 var frame:float=m.frame if attack else 0.
 var widow_nod:float=0.
 var marksman_nod:float=0.
 var brace:float=clampf(m.stroke.x,0.,1.)
 var action:float=clampf(m.stroke.y,0.,1.)
 var room:float=m.live.maul_space if rival==Motion.Tactics.JAILER and m.live!=null else INF
 var close_guard:float=1.-smoothstep(Motion.Tactics.JAILER_GAP,2.4,room) if is_finite(room) else 0.
 var follow:float=m.stroke.w
 var swing:float=m.weight*cos(m.gait-.26)
 var lag:float=m.weight*cos(m.gait-.81)
 if rival==27:
  swing*=.58
  lag*=.58
 if rival==5:
  swing=m.wing
  lag=m.wing_lag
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
 if acolyte!=null:
  frame=m.strike_pose()
  acolyte.sample(m,frame)
  var high:bool=move in [Move.RISE,Move.SIGIL]
  var down:bool=move in [Move.LOW,Move.WAVE]
  var load:float=acolyte.coil
  var push:float=acolyte.drive
  var tail:float=acolyte.trail
  var blend:float=smoothstep(0.,9.,frame)*(1.-smoothstep(34.,47.,frame))
  lean=lerpf(lean,(-.13 if not high else .11)*load+(-.08 if high else (.23 if down else .13))*push+.06*tail,blend)
  drift.x=lerpf(drift.x,-.054*load+(.038 if high else .061)*push+.009*tail,blend)
  drift.y=lerpf(drift.y,(.065 if move==Move.RISE else .023)*load+(.079 if down else (-.024 if high else .016))*push+.018*tail,blend)
  drift.y+=.012*m.weight*cos(2.*m.gait-.56)
 elif rival==WIDOW:
  frame=m.strike_pose()
  var coil:float=smoothstep(0.,13.,frame)*(1.-smoothstep(14.,22.,frame))
  var drive:float=smoothstep(14.,22.,frame)*(1.-smoothstep(26.,44.,frame))
  var settle:float=smoothstep(24.,32.,frame)*(1.-smoothstep(32.,47.,frame))
  var sink:float=1. if move in [Move.LOW,Move.WAVE] else (.48 if move==Move.REAP else 0.)
  var lift:float=1. if move==Move.SIGIL else 0.
  drift+=Vector2(-.034,.022)*coil+Vector2(.031-.043*lift,.063*sink-.025*lift)*drive
  # La pelvis adelanta el hombro y llega al apoyo antes del contacto.
  var push:float=smoothstep(12.,18.,frame)*(1.-smoothstep(18.,23.,frame))
  var force:float=.62 if move==Move.FEINT else 1.
  drift+=force*(Vector2(-.008,.007)*coil+Vector2(.014-.012*lift,.006*sink-.008*lift)*push)
  # La nuca sigue el impulso de la campana y amortigua la frenada.
  var nod_peak:float=smoothstep(18.,25.,frame)*(1.-smoothstep(25.,35.,frame))
  var rebound:float=smoothstep(30.,36.,frame)*(1.-smoothstep(36.,46.,frame))
  widow_nod=force*(-.029*coil+(.059+.024*sink-.112*lift)*(nod_peak-.28*rebound))
  drift.y+=.006*m.weight*cos(2.*m.gait-.5)
  drift.y=clampf(drift.y,-.034,.092)
  lean+=-.064*coil+(.046+.075*sink-.106*lift)*drive+.028*settle
  launch=Vector2(-.013*lag,.008*swing)
  pitch=.104*m.weight*cos(m.gait-1.42)+.049*m.vital.y
  # El hombro recoge el asa mientras el velo continúa el giro.
  launch+=Vector2(-.084,-.044)*m.pivot
  pitch+=.29*m.swivel.transfer-.18*m.pivot
  lean+=.071*m.swivel.transfer
  lean=clampf(lean,-.16,.19)
  if frame>0. and WIDOW_KEYS.has(move):
   var wind:Vector3=WIDOW_KEYS[move][0]
   var hit:Vector3=WIDOW_KEYS[move][1]
   var draw:float=smoothstep(1.,14.,frame)
   var snap:float=smoothstep(16.,23.,frame)
   var return_weight:float=1.-smoothstep(27.,47.,frame)
   var pose:Vector3=(wind*draw).lerp(hit,snap)*return_weight
   launch+=Vector2(pose.x,pose.y)
   pitch+=lerpf(wind.z*draw,hit.z,smoothstep(19.,24.,frame))*return_weight-.13*settle
   if move==Move.FEINT: launch.x+=.081*sin(PI*smoothstep(1.,13.,frame))
 elif rival==8:
  pitch+=.15*brace-.21*action+.09*follow
 elif rival==32:
  frame=m.strike_pose()
  var aim:=smoothstep(1.,16.,frame)*(1.-smoothstep(25.,33.,frame))
  var recoil:=smoothstep(23.,25.,frame)*(1.-smoothstep(25.,31.,frame))
  var reload:=smoothstep(28.,35.,frame)*(1.-smoothstep(37.,46.,frame))
  pitch+=.18+.036*lag
  launch=Vector2(-.014*lag,.008*swing)
  drawstring=smoothstep(23.,23.7,frame)*(1.-smoothstep(32.,40.,frame))
  bolt_visible=frame<23. or frame>=42.
  if move==Move.BOLT:
   pitch+=-.18*aim+.32*reload-.065*recoil
   launch+=Vector2(.025*aim-.042*recoil-.035*reload,-.018*aim+.052*reload)
   drift+=Vector2(-.018*recoil,.03*reload)
   lean+=.046*aim-.052*recoil+.084*reload
   marksman_nod=.042*aim-.034*recoil+.13*reload
  else:
   # Recoger contra las costillas antes del empuje con ambas manos.
   var pull:float=smoothstep(0.,14.,frame)*(1.-smoothstep(15.,22.,frame))
   var shove:float=smoothstep(16.,23.,frame)*(1.-smoothstep(26.,44.,frame))
   var dip:float=1. if low else (-.68 if raised else 0.)
   pitch+=(.36 if raised else (-.59 if move==Move.SLAM else -.22))*pull
   pitch+=(.32*dip+(.17 if move==Move.SLAM else -.12))*shove
   launch+=Vector2(-.072,.043 if raised else -.036)*pull
   launch+=Vector2(.12 if thrust else .092,.052*dip)*shove
   if move==Move.FEINT: launch.x+=.085*sin(PI*smoothstep(0.,13.,frame))
   drift+=Vector2(-.022,.023)*pull+Vector2(.026,.034*dip)*shove
   lean+=-.054*pull+(.055+.044*dip)*shove
   marksman_nod=-.032*pull+(.046+.055*dip)*smoothstep(19.,25.,frame)*(1.-smoothstep(25.,38.,frame))
   drawstring=0.
   bolt_visible=true
 elif rival==Motion.Tactics.GRAVEDIGGER:
  frame=m.strike_pose()
  var load:float=smoothstep(0.,13.,frame)*(1.-smoothstep(14.,22.,frame))
  var drive:float=smoothstep(12.,21.,frame)*(1.-smoothstep(25.,43.,frame))
  var settle:float=smoothstep(22.,28.,frame)*(1.-smoothstep(28.,45.,frame))
  var tread:float=m.weight*cos(2.*m.gait-.72)
  lean=.46*lean-.156*load+.184*drive+.055*settle+.013*lag
  drift.y+=.007*tread+.022*load
  drift+=Vector2(-.071,.048 if raised else .018)*load+Vector2(.087,.052 if low else -.009)*drive
  launch=Vector2(-.294,.084)+Vector2(.016*lag,.009*tread)
  pitch+=.405-.031*lag
  if move==Move.CUT or raised:
   drift.y+=.043*load-.026*drive
 elif two_grips:
  pitch+=style.x*(.45 if raised else -.77)*brace+(.24 if raised else .73)*action+.09*follow
  if rival==7: pitch-=.54*action
  if rival==10: pitch-=.34*action
  if rival==7:
   # El torso acompaña el golpe y la mano atrasada tira del asta.
   lean+=.067*action
   drift.x+=.064*action
   launch.x-=.056*action
  launch.y-=.032*brace
 else:
  pitch+=style.x*(.43 if raised else (-.34 if thrust else -1.))*brace
  pitch+=wrapf(drop-rest,-PI,PI)*action+.17*follow
  if rival==35: pitch=clampf(pitch,-.38,1.2)
 if rival==Motion.Tactics.JAILER:
  var drive:float=m.stroke.z
  var heavy:bool=move in [Move.SLAM,Move.CRUSH,Move.LOW]
  # La pelvis sale antes que la coraza. Al frenar, el peso vuelve al talón.
  var lift:float=4.*brace*maxf(0.,1.-brace-action)
  var transfer:float=drive*(1.-action)
  lean=.55*lean+.042*lift-.188*brace+.104*drive+(.161 if heavy else .071)*action+.043*follow
  drift.x=.65*drift.x-.045*brace+.074*drive-.017*follow
  drift.y=.55*drift.y+.032*lift-.03*brace-.038*transfer+(.094 if heavy else .042)*action+.014*follow
  var march:float=m.weight*(1.-maxf(brace,action))
  drift.y+=.013*march*cos(2.*m.gait-.78)
  lean+=.022*march*sin(m.gait-.63)
  if move==Move.RUSH:
   lean+=.041*brace+.088*transfer+.058*action
   drift+=Vector2(-.012,.025)*brace+Vector2(.019,.028)*action
  elif move==Move.SWEEP:
   lean+=.064*brace+.055*transfer
   drift+=Vector2(-.023,.057)*brace
  elif move==Move.LOW:
   lean+=.098*brace+.061*transfer
   drift+=Vector2(-.014,.097)*brace+Vector2(0.,.042)*transfer
  elif move==Move.RISE:
   # En el ascendente se carga desde abajo, con el pecho sobre los puños.
   lean+=.271*brace-.095*action
   drift+=Vector2(.031,.103)*brace-Vector2(.008,.065)*action
  # Cargar sobre la pierna trasera cuando no hay sitio para extender los dos codos.
  var tuck:float=close_guard*(1.-brace) if move!=Move.RISE else close_guard
  drift.x-=.079*tuck
  lean-=.196*tuck
 if rival==27:
  var drive:float=m.stroke.z
  var jump:bool=move==Move.POUNCE
  var dip:float=.067 if jump or raised else (.054 if low else .037)
  var crouch:float=.055 if move==Move.LOW or move==Move.FEINT else (-.038 if raised else .018)
  var recoil:float=.058 if jump or move==Move.SLAM else .024
  var settle:float=m.weight*cos(2.*m.gait-.78)
  drift.x*=1.-.55*m.weight
  lean=.55*lean+.038*swing+.055*m.weight+.13*brace+(.22 if not raised else -.09)*drive+.064*follow
  drift.x=lerpf(drift.x-.068*brace+.019*lag,.103,drive)
  drift.y=lerpf(drift.y+.006*settle+dip*brace,crouch,drive)+recoil*follow
  drift.y=minf(drift.y,.059)
 if rival==12:
  # El Devorador se aplasta antes de saltar. En la descarga helada
  # las dos garras caen a la vez y el cráneo queda entre los hombros.
  lean+=.115*brace+.083*action
  drift.y+=.066*brace
  launch.y+=.098*action if move==Move.FROST else -.072*action
 if rival==Motion.Tactics.GHOUL:
  frame=m.strike_pose()
  var sink:bool=move in [Move.LOW,Move.WAVE,Move.QUAKE]
  var stalk:float=m.weight*cos(m.gait-.72)
  var coil:float=smoothstep(0.,13.,frame)*(1.-smoothstep(15.,22.,frame))
  var drive:float=smoothstep(15.,23.,frame)*(1.-smoothstep(26.,43.,frame))
  var feint:float=sin(PI*smoothstep(2.,14.,frame)) if move==Move.FEINT else 0.
  lean+=.045*stalk-.095*coil+(.21 if sink else .12)*drive+.08*feint
  drift+=Vector2(-.047,.082 if move==Move.POUNCE else .027)*coil
  drift+=Vector2(.058,.073 if sink else (-.045 if raised else .015))*drive
  drift.y+=.018*m.weight*cos(2.*m.gait-.91)
  launch=Vector2(-.071,.11 if raised else -.074)*coil+Vector2(.065,-.028)*feint
  # En guardia, doblar la muñeca bajo el hombro antes de extender los dedos.
  launch+=Vector2(-.158+.024*stalk,.024*lag)*(1.-coil)
  pitch=.44+.11*lag+(.04 if raised else (-1.36 if move==Move.QUAKE else -.93))*coil
  if move==Move.QUAKE: launch.y-=.088*coil
  hunger=smoothstep(2.,17.,frame)*(1.-smoothstep(23.,31.,frame))
 if rival==5:
  # Suspensión antes del picado, pecho arriba al frenar. La subida invierte el arco.
  var arc:float=-1. if raised else (1. if move==Move.DIVE else .55)
  lean=.095*lag-.042*swing+.055*m.weight+arc*(-.21*brace+.16*action-.07*follow)
  var release:float=-.048 if cast else .092
  drift.y+=.016*swing-.041*arc*brace+.028*arc*follow
  drift.x=lerpf(drift.x+.018*(swing-lag)-.074*brace,release,m.stroke.z)
  lean+=arc*(.10*follow-.073*brace)
 if rival in [13,36,38]: lean*=.72
 if porter!=null:
  porter.sample(m)
  lean=porter.lean
  drift=porter.drift
 # La cadera recoge el peso antes del cambio de perfil, también si
 # el jugador cruza cuando el arma aún está volviendo a la guardia.
 var waist:Vector2=(hip-base)*unit+drift
 if m.swivel.yaw>0.:
  var fold:float=m.swivel.yaw
  match rival:
   WIDOW:
    waist.x=lerpf(waist.x,.012,fold)
    lean=lerpf(lean,-.045,fold)
   5:
    lean=lerpf(lean,-.36,fold)
    waist.x=lerpf(waist.x,-.242,fold)
   27:
    lean=lerpf(lean,-.68,fold)
    waist.x=lerpf(waist.x,-.02,fold)
   Motion.Tactics.JAILER:
    lean=lerpf(lean,-.43,fold)
    waist.x=lerpf(waist.x,-.012,fold)
   Motion.Tactics.ACOLYTE:
    lean=lerpf(lean,-.58,fold)
    waist.x=lerpf(waist.x,-.014,fold)
 if phase_roll>0.:
  spin=Transform2D(signf(m.tumble)*TAU*smoothstep(.14,.86,phase_roll),Vector2.ZERO)
  var crouch:float=smoothstep(0.,.2,phase_roll)*(1.-smoothstep(.78,1.,phase_roll))
  waist=waist.lerp(Vector2(-.09,-.32),crouch)
  lean=lerpf(lean,.78,roll_tuck)
  # El apoyo pasa de las botas al hombro y después a la espalda.
  var center:=Vector2(.035,-.36)
  spin.origin=center-spin*center
  var key:float=(phase_roll if m.tumble>0. else 1.-phase_roll)*20.
  var k:int=clampi(floori(key),0,19)
  spin.origin.y+=.045*roll_tuck-lerpf(ROLL_SUPPORT[k],ROLL_SUPPORT[k+1],key-k)
 var body:=pin(hip,waist,lean)
 var neck:Vector2=pupil+Vector2(-47,51)
 var head:=pin(neck,body*neck,porter.nod if porter!=null else .44*lean+.59*m.detail.x)
 if roll_tuck>0.: head=pin(neck,body*neck,lerpf(.44*lean+.59*m.detail.x,1.56,roll_tuck))
 if rival==Motion.Tactics.JAILER:
  # Contrarrotación del casco para conservar la mirada en el blanco.
  var rising:bool=move==Move.RISE
  var low_target:bool=move in [Move.LOW,Move.SLAM,Move.CRUSH]
  var gaze:float=.22*lean-.058*brace+.063*m.stroke.z
  gaze+=(.09 if low_target else (-.134 if rising else -.036))*action
  gaze+=(.059 if low_target else (-.044 if rising else .024))*follow
  head=pin(neck,body*neck,gaze)
 var jaw:Transform2D
 if rival==5:
  head=pin(neck,body*neck,lean*.32+.35*m.detail.x-.09*brace+.07*action)
  # La mandíbula acompaña la nuca. La dentellada cierra al contacto.
  var bite:bool=move in [Move.DIVE,Move.POUNCE]
  var opening:float=clampf(.27+.06*m.vital.x+.73*brace+(.82 if cast else .28)*action,0.,1.)
  if bite: opening*=1.-smoothstep(.38,.93,action)
  var hinge:=Vector2(470,307)
  jaw=pin(hinge,head*hinge,head.get_rotation()-.58*(1.-opening))
  if move==Move.BOLT:
   # El torso lleva el hueco entre los colmillos al origen del disparo.
   # La boca sigue anclada a la nuca durante la suspensión y el retroceso.
   var mouth:Vector2=((head*Vector2(500,299))+(jaw*Vector2(489,330)))*.5
   var key:float=m.strike_key()
   var aim:float=smoothstep(14.,22.,key)*(1.-smoothstep(24.,36.,key))*m.strike_weight()
   var target:Vector2=Vector2(Motion.Tactics.SHOT_START,-Motion.Tactics.SHOT_HEIGHT)/Motion.Game.ENEMY_HEIGHT[rival/3]
   target.y+=m.clearance
   var shift:Vector2=(target-mouth)*aim
   body.origin+=shift
   head.origin+=shift
   jaw.origin+=shift
   if m.live!=null:
    m.live.muzzle=mouth+shift
    m.live.muzzle.x*=1.-.39*m.pivot
 if rival==27:
  head=pin(neck,body*neck,.26*lean+.32*m.detail.x-.13*brace+.042*follow-.038*lag)
 if rival==Motion.Tactics.ACOLYTE:
  var nod:float=.027*m.weight*cos(2.*m.gait-1.32)+.054*brace-.043*action+.033*follow
  head=pin(Acolyte.NECK,body*Acolyte.NECK,head.get_rotation()+nod)
 if rival==Motion.Tactics.CROSSBOW:
  head=pin(neck,body*neck,head.get_rotation()+marksman_nod)
 if rival==WIDOW and frame>0.:
  var nape:=Vector2(390,140)
  head=pin(nape,head*nape,head.get_rotation()+widow_nod)
 eye=head*pupil
 crown=head*(pupil-Vector2(31,64))
 var shoulder:Vector2=body*wrist
 var lead:Vector2=launch+Vector2(-.019*swing,.011*lag+.008*m.vital.y)
 var handle:Vector2=wrist.lerp(free_wrist,.51) if two_grips else wrist
 var weapon:=pin(handle,body*handle+lead,pitch+.51*lean)
 if roll_tuck>0.:
  var grip_mid:=Vector2(360,270)
  var tucked_pick:=pin(grip_mid,Vector2(.04,-.33),.62)
  weapon=weapon.interpolate_with(tucked_pick,roll_tuck)
 if rival==Motion.Tactics.GRAVEDIGGER and frame>0.:
  # La mano trasera hace palanca. La delantera guía el hierro hasta el contacto.
  var arc_start:float=16.5 if move==Move.FEINT else 13.
  var upward:bool=raised or move==Move.CUT
  var coil:float=smoothstep(0.,arc_start,frame)*(1.-smoothstep(27.,43.,frame))
  var wind:float=-.42
  var grip:=Vector2(-.16,-.51)
  match move:
   Move.SLAM:
    wind=-.73
    grip=Vector2(-.09,-.58)
   Move.LOW:
    wind=-.16
   Move.RISE:
    wind=1.03
    grip=Vector2(-.21,-.54)
   Move.CUT:
    wind=.89
    grip=Vector2(-.25,-.46)
   Move.FEINT:
    wind=-.31+.46*sin(PI*smoothstep(0.,arc_start,frame))
  if Motion.Tactics.ranged(move):
   wind=-.68 if move==Move.WAVE else -.87
   grip=Vector2(-.1,-.57)
  var loaded:Vector2=(weapon*free_wrist).lerp(grip,coil)
  var loaded_angle:float=lerp_angle(weapon.get_rotation(),wind,coil)
  var sweep_time:float=clampf(inverse_lerp(arc_start,23.,frame),0.,1.)
  var release:float=smoothstep(29.,46.,frame)
  var turn:float=smoothstep(.21,1.05,sweep_time)/smoothstep(.21,1.05,1.)
  var advance:float=smoothstep(arc_start,23.,frame)
  var brake:float=smoothstep(23.,32.,frame)
  var angle:float=.62
  var depth:float=.36
  match move:
   Move.SLAM:
    angle=.92
    depth=.105
   Move.LOW:
    angle=.73
    depth=.19
   Move.RISE:
    angle=.52
    depth=.40
   Move.CUT:
    angle=.43
    depth=.34
   Move.FEINT:
    angle=.67
    depth=.30
  var height:float=Motion.Game.ENEMY_HEIGHT[rival/3]
  var reach:float=Motion.Tactics.melee_limit(rival,move,brake)-Motion.Tactics.contact_margin(rival,move)
  if Motion.Tactics.ranged(move):
   reach=Motion.Tactics.PICK_GROUND
   angle=.97
   depth=.015
  var carry:float=sin(PI*.5*smoothstep(23.,27.,frame))*(1.-smoothstep(27.,38.,frame))
  if Motion.Tactics.ranged(move): carry=0.
  angle+=(-.18 if upward else .16)*carry
  depth+=.105*carry if upward else -.075*carry
  var aim:=Vector2(reach/height,-depth)
  # El puño trasero hace de pivote. La pelvis avanza antes que la cabeza del pico.
  var pivot_at:Vector2=aim-(point-free_wrist).rotated(angle)*unit
  var rear:Vector2=loaded.lerp(pivot_at,advance)
  var pivot_drop:float=.065 if upward else -.045
  rear.y+=sin(PI*sweep_time)*pivot_drop
  var swing_angle:float=lerp_angle(loaded_angle,angle,turn)
  # Mantener el filo dentro del alcance mientras completa el arco.
  if frame<23.:
   var edge_x:float=rear.x+(point-free_wrist).rotated(swing_angle).x*unit
   rear.x-=maxf(0.,edge_x-aim.x+.12*(1.-advance))
  # Retirar las manos antes de volver a levantar el hierro.
  rear.x-=.067*smoothstep(25.,33.,frame)
  rear=rear.lerp(weapon*free_wrist,release)
  weapon=pin(free_wrist,rear,lerp_angle(swing_angle,weapon.get_rotation(),smoothstep(31.,47.,frame)))
 if rival==Motion.Tactics.GHOUL:
  heart_shard=body*Vector2(961,237)
  heart_shard.x*=1.-.39*m.pivot
  var height:float=Motion.Game.ENEMY_HEIGHT[rival/3]
  if move in [Move.QUAKE,Move.WAVE]:
   var strike:float=smoothstep(17.,23.,frame)*(1.-smoothstep(25.,36.,frame))
   var ground:=Vector2(Motion.Tactics.GHOUL_WAVE/height,-.022)
   weapon=weapon.interpolate_with(pin(point,ground,.08),strike)
  elif frame>0.:
   # La escápula recoge el brazo arriba. El codo abre el arco y las
   # uñas arrastran tras el contacto antes de volver junto a las costillas.
   var ready:float=smoothstep(0.,13.,frame)
   var cut:float=smoothstep(14.5,23.,frame)
   var drag:float=smoothstep(23.,31.,frame)
   var recover:float=smoothstep(30.,46.,frame)
   var focus:=Vector2(Motion.Tactics.span(move,rival)/height,-.49)
   var angle:float=-1.27
   var lift:float=1.115
   var fall:float=.16
   match move:
    Move.RISE:
     focus.y=-.72
     lift=1.145
     angle=-1.48
    Move.LOW,Move.FEINT:
     focus.y=-.22 if move==Move.LOW else -.29
     lift=1.085
     fall=.07
     angle=-1.14
    Move.POUNCE:
     focus.y=-.38
     lift=1.13
     fall=.2
    Move.RUSH:
     angle=-1.42
     fall=.09
   var loaded:=Vector2(.215,-lift-.046)
   if move==Move.RUSH: loaded=Vector2(.265,-1.13)
   elif move==Move.SWEEP: loaded.x=.19
   if move==Move.FEINT: loaded.x+=.105*sin(PI*smoothstep(4.,15.,frame))
   var contact:Vector2=pin(point,focus,angle)*wrist
   var palm:Vector2=(weapon*wrist).lerp(loaded,ready).lerp(contact,cut)
   # Sacar el puño delante del rostro antes de cerrar el arco.
   palm+=Vector2(.244,-.065)*sin(PI*ready)
   palm+=Vector2(.151,-.115 if raised else -.164)*sin(PI*cut)+Vector2(-.105,fall)*drag
   var curl:float=lerp_angle(weapon.get_rotation(),-1.47-.43*sin(PI*ready),ready)
   curl=lerp_angle(curl,angle,cut)+.32*drag
   weapon=pin(wrist,palm.lerp(weapon*wrist,recover),lerp_angle(curl,weapon.get_rotation(),recover))
 if rival==WIDOW and frame>0. and cast:
  # El asa pivota dentro del guante. El cristal alcanza la salida al tañer.
  var ring:float=smoothstep(16.,23.,frame)*(1.-smoothstep(24.,34.,frame))
  var angle:float=weapon.get_rotation()+.33*smoothstep(3.,15.,frame)*(1.-ring)*(1.-smoothstep(23.,31.,frame))
  var bell_hand:Vector2=weapon*wrist
  if Motion.Tactics.projectile(move):
   var wave:bool=move==Move.WAVE
   var source:Vector2=Vector2(Motion.Tactics.WIDOW_WAVE if wave else Motion.Tactics.WIDOW_BOLT,-.67 if wave else -Motion.Tactics.SHOT_HEIGHT)/Motion.Game.ENEMY_HEIGHT[rival/3]
   angle=lerpf(angle,-.23 if wave else -.52,ring)
   bell_hand=bell_hand.lerp(source-(point-wrist).rotated(angle)*unit,ring)
  else:
   angle=lerpf(angle,-.63,ring)
  weapon=pin(wrist,bell_hand,angle)
 if rival==WIDOW and frame>0. and not cast:
  var contact:float=smoothstep(17.,23.,frame)*(1.-smoothstep(32.,43.,frame))
  var reach:float=Motion.Tactics.span(move,rival)/Motion.Game.ENEMY_HEIGHT[rival/3]
  weapon.origin.x+=(reach-(weapon*point).x)*contact
 if rival==Motion.Tactics.JAILER:
  weapon=jailer_maul(body,move,brace,action,follow,m.gait,m.weight,close_guard)
  if m.swivel.yaw>0.:
   var transfer:float=m.swivel.yaw
   var hold:Vector2=(weapon*wrist).lerp(Vector2(0.,-.73),transfer)
   var upright:float=-PI*.5-(point-wrist).angle()
   weapon=pin(wrist,hold,lerp_angle(weapon.get_rotation(),upright,transfer))
 if rival==27: weapon=raider_knife(body,m,brace,action,follow,swing,lag)
 if acolyte!=null:
  weapon=acolyte.censer(self,body,m)
 if rival==32:
  var target:=Vector2(Motion.Tactics.BOW_START,-Motion.Tactics.BOW_HEIGHT)/Motion.Game.ENEMY_HEIGHT[10]
  var lock:float=smoothstep(6.,19.,frame)*(1.-smoothstep(23.,29.,frame)) if move==Move.BOLT else 0.
  var level:=pin(point,target,.0)
  weapon=weapon.interpolate_with(level,lock)
  if Motion.Tactics.projectile(move):
   # El tirador baja el hombro al encarar la culata.
   var rest_shift:=Vector2(-.024,.019)*lock
   body.origin+=rest_shift
   head.origin+=rest_shift
   eye+=rest_shift
   crown+=rest_shift
  elif frame>0.:
   var contact:float=smoothstep(17.,23.,frame)*(1.-smoothstep(32.,42.,frame))
   var reach:float=Motion.Tactics.span(move,rival)/Motion.Game.ENEMY_HEIGHT[10]
   weapon.origin.x+=(reach-(weapon*point).x)*contact
 # Mantener el extremo más bajo del arma sobre la losa.
 var bottom:float=-INF
 if rival==Motion.Tactics.JAILER:
  # Extremos reales de las púas, sin el margen transparente del atlas.
  var front:=Vector2(-INF,0.)
  for spike:Vector2 in MACE_SPIKES:
   var edge:Vector2=weapon*(wrist+(spike-wrist)*MACE_SCALE)
   bottom=maxf(bottom,edge.y)
   if edge.x>front.x: front=edge
  # El hierro roza la silueta sólo al conectar. Recoger los dos puños juntos.
  if is_finite(room):
   var touch:float=smoothstep(.91,1.,action)*(1.-smoothstep(.48,1.,follow))
   var space:float=room-lerpf(.32,Motion.Tactics.contact_margin(rival,move),touch)
   space=minf(space,Motion.Tactics.span(move,rival))
   var pull:float=maxf(0.,front.x-space/Motion.Game.ENEMY_HEIGHT[rival/3])
   weapon.origin.x-=pull
   m.live.maul_contact=front-Vector2(pull,maxf(0.,bottom))
 else:
  for i:int in range(weapon_start,far_start): bottom=maxf(bottom,(weapon*src[i]).y)
 weapon.origin.y-=maxf(0.,bottom-(0. if rival==Motion.Tactics.JAILER else .012))
 if roll_tuck>0.:
  # Elevar el asta en las dos verticales antes de resolver los codos.
  var bottom_pick:float=-INF
  for i:int in range(weapon_start,pick_glove):
   bottom_pick=maxf(bottom_pick,(spin*(weapon*src[i])).y)
  weapon.origin+=spin.basis_xform_inv(Vector2.UP*maxf(0.,bottom_pick+.025))
 var guide:Transform2D=weapon
 if rival==Motion.Tactics.GRAVEDIGGER:
  var slide:float=.36 if move==Move.SLAM else .21 if move==Move.CUT else .29
  var close:float=smoothstep(16.,24.,frame)*(1.-smoothstep(29.,44.,frame))
  var spacing:float=lerpf(.15,slide,close)
  # Ambas palmas se deslizan sobre la recta del asta.
  var grip_axis:=Vector2(415,-347)
  guide.origin+=weapon.basis_xform(Vector2(0,-6)-grip_axis*(spacing*.68))
 hand=guide*wrist
 tip=weapon*point
 var wrist_delta:Vector2=hand-shoulder
 var elbow_delta:=wrist_delta*.49+Vector2(-.017*brace,.024*action+.011*lag)
 var guard_angle:=style.z*(-.56*lag+.55*action-.41*brace)+.035*m.vital.y
 if rival==WIDOW:
  guard_angle+=.105*lag+.16*brace-.22*action+.076*follow-.23*m.swivel.transfer
 if rival==27:
  guard_angle=.24*lag+.26*brace-.39*action+.16*follow+.034*m.vital.y
 var free:=pin(back_elbow,body*back_elbow+Vector2(.024*swing-.024*action,-.01*lag),lean+guard_angle)
 var guard_delta:Vector2=free*back_elbow-body*back_elbow
 var palm_delta:Vector2=weapon*free_wrist-body*free_wrist if two_grips else free*free_wrist-body*free_wrist
 if rival==12: palm_delta+=Vector2(.085*action,-.108*brace+.061*action)
 if rival==Motion.Tactics.GHOUL:
  palm_delta=Vector2.ZERO
  guard_delta=Vector2.ZERO
 var trigger:Transform2D=weapon
 if rival==Motion.Tactics.GRAVEDIGGER:
  var hold:float=1.-smoothstep(3.,16.,frame)+smoothstep(32.,47.,frame)
  trigger.origin+=weapon.basis_xform(Vector2(0,-9)+Vector2(415,-347)*(.15*hold))
  palm_delta=trigger*free_wrist-body*free_wrist
 if rival==32 and move==Move.BOLT and frame>31. and frame<45.:
  trigger=reload_hand(body,weapon,frame)
 if not sleeves.is_empty():
  elbow_delta=sleeve(0,body,guide)
  if two_grips: guard_delta=sleeve(1,body,trigger,frame if rival==32 and move==Move.BOLT else 0.)
 var shin:=Transform2D.IDENTITY
 var foot:=Transform2D.IDENTITY
 var tucked:=Vector2(-.031*m.wing_lag-.092*action,.037*m.wing+.075*brace)
 if rival==5:
  # Corvejón y dedos siguen a la pelvis con retraso.
  var knee:=Vector2(287,414)
  shin=pin(knee,body*knee,lean+.19*lag-.32*brace+.38*action-.15*follow)
  var ankle:=Vector2(177,464)
  foot=pin(ankle,shin*ankle,shin.get_rotation()+.24*(lag-swing)-.28*brace+.19*action)
 if s!=null:
  for side:int in range(2): place_leg(side,s.boots[side],m,body)
 var cloth:float=style.w*(.018*sin(m.seconds*3.1)+.022*lag-.039*action+.013*brace)
 if rival==WIDOW:
  cloth+=.026*m.weight*cos(m.gait-1.95)+.029*follow-.038*m.swivel.transfer
 if acolyte!=null:
  cloth+=.021*m.weight*cos(m.gait-1.72)+.026*acolyte.coil-.032*acolyte.drive+.019*acolyte.trail
 if rival==Motion.Tactics.JAILER:
  cloth+=.036*follow-.017*m.stroke.z
  cloth-=m.weight*(.071+.018*sin(m.gait-1.22))
 if porter!=null: cloth=porter.sway
 var first:int=0
 if rival==Motion.Tactics.GHOUL:
  var socket:Vector2=Atlas.SHOULDERS[rival][0]
  var upper:=Base.bone(socket,elbow,body*socket,body*elbow+elbow_delta,unit)
  for i:int in range(shoulder_start,tail_start): vertices[i]=upper*src[i]
 if rival==Motion.Tactics.CROSSBOW:
  for i:int in range(4): vertices[i]=body*src[i]
  var upper_arm:=Base.bone(Vector2(405,240),elbow,body*Vector2(385,184),body*elbow+elbow_delta,unit)
  for i:int in range(4,10): vertices[i]=upper_arm*src[i]
  var rear_arm:=Base.bone(Vector2(278,188),back_elbow,body*Vector2(282,178),body*back_elbow+guard_delta,unit)
  for i:int in range(10,15): vertices[i]=rear_arm*src[i]
  first=15
 if rival==WIDOW:
  # El codo baja al recoger el asa. El guante acompaña la anilla sin
  # transmitir al torso la rotación de la campana.
  var anchor:=Vector2(427,201)
  var joint:Vector2=body*elbow+wrist_delta*.52+Vector2(-.008,.022*brace)
  var upper:=Base.bone(anchor,elbow,body*anchor,joint,unit)
  var lower:=Base.bone(elbow,wrist,joint,hand,unit)
  for i:int in range(widow_arm_start,widow_arm_end):
   var v:Vector2=src[i]
   var arm_at:Vector2=(upper*v).lerp(lower*v,smoothstep(436.,464.,v.x))
   vertices[i]=arm_at.lerp(body*v+wrist_delta,smoothstep(493.,529.,v.x))
 if acolyte!=null:
  acolyte.articulate(self,m,body,head,hand,thighs,shins,boots)
  first=acolyte.ends[-1]
 for i:int in range(first,body_end):
  if rival==WIDOW and i>=widow_arm_start and i<widow_arm_end: continue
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
  if h.y>0.:
   var lower:Vector2=(shin*p).lerp(foot*p,smoothstep(435.,505.,p.y)) if rival==5 else (p-base)*unit+tucked
   at=at.lerp(lower,h.y)
  if h.z>0.:
   if rival==WIDOW:
    if p.y>390.:
     at+=Vector2(.44*cloth,-.024*m.weight)*h.z
     at.y=minf(at.y,-.008)
    else:
     at+=Vector2(.42*cloth,.64*cloth+.008*m.vital.y)*h.z
   else: at+=Vector2(cloth,.52*cloth+.008*m.vital.y)*h.z
  if two_grips:
   at=at.lerp(body*p+elbow_delta,h.x)
  elif w.x>0.:
   if sleeves.is_empty(): at=at.lerp(body*p+elbow_delta.lerp(wrist_delta,w.y),w.x)
   else: at=at.lerp(body*p+elbow_delta,w.x*(1.-w.y))
  if w.z>0.:
   if two_grips: at=at.lerp(body*p+guard_delta,w.z*(1.-w.w))
   else: at=at.lerp(body*p+guard_delta.lerp(palm_delta,w.w),w.z)
  if rival==Motion.Tactics.JAILER and p.y>1030.:
   at.y=minf(at.y,-.006)
  if roll_tuck>0. and p.y>hip.y and leg.w<.9:
   at=at.lerp(waist+(at-waist)*.52,roll_tuck*smoothstep(hip.y,490.,p.y))
  vertices[i]=at
 if porter!=null:
  weapon=porter.weapon(self,body,elbow)
  hand=weapon*wrist
  tip=weapon*point
 if rival==27:
  # La onda viaja desde la pelvis. La punta queda libre de la zancada.
  var root:=Vector2(787,1056)
  var anchor:Vector2=body*root
  var wave:float=m.seconds*2.7
  for i:int in range(tail_start,claw_start):
   var p:Vector2=src[i]
   var phase:float=clampf((root.x-p.x)/197.,0.,1.)
   var trail:float=lerpf(.025*sin(wave-2.6*phase),.042*sin(m.gait-.64-2.6*phase),m.weight)
   trail+=.045*brace-.09*action+.12*follow-.05*m.pivot
   var at:Vector2=(body*p).lerp(anchor+(p-root)*unit,smoothstep(.03,.52,phase))
   at.y=minf(-.014,at.y+phase*trail)
   vertices[i]=at
 if porter!=null:
  porter.free_arm(self,body,back_elbow,free_wrist,.15*brace-.17*action+.076*lag,weapon_start)
 elif rival==Motion.Tactics.JAILER:
  jailer_arms(body,weapon,brace,action)
 elif rival==Motion.Tactics.GRAVEDIGGER:
  var cape:int=mantle_start
  for i:int in range(claw_start,cape):
   var p:Vector2=src[i]
   var side:int=0 if p.x<hip.x else 1
   vertices[i]=(body*p).lerp(thighs[side]*p,.52*smoothstep(310.,510.,p.y))
   if roll_tuck>0. and p.y>hip.y:
    var fold_at:=waist+Vector2((p.x-hip.x)*.65,(p.y-hip.y)*.45)*unit
    vertices[i]=vertices[i].lerp(fold_at,roll_tuck)
  # La nuca gira con la cabeza y la base queda cosida bajo el cuello.
  for i:int in range(cape,collar_start):
   var neck_pt:Vector2=src[i]
   vertices[i]=(head*neck_pt).lerp(body*neck_pt,smoothstep(176.,235.,neck_pt.y))
  for i:int in range(collar_start,elbow_seam): vertices[i]=body*src[i]
  for i:int in range(elbow_seam,weapon_start): vertices[i]=head*src[i]
 elif rival==Motion.Tactics.GHOUL:
  var socket:=Vector2(846,207)
  var upper_bone:=pin(socket,body*socket,lean+.08*action-.06*brace)
  var broken_bones:=pin(back_elbow,upper_bone*back_elbow,lean+.21*action-.11*brace-.16*lag)
  for i:int in range(claw_start,elbow_seam): vertices[i]=upper_bone*src[i]
  for i:int in range(elbow_seam,weapon_start): vertices[i]=broken_bones*src[i]
 elif claw_start<weapon_start:
  var fold:float=(.19*brace-.17*action+.076*lag) if rival==12 else (-.18*brace+.24*action-.09*lag)
  if rival==27: fold*=.51
  var palm:=pin(free_wrist,body*free_wrist+palm_delta,lean+guard_angle)
  var knuckle:=free_wrist+Vector2(10,55)
  var talons:=pin(knuckle,palm*knuckle,palm.get_rotation()+fold)
  for i:int in range(claw_start,weapon_start):
   var p:Vector2=src[i]
   vertices[i]=(palm*p).lerp(talons*p,smoothstep(0.,63.,p.y-knuckle.y))
 var handle_end:int=porter.bell_start if porter!=null else (weapon_start if rival==5 else far_start)
 if rival==Motion.Tactics.JAILER:
  for i:int in range(mace.size()): vertices[weapon_start+i]=weapon*mace[i]
 else:
  var rigid_end:int=pick_glove if rival==Motion.Tactics.GRAVEDIGGER else handle_end
  for i:int in range(weapon_start,rigid_end): vertices[i]=weapon*src[i]
  if rival==Motion.Tactics.GRAVEDIGGER:
   for i:int in range(pick_glove,rear_glove): vertices[i]=guide*src[i]
   for i:int in range(rear_glove,handle_end): vertices[i]=trigger*src[i]
 if porter!=null:
  for i:int in range(porter.bell_start,far_start): vertices[i]=weapon*Porter.enlarged(src[i])
 if rival==5:
  wings(body,head,m,brace,action,follow)
  bat_arm(body,m,false)
  bat_arm(body,m,true)
  for i:int in range(jaw_start,arm_start):
   var p:Vector2=src[i]
   vertices[i]=(head*p).lerp(jaw*p,smoothstep(307.,338.,p.y))
 if rival==32:
  # Las plumas giran con el asta hasta quedar bajo los dedos en la guía.
  var feather:Transform2D=body
  if move==Move.BOLT and frame>35. and frame<42.:
   var angle:=carried_bolt.get_rotation()-1.24
   feather=pin(Vector2(289,86),carried_bolt*Vector2(435,202),angle)
   feather=feather.scaled_local(Vector2.ONE*(1.-smoothstep(41.,42.,frame)))
   feather.origin=carried_bolt*Vector2(435,202)-feather.basis_xform(Vector2(289,86))
  elif move==Move.BOLT and frame>=42.:
   feather.origin+=body.basis_xform(Vector2(-12,2)*(1.-smoothstep(42.,46.,frame)))
  for i:int in range(feather_start,trigger_start): vertices[i]=feather*src[i]
  for i:int in range(trigger_start,far_start): vertices[i]=trigger*src[i]
 if m.pivot>0. and rival!=WIDOW:
  var turn:float=1.-.39*m.pivot
  for i:int in range(vertices.size()): vertices[i].x*=turn
  tip.x*=turn
  eye.x*=turn
  crown.x*=turn
  hand.x*=turn
 if rival==32:
  bow=weapon.scaled(Vector2(1.-.39*m.pivot,1.))
  if bolt_visible or frame<=31.: carried_bolt=bow
  else: carried_bolt=carried_bolt.scaled(Vector2(1.-.39*m.pivot,1.))
  if frame<=31. or bolt_visible: extracted=0.
  bolt_center=bow*Vector2(410+137*drawstring,206)
 if rival==Motion.Tactics.GRAVEDIGGER:
  pick_pose=weapon.scaled(Vector2(1.-.39*m.pivot,1.))
  if phase_roll>0.:
   for i:int in range(vertices.size()):
    vertices[i]=spin*vertices[i]
   pick_pose=spin*pick_pose
   tip=spin*tip
   eye=spin*eye
   crown=spin*crown
   hand=spin*hand
  pick_flash=smoothstep(Motion.CONTACT-3.,Motion.CONTACT,frame)*(1.-smoothstep(Motion.CONTACT+2.,37.,frame))
  pick_charge=smoothstep(2.,21.,frame)*(1.-smoothstep(24.,38.,frame))
  pick_phase=fposmod(m.seconds*.72+pick_charge*.36,1.)
 flare=0.
 var intensity:float=m.flare if rival!=32 else smoothstep(13.,19.,frame)*(1.-smoothstep(21.,23.,frame))
 sweep=clampf(intensity,0.,1.)

const MACE_SPIKES:=[Vector2(510,697),Vector2(546,647),Vector2(606,654),Vector2(633,692),Vector2(621,741),Vector2(588,763),Vector2(522,730)]

func jailer_maul(body:Transform2D,move:int,load:float,hit:float,tail:float,phase:float,pace:float,close_guard:float)->Transform2D:
 var rest:Vector2=body*Vector2(466,862)
 rest+=Vector2(.016*sin(phase-1.21),.013*cos(2.*phase-1.53))*pace
 var high:=Vector2(.211,-1.134)
 var arc:=Vector2(.088,-.056)
 var draw:=Vector2(-.063,.017)
 var end:=Vector2(.55,-.337)
 var up:float=-2.65
 var down:float=.36
 match move:
  Move.CRUSH:
   high=Vector2(.176,-1.144)
   arc=Vector2(.069,-.09)
   draw=Vector2(-.046,.026)
   up=-2.83
   end=Vector2(.54,-.305)
   down=.27
  Move.LOW:
   high=Vector2(.245,-.774)
   arc=Vector2(.093,-.012)
   draw=Vector2(-.093,-.012)
   up=-1.67
   end=Vector2(.535,-.28)
   down=.2
  Move.SWEEP:
   high=Vector2(.19,-.889)
   arc=Vector2(.105,-.027)
   draw=Vector2(-.078,.064)
   up=-2.03
   end=Vector2(.55,-.535)
   down=.14
  Move.RUSH:
   high=Vector2(.224,-1.035)
   arc=Vector2(.084,-.075)
   draw=Vector2(-.084,.079)
   up=-2.39
   end=Vector2(.58,-.54)
   down=.07
  Move.RISE:
   high=Vector2(.311,-.489)
   arc=Vector2(.117,.095)
   draw=Vector2(-.055,-.035)
   up=.584
   end=Vector2(.51,-.82)
   down=-.64
 # Los puños trazan un arco. La cabeza queda atrás al arrancar y
 # continúa bajando mientras los codos ya empiezan a recoger el mango.
 var swing:float=4.*load*hit
 var guard:float=maxf(0.,1.-load-hit)
 var lift:float=4.*guard*load
 var recovery:float=4.*guard*hit
 var target:=rest+(high-rest)*load+(end-rest)*hit
 var carry:=Vector2(.085,.012)
 if move==Move.RUSH: carry=Vector2(.094,-.014)
 elif move==Move.SWEEP: carry=Vector2(.052,.031)
 elif move==Move.LOW: carry=Vector2(-.025,.042)
 elif move==Move.RISE: carry=Vector2(.028,.052)
 target+=arc*swing+carry*lift
 target+=draw*recovery+Vector2(-.018,-.015 if move==Move.RISE else .032)*tail
 # Tras el contacto, el peso sigue girando mientras los codos se recogen.
 var finish:float=0.
 if move==Move.RUSH: finish=.24
 elif move==Move.SWEEP: finish=.169
 elif move==Move.LOW: finish=.098
 elif move==Move.RISE: finish=-.164
 target+=Vector2(-.046*absf(finish),.19*finish)*tail
 # Guiar el peso hacia el pecho antes de que la cabeza quede horizontal.
 var compact:float=close_guard*(swing+.7*recovery)
 if move==Move.RISE: compact+=close_guard*lift
 target.x-=.21*compact
 if move==Move.RISE:
  target.y+=.076*hit*close_guard
  down+=.104*close_guard
 if move in [Move.LOW,Move.SLAM,Move.CRUSH]: down+=.22*close_guard
 var angle:float=-.96+(up+.96)*load+(down+.96)*hit
 angle-=.39*close_guard*guard
 # El desfase sigue el sentido del golpe, también al recoger el ascendente.
 angle+=.047*pace*guard*sin(phase-1.1)-.115*(up+.96)*lift
 angle+=(down-up)*(-.127*swing+.014*tail)+.136*(down+.96)*recovery+finish*tail
 return pin(wrist,target,angle-(point-wrist).angle())

func jailer_arms(body:Transform2D,weapon:Transform2D,load:float,hit:float)->void:
 var root:=Vector2(226,811)
 # La hombrera cubre el desplazamiento de la articulación al elevar el brazo.
 var shoulder:Vector2=body*Vector2(244,802)+Vector2(.054,-.031)*load+Vector2(.018,.012)*hit
 var fist:Vector2=weapon*(wrist+LOWER_GRIP)
 var joint:=jailer_elbow(shoulder,fist,.259,.257)
 jailer_segment(claw_start,elbow_seam,root,Vector2(143,892),shoulder,joint)
 jailer_segment(elbow_seam,arm_start,Vector2(151,880),free_wrist,joint,fist)
 jailer_cuff(elbow_seam,joint,fist,weapon)
 var rear:Vector2=body*Vector2(341,815)+Vector2(.018,-.015)*load
 var upper:Vector2=weapon*wrist
 var far_joint:=jailer_elbow(rear,upper,.221,.239)
 jailer_segment(arm_start,far_elbow_seam,root,Vector2(143,892),rear,far_joint)
 jailer_segment(far_elbow_seam,shoulder_start,Vector2(355,871),Vector2(438,856),far_joint,upper)
 jailer_cuff(far_elbow_seam,far_joint,upper,weapon)
 # La hombrera desliza sobre el bíceps sin girar tanto como el húmero.
 var pivot:=Vector2(258,786)
 var raise_angle:float=body.y.angle_to(joint-shoulder)
 var center:Vector2=body*pivot+.55*(shoulder-body*Vector2(244,802))
 var plate:=pin(pivot,center,body.get_rotation()+clampf(.62*raise_angle-.28,-1.16,.08))
 for i:int in range(shoulder_start,weapon_start): vertices[i]=plate*src[i]

# La última lámina del brazal acompaña la flexión del guante. El puño
# sigue cerrado sobre el mango y la placa del codo conserva su eje.
func jailer_cuff(first:int,joint:Vector2,fist:Vector2,weapon:Transform2D)->void:
 var bend:float=(fist-joint).angle_to(weapon.x)
 var flex:float=clampf(.42*bend,-.36,.36)
 for i:int in range(first+3,first+5):
  vertices[i]=fist+(vertices[i]-fist).rotated(flex)

# Triángulo hombro-codo-puño con transición suave al límite de extensión.
func jailer_elbow(socket:Vector2,grip:Vector2,arm:float,forearm:float)->Vector2:
 var axis:Vector2=grip-socket
 var length:float=maxf(.001,axis.length())
 var along:float=.5*(length+(arm*arm-forearm*forearm)/length)
 var height_sq:float=arm*arm-along*along
 var bend:float=sqrt(.5*(height_sq+sqrt(height_sq*height_sq+.000002)))
 # En escorzo, guiar el codo hacia abajo aunque la mano cruce el hombro.
 var plane:Vector2=(axis*along-axis.orthogonal()*bend)/length
 # Al recoger el pomo ante la coraza, el codo se ve en escorzo.
 var folded:Vector2=axis*.5+Vector2(-.15,.13)*maxf(0.,1.-length/(arm+forearm))
 return socket+folded.lerp(plane,smoothstep(.03,.24,axis.x))

func jailer_segment(first:int,last:int,a:Vector2,b:Vector2,start:Vector2,end:Vector2)->void:
 # La sección del brazal sigue el escorzo cuando se pliega sobre el codo.
 var width:float=unit*minf(1.,start.distance_to(end)/.104)
 var bone:=Base.bone(a,b,start,end,width)
 for i:int in range(first,last): vertices[i]=bone*src[i]

func raider_knife(body:Transform2D,m:Motion,brace:float,action:float,follow:float,swing:float,lag:float)->Transform2D:
 # Ángulos absolutos de brazo, antebrazo y filo. El codo y el puño
 # son pivotes compartidos, sin reescalar la hoja ni sumar otra embestida.
 var drive:float=m.stroke.z
 var wind:=Vector3(1.59,-.41,-1.03)
 var hit:=Vector3(.51,-.08,-.13)
 var carry:=Vector3(.41,.44,.74)
 match m.hunt_move:
  Move.THRUST:
   wind=Vector3(2.12,-.22,.02)
   hit=Vector3(.32,-.04,0.)
   carry=Vector3(.08,-.06,.04)
  Move.SWEEP:
   wind=Vector3(1.86,.94,.88)
   hit=Vector3(.47,-.18,-.21)
   carry=Vector3(-.14,-.27,-.63)
  Move.POUNCE:
   wind=Vector3(1.93,.11,-.38)
   hit=Vector3(.32,-.17,-.14)
   carry=Vector3(.52,.46,.39)
  Move.LOW,Move.FEINT:
   wind=Vector3(1.73,.47,.03)
   hit=Vector3(.56,.20,.10)
   carry=Vector3(.28,.29,.51)
   if m.hunt_move==Move.FEINT: wind=Vector3(1.44,-.41,-.97)
  Move.RISE:
   wind=Vector3(1.65,.78,.42)
   hit=Vector3(.34,-.31,-.42)
   carry=Vector3(-.25,-.6,-.81)
  Move.SLAM:
   wind=Vector3(.83,-1.08,-1.38)
   hit=Vector3(.65,.12,.19)
   carry=Vector3(.51,.52,.79)
 var rest_pose:=Vector3(1.+.21*swing,-.025+.15*lag,-.495+.117*lag+.029*m.vital.y)
 var pose:Vector3=rest_pose.lerp(wind,brace)
 var shoulder:float=drive
 if m.state==Motion.State.ATTACK and m.frame<Motion.CONTACT:
  shoulder=smoothstep(15.5,22.5,m.frame)
 pose.x=lerpf(pose.x,hit.x,shoulder)
 pose.y=lerpf(pose.y,hit.y,action)
 pose.z=lerpf(pose.z,hit.z,action)
 pose+=carry*follow
 var push:float=.013
 if m.hunt_move==Move.POUNCE: push=.004
 elif m.hunt_move==Move.THRUST: push=-.0006
 elif m.hunt_move==Move.SWEEP: push=.0207
 elif m.hunt_move==Move.SLAM: push=-.014
 elif m.hunt_move==Move.RISE: push=.032
 elif m.hunt_move in [Move.LOW,Move.FEINT]: push=.025
 var root:Vector2=body*RAIDER_SHOULDER+Vector2(push*drive,-.018*brace)
 if m.swivel.yaw>0.:
  var fold:float=m.swivel.yaw
  pose=pose.lerp(Vector3(2.39,1.03,1.57),fold)
 var arm:=pin(RAIDER_SHOULDER,root,pose.x-(elbow-RAIDER_SHOULDER).angle())
 var fore:=pin(elbow,arm*elbow,pose.y-(wrist-elbow).angle())
 var blade:=pin(wrist,fore*wrist,pose.z-(point-wrist).angle())
 var seam:int=tail_start-RAIDER_FOREARM.size()/2
 for i:int in range(body_end,seam): vertices[i]=arm*src[i]
 for i:int in range(seam,tail_start):
  var p:Vector2=src[i]
  vertices[i]=(fore*p).lerp(blade*p,smoothstep(1043.,1080.,p.x))
 return blade

func bat_limb(ink:Color)->void:
 piece(polygon(BAT_UPPER),ink)
 piece(polygon(BAT_FORE),ink)
 piece(polygon([502,377,510,364,622,350,622,479,511,468,513,399]),ink)

func bat_arm(body:Transform2D,m:Motion,near:bool)->void:
 var active:bool=near==m.bat_near
 var physical:bool=not Motion.Tactics.ranged(m.hunt_move)
 var load_up:float=m.stroke.x if physical else 0.
 var strike:float=m.stroke.y if physical else 0.
 var drive:float=m.stroke.z if physical else 0.
 var trail:float=m.stroke.w if physical else 0.
 # Al abrir el codo la muñeca sigue armada hasta que el pecho termina de girar.
 var cock:float=maxf(0.,drive-strike)
 var rising:bool=m.hunt_move==Move.RISE
 var low:bool=m.hunt_move==Move.LOW
 var sweep_dir:float=-1. if rising else 1.
 var joint_root:Vector2=body*(BAT_SOCKET if near else Vector2(394,308))
 var socket:Vector2=joint_root
 var upper_angle:float=body.get_rotation()+(2.53 if near else 1.53)+.11*m.wing
 var fore_angle:float=(.66 if near else .03)+.14*m.wing_lag
 var palm_angle:float=(1.03 if near else .12)+.13*m.wing_lag
 if active:
  # Primero rota la escápula. El codo se despliega antes de que barran las uñas.
  socket.x+=((.064 if near else -.026)+(.025 if rising else 0.))*drive-.036*load_up
  upper_angle=lerpf(upper_angle+.36*load_up,.63 if not rising else .32,drive)+.22*sweep_dir*trail
  fore_angle=lerpf(fore_angle-.65*sweep_dir*load_up,-.22*sweep_dir if not low else .05,strike)
  fore_angle+=sweep_dir*((.27 if low else .46)*trail-(.22 if rising else 1.15)*cock)
  palm_angle=lerpf(palm_angle-.73*sweep_dir*load_up,-.60*sweep_dir,strike)
  palm_angle+=sweep_dir*(.82*trail-(.14 if rising else 1.30)*cock)
 else:
  upper_angle+=.22*drive
  fore_angle+=.26*drive
  palm_angle+=.28*drive
 if m.swivel.yaw>0.:
  var fold:float=m.swivel.yaw
  # Replegar las dos garras bajo el pecho sin desanclar la escápula.
  socket=socket.lerp(joint_root,fold)
  upper_angle=lerp_angle(upper_angle,1.81 if near else -.46,fold)
  fore_angle=lerp_angle(fore_angle,.234 if near else 2.06,fold)
  palm_angle=lerp_angle(palm_angle,PI*.5-(point-wrist).angle(),fold)
 var upper:=pin(BAT_SOCKET,socket,upper_angle-(back_elbow-BAT_SOCKET).angle())
 var fore:=pin(back_elbow,upper*back_elbow,fore_angle-(BAT_PALM-back_elbow).angle())
 var palm:=pin(wrist,fore*BAT_PALM,palm_angle)
 # En vuelo rasante, recoger antebrazo y garra juntos antes de rozar la losa.
 if active and rising and (palm*point).y>m.clearance:
  var hinge:Vector2=upper*back_elbow
  var ray:Vector2=palm*point-hinge
  var turn:float=asin(clampf((m.clearance-hinge.y)/maxf(ray.length(),.001),-1.,1.))-ray.angle()
  var lift:=Transform2D(turn,hinge-hinge.rotated(turn))
  fore=lift*fore
  palm=lift*palm
 var start:int=arm_start if near else weapon_start
 var joint:int=start+BAT_UPPER.size()/2
 var fingers:int=joint+BAT_FORE.size()/2
 for i:int in range(start,joint): vertices[i]=upper*src[i]
 for i:int in range(joint,fingers): vertices[i]=fore*src[i]
 for i:int in range(fingers,shoulder_start if near else far_start): vertices[i]=palm*src[i]
 if near:
  for i:int in range(shoulder_start,src.size()): vertices[i]=socket+body.basis_xform(src[i]-BAT_SOCKET)
 if active:
  hand=palm*wrist
  tip=palm*point

# Las celdas del hombro permiten plegar el ala sin arrastrar la oreja.
func wing_mesh(outline:PackedVector2Array,ink:Color,divisions:int=8)->void:
 var bounds:=Rect2(outline[0],Vector2.ZERO)
 for v:Vector2 in outline: bounds=bounds.expand(v)
 var step:Vector2=bounds.size/float(divisions)
 for row:int in range(divisions):
  for col:int in range(divisions):
   var a:Vector2=bounds.position+Vector2(col,row)*step
   var cell:=PackedVector2Array([a,a+Vector2(step.x,0),a+step,a+Vector2(0,step.y)])
   for poly:PackedVector2Array in Geometry2D.intersect_polygons(cell,outline):
    piece(poly,ink)

func wings(body:Transform2D,head:Transform2D,m:Motion,brace:float,action:float,follow:float)->void:
 # Húmero, carpo y radios de la membrana. La punta remata la batida
 # después del carpo, mientras el ala del fondo queda en escorzo.
 for side:int in range(2):
  var far:bool=side==0
  var root:=Vector2(434,174) if far else Vector2(343,235)
  var joint:=Vector2(514,127) if far else Vector2(327,110)
  var sweep_back:float=.61 if m.hunt_move==Move.DIVE else .34
  if m.hunt_move==Move.RISE: sweep_back=-.31
  var push:float=action if Motion.Tactics.ranged(m.hunt_move) else m.stroke.z
  var fold:float=-.34*brace+sweep_back*push-.20*follow
  var beat:float=m.wing*.57+m.wing_lag*.08
  var bend:float=.36*(m.wing-m.wing_lag)
  if far:
   beat*=.59
   fold*=.52
   bend*=.5
  var sign_wing:float=1. if far else -1.
  var arm:=pin(root,body*root,body.get_rotation()+sign_wing*(beat+fold))
  var fan:=pin(joint,arm*joint,arm.get_rotation()+bend-.13*fold)
  for i:int in range(far_start if far else near_start,near_start if far else jaw_start):
   var p:Vector2=src[i]
   var at:Vector2=(arm*p).lerp(fan*p,smoothstep(40.,245.,joint.x-p.x))
   var blend:float=smoothstep(42.,135.,p.distance_to(root))
   var anchor:Vector2=body*p
   if far:
    anchor=anchor.lerp(head*p,smoothstep(380.,450.,p.x))
    blend=1.-smoothstep(95.,167.,p.y)
   vertices[i]=anchor.lerp(at,blend)

var veil_phase:float=1.

func palette(tint:Color,shadow:=false)->PackedColorArray:
 if rival==Motion.Tactics.GRAVEDIGGER and not shadow and pick_flash>0.:
  super(tint,false)
  for i:int in range(pick_steel,pick_glove):
   colors[i]=tint*masks[i].lerp(Color(.78,2.85,2.46),pick_flash)
  return colors
 if shadow or rival!=WIDOW or veil_phase>=1.: return super(tint,shadow)
 # El borde de luz sube desde los pies y baja al materializarse.
 var front:float=lerpf(1.24,-.24,smoothstep(.0,.91,absf(veil_phase)))
 for i:int in range(vertices.size()):
  var d:float=-vertices[i].y-front+.055*sin(vertices[i].x*12.+veil_phase*8.)
  var light:float=1.-smoothstep(.0,.22,absf(d))
  var color:Color=(tint*masks[i]).lerp(Color(1.45,2.4,2.55),light)
  color.a=tint.a*masks[i].a*smoothstep(-.075,.075,d)
  colors[i]=color
 return colors

func draw(canvas:Node2D,tint:Color,shadow:=false)->void:
 super(canvas,tint,shadow)
 if shadow: return
 if rival==Motion.Tactics.GRAVEDIGGER:
  var power:float=tint.a*(.49+.15*cos(TAU*pick_phase)+.46*pick_charge)
  var socket:Vector2=pick_pose*Vector2(573,98)
  var heel:Vector2=pick_pose*Vector2(615,31)
  var edge:Vector2=pick_pose*Vector2(701,133)
  var light:=Color(.27,.94,.78,power)
  for i:int in 13:
   pick_arc[i]=socket.bezier_interpolate(heel,edge,tip,float(i)/12.)
  if pick_flash>.01:
   canvas.draw_polyline(pick_arc,Color(.12,.95,.72,.14*tint.a*pick_flash),.093*pick_flash,true)
   canvas.draw_polyline(pick_arc,Color(.18,1.,.82,.24*tint.a*pick_flash),.049*pick_flash,true)
  for i:int in 12:
   var t:float=float(i)/12.
   var flash:float=pow(.5+.5*cos(TAU*(t-pick_phase)),5.)
   light.a=lerpf(power*(.23+.72*flash),tint.a,pick_flash)
   canvas.draw_line(pick_arc[i],pick_arc[i+1],light,.004+.003*flash+.006*pick_flash,true)
  canvas.draw_circle(socket,.013,Color(.39,1.,.86,power))
  for layer:int in range(8,0,-1):
   canvas.draw_circle(tip,.007*layer,Color(.27,.94,.78,.075*power))
  if pick_flash>.01:
   var glow:=Color(.67,1.,.92,tint.a*pick_flash)
   var ray:Vector2=(tip-edge).normalized()*.085*pick_flash
   canvas.draw_line(tip-ray,tip+ray,glow,.005,true)
   ray=ray.orthogonal()*.57
   canvas.draw_line(tip-ray,tip+ray,glow,.004,true)
  canvas.draw_circle(tip,.009+.011*pick_flash,Color(.86,1.,.97,minf(tint.a,power+pick_flash)))
 if sweep>.01 and porter==null and rival!=Motion.Tactics.GRAVEDIGGER:
  canvas.draw_circle(tip,.012*sweep,Color(.94,.77,.57,tint.a*.77*sweep))
 if rival==Motion.Tactics.GHOUL and hunger>.01:
  var ruby:=Color(.93,.09,.13,tint.a*hunger)
  canvas.draw_line(heart_shard+Vector2(-.011,.016),heart_shard+Vector2(.009,-.014),ruby,.009,true)
  canvas.draw_circle(eye,.006,Color(1.,.72,.52,tint.a*hunger))
  if hunger>.5:
   canvas.draw_circle(heart_shard,.005,Color(1.,.77,.57,tint.a*(2.*hunger-1.)))
 if rival!=32: return
 var string:=Color(.67,.57,.45,tint.a)
 canvas.draw_line(bow*Vector2(520,143),bolt_center,string,.005)
 canvas.draw_line(bow*Vector2(516,286),bolt_center,string,.005)
 if bolt_visible or extracted>0.:
  var shaft:Transform2D=carried_bolt
  if not bolt_visible and extracted<1.:
   canvas.draw_line(shaft*Vector2(412,201),shaft*Vector2(435+161*extracted,204),Color(.74,.67,.53,tint.a),.007)
   return
  canvas.draw_line(shaft*Vector2(412,201),shaft*Vector2(596,204),Color(.74,.67,.53,tint.a),.007)
  canvas.draw_line(shaft*Vector2(593,205),shaft*Vector2(606,206),Color(.61,.49,.35,tint.a),.007)
  canvas.draw_line(shaft*Vector2(603,202),shaft*point,Color(.78,.74,.66,tint.a),.005)
  canvas.draw_line(shaft*Vector2(603,211),shaft*point,Color(.38,.34,.31,tint.a),.006)
  canvas.draw_line(shaft*Vector2(604,206),shaft*point,Color(.53,.49,.44,tint.a),.007)

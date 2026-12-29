extends RefCounted

# Stable IDs are used in saves. Map positions are on the 1100 x 740 relief.
# Name, position, width, natural climate, ground, foliage, encounters, waystones.
const PRACTICE_ONLY:bool=true
const LAND := [
 ["Refugio",Vector2(487,370),108,0,1,-1,[],"Hoguera del refugio"],
 ["Valle de las campanas",Vector2(494,301),324,2,0,0,[24,0,26,4,25],"Acueducto|Prado del vigía|Puente del alba"],
 ["Bosque de Linde",Vector2(318,307),408,2,0,0,[4,2,27,5,34],"Túmulo verde|Coto de lobos|Roble partido"],
 ["Camposanto de Véspera",Vector2(311,204),291,1,1,1,[1,30,31,7,9],"Sepultura común|Fosa de los santos|Colina de las viudas"],
 ["Abadía sin techo",Vector2(454,230),342,2,1,0,[6,29,32,35,17],"Coro|Claustro roto|Atrio del sol"],
 ["Villa del molino",Vector2(384,345),178,2,1,0,[],"Soto|Plaza del grano|Molino alto"],
 ["Ciudad de Nácar",Vector2(741,262),264,2,1,0,[],"Arco de poniente|Plaza real|Torre del reloj"],
 ["Arboleda de los ecos",Vector2(133,147),438,7,0,4,[34,41,43,14,44],"Pozo de luz|Hayedo azul|Jardín espectral"],
 ["Marismas de índigo",Vector2(140,300),357,1,0,1,[8,31,40,41,5],"Sauce negro|Junquera|Isla del ahogado"],
 ["Paso del vendaval",Vector2(617,153),465,3,1,2,[32,16,10,42,15],"Portillo|Senda de cabras|Aguja sur"],
 ["Pinar de escarcha",Vector2(377,129),420,4,2,2,[4,12,16,14,46],"Primer alud|Ladera del ciervo|Ermita helada"],
 ["Garganta de cristal",Vector2(522,65),384,6,2,2,[12,13,17,49,48],"Lengua glaciar|Lago quebrado|Fin del norte"],
 ["Aldea del alud",Vector2(503,158),159,4,2,2,[],"Cabañas|Horno comunal|Granero"],
 ["Dunas de azafrán",Vector2(507,505),510,3,3,5,[27,30,13,43,33],"Caravana|Mar de huesos|Duna del ocaso"],
 ["Cañón de los hornos",Vector2(928,588),417,5,3,1,[33,36,42,10,48],"Mina vieja|Cantera roja|Cornisa"],
 ["Bazar de la luna",Vector2(648,574),228,2,3,5,[],"Zoco|Fuentes|Palmeral"],
 ["Templo del mediodía",Vector2(744,488),360,7,3,5,[35,17,47,18,51],"Obeliscos|Reloj solar|Altar de oro"],
 ["Costa del faro",Vector2(132,463),375,3,1,1,[25,37,32,39,38],"Cabo de la sal|Desfiladero|Faro viejo"],
 ["Puerto de las velas",Vector2(309,518),204,1,1,-1,[],"Astillero|Lonja|Rompeolas"],
 ["Bahía de los pecios",Vector2(186,599),429,1,1,1,[37,38,40,11,39],"Dique hundido|Cementerio naval|Bajío"],
 ["Reino de la marea",Vector2(66,555),390,7,1,4,[39,40,19,38,20],"Arena negra|Foro sumergido|Trono de coral"],
 ["Santuario de arces",Vector2(840,348),456,2,0,3,[45,46,16,43,47],"Camino carmesí|Mil peldaños|Campana de jade"],
 ["Ciudad del ibis",Vector2(971,337),246,2,1,3,[],"Canal|Patio de seda|Torre de lacre"],
 ["Caldera del ocaso",Vector2(980,187),462,5,1,1,[36,48,50,22,52],"Río de escoria|Escala de hierro|Boca del volcán"],
 ["Ciudadela del eclipse",Vector2(1013,87),495,5,1,1,[15,19,21,23,51],"Muralla|Desfile de ceniza|Torre sin sol"]
]
# Entrance -> shortcut, three distinct chambers, warden, retinue, relief pin.
const VAULTS := [
 ["Cripta del diezmo",3,1,[24,30,24],55,[1,25,30,7],Vector2(389,225),"Osarios|Pozo de cal|Patriarca"],
 ["Raíces del patíbulo",2,7,[31,25,31],44,[2,34,41,14],Vector2(228,234),"Corteza|Savia|Horca"],
 ["Archivo de las ánimas",4,6,[29,24,27],20,[6,29,35,18],Vector2(604,240),"Índice|Nichos|Púlpito"],
 ["Caverna de las agujas",10,11,[25,31,25],49,[5,12,13,16],Vector2(359,57),"Geodas|Grieta|Corona"],
 ["Cárcel de la cumbre",9,24,[30,26,30],50,[28,32,15,17],Vector2(740,115),"Rejas|Fuegos|Jaula"],
 ["Tumba del sol",13,16,[24,29,27],51,[30,10,35,47],Vector2(615,640),"Vestíbulo|Oráculo|Cenit"],
 ["Fragua de los gigantes",14,23,[26,30,26],22,[36,42,48,52],Vector2(1016,518),"Yunque|Cadenas|Crisol"],
 ["Bodega de los náufragos",19,18,[30,24,25],53,[37,38,40,39],Vector2(294,633),"Celdas|Lastre|Linterna"],
 ["Gruta de los ahogados",8,20,[31,25,24],19,[8,31,40,39],Vector2(67,384),"Juncos|Lago|Capilla"],
 ["Pagoda de las máscaras",21,22,[29,27,29],47,[45,46,34,16],Vector2(865,423),"Espejos|Jardín|Péndulo"],
 ["Basílica invertida",24,21,[27,30,27],23,[18,20,48,51],Vector2(898,133),"Nave|Sacristía|Ábside"],
 ["Mina del bronce",1,13,[25,26,30],10,[0,24,3,26,28],Vector2(569,405),"Socavón|Veta|Laberinto"]
]
const TOWNS:=[5,6,12,15,18,22]
const INNS:=["El trigal","La perla","La lumbre","La media luna","El ancla","La grulla"]
# West to east in playable coordinates. IDs stay stable for existing saves.
const HIGHWAY:=[0,1,2,7,8,17,20,19,18,5,3,10,12,11,9,4,6,13,15,16,14,22,21,23,24]
# Physical order includes every interior. Roads are optional shortcuts.
const TERRAIN:=[0,1,36,54,2,26,44,7,8,33,51,17,20,19,32,50,18,41,5,37,3,25,43,10,28,46,12,39,11,9,29,47,4,27,45,6,38,13,30,48,15,40,16,14,31,49,22,42,21,34,52,23,53,35,24]
const ROADS:=[
 [0,1],[1,2],[1,4],[1,6],[1,5],[2,3],[2,5],[2,7],[3,4],[3,10],[4,9],[4,6],
 [5,17],[5,18],[6,13],[6,21],[7,8],[7,10],[8,17],[9,12],[9,11],[9,21],
 [10,12],[11,12],[13,15],[13,14],[13,18],[14,15],[14,16],[14,22],[15,16],
 [17,18],[17,19],[18,19],[19,20],[21,22],[22,23],[23,24],[17,20],[5,3],[21,23]
]
const FIRST_VAULT:=25
const FIRST_INN:=37
const FIRST_DEPTH:=43
# Optional passages rejoin their dungeon before the guardian's arena.
# Name, distance, panorama, patrol, positions of the two stairways.
const DEPTHS:=[
 ["Fosa del recaudador",144,25,[0,3,7,30],.19,.67],
 ["Vivero de larvas",178,31,[34,43,41,44],.26,.64],
 ["Depósito de códices",132,29,[5,6,35,47],.17,.73],
 ["Lago subterráneo",204,25,[13,12,16,49],.24,.69],
 ["Camino de los grilletes",186,30,[24,28,32,33],.28,.71],
 ["Cámara de perfumes",159,37,[29,35,13,51],.2,.62],
 ["Canal de escoria",202,26,[10,36,48,42],.24,.69],
 ["Santuario de los pilotos",143,27,[37,39,40,38],.16,.65],
 ["Cauce de raíces",182,31,[8,40,41,43],.27,.68],
 ["Sala de las horas",169,29,[45,47,46,16],.21,.66],
 ["Galería de los mártires",213,24,[15,17,18,19],.25,.72],
 ["Pozo de fundición",124,26,[24,3,25,28],.17,.66]
]
const LAST:=FIRST_DEPTH+11

# Relieve de la nueva lámina en la retícula 1100 × 740. Los índices son los
# mismos de las partidas. Hasta importar la ilustración se usa el atlas anterior.
const ECLIPSE_PATH := "res://art/AtlasDelEclipse.png"
const ECLIPSE_PINS: Array[Vector2] = [
 Vector2(330,355), Vector2(322,282), Vector2(150,339), Vector2(235,213), Vector2(529,223),
 Vector2(355,424), Vector2(540,317), Vector2(161,202), Vector2(221,491), Vector2(567,115),
 Vector2(195,125), Vector2(382,89), Vector2(373,215), Vector2(536,580), Vector2(910,543),
 Vector2(636,648), Vector2(721,588), Vector2(122,436), Vector2(231,573), Vector2(188,650),
 Vector2(98,556), Vector2(909,387), Vector2(965,416), Vector2(1026,124), Vector2(907,142),
 # Entradas a las doce mazmorras. Las galerías comparten el punto de su entrada.
 Vector2(264,261), Vector2(120,254), Vector2(468,281), Vector2(243,75), Vector2(695,147),
 Vector2(532,648), Vector2(1018,285), Vector2(318,612), Vector2(62,345), Vector2(857,459),
 Vector2(851,281), Vector2(439,394)
]
static var eclipse: bool = ResourceLoader.exists(ECLIPSE_PATH, "Texture2D")
static var _relief: Array[Array] = []

static func _static_init() -> void:
 if not eclipse: return
 for id: int in FIRST_INN:
  var entry: Array = _region(id).duplicate()
  entry[1] = ECLIPSE_PINS[id]
  _relief.append(entry)

static func parent(id:int)->int:
 if id>=FIRST_DEPTH: return FIRST_VAULT+id-FIRST_DEPTH
 if id>=FIRST_INN: return TOWNS[id-FIRST_INN]
 return id

static func inn(id:int)->bool:
 return id>=FIRST_INN and id<FIRST_DEPTH

static func view(id:int,sector:int)->int:
 if id>=FIRST_DEPTH: return DEPTHS[id-FIRST_DEPTH][2]
 if inn(id): return [28,32,33,34,35,36][id-FIRST_INN]
 if vault(id): return VAULTS[id-FIRST_VAULT][3][sector]
 return maxi(0,id-1)

static func _region(id:int)->Array:
 if id<FIRST_VAULT: return LAND[id]
 var v:Array=VAULTS[id-FIRST_VAULT]
 return [v[0],v[6],234+id%4*21,0,1,-1,v[5],v[7]]

static func zone(id:int)->Array:
 if id<FIRST_INN: return _relief[id] if eclipse else _region(id)
 if id>=FIRST_DEPTH:
  var branch:Array=DEPTHS[id-FIRST_DEPTH]
  return [branch[0],zone(parent(id))[1],branch[1],0,1,-1,branch[3],"Galería inferior"]
 var town:int=TOWNS[id-FIRST_INN]
 return [INNS[id-FIRST_INN],zone(town)[1],28,0,1,-1,[],"Salón"]

static func neighbors(id:int)->Array[int]:
 var result:Array[int]=[]
 for pair:Array in ROADS:
  if id in pair: result.append(pair[1] if pair[0]==id else pair[0])
 for i:int in VAULTS.size():
  var v:Array=VAULTS[i]
  if id==i+FIRST_VAULT: result.assign([v[1],v[2]])
  elif id in [v[1],v[2]]: result.append(i+FIRST_VAULT)
 if id==0: result.append(2)
 elif id==2: result.append(0)
 if id in TOWNS: result.append(FIRST_INN+TOWNS.find(id))
 elif id>=FIRST_INN: result.append(parent(id))
 if vault(id): result.append(FIRST_DEPTH+id-FIRST_VAULT)
 return result

static func vault(id:int)->bool:
 return id>=FIRST_VAULT and id<FIRST_INN

static func seal(from:int,to:int)->int:
 if PRACTICE_ONLY: return 0
 var dungeon:=maxi(from,to)
 if vault(dungeon) and VAULTS[dungeon-FIRST_VAULT][2]==mini(from,to): return dungeon
 return 0

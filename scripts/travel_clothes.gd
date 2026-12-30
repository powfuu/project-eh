extends RefCounted

# The two silhouettes share the half-resolution coordinates of BaseSaten.
# The space between them carries the individual pieces for the animation rig.
const CHEST:=Rect2(554,70,226,356)
const THIGH:=Rect2(568,428,182,318)
const SHIN:=Rect2(770,90,170,366)
const FOOT:=Rect2(782,464,184,124)
const SLEEVE:=Rect2(794,586,144,244)
const GUARD:=Rect2(816,834,110,194)
const SHEETS: Array[Texture2D]=[
 preload("res://art/ViajeAnime0.png"),
 preload("res://art/ViajeAnime1.png"),
 preload("res://art/ViajeAnime2.png"),
 preload("res://art/ViajeAnime3.png")
]

static func sheet(i:int)->Texture2D:
 return SHEETS[i]

# Centro del cuello, borde superior y línea de las suelas en cada vista MFU.
const FRONT:=[Vector3(399,77,1210),Vector3(388,68,1223),Vector3(415,101,1210),Vector3(410,64,1210)]
const SIDE:=[Vector3(866,78,1207),Vector3(865,69,1221),Vector3(862,100,1208),Vector3(861,67,1206)]
# Semiancho interior, profundidad central y caída del borde delantero.
const RIMS:=[Vector3(43,24,12),Vector3(34,28,15),Vector3(40,28,18),Vector3(37,21,11)]
const FITTED:Array[Texture2D]=[
 preload("res://art/MFU/Viaje0.png"),
 preload("res://art/MFU/Viaje1.png"),
 preload("res://art/MFU/Viaje2.png"),
 preload("res://art/MFU/Viaje3.png")
]

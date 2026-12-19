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

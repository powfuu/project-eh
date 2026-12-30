extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const OracleSkin=preload("res://scripts/oracle_skin.gd")
const T=Game.Tactics

func _init()->void:
 var game:=Game.new()
 game.test_mode=true
 game.tile=0
 game.add_creature(T.ORACLE,0,-13.,Vector2(-24.,-2.))
 var foe:Dictionary=game.foes[0]
 foe.arrival=0.
 var motion:=Stage.RivalMotion.new()
 var sheet:=preload("res://art/conceptos/Luto_corte.png")
 var mask:=BitMap.new()
 mask.create_from_image_alpha(sheet.get_image())
 var rig:=Stage.build_rival_parts(T.ORACLE,Stage.Cel.REST,sheet,mask)[0]
 var skin:=rig.guard_skin as OracleSkin
 var ok:bool=skin!=null
 if ok:
  for side:int in [-1,1]:
   foe.side=side
   foe.read.side=side
   foe.motion=1.
   foe.clock=0.
   var sweep:=Rect2()
   var lift:=Vector2.ZERO
   var reach:=Rect2()
   for frame:int in 60:
    foe.stride=TAU*frame/60.
    motion.solve(foe,T.ORACLE,frame/60.)
    rig.pose(motion)
    if frame==0: sweep=Rect2(skin.tip,Vector2.ZERO)
    sweep=sweep.expand(skin.tip)
    var cuff:Vector2=skin.vertices[skin.ends[-4]]
    if frame==0: reach=Rect2(cuff,Vector2.ZERO)
    reach=reach.expand(cuff)
    for foot:int in 2:
     lift[foot]=maxf(lift[foot],-skin.steps[foot].y)
    ok=ok and maxf(skin.steps[0].y,skin.steps[1].y)>-.001
    ok=ok and connected(skin)
   ok=ok and sweep.size.length()>.025 and reach.size.x>.10 and minf(lift.x,lift.y)>.05
   foe.motion=0.
   for move:int in OracleSkin.CASTS:
    T.begin(foe,T.ORACLE,move,foe.x+side*4.,1.3)
    for frame:int in 70:
     foe.clock=.001+frame/60.
     motion.solve(foe,T.ORACLE,frame/60.)
     rig.pose(motion)
     ok=ok and skin.steps[0].is_zero_approx() and skin.steps[1].is_zero_approx()
     ok=ok and connected(skin)
 game.free()
 if not ok: push_error("Oráculo: revisar apoyos, balanceo de brazos y anclaje del péndulo.")
 quit(0 if ok else 1)

func connected(skin:OracleSkin)->bool:
 # Los pares de bordes del pantalón deben compartir centro en la rodilla.
 for side:int in 2:
  var upper:int=skin.ends[3*side]
  var lower:int=skin.ends[3*side+1]
  var knee:Vector2=(skin.vertices[upper+3]+skin.vertices[upper+5])*.5
  var hinge:Vector2=(skin.vertices[lower+1]+skin.vertices[lower+7])*.5
  var ankle:Vector2=(skin.vertices[lower+3]+skin.vertices[lower+5])*.5
  var support:Vector2=(OracleSkin.ANKLES[side]-OracleSkin.FEET)*skin.unit+skin.steps[side]
  if knee.distance_to(hinge)>.00001 or ankle.distance_to(support)>.00001: return false
  var shoe:int=skin.ends[3*side+2]
  var edge:Vector2=skin.src[shoe+1]-skin.src[shoe]
  var angle:float=edge.angle_to(skin.vertices[shoe+1]-skin.vertices[shoe])
  var pivot:Vector2=(OracleSkin.ANKLES[1]-skin.src[shoe]).rotated(angle)*skin.unit
  if (skin.vertices[shoe]+pivot).distance_to(ankle)>.00001: return false
  if ankle.y-knee.y<.075: return false
 # Cada paño conserva su forma tanto en el cruce como en la descarga.
 for panel:int in range(skin.skirt_start,skin.skirt_start+4):
  var first:int=skin.ends[panel]
  for i:int in range(first+1,skin.ends[panel+1]):
   var length:float=skin.src[first].distance_to(skin.src[i])*skin.unit
   if absf(skin.vertices[first].distance_to(skin.vertices[i])-length)>.00001: return false
 var chain:float=skin.point.distance_to(skin.wrist)*skin.unit
 if not is_equal_approx(skin.hand.distance_to(skin.tip),chain): return false
 for vertex:Vector2 in skin.vertices:
  if not vertex.is_finite(): return false
 return skin.tip.y<0.



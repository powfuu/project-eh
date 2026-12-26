extends RefCounted

const Rig=preload("res://scripts/female_motion.gd")
const Views=preload("res://scripts/soul_turn.gd")
const SHEET:Texture2D=Views.PICKUP
const UNIT:float=1790./923.

# Contornos en la lámina original. Los extremos se solapan en cada articulación.
var torso:=PackedVector2Array([Vector2(460,113),Vector2(503,124),Vector2(539,167),Vector2(611,221),Vector2(611,320),Vector2(555,319),Vector2(571,385),Vector2(566,427),Vector2(527,466),Vector2(437,444),Vector2(427,401),Vector2(452,356),Vector2(466,315),Vector2(440,275),Vector2(451,221),Vector2(434,172)])
var head:=PackedVector2Array([Vector2(735,0),Vector2(910,0),Vector2(910,150),Vector2(847,146),Vector2(841,170),Vector2(790,170),Vector2(795,140),Vector2(740,103)])
var thigh:=PackedVector2Array([Vector2(65,412),Vector2(94,388),Vector2(163,453),Vector2(164,503),Vector2(130,656),Vector2(118,665),Vector2(82,665),Vector2(62,526)])
var calf:=PackedVector2Array([Vector2(78,620),Vector2(132,620),Vector2(147,716),Vector2(110,882),Vector2(59,882),Vector2(48,717)])
var foot:=PackedVector2Array([Vector2(757,855),Vector2(826,855),Vector2(908,914),Vector2(908,942),Vector2(757,942)])
var upper:=PackedVector2Array([Vector2(68,177),Vector2(114,179),Vector2(99,251),Vector2(93,331),Vector2(86,358),Vector2(52,345)])
var lower:=PackedVector2Array([Vector2(61,312),Vector2(96,322),Vector2(63,441),Vector2(60,548),Vector2(19,548),Vector2(19,438)])

func piece(s:Node2D,pose:Transform2D,points:PackedVector2Array,tint:Color)->void:
 var uv:=Transform2D(0.,Vector2.ONE/SHEET.get_size(),0.,Vector2(4,0))
 if s.projecting_hero:
  var rect:Rect2=Rect2(points[0],Vector2.ZERO)
  for pt:Vector2 in points: rect=rect.expand(pt)
  var colors:=PackedColorArray()
  for pt:Vector2 in points:
   var local:Vector2=(pt-rect.position)/rect.size
   var h:float=(s.shadow_floor-(pose*pt).y)/s.shadow_height
   colors.append(Color(clampf(.25+.5*h,0.,1.),local.x,local.y,s.shadow_opacity))
  s.canvas.draw_set_transform_matrix(s.floor_projection*pose)
  s.canvas.draw_polygon(points,colors,Transform2D(0.,uv.get_scale(),0.,Vector2(-2,0))*points,SHEET)
 s.pose_transform(pose)
 s.canvas.draw_colored_polygon(points,tint,uv*points,SHEET)

func link(a:Vector2,b:Vector2,start:Vector2,end:Vector2)->Transform2D:
 var angle:float=(b-a).angle()
 var scale:=Vector2(start.distance_to(end)/a.distance_to(b),UNIT)
 return Transform2D((end-start).angle(),scale,0.,start)*Transform2D(-angle,Vector2.ZERO).translated_local(-a)

func arm(s:Node2D,body:Transform2D,i:int,tint:Color)->void:
 var rig:Rig=s.motion
 var shoulder:Vector2=rig.upper[i]*Rig.SHOULDER
 var elbow:Vector2=rig.upper[i]*Rig.ELBOW
 var palm:Vector2=rig.lower[i]*(Rig.FIST if rig.fists[i] else Rig.OPEN)
 piece(s,body*link(Vector2(90,202),Vector2(78,332),shoulder,elbow),upper,tint)
 piece(s,body*link(Vector2(78,332),Vector2(41,488),elbow,palm),lower,tint)

func draw(s:Node2D,base:Transform2D,body:Transform2D,tint:Color,far:Color,traits:Array)->void:
 var rig:Rig=s.motion
 arm(s,body,0,far)
 for i:int in 2:
  var shade:Color=tint if i else far
  var knee:Vector2=rig.knees[i]
  var ankle:Vector2=rig.ankles[i]
  var leg:Transform2D=link(Vector2(110,443),Vector2(105,641),rig.sockets[i],knee)
  var shin:Transform2D=link(Vector2(105,641),Vector2(86,873),knee,ankle)
  piece(s,base*leg,thigh,shade)
  piece(s,base*shin,calf,shade)
  piece(s,base*Transform2D(rig.foot_angles[i],Vector2.ONE*UNIT,0.,ankle).translated_local(Vector2(-798,-873)),foot,shade)
 var shape:Vector3=s.MfuProportions.shape(traits)
 var trunk:=Transform2D(0.,Vector2(1.+shape.x+.12*shape.y,1.)*UNIT,0.,Rig.PELVIS).translated_local(Vector2(-498,-441))
 piece(s,body*trunk,torso,tint)
 var skull:Transform2D=body*Transform2D(rig.head,Vector2.ONE*UNIT,0.,trunk*Vector2(482,150)).translated_local(Vector2(-818,-150))
 piece(s,skull,head,tint)
 var hair:int=s.game.profile.get("mfu_hair",0)
 if hair>0:
  s.pose_transform(skull*Transform2D(0.,Vector2.ONE*1.97,0.,Vector2(820,77)).translated_local(Vector2(-197,-55)))
  var dye:Color=s.CreatorPortrait.hair_color(s.Game.HAIR,traits[5])
  s.mfu_hair.draw(s.canvas,hair,Color(dye,tint.a),s.MfuPose.IDLE,0,true)
 arm(s,body,1,tint)

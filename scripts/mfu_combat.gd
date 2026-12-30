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

# El perfil conserva el borde del hombro. La mano cerrada se monta sobre el mango.
var shoulder_cap:=PackedVector2Array([Vector2(779,203),Vector2(786,182),Vector2(799,173),Vector2(815,174),Vector2(831,185),Vector2(839,205),Vector2(828,244),Vector2(818,330),Vector2(814,347),Vector2(797,352),Vector2(780,343),Vector2(777,303)])
var wrist:=PackedVector2Array([Vector2(780,323),Vector2(791,313),Vector2(813,316),Vector2(818,334),Vector2(827,377),Vector2(831,416),Vector2(843,458),Vector2(812,467),Vector2(799,413),Vector2(784,361)])
var hip_curve:=PackedVector2Array([Vector2(741,423),Vector2(770,389),Vector2(789,382),Vector2(811,456),Vector2(809,485),Vector2(782,492),Vector2(739,473)])
var instep:=PackedVector2Array([Vector2(777,846),Vector2(798,838),Vector2(819,848),Vector2(827,877),Vector2(908,914),Vector2(908,942),Vector2(757,942),Vector2(757,881)])
var hip_panel:=PackedVector2Array([Vector2(465,113),Vector2(507,120),Vector2(546,175),Vector2(611,220),Vector2(611,320),Vector2(555,319),Vector2(573,385),Vector2(560,427),Vector2(524,469),Vector2(452,452),Vector2(435,425),Vector2(451,368),Vector2(462,310),Vector2(445,284),Vector2(455,221),Vector2(458,174)])

var fitted_torso:PackedVector2Array
var fitted_shape:=Vector3.INF
var fitted_panel:bool=false

func fit_torso(points:PackedVector2Array,shape:Vector3,panel:bool)->void:
 if shape==fitted_shape and panel==fitted_panel: return
 fitted_shape=shape
 fitted_panel=panel
 fitted_torso=points.duplicate()
 for i:int in points.size():
  var p:Vector2=points[i]
  var chest:float=smoothstep(510.,578.,p.x)*(1.-smoothstep(47.,101.,absf(p.y-264.)))
  var waist:float=1.-smoothstep(20.,72.,absf(p.y-361.))
  var build:float=smoothstep(145.,218.,p.y)*(1.-smoothstep(385.,442.,p.y))
  fitted_torso[i].x+=(p.x-498.)*(shape.x*.62*build+shape.z*1.22*waist)
  var depth:float=36. if shape.y<0. else 24.
  fitted_torso[i]+=Vector2(depth,(p.y-248.)*.13)*chest*shape.y

func piece(s:Node2D,pose:Transform2D,points:PackedVector2Array,tint:Color,fitted:bool=false)->void:
 var uv:=Transform2D(0.,Vector2.ONE/SHEET.get_size(),0.,Vector2.ZERO if s.motion.weapon.katana else Vector2(4,0))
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
 s.canvas.draw_colored_polygon(fitted_torso if fitted else points,tint,uv*points,SHEET)

func link(a:Vector2,b:Vector2,start:Vector2,end:Vector2)->Transform2D:
 var angle:float=(b-a).angle()
 var scale:=Vector2(start.distance_to(end)/a.distance_to(b),UNIT)
 return Transform2D((end-start).angle(),scale,0.,start)*Transform2D(-angle,Vector2.ZERO).translated_local(-a)

func arm(s:Node2D,body:Transform2D,i:int,tint:Color)->void:
 var rig:Rig=s.motion
 var shoulder:Vector2=rig.upper[i]*Rig.SHOULDER
 var elbow:Vector2=rig.upper[i]*Rig.ELBOW
 var palm:Vector2=rig.lower[i]*(Rig.FIST if rig.fists[i] else Rig.OPEN)
 if rig.weapon.katana:
  piece(s,body*link(Vector2(805,205),Vector2(799,332),shoulder,elbow),shoulder_cap,tint)
  piece(s,body*link(Vector2(799,332),Vector2(830,466),elbow,palm),wrist,tint)
 else:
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
  piece(s,base*Transform2D(rig.foot_angles[i],Vector2.ONE*UNIT,0.,ankle).translated_local(Vector2(-798,-873)),instep if rig.weapon.katana else foot,shade)
 var shape:Vector3=s.MfuProportions.shape(traits)
 var trunk:=Transform2D(0.,Vector2.ONE*UNIT,0.,Rig.PELVIS).translated_local(Vector2(-498,-441))
 if rig.weapon.katana:
  piece(s,body*trunk.translated_local(Vector2(-331,0)),hip_curve,tint)
 var outline:PackedVector2Array=hip_panel if rig.weapon.katana else torso
 fit_torso(outline,shape,rig.weapon.katana)
 piece(s,body*trunk,outline,tint,true)
 var skull:Transform2D=body*Transform2D(rig.head,Vector2.ONE*UNIT,0.,trunk*Vector2(482,150)).translated_local(Vector2(-818,-150))
 if rig.weapon.katana:
  var age:float=1.-s.game.remaining("flinch")/.32
  var reaction:float=-.22*rig.weapon.recoil+.19*sin(PI*smoothstep(.26,1.,age))
  skull=skull.translated_local(Vector2(818,150)).rotated_local(reaction).translated_local(Vector2(-818,-150))
 piece(s,skull,head,tint)
 var hair:int=s.game.profile.get("mfu_hair",0)
 if hair>0:
  s.pose_transform(skull*Transform2D(0.,Vector2.ONE*1.97,0.,Vector2(820,77)).translated_local(Vector2(-197,-55)))
  var dye:Color=s.CreatorPortrait.hair_color(s.Game.HAIR,traits[5])
  s.mfu_hair.draw(s.canvas,hair,Color(dye,tint.a),s.MfuPose.IDLE,0,true)
 arm(s,body,1,tint)

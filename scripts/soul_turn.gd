extends RefCounted

const Game=preload("res://scripts/game.gd")
const Portrait=preload("res://scripts/creator_front.gd")
const CLOTHES: Array[Texture2D]=[
 preload("res://art/Giro0.png"),preload("res://art/Giro1.png"),
 preload("res://art/Giro2.png"),preload("res://art/Giro3.png"),
 preload("res://art/Giro4.png"),preload("res://art/Giro5.png")]
const FABRIC: Array[Color]=[Color("42463c"),Color("80533c"),Color("404969"),Color("502334"),Color("673747"),Color("532c43")]
const INK:=Color("211a27")
const SIDES:Array[int]=[-1,1]
const SHOULDER:=preload("res://art/AtuendoAnime.png")
const FORM_CLOTH: Array[Color]=[Color.WHITE,Color("663746"),Color("e3d3cc"),Color("382931"),Color("322837")]
const FORM_SKIN: Array[Color]=[Color.WHITE,Color("ffdebd"),Color("ffdfcc"),Color("cb896d"),Color("392f3d")]
var hat:=PackedVector2Array([Vector2(-36,29),Vector2(-16,16),Vector2(-8,3),Vector2(-24,10),Vector2(-10,-8),Vector2(-4,-10),Vector2(12,-5),Vector2(19,10),Vector2(36,14),Vector2(17,21),Vector2(-18,29)])
var weapon:=preload("res://scripts/origin_weapon.gd").new()
var back:=PackedVector2Array([Vector2(-6,27),Vector2(-19,33),Vector2(-17,48),Vector2(-12,63),Vector2(-15,79),Vector2(0,82),Vector2(15,79),Vector2(12,63),Vector2(17,48),Vector2(19,33),Vector2(6,27)])
var yoke:=PackedVector2Array([Vector2(-19,33),Vector2(-6,27),Vector2(6,27),Vector2(19,33),Vector2(14,42),Vector2(0,51),Vector2(-14,42)])
var plate_shape:=PackedVector2Array([Vector2(-15,43),Vector2(0,52),Vector2(15,43),Vector2(12,55),Vector2(0,64),Vector2(-12,55)])
var hair_shape:=PackedVector2Array([Vector2(-10,10),Vector2(-7,4),Vector2(-2,1),Vector2(5,2),Vector2(10,7),Vector2(12,18),Vector2(10,30),Vector2(8,26),Vector2(7,32),Vector2(5,29),Vector2(1,33),Vector2(-5,31),Vector2(-8,27),Vector2(-10,31),Vector2(-12,19)])
var lock:=PackedVector2Array([Vector2(-7,0),Vector2(6,0),Vector2(7,17),Vector2(4,28),Vector2(3,22),Vector2(-1,34),Vector2(-5,24),Vector2(-7,29),Vector2(-6,13)])
var limb:=PackedVector2Array([Vector2(-4,0),Vector2(-4.4,8),Vector2(-2.6,26),Vector2(2.6,26),Vector2(4.4,8),Vector2(4,0)])
var shade:=PackedVector2Array([Vector2(-4,0),Vector2(-4.4,8),Vector2(-2.6,26),Vector2(-.8,26),Vector2(-1,10),Vector2(2,1)])

func segment(c:Node2D,base:Transform2D,start:Vector2,end:Vector2,width:float,dye:Color)->void:
 var axis:Vector2=end-start
 c.draw_set_transform_matrix(base*Transform2D(Vector2.DOWN.angle_to(axis),Vector2(width,axis.length()/26.),0.,start))
 c.draw_colored_polygon(limb,dye)
 c.draw_colored_polygon(shade,dye.darkened(.26))
 c.draw_polyline(limb,INK,.65,true)
 c.draw_circle(Vector2.ZERO,4.,dye)

func arm(c:Node2D,base:Transform2D,reach:float,cloth:Color,skin:Color,metal:Color,plates:bool)->Vector2:
 var elbow:=Vector2(3.+17.*reach,28.-10.*reach)
 var wrist:=elbow+Vector2(3.+18.*reach,25.-39.*reach)
 segment(c,base,Vector2.ZERO,elbow,1.05,cloth)
 segment(c,base,elbow,wrist,.85,metal if plates else skin)
 c.draw_set_transform_matrix(base*Transform2D(-1.72*reach,wrist))
 c.draw_circle(Vector2(0,3),3.3,skin.darkened(.23))
 c.draw_circle(Vector2(.6,3),2.85,skin)
 for i:int in range(4):
  var x:float=i*1.35-2.
  var tip:=Vector2(x*(1.+.5*reach),10.-absf(x)-reach)
  c.draw_line(Vector2(x,5),tip,skin.darkened(.13 if i==0 else .03),1.3,true)
 c.draw_line(Vector2(-2,2),Vector2(-4.-reach,5),skin,1.6,true)
 if plates:
  c.draw_set_transform_matrix(base*Transform2D(-.38*reach,Vector2.ZERO))
  c.draw_texture_rect_region(SHOULDER,Rect2(-9,-7,19,18),Rect2(782,47,411,440),metal)
 return base*(wrist+Vector2(4.*reach,3.))

const PICKUP:Texture2D=preload("res://art/MFU/MFU_Alma.res")
static var contours:ImageTexture

# Límites de la silueta y de cada pierna por fila, relativos al eje de apoyo.
static func turn_contours()->ImageTexture:
 if contours!=null: return contours
 var mask:=BitMap.new()
 mask.create_from_image_alpha(PICKUP.get_image(),.5)
 var rows:=Image.create(3,943,false,Image.FORMAT_RGBAF)
 var centers:Array[int]=[823,1160,1502]
 for view:int in 3:
  var center:int=centers[view]
  for y:int in 943:
   var left:int=-150
   var right:int=150
   while left<150 and not mask.get_bit(center+left,y): left+=1
   if left==150: continue
   while right>left and not mask.get_bit(center+right,y): right-=1
   var split:int=(left+right)/2
   if view==1: split=roundi(lerpf(-12.,-4.,smoothstep(840.,920.,y)))
   if view==2: split=0
   var inner_left:int=split
   var inner_right:int=split
   if y>535 and view>0:
    while inner_left>left and not mask.get_bit(center+inner_left,y): inner_left-=1
    while inner_right<right and not mask.get_bit(center+inner_right,y): inner_right+=1
   rows.set_pixel(view,y,Color(left,inner_left+1,inner_right,right+1))
 contours=ImageTexture.create_from_image(rows)
 return contours

const TAG:=Vector2(4,0)
const SEAM:Array[Vector2]=[
 Vector2(1552,166),Vector2(1555,190),Vector2(1559,206),Vector2(1563,220),
 Vector2(1566,235),Vector2(1564,248),Vector2(1563,260),Vector2(1561,280),
 Vector2(1560,300),Vector2(1565,320),Vector2(1568,340),Vector2(1573,360),
 Vector2(1582,380),Vector2(1590,400),Vector2(1599,420),Vector2(1606,440),
 Vector2(1609,460),Vector2(1610,480),Vector2(1611,500),Vector2(1611,515),Vector2(1607,550)]
var pickup_body:=PackedVector2Array([Vector2(1334,0),Vector2(1666,0),Vector2(1666,166)])
var pickup_arm:=PackedVector2Array()
var arm_indices:=PackedInt32Array()
var arm_points:=PackedVector2Array()
var arm_uv:=PackedVector2Array()
var body_uv:=PackedVector2Array()
const FRAMES:int=16
const RETURN_AT:float=1.70
const TURN_SECONDS:float=.26
const GRASP_TIMES:Array[float]=[TURN_SECONDS,.42,.60,.72,.84,.96,1.08,1.16,1.23,Game.SoulFlight.TAKE,1.40,1.465,1.518,1.57,1.625,RETURN_AT]
const PICKUP_FRAMES:int=3*FRAMES
var pickup_poses:PackedVector4Array=PackedVector4Array()
var pickup_accents:PackedVector4Array=PackedVector4Array()
var hair_quad:=PackedVector2Array([Vector2(-94,-55),Vector2(94,-55),Vector2(94,145),Vector2(-94,145)])
var hair_uv:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])

func _init()->void:
 turn_contours()
 var take:float=Game.SoulFlight.TAKE
 for point:Vector2 in SEAM:
  var n:int=pickup_arm.size()
  pickup_body.append(point)
  pickup_arm.append(point)
  pickup_arm.append(Vector2(1605.+61.*smoothstep(235.,420.,point.y),point.y))
  if n>0: arm_indices.append_array(PackedInt32Array([n-2,n-1,n,n,n-1,n+1]))
 pickup_body.append_array(PackedVector2Array([Vector2(1666,550),Vector2(1666,942),Vector2(1334,942)]))
 var uv:=Transform2D(0.,Vector2.ONE/PICKUP.get_size(),0.,TAG)
 arm_uv=uv*pickup_arm
 body_uv=uv*pickup_body
 arm_points.resize(pickup_arm.size())
 for frame:int in range(PICKUP_FRAMES):
  var f:int=frame%FRAMES
  var phase:float=float(f)/(FRAMES-1)
  var t:float=GRASP_TIMES[f]
  if frame<FRAMES:
   t=lerpf(0.,TURN_SECONDS,phase)
  elif frame>=2*FRAMES:
   t=lerpf(RETURN_AT,Game.SoulFlight.DURATION,phase)
  var pivot:float=smoothstep(0.,TURN_SECONDS,t)*(1.-smoothstep(RETURN_AT,Game.SoulFlight.DURATION,t))
  var reach:float=smoothstep(TURN_SECONDS,1.14,t)*(1.-smoothstep(take,1.68,t))
  var fore:float=smoothstep(.42,1.20,t)*(1.-smoothstep(take+.02,1.69,t))
  var wrist:float=smoothstep(.49,1.24,t)*(1.-smoothstep(take+.04,RETURN_AT,t))
  var catch:float=smoothstep(1.16,take,t)*(1.-smoothstep(take,1.58,t))
  var recoil:float=smoothstep(take,1.41,t)*(1.-smoothstep(1.41,1.68,t))
  var sway:float=.024*sin(TAU*pivot)+.026*(reach-wrist)-.018*recoil
  pickup_poses.append(Vector4(pivot,reach,fore,wrist))
  pickup_accents.append(Vector4(catch,recoil,sway,sin(PI*fore)))

func turn_frame(progress:float)->float:
 # Reservar más tiempo para el cambio de perfil a tres cuartos.
 var t:float=clampf(progress,0.,1.)
 return (FRAMES-1)*(t+.02*sin(TAU*t))

# Velocidad compartida entre tramos. Frenar al invertir el gesto sin rebasar la pose.
func grasp_velocity(track:PackedVector4Array,key:int)->Vector4:
 if key==0 or key==FRAMES-1: return Vector4.ZERO
 var i:int=FRAMES+key
 var a:Vector4=(track[i]-track[i-1])/(GRASP_TIMES[key]-GRASP_TIMES[key-1])
 var b:Vector4=(track[i+1]-track[i])/(GRASP_TIMES[key+1]-GRASP_TIMES[key])
 var speed:=Vector4.ZERO
 for axis:int in 4:
  if a[axis]*b[axis]>0.:
   speed[axis]=2.*a[axis]*b[axis]/(a[axis]+b[axis])
 return speed

func sample_pickup(track:PackedVector4Array,age:float)->Vector4:
 if age<TURN_SECONDS or age>RETURN_AT:
  var cursor:float=turn_frame(age/TURN_SECONDS) if age<TURN_SECONDS else 2*FRAMES+turn_frame(inverse_lerp(RETURN_AT,Game.SoulFlight.DURATION,age))
  var index:int=mini(floori(cursor),PICKUP_FRAMES-2)
  var start:int=0 if index<FRAMES else 2*FRAMES
  var end:int=start+FRAMES-1
  var t_turn:float=cursor-index
  var from_speed:Vector4=(track[index+1]-track[index-1])*.5 if index>start else Vector4.ZERO
  var to_speed:Vector4=(track[index+2]-track[index])*.5 if index+1<end else Vector4.ZERO
  return track[index].lerp(track[index+1],smoothstep(0.,1.,t_turn))+t_turn*(1.-t_turn)*((1.-t_turn)*from_speed-t_turn*to_speed)
 var key:int=clampi(GRASP_TIMES.bsearch(age)-1,0,FRAMES-2)
 var span:float=GRASP_TIMES[key+1]-GRASP_TIMES[key]
 var t:float=(age-GRASP_TIMES[key])/span
 var pose:Vector4=track[FRAMES+key].lerp(track[FRAMES+key+1],smoothstep(0.,1.,t))
 return pose+span*t*(1.-t)*((1.-t)*grasp_velocity(track,key)-t*grasp_velocity(track,key+1))

func draw_pickup(s:Node2D,foot:Vector2,height:float,hand:int,facing:int,age:float,tint:Color,traits:Array)->Vector2:
 var pose:Vector4=sample_pickup(pickup_poses,age)
 var accent:Vector4=sample_pickup(pickup_accents,age)
 var pivot:float=pose.x
 var hair:int=s.game.profile.get("mfu_hair",0)
 var dye:=Color(Portrait.hair_color(Game.HAIR,traits[5]),tint.a)
 # Altura visible del reposo (459 de 469) y de las vistas de Alma.
 var scale_px:float=height*(459./469.)/925.
 var c:Node2D=s.canvas
 if pivot<1.:
  var center:float=1160.
  var rect:=Rect2(1000,0,330,942)
  var dip:float=sin(PI*pivot)
  var turn:=Transform2D(0.,Vector2(facing,1.-.009*dip)*scale_px,0.,foot).translated_local(Vector2(-center,-938))
  s.stage_ink.set_shader_parameter("soul_turn",pivot*hand*facing)
  s.stage_ink.set_shader_parameter("soul_contours",turn_contours())
  if s.projecting_hero:
   var src:=Rect2(663 if pivot<.3 else (1000 if pivot<.75 else 1342),0,330,942)
   s.project_piece(PICKUP,rect,src,turn)
  s.pose_transform(turn)
  var quad:=PackedVector2Array([rect.position,Vector2(rect.end.x,0),rect.end,Vector2(rect.position.x,942)])
  var uv:=Transform2D(0.,Vector2.ONE/PICKUP.get_size(),0.,TAG)
  c.draw_colored_polygon(quad,tint,uv*quad,PICKUP)
  if hair>0:
   var head:=turn*Transform2D(accent.z,Vector2.ONE*1.97,0.,Vector2(center-5.*(1.-pivot),122))
   if pivot+.09*dip<.3:
    s.pose_transform(head.translated_local(Vector2(-197,-55)))
    s.mfu_hair.draw(c,hair,dye,s.MfuPose.IDLE,0,true)
   else: draw_back_hair(s,head,hair,dye)
  s.pose_transform(Transform2D.IDENTITY)
  return turn*Vector2(center+lerpf(12.,122.*hand*facing,pivot),495.+4.*pivot)
 var body:=Transform2D(0.,Vector2(hand,1.)*scale_px,0.,foot)
 body.y.x-=hand*scale_px*(.028*pose.y-.014*accent.y)
 body.y.y-=scale_px*(.008*pose.y+.009*accent.y)
 body=body.translated_local(Vector2(-1502,-938))
 var shoulder:=Vector2(1571,216)
 var elbow:=Vector2(1599,352)
 var wrist:=Vector2(1619,455)
 var swing:float=-.79*pose.y+.045*accent.y
 var upper:=Transform2D(swing,shoulder).translated_local(-shoulder)
 var lower:=Transform2D(swing-.39*pose.z-.17*accent.w-.13*accent.x,upper*elbow).translated_local(-elbow)
 var palm:=Transform2D(-.72*pose.w+.22*accent.x,lower*wrist).translated_local(-(lower*wrist))
 for i:int in pickup_arm.size():
  var pt:Vector2=pickup_arm[i]
  var bent:Vector2=(upper*pt).lerp(lower*pt,smoothstep(308.,400.,pt.y))
  bent=bent.lerp(palm*bent,smoothstep(425.,480.,pt.y))
  # Mantener el hombro unido al torso hasta la axila.
  var outer:bool=i%2==1
  var blend:float=smoothstep(166.,239.,pt.y) if outer else smoothstep(225.,286.,pt.y)
  arm_points[i]=pt.lerp(bent,blend)
 if s.projecting_hero:
  c.draw_set_transform_matrix(s.floor_projection*body)
  project_pickup(s,body,pickup_body,body_uv)
  project_pickup(s,body,arm_points,arm_uv,true)
 s.pose_transform(body)
 c.draw_colored_polygon(pickup_body,tint,body_uv,PICKUP)
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),arm_indices,arm_points,PackedColorArray([tint]),arm_uv,PackedInt32Array(),PackedFloat32Array(),PICKUP.get_rid())
 if hair>0:
  var head:=Transform2D(accent.z,Vector2.ONE*1.97,0.,Vector2(1502,122))
  draw_back_hair(s,body*head,hair,dye)
 s.pose_transform(Transform2D.IDENTITY)
 return body*palm*lower*Vector2(1624,499)

func project_pickup(s:Node2D,body:Transform2D,points:PackedVector2Array,uv:PackedVector2Array,arm_mesh:bool=false)->void:
 var colors:=PackedColorArray()
 var coords:=PackedVector2Array()
 for i:int in points.size():
  var altitude:float=(s.shadow_floor-(body*points[i]).y)/s.shadow_height
  var local:Vector2=uv[i]-TAG
  colors.append(Color(clampf(.25+.5*altitude,0.,1.),local.x,local.y,s.shadow_opacity))
  coords.append(local-Vector2(2,0))
 if arm_mesh:
  RenderingServer.canvas_item_add_triangle_array(s.canvas.get_canvas_item(),arm_indices,points,colors,coords,PackedInt32Array(),PackedFloat32Array(),PICKUP.get_rid())
 else:
  s.canvas.draw_polygon(points,colors,coords,PICKUP)

func draw_back_hair(s:Node2D,head:Transform2D,hair:int,dye:Color)->void:
 s.pose_transform(head)
 if s.mfu_hair.style!=hair:
  s.mfu_hair.sheet=load(s.mfu_hair.path(hair))
  s.mfu_hair.style=hair
 var tag:float=88. if hair==9 else 86.
 hair_uv[0]=Vector2(tag,0)
 hair_uv[1]=Vector2(tag+1.,0)
 hair_uv[2]=Vector2(tag+1.,1)
 hair_uv[3]=Vector2(tag,1)
 s.canvas.draw_colored_polygon(hair_quad,dye,hair_uv,s.mfu_hair.sheet)

func draw(s:Node2D,foot:Vector2,flight:Game.SoulFlight)->Vector2:
 var g:Game=s.game
 var traits:Array=s.appearance()
 var age:float=flight.elapsed
 var turn:float=smoothstep(.04,Game.SoulFlight.TURN,age)*(1.-smoothstep(1.62,1.96,age))
 var reach:float=smoothstep(.25,.78,age)*(1.-smoothstep(Game.SoulFlight.TAKE,1.73,age))
 reach*=1.-.09*smoothstep(.94,Game.SoulFlight.TAKE,age)
 var hand:int=-int(flight.direction)
 var facing:int=flight.original_side
 var tint:Color=s.lighting(foot)
 var h:float=s.SIZE[g.hero]*s.u*(traits[13]/175. if g.hero==0 else 1.)
 # Usar el mismo modelo visible que en reposo, también con coraza equipada.
 if g.playing_beta():
  return draw_pickup(s,foot,h,hand,facing,age,tint,traits)
 var style:int=traits[Game.CLOTHING] if g.is_mfu() else (4 if g.hero==1 else 0)
 var plate:int=g.item(g.hero,2)
 var plates:bool=plate>0 or style in [3,4]
 var skin:Color=(Game.complexion(traits) if g.hero==0 else FORM_SKIN[g.hero])*tint
 var metal:Color=s.METAL[plate]*tint
 var cloth:Color=(FABRIC[style] if g.hero==0 else FORM_CLOTH[g.hero])*tint
 if plate>0: cloth=Color("484456")*metal
 var scale_px:float=h/210.
 var base:=Transform2D(0.,Vector2.ONE*scale_px,0.,foot-Vector2(0,h))
 var hips:=base*Transform2D(0.,Vector2(.67+.33*turn,1.),0.,Vector2(0,77))
 var c:Node2D=s.canvas
 if g.hero>=2:
  mantle(s,hips,g.hero,tint)
 else:
  trousers(s,hips,style,tint)
 var shoulder_y:float=36.+sin(age*PI)*.9+reach*1.2
 var torso:=base*Transform2D(0.,Vector2(.54+.46*turn,1.),0.,Vector2(facing*(1.-turn)*2.,shoulder_y-36.))
 var target:=Vector2.ZERO
 var sleeve:Color=skin if (style==5 or g.hero in [2,3]) and not plates else cloth
 for sign_x:int in SIDES:
  var shoulder:=torso*Vector2(sign_x*17.,36.+sign_x*facing*2.*sin(turn*PI))
  var mount:=Transform2D(0.,Vector2(sign_x,1.)*scale_px,0.,shoulder)
  var bend:float=reach if sign_x==hand else .08*turn
  var palm:Vector2=arm(c,mount,bend,sleeve,skin,metal,plates)
  if sign_x==hand: target=palm
 c.draw_set_transform_matrix(torso)
 c.draw_colored_polygon(back,skin if style==5 and not plates else cloth)
 c.draw_polyline(back,INK,.85,true)
 c.draw_line(Vector2(0,21),Vector2(0,34),skin.darkened(.16),11.,true)
 if g.hero>=2:
  c.draw_line(Vector2(-12,63),Vector2(12,65),cloth.darkened(.3),4.,true)
  c.draw_line(Vector2(-12,65),Vector2(12,67),cloth.lightened(.12),1.,true)
 elif style==5 and not plates:
  bare_back(c,skin,cloth)
 else:
  cuirass(c,plates,metal,cloth,s.GOLD*tint,tint)
 if g.is_mfu():
  var gear:=Transform2D(-.18,Vector2.ONE*.089,0.,Vector2(-27.-18.*hand*turn,22.))
  weapon.id=traits[Game.INITIAL_WEAPON_INDEX]
  weapon.stowed(c,base*gear,g.item(0,0),tint)
 var head:=base*Transform2D(-.12*hand*reach,Vector2.ONE,0.,Vector2(facing*(1.-turn)*3.,shoulder_y-36.+reach*1.5))
 draw_head(s,head,skin,tint,traits)
 s.pose_transform(Transform2D.IDENTITY)
 return target

func mantle(s:Node2D,hips:Transform2D,id:int,tint:Color)->void:
 s.pose_transform(hips)
 if id==2:
  s.actor_region(s.cast_art,Rect2(-16,-3,32,49),Rect2(478,324,148,192),tint)
  s.actor_region(s.cast_art,Rect2(-29,46,58,87),Rect2(430,516,242,364),tint)
 elif id==3:
  s.actor_region(s.cast_art,Rect2(-37,-1,74,134),Rect2(722,383,317,497),tint)
 else:
  s.actor_region(s.cast_art,Rect2(-21,-1,42,44),Rect2(1148,298,165,129),tint)
  s.actor_region(s.cast_art,Rect2(-35,43,70,90),Rect2(1096,494,271,384),tint)
  for wing:int in SIDES:
   var src:=Rect2(1050 if wing<0 else 1316,148,84,462)
   s.actor_region(s.cast_art,Rect2(-44 if wing<0 else 15,-41,29,111),src,tint)

func trousers(s:Node2D,hips:Transform2D,style:int,tint:Color)->void:
 var g:Game=s.game
 var skirt:bool=style==4 and g.item(g.hero,3)==0
 var legs:int=style if g.item(g.hero,3)==0 else 3
 var leg_tint:Color=tint*s.METAL[g.item(g.hero,3)]
 var tex:Texture2D=CLOTHES[legs]
 s.pose_transform(hips)
 var center:float=190. if skirt else 180.
 var upper:=Rect2(99 if skirt else 73,326,177 if skirt else 214,92)
 var middle:=Rect2(78 if skirt else 70,418,225 if skirt else 220,100)
 var lower:=Rect2(12 if skirt else 51,518,352 if skirt else 258,480)
 var a:=Rect2((upper.position.x-center)*.198,0,upper.size.x*.198,18.2)
 var m:=Rect2((middle.position.x-center)*.198,18.2,middle.size.x*.198,19.8)
 var b:=Rect2((lower.position.x-center)*.198,38.,lower.size.x*.198,95.)
 if g.hero==0:
  s.project_piece(tex,a,upper,hips)
  s.project_piece(tex,m,middle,hips)
  s.project_piece(tex,b,lower,hips)
 s.actor_region(tex,a,upper,leg_tint)
 s.actor_region(tex,m,middle,leg_tint)
 s.actor_region(tex,b,lower,leg_tint)

func bare_back(c:Node2D,skin:Color,cloth:Color)->void:
 c.draw_line(Vector2(0,29),Vector2(0,41),skin.darkened(.19),.8,true)
 c.draw_line(Vector2(0,57),Vector2(0,69),skin.darkened(.15),.75,true)
 c.draw_rect(Rect2(-15,45,30,10),cloth)
 c.draw_rect(Rect2(-15,52,30,3),cloth.darkened(.3))
 for sign_x:int in SIDES:
  c.draw_line(Vector2(sign_x*16,36),Vector2(sign_x*13,44),skin.darkened(.21),2.,true)
  c.draw_line(Vector2(sign_x*11,31),Vector2(sign_x*10,46),cloth,2.,true)

func cuirass(c:Node2D,plates:bool,metal:Color,cloth:Color,gold:Color,tint:Color)->void:
 var steel:Color=Color("858193")*metal if plates else cloth.lightened(.12)
 c.draw_colored_polygon(yoke,steel.darkened(.24))
 c.draw_colored_polygon(plate_shape,steel.darkened(.41))
 c.draw_polyline(yoke,INK,.95,true)
 c.draw_polyline(plate_shape,INK,.8,true)
 for sign_x:int in SIDES:
  var edge:=Vector2(sign_x*14,42)
  c.draw_line(edge,Vector2(0,51),steel.lightened(.34),1.,true)
  c.draw_line(edge,Vector2(sign_x*17,34),steel.lightened(.42),.85,true)
  c.draw_line(Vector2(sign_x*12,55),Vector2(0,64),steel,.8,true)
  c.draw_circle(Vector2(sign_x*11,40),1.,gold)
 c.draw_line(Vector2(0,32),Vector2(0,69),INK,.7,true)
 c.draw_rect(Rect2(-14,69,28,6),Color("37262b")*tint)
 c.draw_line(Vector2(-14,69),Vector2(14,69),Color("99755b")*tint,1.)
 c.draw_rect(Rect2(-3,69,6,6),gold,false,.8)

func draw_head(s:Node2D,head:Transform2D,skin:Color,tint:Color,traits:Array)->void:
 var g:Game=s.game
 var c:Node2D=s.canvas
 c.draw_set_transform_matrix(head)
 c.draw_circle(Vector2(0,14),11.,INK)
 c.draw_circle(Vector2(0,14),10.45,skin.darkened(.2))
 c.draw_circle(Vector2(0,12.7),9.2,skin)
 for ear:int in SIDES:
  c.draw_line(Vector2(ear*10.,13.),Vector2(ear*9.,18.),skin.darkened(.07),2.6,true)
 var cut:int=traits[4] if g.hero==0 else 3
 var bald:bool=cut==8
 var hood:int=g.item(g.hero,1)
 if not bald or hood>0:
  var hair:Color=Color("403349")*s.METAL[hood]*tint if hood else Portrait.hair_color(Game.HAIR,traits[5])*tint
  if g.hero!=0: hair=Color("291d2a")*tint
  if (cut in [2,5,6] or g.hero in [2,3]) and not hood:
   var size:=Vector2(1.8,3.) if g.hero==2 else (Vector2(.85,2.) if g.hero==3 else Vector2.ONE)
   c.draw_set_transform_matrix(head*Transform2D(.09*sin(s.clock*5.),size,0.,Vector2(0,17)))
   c.draw_colored_polygon(lock,hair.darkened(.16))
   for i:int in range(-2,3):
    c.draw_line(Vector2(i*2,2),Vector2(i*2.35,21.+cos(i*2.)*3.),hair.lightened(.07),.7,true)
   c.draw_set_transform_matrix(head)
  hair=hair.darkened(.24) if not hood else hair
  c.draw_colored_polygon(hair_shape,hair.darkened(.27))
  c.draw_circle(Vector2(0,12),10.4,hair)
  c.draw_polyline(hair_shape,INK,.85,true)
  for i:int in range(-4,5):
   var strand:=Vector2(i*2.35,12.+absf(i)*.78)
   var end:=Vector2(i*2.15,27.+sin(i*4.)*2.)
   c.draw_line(strand,end,hair.darkened(.15+.1*sin(i*1.5)),2.35,true)
   c.draw_line(strand, strand+Vector2(.6,2.+cos(i*3.)),hair.lightened(.32),1.6,true)
   c.draw_line(end-Vector2(1.,4.),end+Vector2(.35,2.),INK,.5,true)
 if g.hero==3:
  c.draw_colored_polygon(hat,Color("362833")*tint)
  c.draw_polyline(hat,INK,1.,true)
  c.draw_line(Vector2(-15,15),Vector2(17,10),Color("855144")*tint,3.,true)
 if g.hero==4:
  for horn:int in SIDES:
   c.draw_arc(Vector2(horn*2,6),10.,-.98*horn-PI*.5*(1-horn),.62*horn-PI*.5*(1-horn),12,Color("d8c8bd")*tint,2.4,true)


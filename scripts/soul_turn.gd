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

var mfu_legs:=PackedVector2Array([Vector2(103,340),Vector2(217,340),Vector2(243,382),
 Vector2(247,462),Vector2(264,490),Vector2(264,867),Vector2(56,867),Vector2(56,490),
 Vector2(73,462),Vector2(77,382)])
var nape:=PackedVector2Array([Vector2(-94,-52),Vector2(-16,-52),Vector2(-16,140),Vector2(-94,140)])
var tied_nape:=PackedVector2Array([Vector2(-39,-52),Vector2(-16,-52),Vector2(-16,32),Vector2(-39,32)])
var mfu_back:=PackedVector2Array([Vector2(-5,25),Vector2(-7,29),Vector2(-17,32),Vector2(-17,41),
 Vector2(-14,53),Vector2(-11,62),Vector2(-11,67),Vector2(-13,74),Vector2(-16,80),
 Vector2(0,83),Vector2(16,80),Vector2(13,74),Vector2(11,67),Vector2(11,62),
 Vector2(14,53),Vector2(17,41),Vector2(17,32),Vector2(7,29),Vector2(5,25)])

const PICKUP:Texture2D=preload("res://art/MFU_Recogida.png")
const BACK_TURN:Texture2D=preload("res://art/MFU_Giro_Espalda.png")
const TURN_PALMS:Array[Vector2]=[Vector2(35,475),Vector2(55,475),Vector2(88,475),Vector2(96,475),Vector2(106,475)]
# La costura del hombro comparte ambos vértices con el cuerpo.
var pickup_body:=PackedVector2Array([Vector2.ZERO,Vector2(1122,0),Vector2(1122,238),
 Vector2(560,238),Vector2(570,335),Vector2(605,380),Vector2(605,450),
 Vector2(638,590),Vector2(1122,590),Vector2(1122,1402),Vector2(0,1402)])
var pickup_arm:=PackedVector2Array([Vector2(560,238),Vector2(570,335),
 Vector2(638,242),Vector2(592,372),Vector2(740,354),Vector2(669,436),
 Vector2(812,417),Vector2(766,504),Vector2(885,463),Vector2(830,555),
 Vector2(1000,446),Vector2(1000,582)])
var arm_indices:=PackedInt32Array([0,1,2,2,1,3,2,3,4,4,3,5,4,5,6,6,5,7,6,7,8,8,7,9,8,9,10,10,9,11])
var arm_points:PackedVector2Array=pickup_arm.duplicate()
var pickup_uv:=Transform2D(0.,Vector2.ONE/PICKUP.get_size(),0.,Vector2(84,0))
var arm_uv:PackedVector2Array=pickup_uv*pickup_arm
var body_uv:PackedVector2Array=pickup_uv*pickup_body
var arm_color:=PackedColorArray([Color.WHITE])
const PICKUP_FRAMES:int=48
var pickup_poses:PackedVector4Array=PackedVector4Array()
var pickup_accents:PackedVector4Array=PackedVector4Array()
var hair_quad:=PackedVector2Array([Vector2(-94,-55),Vector2(94,-55),Vector2(94,145),Vector2(-94,145)])
var hair_uv:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])

func _init()->void:
 var take:float=Game.SoulFlight.TAKE
 for frame:int in range(PICKUP_FRAMES):
  var t:float=Game.SoulFlight.DURATION*frame/(PICKUP_FRAMES-1)
  var pivot:float=smoothstep(.075,Game.SoulFlight.TURN,t)*(1.-smoothstep(1.68,1.925,t))
  var reach:float=smoothstep(.28,1.04,t)*(1.-smoothstep(take+.06,1.81,t))
  var fore:float=smoothstep(.38,1.12,t)*(1.-smoothstep(take+.10,1.84,t))
  var wrist:float=smoothstep(.49,1.19,t)*(1.-smoothstep(take+.14,1.87,t))
  var catch:float=smoothstep(1.16,take,t)*(1.-smoothstep(take,1.58,t))
  var recoil:float=smoothstep(take,1.41,t)*(1.-smoothstep(1.41,1.68,t))
  var sway:float=.024*sin(TAU*pivot)+.026*(reach-wrist)-.018*recoil
  pickup_poses.append(Vector4(pivot,reach,fore,wrist))
  pickup_accents.append(Vector4(catch,recoil,sway,smoothstep(.08,.94,pivot)))

func draw_pickup(s:Node2D,foot:Vector2,height:float,hand:int,facing:int,age:float,tint:Color,traits:Array)->Vector2:
 var cursor:float=clampf(age/Game.SoulFlight.DURATION,0.,1.)*(PICKUP_FRAMES-1)
 var i0:int=mini(floori(cursor),PICKUP_FRAMES-2)
 var pose:Vector4=pickup_poses[i0].lerp(pickup_poses[i0+1],cursor-i0)
 var accent:Vector4=pickup_accents[i0].lerp(pickup_accents[i0+1],cursor-i0)
 var pivot:float=pose.x
 var reach:float=pose.y
 var fore:float=pose.z
 var wrist:float=pose.w
 var catch:float=accent.x
 var hair:int=s.game.profile.get("mfu_hair",0)
 if pivot<.95:
  var frame:int=floori(pivot*5.)
  var turn:=Transform2D(0.,Vector2(facing,1.)*(height/839.),0.,foot)
  s.pose_transform(turn)
  s.actor_region(BACK_TURN,Rect2(-160,-867,320,880),Rect2(frame*320,0,320,880),tint)
  if hair>0:
   var dye:Color=Color(Portrait.hair_color(Game.HAIR,traits[5]),tint.a)
   var head:=turn*Transform2D(0.,Vector2.ONE*1.82,0.,Vector2(0,-784))
   if frame<2:
    s.pose_transform(head.translated_local(Vector2(-197,-55)))
    s.mfu_hair.draw(s.canvas,hair,dye,s.MfuPose.IDLE,0,true)
   else:
    draw_back_hair(s,head,hair,dye)
  s.pose_transform(Transform2D.IDENTITY)
  var palm_pos:Vector2=TURN_PALMS[frame]
  if frame==4:
   palm_pos.x*=hand*facing
  return turn*(palm_pos-Vector2(0,867))
 var scale_px:float=height/1318.
 var body:=Transform2D(0.,Vector2(hand,1.)*scale_px,0.,foot).translated_local(Vector2(-502,-1353))
 # El peso pasa al pie adelantado mientras el talón de apoyo sigue en el suelo.
 var lean:float=.021*reach+.006*catch-.014*accent.y-.008*sin(PI*pivot)
 body.y.x-=hand*scale_px*lean
 body.origin.x+=hand*scale_px*lean*1353.
 var settle:float=.018*sin(PI*pivot)-.006*reach+.012*accent.y
 body.y.y-=scale_px*settle
 body.origin.y+=scale_px*settle*1353.
 var width:float=.76+.24*accent.w
 body.origin.x+=body.x.x*502.*(1.-width)
 body.x.x*=width
 var c:Node2D=s.canvas
 s.pose_transform(body)
 c.draw_colored_polygon(pickup_body,tint,body_uv,PICKUP)
 var shoulder:=Vector2(566,303)
 var elbow:=Vector2(699,405)
 var swing:float=lerpf(.73,.045,reach)-.04*catch+.08*accent.y
 var lift:float=.025*(1.-fore)-.24*fore-.13*sin(PI*fore)-.11*catch
 var upper:=Transform2D(swing,shoulder).translated_local(-shoulder)
 var lower:=Transform2D(swing+lift,upper*elbow).translated_local(-elbow)
 var joint:Vector2=lower*Vector2(855,506)
 var palm:=Transform2D(.035*(1.-wrist)-.13*wrist-.09*catch,joint).translated_local(-joint)
 for i:int in range(2,arm_points.size()):
  var point:Vector2=pickup_arm[i]
  var bent:Vector2=(upper*point).lerp(lower*point,smoothstep(625.,770.,point.x))
  arm_points[i]=bent.lerp(palm*bent,smoothstep(810.,885.,point.x))
 arm_color[0]=tint
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),arm_indices,arm_points,arm_color,arm_uv,PackedInt32Array(),PackedFloat32Array(),PICKUP.get_rid())
 if hair>0:
  var dye:Color=Color(Portrait.hair_color(Game.HAIR,traits[5]),tint.a)
  var head:=Transform2D(accent.z,Vector2(2.9/width,2.95),0.,Vector2(478,124))
  draw_back_hair(s,body*head,hair,dye)
 s.pose_transform(Transform2D.IDENTITY)
 return body*palm*lower*Vector2(905,510)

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

func draw_mfu_hair(s:Node2D,head:Transform2D,index:int,dye:Color)->void:
 if s.mfu_hair.style!=index:
  s.mfu_hair.sheet=load(s.mfu_hair.path(index))
  s.mfu_hair.style=index
 var hair:Texture2D=s.mfu_hair.sheet
 var center:Vector2=Vector2(197,55)
 var uv:=Transform2D(0.,Vector2.ONE/hair.get_size(),0.,Vector2(8,2)+center/hair.get_size())
 s.pose_transform(head)
 for side:int in SIDES:
  if side==1 and index in [5,7,9]:
   var crown:=Transform2D(0.,Vector2(.52,.38),0.,Vector2(8.7,14))
   s.canvas.draw_colored_polygon(crown*tied_nape,dye,uv*tied_nape,hair)
   continue
  var mount:=Transform2D(0.,Vector2(side*.43,.39),0.,Vector2(side*7.,14))
  if index==7: mount.x.x*=.85
  s.canvas.draw_colored_polygon(mount*nape,dye,uv*nape,hair)

func draw(s:Node2D,foot:Vector2,flight:Game.SoulFlight)->Vector2:
 var g:Game=s.game
 var traits:Array=s.appearance()
 var age:float=flight.elapsed
 var turn:float=smoothstep(.04,Game.SoulFlight.TURN,age)*(1.-smoothstep(1.62,1.96,age))
 var reach:float=smoothstep(.25,.78,age)*(1.-smoothstep(Game.SoulFlight.TAKE,1.73,age))
 reach*=1.-.09*smoothstep(.94,Game.SoulFlight.TAKE,age)
 var hand:int=-int(flight.direction)
 var facing:int=flight.original_side
 var beta:bool=g.playing_beta()
 var style:int=traits[Game.CLOTHING] if g.is_mfu() else (4 if g.hero==1 else 0)
 if beta: style=5
 var plate:int=g.item(g.hero,2)
 var plates:bool=plate>0 or style in [3,4]
 var tint:Color=s.lighting(foot)
 var skin:Color=(Color(Game.MFU_SKIN) if beta else (Game.complexion(traits) if g.hero==0 else FORM_SKIN[g.hero]))*tint
 var metal:Color=s.METAL[plate]*tint
 var cloth:Color=(FABRIC[style] if g.hero==0 else FORM_CLOTH[g.hero])*tint
 if plate>0: cloth=Color("484456")*metal
 var h:float=s.SIZE[g.hero]*s.u*(traits[13]/175. if g.hero==0 else 1.)
 if beta and not plates:
  return draw_pickup(s,foot,h,hand,facing,age,tint,traits)
 var scale_px:float=h/210.
 var base:=Transform2D(0.,Vector2.ONE*scale_px,0.,foot-Vector2(0,h))
 var hips:=base*Transform2D(0.,Vector2(.67+.33*turn,1.),0.,Vector2(0,77))
 var c:Node2D=s.canvas
 if g.hero>=2:
  mantle(s,hips,g.hero,tint)
 elif beta and plates:
  var sheet:Texture2D=s.MFU_SHEETS[s.MfuPose.FRONT]
  var uv:=Transform2D(0.,Vector2.ONE/sheet.get_size(),0.,Vector2(62,0))
  var legs:=Transform2D(0.,Vector2.ONE*.25,0.,Vector2(-40,-83.75))
  s.pose_transform(hips)
  c.draw_colored_polygon(legs*mfu_legs,tint,uv*mfu_legs,sheet)
 elif not beta:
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
 var outline:PackedVector2Array=mfu_back if beta else back
 c.draw_colored_polygon(outline,skin if style==5 and not plates else cloth)
 c.draw_polyline(outline,INK,.5 if beta else .85,true)
 c.draw_line(Vector2(0,21),Vector2(0,34),skin.darkened(.16),11.,true)
 if g.hero>=2:
  c.draw_line(Vector2(-12,63),Vector2(12,65),cloth.darkened(.3),4.,true)
  c.draw_line(Vector2(-12,65),Vector2(12,67),cloth.lightened(.12),1.,true)
 elif style==5 and not plates:
  bare_back(c,skin,cloth)
 else:
  cuirass(c,plates,metal,cloth,s.GOLD*tint,tint)
 if g.is_mfu() and not beta:
  var gear:=Transform2D(-.18,Vector2.ONE*.089,0.,Vector2(-27.-18.*hand*turn,22.))
  weapon.id=traits[Game.INITIAL_WEAPON_INDEX]
  weapon.stowed(c,base*gear,g.item(0,0),tint)
 var head:=base*Transform2D(-.12*hand*reach,Vector2.ONE,0.,Vector2(facing*(1.-turn)*3.,shoulder_y-36.+reach*1.5))
 draw_head(s,head,skin,tint,traits,beta)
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

func draw_head(s:Node2D,head:Transform2D,skin:Color,tint:Color,traits:Array,beta:bool)->void:
 var g:Game=s.game
 var c:Node2D=s.canvas
 c.draw_set_transform_matrix(head)
 c.draw_circle(Vector2(0,14),11.,INK)
 c.draw_circle(Vector2(0,14),10.45,skin.darkened(.2))
 c.draw_circle(Vector2(0,12.7),9.2,skin)
 for ear:int in SIDES:
  c.draw_line(Vector2(ear*10.,13.),Vector2(ear*9.,18.),skin.darkened(.07),2.6,true)
 var cut:int=traits[4] if g.hero==0 else 3
 var bald:bool=(g.profile.get("mfu_hair",0)==0) if beta else cut==8
 var hood:int=g.item(g.hero,1)
 if not bald or hood>0:
  var hair:Color=Color("403349")*s.METAL[hood]*tint if hood else Portrait.hair_color(Game.HAIR,traits[5])*tint
  if beta and not hood:
   c.draw_circle(Vector2(0,13),10.7,hair.darkened(.32))
   draw_mfu_hair(s,head,g.profile.mfu_hair,hair)
   return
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


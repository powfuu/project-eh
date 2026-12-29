extends RefCounted

const Game=preload("res://scripts/game.gd")
const Duel=preload("res://scripts/duel.gd")
# Saved IDs in Game.ARMS, independent of gallery order.
enum { FISTS, AXE, GREAT, DAGGER, SWORD, BOW, BOOK, SHIELD, PISTOL, KATANA, DARK, BLOOD }
const MagicItems=preload("res://scripts/magic_items.gd")
const ART:=preload("res://art/ArmasOrigenCel.png")
const REGIONS:=[Rect2(64,81,197,318),Rect2(350,13,243,394),Rect2(703,3,160,415),Rect2(1025,41,141,343),
 Rect2(70,418,175,407),Rect2(375,420,169,395),Rect2(631,510,305,245),Rect2(989,415,213,404),
 Rect2(22,859,255,361),Rect2(417,829,87,421),Rect2(641,864,278,346),Rect2(955,870,288,344)]
const HEIGHTS:=[195.,1055.,1240.,435.,780.,900.,335.,670.,390.,935.,300.,325.]
# Grips are measured in source pixels. The two parts of paired weapons are
# drawn independently. Positive rotation brings an upright point forward.
const ANCHOR:=[Vector2(162,186),Vector2(471,254),Vector2(782,64),Vector2(1096,306),
 Vector2(158,748),Vector2(438,615),Vector2(783,680),Vector2(1096,627),
 Vector2(117,1135),Vector2(448,1158),Vector2(783,1031),Vector2(1095,1029)]
const GAP:=[0.,105.,68.,0.,0.,0.,0.,0.,0.,59.,0.,0.]
const EDGE:=[0.,660.,1084.,336.,633.,0.,0.,632.,0.,745.,0.,0.]
const DYE:=[Color.WHITE,Color("ffb0ac"),Color("b1dcff"),Color("e0bcff")]
const READY:=[Vector3(659,421,0.),Vector3(728,631,.84),Vector3(708,649,.63),
 Vector3(695,636,1.81),Vector3(726,588,.79),Vector3(805,590,.15),
 Vector3(743,630,.09),Vector3(675,642,1.94),Vector3(735,527,1.1),
 Vector3(717,661,.94),Vector3(718,585,0.),Vector3(707,623,0.)]
# Keep each weapon clear of the leading knee, including when jumping armed
# without striking. Coordinates are relative to the moving rib cage.
const AIR_READY:=[Vector3(636,322,0.),Vector3(682,418,.24),Vector3(681,376,.56),
 Vector3(651,611,1.72),Vector3(749,461,1.12),Vector3(658,444,.12),
 Vector3(659,507,.26),Vector3(677,563,1.62),Vector3(727,442,1.56),
 Vector3(752,523,1.02),Vector3(639,372,.24),Vector3(687,526,.35)]
var id:int
var weight:float
var guard:float
var snap:float
var load_weight:float
var follow:float
var shift:Vector2
var tilt:float
var spread:float
var attack:bool
var heavy:bool
var rise:bool
var thrust:bool
var shoot:bool
var phase:float
var hit:float
var release:float
var grip:Vector3
var off:Vector2
var clock:float
var base_pose:Vector3
var eclipse:bool
var flip_punch:bool
var power:bool
var aerial:bool
var flight:float
var bow_angle:float
var knife_angle:float
var aim:float
var torso_pitch:float

func prepare(g:Game,kind:int,live:bool,time:float,show_weapon:bool)->void:
 id=maxi(0,kind)
 clock=time
 attack=live and g.remaining("attack")>0.
 aerial=attack and g.duel.aerial
 flight=0.
 aim=g.duel.aim if aerial else 0.
 phase=g.phase() if attack else 0.
 heavy=attack and g.strong
 power=heavy or (attack and g.combo==3)
 eclipse=attack and g.duel.cut==Duel.Cut.ECLIPSE
 rise=eclipse or (attack and not heavy and g.combo==2)
 flip_punch=rise and id==FISTS
 hit=Duel.impact(heavy)
 shoot=attack and g.duel.ranged
 thrust=id in [FISTS,DAGGER,PISTOL] or (attack and not aerial and g.duel.cut in [Duel.Cut.LUNGE,Duel.Cut.REPLY])
 var raise_time:float=1.-g.remaining("guard_raise")/Game.PARRY_MOTION
 var counter:float=g.remaining("riposte")/.245
 guard=0.
 snap=0.
 if live and not attack:
  guard=smoothstep(.0,.21,raise_time)*(1.-smoothstep(.54,1.,raise_time))
  if counter>0.:
   guard=smoothstep(0.,.51,counter)
   snap=smoothstep(0.,.24,1.-counter)*smoothstep(.23,.76,counter)
 var draw:float=g.remaining("draw")/Game.DRAW_TIME
 var ready:float=smoothstep(0.,1.,1.-draw if g.axe_out else draw)
 if attack:
  ready=1. if g.follow_attack else smoothstep(0.,.136,phase)
 elif not g.axe_out: ready=maxf(ready,smoothstep(.015,.29,g.remaining("armed")))
 weight=maxf(guard,ready) if live else float(show_weapon)
 if live and g.remaining("dash")>0.:
  var roll:float=g.roll_progress()
  weight*=1.-smoothstep(0.,.17,roll)*(1.-smoothstep(.84,1.,roll))
 if live and g.remaining("heal")>0.:
  var sip:float=1.-g.remaining("heal")/.94
  weight*=1.-smoothstep(.0,.18,sip)*(1.-smoothstep(.83,1.,sip))
 var wind:float=smoothstep(0.,hit-.11,phase)
 var swing:float=smoothstep(hit-.135,hit+.038,phase)
 var reset:float=smoothstep(hit+(.20 if power else .115),.98 if power else .81,phase)
 load_weight=wind*(1.-swing)
 follow=swing*(1.-reset)
 var reach:float=.34 if shoot else 1.
 shift=Vector2(((-107. if power else -57.)*load_weight+(149. if power else 94.)*follow)*reach,
   (83. if power else 42.)*load_weight+(123. if power else 61.)*follow)
 shift+=Vector2(-19.*weight+guard*38.+77.*snap,23.*weight+67.*guard)
 tilt=load_weight*(.18 if rise else (-.22 if power else -.115))
 tilt+=follow*(.35 if power else (.105 if rise else .23))*reach
 tilt+=guard*.075+snap*.137
 spread=50.*weight+guard*75.+(201. if power else 119.)*maxf(wind*(1.-reset),follow)*reach
 release=smoothstep(hit-.018,hit+.056,phase)
 if eclipse and not shoot:
  shift.y+=61.*load_weight-118.*follow
  tilt-=.34*follow
 if aerial:
  # Wind up against the jump, then drive the shoulders through the cut.
  # The legs absorb the landing without a second ground lunge.
  var mass:float=1. if id in [AXE,GREAT] else (.68 if id in [SWORD,SHIELD,KATANA] else .4)
  shift.x*=.45
  shift.y*=.54
  tilt=-(.13+.25*mass)*load_weight+(.17+.14*mass+.08*float(power))*follow
  if shoot: tilt=-.16*load_weight+(.22*aim-.1)*follow

func pose(g:Game,pitch:float,step:float,cycle:float,air:float)->void:
 torso_pitch=pitch
 flight=air
 bow_angle=0.
 knife_angle=1.34 if attack and not shoot else .63
 base_pose=READY[id]
 var beat:float=cycle*TAU*2.
 base_pose+=Vector3(11.*cos(beat-.4),-72.+17.*cos(beat-1.6),-.21+.045*sin(beat-1.8))*step
 base_pose.y+=sin(clock*3.)*5.
 base_pose.z-=.64*pitch
 base_pose=base_pose.lerp(AIR_READY[id],air)
 grip=base_pose
 off=Vector2(756,529)
 if attack:
  grip=cut(phase)
  if g.linked_phase>0. and phase<.23 and not shoot and not aerial:
   var current_rise:bool=rise
   var current_power:bool=power
   rise=g.combo==3
   power=false
   grip=cut(g.linked_phase).lerp(grip,smoothstep(0.,.23,phase))
   rise=current_rise
   power=current_power
 if guard>0.:
  var sweep:float=1.-g.remaining("guard_raise")/Game.PARRY_MOTION
  var turn:float=smoothstep(.075,.52,sweep)
  var parry:=Vector3(668.+108.*turn+61.*snap,456.-66.*turn-74.*snap,-.32+.94*turn+.37*snap)
  grip=grip.lerp(parry,guard)
  off=off.lerp(Vector2(868.+54.*snap,406.-72.*snap),guard)
 if GAP[id]>0.:
  off=Vector2(grip.x,grip.y)+Vector2.UP.rotated(grip.z)*GAP[id]
  return
 match id:
  FISTS:
   off=off.lerp(Vector2(691,362),follow)
   off=off.lerp(Vector2(611,310),air)
   if flip_punch:
    off=Vector2(grip.x+52.,grip.y)
    grip=Vector3(636,375,0.)
  DAGGER,SWORD:
   off=off.lerp(Vector2(719,454),weight)
   off=off.lerp(Vector2(840,449),load_weight).lerp(Vector2(332,798),follow)
   if aerial: off=off.lerp(Vector2(86,716),follow*air)
  SHIELD:
   off=off.lerp(Vector2(846,509),1.-guard).lerp(Vector2(719,720),follow)
   off=off.lerp(Vector2(792,343),air*(1.-follow*.7))
  BOW:
   # Far hand holds the riser. Near hand draws to the cheek then releases.
   var draw:float=smoothstep(.01,hit-.061,phase)
   var hold:float=draw*(1.-smoothstep(hit+.1,.9,phase))
   var rest:=Vector2(782,587).lerp(Vector2(808,422),air)
   off=rest.lerp(Vector2(954,376),hold)
   off=off.lerp(Vector2(854,422),guard)
   var pull:Vector2=off-Vector2(172.+(244. if aerial and heavy else 202.)*hold,0.)
   pull=pull.lerp(Vector2(491,380),release*hold)
   bow_angle=-pitch*air*.55
   if aerial:
    bow_angle=lerpf(bow_angle,aim-pitch,hold)
    var joint:=Vector2(482,404)
    off=joint+(off-joint).rotated(bow_angle)
    pull=joint+(pull-joint).rotated(bow_angle)
   else:
    pull=off+(pull-off).rotated(bow_angle)
   grip=Vector3(pull.x,pull.y,0.)
  PISTOL:
   off=Vector2(803,716).lerp(Vector2(901,459),guard)
   off=off.lerp(Vector2(697,660),air)
   if attack and not shoot:
    knife_angle=grip.z if aerial else 1.34
    off=Vector2(grip.x+44.,grip.y)
    grip=Vector3(637,541,.1)
   elif aerial:
    off=off.lerp(Vector2(392,807),follow)
    knife_angle+=follow*.77
  BOOK,DARK,BLOOD:
   off=Vector2(801,594).lerp(Vector2(875,493),guard)
   off=off.lerp(Vector2(836,502),load_weight).lerp(Vector2(742,659),follow)
   if aerial:
    var support:Vector2=Vector2(754,536) if id==BOOK else (Vector2(601,277) if id==DARK else Vector2(617,599))
    off=off.lerp(support,air*(.42+.58*load_weight))
    off=off.lerp(Vector2(657,390) if id==BOOK else Vector2(692,489),follow)

func cut(t:float)->Vector3:
 var wind:float=smoothstep(0.,hit-.115,t)
 var recover:float=smoothstep(hit+(.20 if power else .126),.99 if power else .82,t)
 var wind_pose:=Vector3(666,119,-.66)
 var contact:=Vector3(893,415,1.25)
 var end:=Vector3(720,716,2.14)
 if power:
  wind_pose=Vector3(576,38,-1.12)
  contact=Vector3(888,358,1.21)
  end=Vector3(723,709,2.19)
 if rise:
  wind_pose=Vector3(566,783,2.55)
  contact=Vector3(885,460,1.41)
  end=Vector3(676,121,-.21)
 if thrust:
  wind_pose=Vector3(492,633,.97)
  contact=Vector3(913,397,1.29)
  end=Vector3(909,451,1.42)
 if shoot:
  wind_pose=Vector3(595,500,.83)
  contact=Vector3(890,398,1.47)
  end=Vector3(767,334,1.09)
 if aerial:
  # The trail samples this same path at previous phases. Both hands
  # are solved from its grip, never from independent screen offsets.
  match id:
   FISTS:
    wind_pose=Vector3(406,567,1.1)
    contact=Vector3(875,596,1.97)
    end=Vector3(774,718,2.24)
   AXE:
    wind_pose=Vector3(609,21,-.8)
    contact=Vector3(803,496,1.55)
    end=Vector3(641,722,2.43)
   GREAT:
    wind_pose=Vector3(352,61,-.87)
    contact=Vector3(813,424,1.51)
    end=Vector3(712,427,1.62).lerp(Vector3(592,651,2.45),flight)
   DAGGER,PISTOL:
    wind_pose=Vector3(600,331,.86)
    contact=Vector3(847,586,1.65)
    end=Vector3(742,694,1.97)
   SWORD:
    wind_pose=Vector3(619,65,-.69)
    contact=Vector3(858,523,1.67)
    end=Vector3(559,796,2.72)
   SHIELD:
    wind_pose=Vector3(478,618,.73)
    contact=Vector3(880,560,1.84)
    end=Vector3(787,674,2.07)
   KATANA:
    wind_pose=Vector3(566,52,-.96)
    contact=Vector3(809,542,1.75)
    end=Vector3(535,775,2.86)
  if shoot:
   var direction:float=aim-torso_pitch
   var wrist:=Vector2(420,411)+Vector2(469,0).rotated(direction)
   contact=Vector3(wrist.x,wrist.y,PI*.5+direction)
   match id:
    PISTOL:
     wind_pose=Vector3(593,415,.94)
     end=contact+Vector3(-84,-98,-.53)
    BOOK:
     wind_pose=Vector3(657,355,.41)
     end=contact+Vector3(-98,-54,-.22)
    DARK:
     wind_pose=Vector3(506,134,-.46)
     end=contact+Vector3(-40,-113,-.24)
    BLOOD:
     wind_pose=Vector3(513,708,1.64)
     end=contact+Vector3(-141,18,.45)
   if power:
    wind_pose.y-=69.
    end+=Vector3(-34,-37,-.16)
  else:
   # Extra wind-up for a heavy blow, without extending either arm.
   if power:
    wind_pose.x-=70.
    wind_pose.z-=.36
    contact.z+=.08
   contact.z+=.19*flight
 # Use a non-zero angular velocity at contact. Each cut crosses its
 # attack line on the exact normalised tick that resolves damage.
 var start:Vector3=base_pose.lerp(wind_pose,wind)
 var u:float=clampf((t-hit+.127)/.127,0.,1.)
 var v:float=clampf((t-hit)/.143,0.,1.)
 if shoot:
  u=smoothstep(hit-.16,hit-.026,t)
  v=smoothstep(hit,hit+.12,t)
 var pose_at:Vector3=start.lerp(contact,u*u*(2.-u)).lerp(end,v*(1.+v-v*v))
 pose_at.y+=sin(PI*recover)*(42. if power else 23.)
 return pose_at.lerp(base_pose,recover)

func hand(i:int)->Vector2:
 if i==0: return off
 return Vector2(grip.x,grip.y)+Vector2.DOWN.rotated(grip.z)*GAP[id]

func closed(i:int)->bool:
 if weight<.01: return false
 if id in [DARK,BLOOD,BOOK]: return false
 return i==1 or id not in [DAGGER,SWORD]

func draw_part(c:Node2D,base:Transform2D,kind:int,tint:Color)->void:
 var src:Rect2=REGIONS[kind]
 var scale:float=HEIGHTS[kind]/src.size.y
 var angle:float=0.
 var item:=MagicItems.origin(kind)
 if item>=0:
  c.draw_set_transform_matrix(base)
  MagicItems.draw(c,item,Rect2((src.position-ANCHOR[kind])*scale,src.size*scale),clock,tint)
  return
 match kind:
  GREAT:
   # Lengthen only the wrapped leather. Preserve the full guard, blade
   # and pommel at their painted aspect ratio.
   c.draw_set_transform_matrix(base*Transform2D(PI,Vector2.ZERO))
   var blade:=Rect2(703,95,160,323)
   var leather:=Rect2(703,47,160,48)
   var pommel:=Rect2(703,3,160,44)
   c.draw_texture_rect_region(ART,Rect2(-79.*scale,131.,160.*scale,323.*scale),blade,tint)
   c.draw_texture_rect_region(ART,Rect2(-79.*scale,-132.,160.*scale,264.),leather,tint)
   c.draw_texture_rect_region(ART,Rect2(-79.*scale,-131.-44.*scale,160.*scale,44.*scale),pommel,tint)
   return
  KATANA: angle=-.138
  PISTOL:
   src=Rect2(22,859,162,361)
   angle=-.184
  SHIELD: src=Rect2(989,493,213,326)
  BOW:
   # The string is redrawn between the nocks and the actual fingertips.
   src=Rect2(375,420,135,395)
   base=base.scaled_local(Vector2(-1.,1.))
 c.draw_set_transform_matrix(base*Transform2D(angle,Vector2.ZERO))
 c.draw_texture_rect_region(ART,Rect2((src.position-ANCHOR[kind])*scale,src.size*scale),src,tint)

func stowed(c:Node2D,body:Transform2D,metal:int,tint:Color)->void:
 if id==FISTS or weight>=1.: return
 var shade:=Color(tint*DYE[metal],tint.a*(1.-smoothstep(.04,.64,weight)))
 if id in [DAGGER,PISTOL,BOOK,DARK,BLOOD]:
  draw_part(c,body*Transform2D(PI+.28,Vector2(331,871)),id,shade)
 elif id==SHIELD:
  draw_part(c,body*Transform2D(.22,Vector2(286,571)),SHIELD,shade)
 else:
  draw_part(c,body*Transform2D(PI+.31,Vector2(288,410) if id!=BOW else Vector2(222,681)),id,shade)

func held(c:Node2D,body:Transform2D,hands:Array[Vector2],metal:int,tint:Color)->void:
 if weight<=0. or id==FISTS: return
 var shade:=Color(tint*DYE[metal],tint.a*smoothstep(.06,.68,weight))
 var near:Vector2=hands[1]
 var far:Vector2=hands[0]
 var pivot:Vector2=near.lerp(far,.5) if GAP[id]>0. else near
 var angle:float=grip.z
 match id:
  SHIELD:
   draw_part(c,body*Transform2D(.1-.24*guard,far),SHIELD,shade)
   draw_part(c,body*Transform2D(angle,near),SWORD,shade)
  PISTOL:
   draw_part(c,body*Transform2D(angle,near),PISTOL,shade)
   var knife:=Rect2(178,894,99,297)
   c.draw_set_transform_matrix(body*Transform2D(knife_angle,far))
   c.draw_texture_rect_region(ART,Rect2((knife.position-Vector2(225,1126))*1.28,knife.size*1.28),knife,shade)
  BOW:
   var bow:=body*Transform2D(bow_angle,far)
   draw_part(c,bow,BOW,shade)
   c.draw_set_transform_matrix(bow)
   var nock:=(near-far).rotated(-bow_angle).lerp(Vector2(-172,0),release)
   c.draw_polyline(PackedVector2Array([Vector2(-156,-430),nock,Vector2(-156,428)]),shade*Color("f7dbad"),5.,true)
   if phase<hit:
    c.draw_line(nock,Vector2(138,0),shade,8.,true)
    spike(c,Vector2(173,0),Vector2.RIGHT,61.,shade)
  BOOK,DARK,BLOOD:
   var float_at:=far-Vector2(-75.,171.+11.*sin(clock*4.))
   var spin:float=.083*sin(clock*2.)
   if aerial:
    float_at+=Vector2(-66.,-33.)*load_weight+Vector2(45.,33.)*follow
    spin+=(-.31*load_weight+.21*follow)*(1. if id!=BLOOD else -1.)
   draw_part(c,body*Transform2D(spin,float_at),id,shade)
  _: draw_part(c,body*Transform2D(angle,pivot),id,shade)

static func spike(c:Node2D,tip:Vector2,direction:Vector2,length:float,color:Color)->void:
 var tail:Vector2=tip-direction*length
 var normal:Vector2=direction.orthogonal()*minf(24.,length*.28)
 c.draw_colored_polygon(PackedVector2Array([tip,tail+normal,tail-normal]),color)

func muzzle()->Vector2:
 match id:
  BOW: return off
  PISTOL: return hand(1)+Vector2(0,-284).rotated(grip.z)
  _: return hand(1)+Vector2(53,-12)

func trail(c:Node2D,body:Transform2D,ink:Color)->void:
 if not attack or shoot: return
 var age:float=phase-hit
 if age<-.13 or age>.23: return
 var fade:float=smoothstep(-.13,-.055,age)*(1.-smoothstep(.084,.23,age))
 c.draw_set_transform_matrix(body)
 if thrust:
  var ray:Vector2=Vector2.RIGHT.rotated(-tilt-.04)
  if aerial: ray=Vector2.UP.rotated(knife_angle if id==PISTOL else cut(phase).z)
  var origin:=hand(0) if flip_punch or id==PISTOL else hand(1)
  var length:float=794. if power else 601.
  if aerial: length=(393. if id==FISTS else 510.)*(1.16 if power else 1.)
  var tip:Vector2=origin+ray*length*smoothstep(-.102,.015,age)
  if origin.distance_squared_to(tip)>1.:
   c.draw_line(origin,tip,Color(ink,.3*fade),73. if power else 44.,true)
   c.draw_line(origin,tip,Color(ink,fade),21.,true)
   c.draw_line(origin,tip,Color(Color.WHITE,fade),7.,true)
  return
 var previous:=Vector2.ZERO
 for i:int in range(19):
  var fraction:float=i/18.
  var last:=cut(phase-(1.-fraction)*(.127 if power else .093))
  var point:=Vector2(last.x,last.y)+Vector2(0,-EDGE[id]).rotated(last.z)
  if i and previous.distance_squared_to(point)>.4:
   c.draw_line(previous,point,Color(ink,.25*fade*fraction),(143. if power else 89.)*fraction,true)
   c.draw_line(previous,point,Color(ink,.83*fade*fraction),(54. if power else 32.)*fraction,true)
   c.draw_line(previous,point,Color(Color.WHITE,fade*fraction),11.*fraction,true)
  previous=point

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
var dip:float=0.
var shorten:float=0.
var torso_pitch:float
var katana:bool
var recoil:float
var clash:float
var sunder:bool

func prepare(g:Game,kind:int,live:bool,time:float,show_weapon:bool)->void:
 id=maxi(0,kind)
 katana=live and id==KATANA and g.is_mfu()
 sunder=katana and g.duel.cut==Duel.Cut.SUNDER
 recoil=0.
 clash=0.
 clock=time
 attack=live and g.remaining("attack")>0.
 aerial=attack and g.duel.aerial
 flight=0.
 aim=g.duel.aim if aerial else 0.
 phase=g.weapon_phase() if attack else 0.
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
 if katana and not attack:
  var hurt:float=1.-g.remaining("flinch")/.32
  recoil=smoothstep(0.,.11,hurt)*(1.-smoothstep(.26,.97,hurt))
  if counter>0.:
   clash=1.-counter
   snap=smoothstep(0.,.21,clash)*(1.-smoothstep(.24,.83,clash))
  elif g.remaining("guard_raise")>0.:
   guard=smoothstep(-.05,.14,raise_time)*(1.-smoothstep(.53,1.,raise_time))
 var draw:float=g.remaining("draw")/Game.DRAW_TIME
 var ready:float=smoothstep(0.,1.,1.-draw if g.axe_out else draw)
 if attack:
  ready=1. if g.follow_attack else smoothstep(0.,.136,phase)
 elif not g.axe_out: ready=maxf(ready,smoothstep(.015,.29,g.remaining("armed")))
 weight=maxf(guard,ready) if live else float(show_weapon)
 if katana:
  if attack or g.remaining("flinch")>0.: weight=1.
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
 if katana:
  # Transferir el peso antes del filo y absorber el retroceso con la rodilla.
  shift+=Vector2(-36.,46.)*load_weight+Vector2(24.,37.)*follow
  shift+=Vector2(-72.,48.)*guard+Vector2(48.,-30.)*snap
  tilt+=.10*load_weight if rise else -.075*load_weight
  tilt+=.06*follow-.12*guard-.17*snap
  spread+=42.*guard+32.*recoil
 release=smoothstep(hit-.018,hit+.056,phase)
 # Recoger los codos al usar el espadón con una estatura alta. La
 # constitución del personaje no aumenta el alcance de la misma arma.
 shorten=0.
 if attack and not aerial and id==GREAT:
  shorten=maxf(0.,1.-1./g.combat_scale())*(1710. if not power else 1020.)
 # La cadera y el hombro acompañan la bajada de ambas manos.
 dip=0.
 if attack and g.duel.low_cut>0.:
  dip=g.duel.low_cut*smoothstep(0.,hit,phase)*(1.-smoothstep(hit+.10,.85,phase))
  if id==GREAT: dip*=.72
  shift.y+=(236. if eclipse else (154. if id in [FISTS,DAGGER,PISTOL] else 105.))*dip
  tilt+=.36*dip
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
  if katana:
   parry=Vector3(758.+68.*turn,575.-72.*turn,.42-.52*turn)
   if g.remaining("riposte")>0.:
    parry=Vector3(827.,504.,-.1).lerp(Vector3(723.,239.,.85),snap)
  grip=grip.lerp(parry,guard)
  off=off.lerp(Vector2(868.+54.*snap,406.-72.*snap),guard)
 if recoil>0.:
  grip=grip.lerp(Vector3(636,774,2.38),recoil)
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

# Centro de las dos manos y ángulo en el espacio del pecho.
func katana_cut(t:float)->Vector3:
 var load_pose:=Vector3(655,232,-.38)
 var strike:=Vector3(882,423,1.36)
 var finish:=Vector3(688,722,2.12)
 if aerial:
  load_pose=Vector3(495,58,-1.23) if heavy else Vector3(626,111,-.71)
  strike=Vector3(819,556,1.98 if heavy else 1.77)
  finish=Vector3(583,744,2.19+.45*flight)
 elif thrust:
  load_pose=Vector3(520,589,1.36)
  strike=Vector3(883,395,1.25)
  finish=Vector3(864,476,1.31)
 elif rise:
  load_pose=Vector3(542,744,2.55) if eclipse else Vector3(673,714,2.17)
  strike=Vector3(882,480,1.43)
  finish=Vector3(645,117,-.5) if eclipse else Vector3(713,204,.05)
 elif power:
  load_pose=Vector3(436,52,-1.52) if sunder else Vector3(564,67,-1.04 if heavy else -.66)
  strike=Vector3(871,386,1.24)
  finish=Vector3(674,704,1.91)
 strike.y+=70.*dip
 strike.z+=.12*dip
 finish.z-=.52*dip
 # El corte cruza el contacto sin detenerse. La punta queda atrás al recoger.
 var wind:float=smoothstep(0.,hit-(.17 if heavy else .15),t)
 var before:float=clampf((t-hit+.15)/.15,0.,1.)
 var after:float=clampf((t-hit)/.156,0.,1.)
 var result:Vector3=base_pose.lerp(load_pose,wind).lerp(strike,before*before*(2.-before))
 result=result.lerp(finish,after*(1.+after-after*after))
 var recover:float=smoothstep(hit+(.235 if power else .185),.99,t)
 result=result.lerp(base_pose,recover)
 result.y+=sin(PI*recover)*54.
 result.z+=sin(PI*recover)*(-.22 if rise else .18)
 return result

func cut(t:float)->Vector3:
 if katana: return katana_cut(t)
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
 # Recoger primero el espadón para que la punta no atraviese el piso.
 if not aerial and not shoot and not thrust and not rise:
  if not power: contact.z+=.15
  if id==GREAT: end.z-=.107+.61*dip
  else: end.z-=.51*dip
 if dip>0.:
  contact.y+=70.*dip
  contact.z+=.12*dip
 if shorten>0.:
  var back:=Vector2.LEFT.rotated(-torso_pitch)*shorten
  contact+=Vector3(back.x,back.y,0.)
  end+=Vector3(back.x,back.y,0.)*.65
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
 if katana and clash>0. and clash<.78:
  c.draw_set_transform_matrix(body*Transform2D(angle,pivot))
  var spark:=Vector2(0,-328)
  var flash:float=1.-smoothstep(.0,.78,clash)
  for i:int in 9:
   var ray:=Vector2.from_angle(2.4*i-.7)
   var extent:float=148.+float(i%4)*86.
   var tip:Vector2=spark+ray*extent*sqrt(clash)
   spike(c,tip,ray,extent*.29*flash,Color(Color.AQUAMARINE,flash))
  c.draw_line(Vector2(0,-104),Vector2(0,-719),Color(Color.WHITE,flash),13.,true)

static func spike(c:Node2D,tip:Vector2,direction:Vector2,length:float,color:Color)->void:
 var tail:Vector2=tip-direction*length
 var normal:Vector2=direction.orthogonal()*minf(24.,length*.28)
 c.draw_colored_polygon(PackedVector2Array([tip,tail+normal,tail-normal]),color)

func muzzle()->Vector2:
 match id:
  BOW: return off
  PISTOL: return hand(1)+Vector2(0,-284).rotated(grip.z)
  _: return hand(1)+Vector2(53,-12)

func edge_at(t:float)->Vector2:
 var pose_at:=cut(t)
 var blade:Vector2=Vector2(-15,-710) if katana else Vector2(0,-EDGE[id])
 return Vector2(pose_at.x,pose_at.y)+blade.rotated(pose_at.z)

# La estela señala el borde de la zona de daño, con la escala del personaje
# y la dirección de la cámara ya incluidas en la transformación.
func thrust_tip(body:Transform2D,origin:Vector2,limit:Vector2)->Vector2:
 var aim_ray:Vector2=Vector2.RIGHT.rotated(-tilt-.04+.48*dip)
 var advance:float
 if aerial:
  aim_ray=Vector2.UP.rotated(knife_angle if id==PISTOL else cut(phase).z)
  advance=(393. if id==FISTS else 510.)*(1.16 if power else 1.)
 else:
  var start:Vector2=body*origin
  var direction:=body.basis_xform(aim_ray)
  if is_zero_approx(direction.x): return origin
  advance=maxf(0.,(limit.x-start.x)/direction.x)
  if direction.y>0.: advance=minf(advance,maxf(0.,(limit.y-start.y)/direction.y))
 return origin+aim_ray*advance*smoothstep(-.102,.015 if aerial else .0,phase-hit)

# La cresta apunta al borde activo. La cola nace del recorrido de la
# hoja y la cabeza sigue unida a su punta al subir y al bajar.
static func crest(t:float,tail:Vector2,tip:Vector2,limit:Vector2)->Vector2:
 var side:float=2.*t-1.
 var x:float=lerpf(limit.x,tail.x if side<0. else tip.x,side*side)
 var rest:float=1.-t
 var factor:float=rest*rest*rest if tail.y<tip.y else rest*rest
 return Vector2(x,lerpf(tip.y,minf(tail.y,limit.y),factor))

func trail(c:Node2D,body:Transform2D,ink:Color,limit:Vector2)->void:
 if not attack or shoot: return
 var age:float=phase-hit
 if age<-.13 or age>.23: return
 var fade:float=smoothstep(-.13,-.055,age)*(1.-smoothstep(.084,.23,age))
 c.draw_set_transform_matrix(body)
 if thrust:
  var origin:=hand(0) if flip_punch or id==PISTOL else hand(1)
  var end:=thrust_tip(body,origin,limit)
  if origin.distance_squared_to(end)>1.:
   c.draw_line(origin,end,Color(ink,.3*fade),73. if power else 44.,true)
   c.draw_line(origin,end,Color(ink,fade),21.,true)
   c.draw_line(origin,end,Color(Color.WHITE,fade),7.,true)
  return
 var span:float=.127 if power else .093
 var weight_arc:float=0. if aerial else smoothstep(-.086,.0,age)*(1.-smoothstep(.0,.13,age))
 if katana:
  katana_trail(c,body,ink,limit,span,weight_arc,fade)
  return
 var tip:Vector2=body*edge_at(phase)
 var tail:Vector2=body*edge_at(phase-span)
 var local:=body.affine_inverse()
 var previous:=Vector2.ZERO
 for i:int in range(19):
  var fraction:float=i/18.
  var point:Vector2=edge_at(phase-(1.-fraction)*span)
  if weight_arc>0.:
   point=point.lerp(local*crest(fraction,tail,tip,limit),weight_arc)
  if i and previous.distance_squared_to(point)>.4:
   c.draw_line(previous,point,Color(ink,.25*fade*fraction),(143. if power else 89.)*fraction,true)
   c.draw_line(previous,point,Color(ink,.83*fade*fraction),(54. if power else 32.)*fraction,true)
   c.draw_line(previous,point,Color(Color.WHITE,fade*fraction),11.*fraction,true)
  previous=point

# Una sola curva continua para el reflejo y la penumbra del filo.
var arc_points:=PackedVector2Array()
var arc_colors:=PackedColorArray()

func katana_trail(c:Node2D,body:Transform2D,ink:Color,limit:Vector2,span:float,arc:float,fade:float)->void:
 const STEPS:=24
 if arc_points.is_empty():
  arc_points.resize(STEPS+1)
  arc_colors.resize(STEPS+1)
 var previous:Vector2=body*edge_at(phase-span)
 var current:Vector2=body*edge_at(phase)
 var local:=body.affine_inverse()
 for i:int in STEPS+1:
  var f:float=float(i)/STEPS
  var point:Vector2=edge_at(phase-span*(1.-f))
  if arc>0.:
   point=point.lerp(local*crest(f,previous,current,limit),arc)
  arc_points[i]=point
  arc_colors[i]=Color(ink,fade*f*.24)
 c.draw_polyline_colors(arc_points,arc_colors,83. if power else 56.,true)
 for i:int in STEPS+1:
  var f:float=float(i)/STEPS
  arc_colors[i]=Color(ink.lerp(Color.WHITE,f*f),fade*sqrt(f))
 c.draw_polyline_colors(arc_points,arc_colors,19. if power else 12.,true)

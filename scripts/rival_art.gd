extends RefCounted

const Impact=preload("res://scripts/impact_art.gd")
const Tactics=preload("res://scripts/rival_tactics.gd")
const FX=preload("res://scripts/combat_fx.gd")
const Stride=preload("res://scripts/rival_stride.gd")
const HuntArt=preload("res://scripts/homunculus_hunt.gd")
const Smear=preload("res://scripts/homunculus_smear.gd")
const Move=Tactics.Move
# Tintes de tinta por entrada del libro, en el mismo orden que las poses.
const INK:Array[Color]=[
 Color("fff3db"),Color("e9decd"),Color("d4e4dc"),Color("ebe6ff"),Color("c4dcff"),Color("ffc7bd"),
 Color("e2f5ef"),Color("efecff"),Color("c4ddcb"),Color("fdd3be"),Color("ffe5bf"),Color("ddd0c8"),
 Color("c0edff"),Color("cfebff"),Color("e4e6d3"),Color("ffded4"),Color("c6d3ef"),Color("b4e8e4"),
 Color("f5c2d4"),Color("e4ddfa"),Color("f8e5bb"),Color("ffe1ad"),Color("ffd4ad"),Color("ffe8ca"),
 Color("fff1dc"), Color("f8e1ff"), Color("e0efd4"), Color("ffe4ec"), Color("e0ebff"), Color("eedaff"),
 Color("e0f9f8"), Color("f5dcff"), Color("fde7e2"), Color("fff3ce"), Color("ffdbdb"), Color("e9e4ff"),
 Color("ffd5b5"), Color("d0f6ff"), Color("dcf0ff"), Color("dcfff8"), Color("f3deff"), Color("e2f4ca"),
 Color("ffdfca"), Color("fff1be"), Color("d6f3b2"), Color("ffe0d4"), Color("f4eafa"), Color("fff0cd"),
 Color("ffe2d7"), Color("cfeaff"), Color("edd3ff"), Color("fff2ca"), Color("ffd3c4"), Color("d3ffff"),
 Color.WHITE, Color.WHITE]
const MARK:Array[Color]=[
 Color("e6c997"),Color("ce9676"),Color("b6ce91"),HuntArt.RUBY,Color("b2caff"),Color("dd5359"),
 Color("9bdef0"),Color("d1b8ed"),Color("9db795"),Color("ed8962"),Color("e5ad68"),Color("be6459"),
 Color("a4ddfa"),Color("bef5fd"),Color("b7d5c9"),Color("ec7c74"),Color("beb5e4"),Color("5fdacb"),
 Color("ef9fb0"),Color("f8dfbb"),Color("ddb765"),Color("f1c474"),Color("ff853e"),Color("ef515e"),
 Color("e6ba71"), Color("c989bc"), Color("a8d69c"), Color("ff7658"), Color("9dc5e6"), Color("e87639"),
 Flames.EMERALD, Color("eeb159"), Color("f48d69"), Color("e8ad51"), Color("f04d65"), Color("d3c8ff"),
 Color("ff7127"), Color("5edad0"), Color("53caff"), Color("85ffdf"), Color("ffcc40"), Color("c0da62"),
 Color("e5754b"), Color("ffde60"), Color("a8df69"), Color("ff6253"), Color("ebdbb5"), Color("e8a952"),
 Color("ff733d"), Color("8be5ff"), Color("c87bff"), Color("ffc647"), Color("ff4056"), Color("54ebda"),
 Color("ffc47a"), Color("f1c398")]
const EYE:=[Vector2(168,46),Vector2(228,90),Vector2(307,57)]
const CHARCOAL:=Color("221926")
const IVORY:=Color("e7d4ae")
const CLAY:=Color("a97d5a")
const MASK:=[Vector2(-55,-27),Vector2(-25,-22),Vector2(-14,-29),Vector2(-6,-18),Vector2(9,-12),Vector2(24,7),Vector2(19,14),Vector2(8,10),Vector2(-1,17),Vector2(-19,6),Vector2(-28,-9)]
const PLATE:=[Vector2(-50,-25),Vector2(-24,-19),Vector2(-14,-26),Vector2(-7,-16),Vector2(8,-10),Vector2(21,6),Vector2(13,5),Vector2(1,-2),Vector2(-24,-10)]
const CHEEK:=[Vector2(-23,-7),Vector2(-7,1),Vector2(6,5),Vector2(-2,14),Vector2(-16,5)]
const CRACK:=[Vector2(-14,-25),Vector2(-15,-15),Vector2(-9,-12),Vector2(-12,-7),Vector2(-7,-4)]
const SLIT:=[Vector2(-8,-3),Vector2(6,1),Vector2(0,2)]
const SCARF:=[Vector2(-24,-9),Vector2(-55,-14),Vector2(-86,-4),Vector2(-112,-6),Vector2(-89,3),Vector2(-58,-7),Vector2(-31,-3)]

static func draco(canvas:Node2D,pose:int,heat:float)->void:
 # El origen local es el ojo. La placa rota deja el colmillo y la mandíbula libres.
 var ember:Color=MARK[22].lerp(Color("fff1a3"),heat)
 canvas.draw_colored_polygon(PackedVector2Array(SCARF),Color("702332"))
 canvas.draw_line(Vector2(-82,-4),Vector2(-55,-13),Color("c35c42"),1.6,true)
 canvas.draw_colored_polygon(PackedVector2Array(MASK),CHARCOAL)
 canvas.draw_colored_polygon(PackedVector2Array(PLATE),IVORY)
 canvas.draw_colored_polygon(PackedVector2Array(CHEEK),CLAY)
 canvas.draw_polyline(PackedVector2Array(CRACK),CHARCOAL,2.,true)
 canvas.draw_polyline(PackedVector2Array(CRACK),ember,.85,true)
 canvas.draw_line(Vector2(-38,-21),Vector2(-24,-17),Color("fff1c8"),1.4,true)
 canvas.draw_colored_polygon(PackedVector2Array(SLIT),ember)
 canvas.draw_circle(Vector2(-22,-7),3.,CHARCOAL,true,-1,true)
 canvas.draw_circle(Vector2(-22,-7),1.8,CLAY,true,-1,true)
 var cord:=Vector2(-22,-7)
 var seal:=cord+Vector2(-6-7*pose,25-3*pose)
 canvas.draw_line(cord,seal,Color("952f29"),2.,true)
 canvas.draw_arc(seal,4.,0.,TAU,16,CHARCOAL,4.,true)
 canvas.draw_arc(seal,4.,0.,TAU,16,IVORY,1.6,true)

static func fence(canvas:Node2D,e:Dictionary,p:Vector2,unit:float)->void:
 var raised:float=smoothstep(.0,.18,Tactics.FENCE_DURATION-e.fence)*smoothstep(.0,.15,e.fence)
 var active:bool=Tactics.parrying(e)
 var pulse:float=Motion.phase_at(minf(Tactics.FENCE_START-e.fence,e.fence-Tactics.FENCE_END)/.045).x
 var at:Vector2=p+Vector2(e.side*.32,-1.23)*unit
 var arc:Vector2=Vector2(e.side*.61,.84)*unit
 var edge:Color=FX.PEARL if active else Color.LIGHT_BLUE
 FX.crescent(canvas,at,arc,-1.24,1.24,unit*lerpf(.06,.14,pulse)*raised,Color(edge,raised))
 FX.crescent(canvas,at,arc*1.08,-1.05,1.05,unit*.035*raised,Color(Color.LIGHT_BLUE,raised))
 var tip:Vector2=at+Vector2(arc.x,unit*(e.fence-.25)*1.6)
 FX.star(canvas,tip,-.62*e.side,unit*lerpf(.22,.49,pulse)*raised,unit*.055*raised,Color(edge,raised))

static func cast_origin(e:Dictionary,id:int,p:Vector2,u:float,stride:Stride)->Vector2:
 var flow:Motion.Flow=e._flow
 var socket:Vector2=flow.muzzle if id==5 else flow.edge
 if socket.is_zero_approx() and stride!=null and stride.gauntlet!=null:
  socket=stride.gauntlet.pose*stride.focus
 return p+Vector2.UP*flow.altitude*u+socket*Vector2(signf(flow.heading),1.)*Motion.Game.ENEMY_HEIGHT[e.kind]*u

const Flames=preload("res://scripts/patriarch_flames.gd")
const Clip=Flames.Clip

static func channel(c:Node2D,source:Vector2,u:float,t:float,seconds:float,side:float,ink:Color)->void:
 var power:float=smoothstep(.01,.26,t)*(1.-smoothstep(.76,1.,t))
 var light:=Color(ink,power)
 Flames.cel(c,Clip.FIRE,source,Vector2(.66,.84)*u,seconds,light,side)
 Flames.cel(c,Clip.CRESCENT,source,Vector2.ONE*.67*u,seconds,Color(ink,power*.76),-side)
static func projectile(c:Node2D,e:Dictionary,p:Vector2,u:float,wind:float,hit:float,ink:Color,stride:Stride=null)->void:
 if e.spent: return
 var wave:bool=e.move==Move.WAVE
 var axis:Vector2=Vector2.RIGHT*Tactics.shot_direction(e)*u
 var y:float=-Tactics.shot_height(e)-e.get("effect_floor",0.)
 var at:Vector2=p+Vector2((Tactics.shot_x(e,hit)-e.x) if wind>=1. else e.side*Tactics.shot_start(e),y)*u
 var id:int=e.kind*3+e.form
 if wind<1. and e.has("_flow") and id!=Tactics.CROSSBOW:
  var focus:Vector2=cast_origin(e,id,p,u,stride)
  channel(c,focus,u,wind,wind*e.wind,e.side,ink)
  var release:float=smoothstep(.65,1.,wind)
  if id==Tactics.WIDOW: at=focus
  if release>0.:
   var tip:Vector2=focus.lerp(at,release)
   Flames.cel(c,Clip.CRESCENT,tip,Vector2.ONE*.48*u,wind*e.wind,Color(ink,release),e.side)
 if e.move==Move.BOLT and e.kind*3+e.form==Tactics.CROSSBOW:
  if wind<1.: return
  var tail:=at-axis*.46
  c.draw_line(tail,at,Color("1c191b"),u*.041)
  c.draw_line(tail,at,Color("aa8b65"),u*.019)
  FX.spike(c,at,-axis*.12,u*.039,Color("dad5ca"))
  for side:float in [-1.,1.]:
   c.draw_line(tail+axis*.13,tail+Vector2(0,side*.039*u),Color("b1a59b"),u*.021)
  return
 if hit>=1.: return
 if wind<1.: return
 var dir:=signf(axis.x)
 var distance:float=hit*(Tactics.SHAPE[e.move].x-Tactics.shot_start(e))
 var elapsed:float=hit*e.active
 var length:float=minf(1.54,.46+distance)
 if wave:
  Flames.cel(c,Clip.WAVE,at+Vector2.DOWN*.22*u,Vector2(length,.87)*u,elapsed,ink,dir)
 else:
  Flames.cel(c,Clip.SPEAR,at,Vector2(.64,length)*u,.13+elapsed,ink,dir,-dir*PI*.5)
  Flames.cel(c,Clip.CRESCENT,at-axis*.22,Vector2.ONE*.55*u,elapsed,ink,dir)
# Arista de tinta con núcleo incandescente y virutas tangenciales.
static func slash(c:Node2D,center:Vector2,radius:Vector2,phase:float,width:float,ink:Color,claws:int=1)->void:
 var fade:float=smoothstep(.0,.28,phase)*(1.-smoothstep(.59,1.,phase))
 if fade<.01: return
 var head:float=lerpf(-1.36,1.45,smoothstep(.0,.78,phase))
 var start:float=lerpf(-1.61,1.38,smoothstep(.28,1.,phase))
 for i:int in range(claws):
  var r:Vector2=radius*(1.-.085*i)
  var arc:float=head-i*.135
  FX.crescent(c,center,r*1.02,start,arc,width*fade*1.38,Color(CHARCOAL,.48*fade))
  FX.crescent(c,center,r,start,arc,width*fade,Color(ink,.95*fade))
  FX.crescent(c,center,r*.99,start+.12,arc,width*.36*fade,Color(FX.PEARL,fade))
  FX.crescent(c,center,r*1.045,start-.085,arc-.18,width*.12*fade,Color(ink,.9*fade))
 for i:int in range(12):
  var z:float=i/12.
  var a:float=lerpf(start,head,z)
  var radial:=Vector2.from_angle(a)*radius
  var tangent:=Vector2(-sin(a),cos(a))*radius
  var pos:Vector2=center+radial*(1.+(.2+.12*cos(42.*i))*phase)
  FX.spike(c,pos,-tangent*(.09+.13*(1.-z)),width*.151*fade,Color(ink if i%3 else FX.PEARL,fade))

# Señal común de todo el bestiario: el arma destella con la misma antelación
# que las garras del Homúnculo. Aprenderla sirve contra cualquier rival.
static func glint(c:Node2D,at:Vector2,side:float,flare:float,u:float,ink:Color)->void:
 # Una estrella de menos de un píxel no se puede triangular.
 if flare<=.12: return
 FX.star(c,at,-.62*side,u*.46*flare,u*.052*flare,Color(ink,flare))
 FX.star(c,at,-.62*side,u*.27*flare,u*.026*flare,Color(FX.PEARL,flare))

static func heavy_arc(canvas:Node2D,e:Dictionary,p:Vector2,unit:float,wind:float,hit:float,ink:Color)->void:
 var rising:bool=e.move==Move.RISE
 var quake:bool=e.move==Move.QUAKE
 var reach:float=Tactics.SHAPE[e.move].x*unit
 var at:Vector2=p+Vector2.UP*1.12*unit
 var tip:Vector2=p+Vector2(e.side*.49,-.48 if rising else -2.04)*unit
 var glow:float=smoothstep(.08,.92,wind)*(1.-smoothstep(.0,.36,hit))
 if glow>0.:
  if not rising:
   for i:int in range(5):
    var angle:float=wind*PI+i*TAU/5.
    var r:float=unit*(.08+.39*(1.-wind))
    canvas.draw_arc(tip,r,angle,angle+.62,8,Color(ink,glow),1.8,true)
  FX.star(canvas,tip,-.52*e.side,.52*unit*glow,unit*.064*glow,ink)
  FX.star(canvas,tip,-.52*e.side,.33*unit*glow,unit*.036*glow,FX.PEARL)
 if not quake:
  var arc:Vector2=Vector2(e.side*reach,unit*(-1.16 if rising else 1.12))
  slash(canvas,at,arc,.47*smoothstep(.7,1.,wind)+.53*hit,unit*(.179 if rising else .218),ink)

# El aviso viaja con la mano incluso cuando la criatura salta o se gira.
# Al descargar, las chispas se abren en la dirección del arma.
static func weapon_light(c:Node2D,rig:Stride,mount:Transform2D,id:int,e:Dictionary,u:float,impact:float,finish:float)->void:
 var wind:float=clampf(e.clock/impact,0.,1.)
 var release:float=clampf((e.clock-impact)/(finish-impact),0.,1.)
 var light:float=smoothstep(.22,.96,wind)*(1.-smoothstep(.04,.77,release))
 if light<=0. or e.bait>0.: return
 var hand:Transform2D=mount*rig.gauntlet.pose
 var tip:Vector2=hand*rig.focus
 var axis:Vector2=tip.direction_to(hand*rig.gauntlet.pivot)
 var ink:Color=Impact.tint(e.move,MARK[id])
 var magic:bool=Tactics.ranged(e.move) or e.move==Move.FROST
 if magic: return
 var width:float=u*light*.13
 if Tactics.charged(e.move) or e.move==Move.SLAM:
  for i:int in range(6):
   var ray:Vector2=axis.rotated(.57*sin(i*1.78))*u
   var t:float=fposmod(wind*1.6+i*.618,1.)
   Impact.mote(c,tip+ray*(.3*t-.13*release),-ray*.1,.015*u,ink,light*(1.-t))
 var angle:float=axis.angle()+wind*.55
 FX.star(c,tip,angle,width*1.4,width*.28,Color(ink,.86*light))
 FX.star(c,tip,angle,width,width*.12,Color(FX.PEARL,light))
 glint(c,tip,signf(mount.x.x),Motion.warning(e),u,ink)

# Las uñas del Homúnculo dibujan su propio tajo. La estela sigue el recorrido
# real de cada punta, así que alcance, dirección y ritmo se leen en la garra.
static func talon_track(e:Dictionary,stride:Stride,brow:Transform2D)->void:
 var at:float=Motion.attack_frame(e.clock,e.wind,Tactics.HOMUNCULUS,e.move)
 if at<Smear.FIRST_FRAME: return
 var flow:Motion.Flow=e._flow
 if flow.smear==null: flow.smear=Smear.new()
 var smear:Smear=flow.smear
 var side:float=-1. if flow.heading<0. else 1.
 var mount:=Transform2D(0.,Vector2(side,1.)*Motion.Game.ENEMY_HEIGHT[e.kind],0.,Vector2(e.x,-e.lift))
 smear.move=e.move
 smear.both=e.move in [Tactics.Hunt.PIN,Tactics.Hunt.SCISSORS]
 smear.gleam=smoothstep(9.,13.,at)*(1.-smoothstep(17.,21.,at))
 # Segundos que faltan para el contacto. El destello sube de golpe y se
 # apaga antes de que llegue la garra: es la señal para esquivar.
 var left:float=e.wind*(1.-e.clock/Motion.Game.CLAW_START)
 smear.flare=smoothstep(-Smear.CUE-.04,-Smear.CUE,-left)*smoothstep(Smear.CUE-.13,Smear.CUE,left)
 smear.record(flow.time,smoothstep(14.,18.,at)*(1.-smoothstep(25.5,29.5,at)),mount,stride,brow)

# Se dibuja después de la heroína: el zarpazo cruza por delante de su cuerpo.
static func talon_slash(canvas:Node2D,e:Dictionary,origin:Vector2,unit:float)->void:
 var flow:Motion.Flow=e.get("_flow")
 if flow==null or flow.smear==null: return
 var side:float=-1. if flow.heading<0. else 1.
 flow.smear.present(canvas,Transform2D(0.,Vector2.ONE*unit,0.,origin),flow.time,side,MARK[Tactics.HOMUNCULUS].lerp(FX.RED,.62))

static func steel_trail(canvas:Node2D,e:Dictionary,p:Vector2,unit:float,ink:Color)->void:
 var flow:Motion.Flow=e._flow
 var side:float=-1. if flow.heading<0. else 1.
 var edge:Vector2=flow.edge*Vector2(side,1.)*Motion.Game.ENEMY_HEIGHT[e.kind]-Vector2.DOWN*flow.altitude
 if e.bait>0.:
  # El amago conserva el reflejo, sin núcleo marfil ni rastro de golpe.
  var show:float=sin(PI*clampf(e.bait/Tactics.bait_time(flow.id),0.,1.))
  FX.star(canvas,p+edge*unit,-.62*side,unit*.16*show,unit*.026*show,Color(ink,show))
  return
 glint(canvas,p+edge*unit,side,.51*Motion.warning(e),unit,ink)
 if flow.frame<12.: return
 if flow.smear==null: flow.smear=Smear.new()
 # Conservar las posiciones del filo en el mundo, incluso durante la zancada.
 var power:float=smoothstep(13.,18.,flow.frame)
 flow.smear.record_edge(flow.time,power,edge+Vector2.RIGHT*e.x,e.step,side)
 var view:=Transform2D(0.,Vector2.ONE*unit,0.,p-Vector2.RIGHT*e.x*unit)
 var width:float=.071 if e.move==Move.THRUST else (.136 if e.move==Move.SLAM else .105)
 var fade:float=1.-smoothstep(23.,27.,flow.frame)
 flow.smear.ribbon(canvas,view,flow.time,Vector3(Smear.NEAR,0.,width),ink,FX.PEARL,fade,Smear.STEEL_LIFE)

# El tajo sale del arma. El borde exterior conserva el alcance del golpe y la
# cabeza del arco sigue a la punta en cada pose, sin adelantarse ni flotar.
static func blade_slash(canvas:Node2D,e:Dictionary,id:int,p:Vector2,unit:float,ink:Color)->void:
 var at:float=Motion.attack_frame(e.clock,e.wind,id,e.move)
 var cut:float=smoothstep(16.,Motion.CONTACT,at)*(1.-smoothstep(25.,Motion.RELEASE,at))
 if Tactics.direct_strike(id,e.move):
  cut=smoothstep(19.,23.,at)*(1.-smoothstep(23.,31.,at))
 if cut<=.01: return
 var flow:Motion.Flow=e._flow
 var move:int=e.move
 var side:float=-1. if flow.heading<0. else 1.
 var tall:float=Motion.Game.ENEMY_HEIGHT[e.kind]*unit
 var foot:Vector2=p+Vector2.UP*flow.altitude*unit
 var tip:Vector2=foot+flow.edge*Vector2(side,1.)*tall
 var radius:float=Tactics.strike_shape(id,move).x*unit
 if (move==Move.THRUST and id!=Tactics.PORTER) or (move==Move.RUSH and id not in [Tactics.JAILER,Tactics.GHOUL]):
  # La estocada se prolonga desde la punta hasta el alcance real.
  var margin:float=.045 if Tactics.EDGE_REACH.has(id) else .25
  var length:float=maxf(margin*unit,radius-absf(tip.x-foot.x))
  var point:Vector2=tip+Vector2(side*length*cut,0.)
  Impact.trail(canvas,point,Vector2(-side*(length+.7*tall)*cut,0.),unit*.27*cut,ink,1.-cut,Impact.Layer.BEAM,id)
  FX.star(canvas,point,.13,unit*.3*cut,unit*.05*cut,Color(FX.PEARL,cut))
  for i:int in range(9 if move==Move.RUSH else 5):
   var t:float=fposmod(.618*i+.09*at,1.)
   var spark:Vector2=point+Vector2(-side*radius*t,unit*sin(i*8.)*(.06+.3*t))
   FX.spike(canvas,spark,Vector2(-side*radius*.3*cut,0.),unit*.022*cut,Color(ink,cut*(1.-t)))
  return
 var rise:float=-1. if move==Move.RISE or (id==27 and move==Move.SWEEP) else 1.
 var low:bool=move in [Move.LOW,Move.FEINT]
 var center:=Vector2(foot.x,foot.y-(.17 if low else .56)*tall)
 # Nace junto a la hoja y se abre hasta donde alcanza el golpe.
 var spread:float=lerpf(minf(absf(tip.x-foot.x),radius),radius,.6)
 var span:=Vector2(side*spread,rise*tall*(.2 if low else (.46 if move==Move.SWEEP else .74)))
 if id==Tactics.PORTER and move==Move.THRUST:
  # De la carga al contacto el borde avanza .85 y baja .22.
  span=Vector2(side*.85,.22)*unit
  center=tip-Vector2(span.x,0.)
 if id==Tactics.GHOUL:
  # Tres surcos desde la garra alta hacia el punto real de contacto.
  span=Vector2(side*.69,.74 if low else (.58 if move==Move.RUSH else .95))*unit
  center=tip-Vector2(span.x,0.)
 if id==Tactics.GRAVEDIGGER:
  # El arco corto termina en la punta del pico, incluso en el gancho.
  var trail_height:float=.72 if move==Move.SLAM else (.29 if low else .44)
  span=Vector2(side*.60,rise*trail_height)*unit
  center=tip-Vector2(span.x,0.)
 if id==Tactics.JAILER:
  # Una descarga corta deja la estela detrás de la cabeza de hierro.
  span=Vector2(side*.54,rise*(.76 if low else 1.18))*unit
  center=tip-Vector2(span.x,0.)
 var ray:Vector2=(tip-center)/span
 var head:float=clampf(ray.angle(),-1.5,1.35)
 var claws:int=3 if id in [5,Tactics.GHOUL] or (id!=27 and move in [Move.POUNCE,Move.DIVE]) else 1
 var width:float=unit*cut*(.075 if claws>1 else .15)
 for i:int in range(claws):
  var arc:Vector2=span*(1.-.085*i)
  var lead:float=head-.1*i
  var tail:float=lead-cut*(1.5-.12*i)
  FX.crescent(canvas,center,arc*1.02,tail,lead,width*1.4,Color(CHARCOAL,.5*cut))
  FX.crescent(canvas,center,arc,tail,lead,width,Color(ink,.95*cut))
  FX.crescent(canvas,center,arc*.99,tail+.1,lead,width*.36,Color(FX.PEARL,cut))
 for i:int in range(9):
  var a:float=lerpf(head-1.4*cut,head,i/9.)
  var spoke:=Vector2.from_angle(a)*span
  var tangent:=Vector2(-sin(a),cos(a))*span
  FX.spike(canvas,center+spoke*(1.03+.1*absf(sin(4.2*i))),-tangent*(.08+.1*(1.-i/9.)),width*.16,Color(ink if i%3 else FX.PEARL,cut))

static func veil_phase(e:Dictionary)->float:
 if e.has("veil_wind"): return -e.veil_wind/.32
 if e.get("veil_arrival",0.)>0.: return 1.-e.veil_arrival/.28
 if e.has("veil_target") and e.clock>=Motion.Game.CLAW_END:
  return inverse_lerp(Motion.Game.CLAW_END,1.16,e.clock)-1.
 return 1.

static func veil_opacity(phase:float)->float:
 return smoothstep(.015,.66,absf(phase))

static func veil_step(canvas:Node2D,e:Dictionary,p:Vector2,u:float,rise:float)->void:
 var phase:=veil_phase(e)
 var arriving:=phase>=0.
 var other:float=e.veil_origin if arriving else e.veil_target
 var end:=p+Vector2(other-e.x,-rise)*u
 var power:=1.-smoothstep(.3,1.,absf(phase))
 var ink:Color=MARK[Tactics.WIDOW]
 var destination:=p if arriving else end
 var origin:=end if arriving else p
 # La corona gira en la losa. Los dos velos se abren al llegar.
 var opening:=smoothstep(-.86,.24,phase)
 var rim:=Vector2(.68,.135)*u
 for direction:float in [-1.,1.]:
  var at:=destination+Vector2(direction*(.12+.51*opening),-.34-.83*opening)*u
  Flames.cel(canvas,Clip.CRESCENT,at,Vector2(.76,.72+1.79*opening)*u,(phase+1.)*.32,Color(ink,power*.76),direction,direction*phase*.36)
  var angle:float=phase*3.+direction*PI*.5
  FX.crescent(canvas,destination,rim,angle,angle+3.12,u*.032,Color(ink,power))
  FX.crescent(canvas,destination,rim*1.21,-angle,-angle+2.67,u*.014,Color(FX.PEARL,power))
  var sweep:=p+Vector2.UP*u*(.13+2.08*(1.-smoothstep(.0,.91,absf(phase))))
  var radius:=Vector2(.84,.16)*u
  FX.crescent(canvas,sweep,radius,angle,angle+3.45,u*.05,Color(ink,power))
  FX.star(canvas,sweep+Vector2.from_angle(angle)*radius,PI*.5,u*.15*power,u*.022,Color(FX.PEARL,power))
 var t:=smoothstep(-.53,.48,phase)
 for i:int in range(22):
  var z:=float(i)/22.
  var progress:=clampf(t*1.52-z*.52,0.,1.)
  var spin:=z*TAU*2.6+phase*5.
  var pos:=origin.lerp(destination,progress)
  pos+=Vector2(.57*cos(spin),-.12-2.*z-.47*sin(PI*progress)+.14*sin(spin))*u
  var tangent:=Vector2(-signf(destination.x-origin.x)*(.07+.23*sin(PI*progress)),.1*cos(spin))*u
  var color:=Color(FX.PEARL if i%3==0 else ink,power)
  FX.spike(canvas,pos,tangent,u*.021,color)
  FX.spike(canvas,pos,-tangent*.31,u*.021,color)

static func attack(canvas:Node2D,e:Dictionary,id:int,p:Vector2,unit:float,impact:float,finish:float,stride:Stride,brow:=Transform2D.IDENTITY)->void:
 if e.fence>0.:
  fence(canvas,e,p,unit)
  return
 var move:int=e.move
 var shape:Vector4=Tactics.strike_shape(id,move) if Tactics.EDGE_REACH.has(id) else Tactics.SHAPE[move]
 var ink:Color=Impact.tint(move,MARK[id])
 var wind:float=Motion.phase_at(e.clock/impact).z if e.clock<impact else 1.
 var travel:float=clampf((e.clock-impact)/(finish-impact),0.,1.)
 var hit:float=Motion.phase_at(travel).z
 if id==Tactics.SPINNER and move!=Move.SIGIL: return
 if id==Tactics.SPINNER and move==Move.SIGIL:
  var knot:=p+Vector2(e.mark-e.x,-e.get("effect_floor",0.))*unit
  var radius_dark:float=shape.x*unit
  var charge:float=clampf(e.clock/impact,0.,1.)
  var fade:float=1.-travel
  var violet:=Color("c19adf")
  var shade:=Color(.047,.018,.078,.91*fade)
  if charge<1.: Impact.magic_warning(canvas,knot,radius_dark,unit,violet,charge,charge*e.wind)
  for i:int in range(-3,4):
   var root:=knot+Vector2.RIGHT*radius_dark*(i/3.5)
   var surge:float=sin(PI*travel)
   var length:float=unit*(charge*(.12+.05*sin(PI*charge+float(i)))+surge*(1.72-.19*absf(i)-.23*(i%2)**2))
   if length<1. or fade<=0.: continue
   var apex:=root+Vector2(-i*.038*unit*surge,-length)
   var base:=Vector2.RIGHT*unit*(.045+.063*surge)
   var ridge:=root.lerp(apex,.35)+base*.43
   canvas.draw_colored_polygon(PackedVector2Array([root-base,apex,root+base]),shade)
   canvas.draw_colored_polygon(PackedVector2Array([ridge,apex,root+base]),Color(.38,.21,.51,fade*.9))
   canvas.draw_line(root+base,apex,Color(violet,.88*charge*fade),unit*.009,true)
  return
 if id==Tactics.ORACLE and move==Move.SIGIL:
  var target:=p+Vector2(e.mark-e.x,-e.get("effect_floor",0.))*unit
  var charge:float=minf(1.,e.clock/impact)
  if charge<1.:
   if e.has("_flow"): channel(canvas,cast_origin(e,id,p,unit,stride),unit,charge,charge*e.wind,e.side,MARK[id])
   Impact.magic_warning(canvas,target,shape.x*unit,unit,MARK[id],charge,charge*e.wind)
  meteors(canvas,target,unit,charge,travel,e.side)
  return
 if id==Tactics.GRAVEDIGGER and Tactics.ranged(move):
  var venom:Color=MARK[id]
  var charge:float=clampf(e.clock/impact,0.,1.)
  var source:Vector2=p+Vector2.RIGHT*e.side*Tactics.PICK_GROUND*unit
  Impact.warning(canvas,source,.55*unit,unit,venom,charge,id)
  if move==Move.WAVE:
   if charge>=1.: projectile(canvas,e,p,unit,charge,travel,venom,stride)
   return
  var scar:=p+Vector2(e.mark-e.x,-e.get("effect_floor",0.))*unit
  if charge<1.:
   Impact.magic_warning(canvas,scar,shape.x*unit,unit,venom,charge,charge*e.wind)
   if (1.-charge)*e.wind<=Tactics.PLAGUE_LOCK:
    FX.star(canvas,scar,0.,unit*.21,unit*.024,venom)
  elif travel<1. and not e.spent:
   for i:int in range(-1,2):
    var root:=scar+Vector2.RIGHT*i*.42*unit
    Flames.cel(canvas,Clip.FIRE,root,Vector2(.66,1.35 if i==0 else .86)*unit,travel*e.active,venom,e.side)
  return
 if id==Tactics.WIDOW and Tactics.ranged(move) and e.has("_flow"):
  var bell:Vector2=cast_origin(e,id,p,unit,stride)
  var pulse:float=clampf((e.clock-impact)*e.active/(finish-impact)/.17,0.,1.)
  if pulse<1.:
   glint(canvas,bell,e.side,smoothstep(.78,1.,wind)*(1.-pulse),unit,ink)
   if e.clock>=impact:
    canvas.draw_arc(bell,unit*(.09+.54*pulse),0.,TAU,32,Color(ink,1.-pulse),maxf(1.,unit*.019),true)
    if move==Move.WAVE:
     var ground:=p+Vector2(e.origin-e.x+Tactics.shot_direction(e)*Tactics.WIDOW_WAVE,-Tactics.shot_height(e)-e.get("effect_floor",0.))*unit
     FX.spike(canvas,bell,ground-bell,unit*.08*(1.-pulse),Color(ink,1.-pulse))
 if id in [Tactics.SENTINEL,Tactics.WATCHMAN,Tactics.WOLF,Tactics.ELDER_WOLF]: return
 if id in [Tactics.SOLDIER,Tactics.LANCER] and e.has("_flow"):
  if move==Move.SLAM:
   var half:float=shape.x*unit*.5
   Impact.warning(canvas,p+Vector2.RIGHT*e.side*half,half,unit,ink,wind,id)
  steel_trail(canvas,e,p,unit,ink)
  return
 if e.bait>0.:
  if id==Tactics.HOMUNCULUS:
   # El amago brilla en la uña que promete el golpe, sin el núcleo claro
   # ni los ojos encendidos del ataque de verdad.
   var facing:float=-1. if e._flow.heading<0. else 1.
   var claw:Vector2=stride.claw_pose*stride.near_talons.tip(1)*Motion.Game.ENEMY_HEIGHT[e.kind]
   var show:float=sin(PI*clampf(1.-e.bait/Tactics.BAIT_TIME,0.,1.))
   FX.star(canvas,p+Vector2(claw.x*facing,claw.y)*unit,-.62*facing,unit*.26*show,unit*.036*show,Color(ink,show))
   return
  var fake:Vector2=p+Vector2(e.side*(.52+wind),-1.28+.47*wind)*unit
  FX.star(canvas,fake,-.64*e.side,wind*unit*.36,wind*unit*.065,ink)
  return
 if id==Tactics.HOMUNCULUS:
  HuntArt.present(canvas,e,p,unit,clampf(e.clock/impact,0.,1.),travel,stride,brow)
  talon_track(e,stride,brow)
  return
 if Tactics.projectile(move):
  projectile(canvas,e,p,unit,clampf(e.clock/impact,0.,1.),travel,ink,stride)
  return
 if id in [Tactics.THIEF,Tactics.RODENT]: return # La malla ya dibuja el filo y su estela.
 if Motion.Repertoire.has(id):
  blade_slash(canvas,e,id,p,unit,ink)
  return
 var radius:float=shape.x*unit
 if Tactics.marked(move):
  var center:Vector2=p+Vector2(e.mark-e.x,-e.get("effect_floor",0.))*unit
  var time:float=clampf(e.clock/impact,0.,1.)
  if e.has("_flow"):
   channel(canvas,cast_origin(e,id,p,unit,stride),unit,time,time*e.wind,e.side,ink)
  Impact.magic_warning(canvas,center,radius,unit,ink,time,time*e.wind)
  return
 if move==Move.FROST:
  var center:Vector2=p+Vector2.RIGHT*e.side*radius*.5
  var time:float=clampf(e.clock/impact,0.,1.)
  if e.has("_flow"):
   channel(canvas,cast_origin(e,id,p,unit,stride),unit,time,time*e.wind,e.side,ink)
  Impact.magic_warning(canvas,center,radius*.5,unit,ink,time,time*e.wind,true)
  return
 if move==Move.SLAM:
  if Tactics.impact_rhythm(id) and e.has("_flow") and Tactics.EDGE_REACH.has(id): blade_slash(canvas,e,id,p,unit,ink)
  Impact.warning(canvas,p+Vector2.RIGHT*e.side*radius*.5,radius*.5,unit,ink,wind,id)
  return
 if e.has("_flow") and Tactics.EDGE_REACH.has(id) and move!=Move.QUAKE:
  blade_slash(canvas,e,id,p,unit,ink)
  return
 if Tactics.charged(move) or move==Move.RISE:
  if move==Move.QUAKE: Impact.warning(canvas,p,radius,unit,ink,wind,id)
  heavy_arc(canvas,e,p,unit,wind,hit,ink)
  return
 var dir:float=e.side
 var low:bool=move in [Move.LOW,Move.FEINT]
 var from:Vector2=p-Vector2(0,(.23 if low else 1.12+e.lift)*unit)
 var tip:Vector2=from+Vector2(dir*radius,0)
 var progress:float=.44*smoothstep(.7,1.,wind)+.56*hit
 var gleam:float=smoothstep(.52,.98,wind)*(1.-smoothstep(.0,.36,hit))
 if gleam>0.:
  var cue:Vector2=from.lerp(tip,.32+.44*progress)
  FX.star(canvas,cue,-.48*dir,unit*.31*gleam,unit*.056*gleam,Color(ink,gleam))
  FX.star(canvas,cue,-.48*dir,unit*.22*gleam,unit*.024*gleam,Color(FX.PEARL,gleam))
 if low or move==Move.REAP:
  var r:=Vector2(dir*radius,.27*unit)
  if move==Move.REAP:
   slash(canvas,from,-r,progress,unit*.107,ink)
   r.y*=1.71
  slash(canvas,from,r,progress,unit*.132,ink)
  return
 if move==Move.THRUST or (move==Move.RUSH and id not in [Tactics.JAILER,Tactics.GHOUL]):
  var drive:float=smoothstep(.7,1.,wind)
  var point:Vector2=from.lerp(tip,drive)
  var fade:float=drive*(1.-smoothstep(.34,1.,hit))
  var shaft:Vector2=(from-point)*(1.-.89*hit)
  Impact.trail(canvas,point,-shaft,unit*.31*fade,ink,hit,Impact.Layer.BEAM,id)
  FX.star(canvas,point,.13,unit*.36*fade,unit*.062*fade,Color(FX.PEARL,fade))
  for i:int in range(11 if move==Move.RUSH else 6):
   var t:float=fposmod(.618*i+progress*1.4,1.)
   var at:Vector2=point+Vector2(-dir*radius*t,unit*sin(i*8.)*(.09+.42*t))
   FX.spike(canvas,at,shaft*.43,unit*.025*fade,Color(ink,fade*(1.-t)))
  return
 var claws:bool=move in [Move.POUNCE,Move.DIVE]
 var vertical:float=unit*(1.17 if move==Move.DIVE else (.61 if move==Move.SWEEP else .89))
 slash(canvas,from,Vector2(dir*radius,vertical),progress,unit*(.084 if claws else .186),ink,3 if claws else 1)

const Motion=preload("res://scripts/rival_motion.gd")

# La estela nace al bajar el ala y pierde velocidad al alejarse. La fase
# y el sentido vienen de la misma batida que mueve las plumas.
static func draft(c:Node2D,shoulder:Vector2,h:float,id:int,m:Motion,flight:float)->void:
 var intensity:float=flight*(1.-m.intensity)
 if intensity<.02: return
 var mantle:bool=id==23
 var span:float=.62 if id==5 else (.46 if mantle else .51)
 var tint:Color=MARK[id].lerp(IVORY,.23)
 if id==19:
  # Dos plumas cruzan la estela al soltar el ala. El cañón sigue
  # visible de canto aunque el ancho de la barba se reduzca al girar.
  for i:int in range(2):
   var t:float=fposmod(m.air_phase-.31-.26*i,1.)
   var spin:float=TAU*t+1.9*i
   var x:float=.47+.12*i+.51*t+.051*sin(spin)
   var y:float=.12+.55*t*t+.076*i+.044*cos(spin)
   var p:=shoulder+Vector2(-m.facing*x,y)*h
   var axis:=Vector2(-m.facing,.36+.86*sin(spin)).normalized()*h*(.049-.012*i)
   var width:Vector2=axis.orthogonal()*(.09+.18*absf(sin(spin+.6)))
   var light:float=intensity*sin(PI*t)
   var bend:Vector2=p+axis*.27+width*.48
   c.draw_colored_polygon(PackedVector2Array([p-axis,p-width,bend+axis*.73,bend+width,p-axis*.51+width*.79]),Color(CHARCOAL,.94*light))
   c.draw_line(p-axis,bend,Color(INK[id],.78*light),h*.004,true)
 for i:int in range(7):
  var delay:float=.117*i if mantle else .039*i
  var t:float=fposmod(m.air_phase-.16-delay,1.)
  var age:float=t*t
  var opacity:float=sin(PI*t)*intensity
  var drift:float=span+.19*sin(i*3.1+1.)+.46*t-.14*age
  var lift:float=.07*i+.12*sin(2.*i+4.*t)+(.19 if mantle else .41)*t
  var point:=shoulder+Vector2(-drift*m.facing,lift)*h
  var speed:=Vector2(-m.facing*(.46-.28*t),.48*cos(2.*i+4.*t)+(.19 if mantle else .41))
  Impact.mote(c,point,speed*h*(.027+.071*(1.-t)),.004*h,tint,opacity*.69)

static func stagger(c:Node2D,foot:Vector2,brow:Vector2,u:float,m:Motion,ink:Color,open:bool)->void:
 var dust:float=m.landing
 if dust>.01:
  for i:int in range(12):
   var side:float=1. if i%2 else -1.
   var step:float=.36+.17*(i/2)
   var at:Vector2=foot+Vector2(side*(step+.22*dust),-.13*dust*absf(sin(i*5.2)))*u
   FX.spike(c,at,Vector2(side*.32,-.033)*u*dust,u*.033*dust,Color(ink,.52*dust))
 if m.intensity<=0.: return
 var t:float=m.frame/(Motion.FRAMES-1)
 var fade:float=m.intensity*smoothstep(.04,.18,t)
 if open:
  # Dos trazos cortos a ambos lados de la cabeza dejan visible el rostro.
  for side:int in [-1,1]:
   var p:Vector2=brow+Vector2(side*.24,-.08-.06*t)*u
   FX.spike(c,p,Vector2(.095*side,-.16)*u*fade,u*.019*fade,Color(FX.SILVER,.88*fade))
 for i:int in 6:
  var age:float=fposmod(i*.618+t*1.12,1.)
  var p:Vector2=foot.lerp(brow,.45+.6*age)+Vector2(cos(i*3.1+t*5.)*(.44-.23*age),.074*sin(i*7.))*u
  var size:float=u*sin(age*PI)*fade
  FX.spike(c,p,Vector2(.016,-.075)*size,.014*size,Color(FX.SILVER,.72*fade))

static func settling_ground(canvas:Node2D,e:Dictionary,p:Vector2,u:float)->void:
 if e.move not in [Tactics.Hunt.RIFT,Tactics.Hunt.HEART]: return
 var side:float=e.read.shot_side if e.move==Tactics.Hunt.RIFT else 1.
 var origin:Vector2=p+Vector2.RIGHT*(e.origin-e.x)*u
 HuntArt.ground(canvas,origin,Vector2.RIGHT*u*side,Vector2.UP*u,e.move,1.,(e.clock-Motion.Game.CLAW_END)/.26)

# La aureola rota se abre al invocar. Las tres piedras conservan su perfil al caer.
const SHALE:=Color("302831")
const LICHEN:=Color("b8da89")
const EMBER:=Color("ffe3a2")

static func oracle_crown(c:Node2D,center:Vector2,h:float,clock:float,tone:Color)->void:
 c.draw_set_transform(Vector2.ZERO)
 var lift:float=sin(PI*clampf(clock/1.16,0.,1.))
 var r:float=h*(.196+.034*lift)
 for i:int in range(-2,3):
  var a:float=i*.57-PI*.5
  var ray:=Vector2.from_angle(a)
  var root:=center+ray*r
  c.draw_arc(center,r,a-.24,a+.24,10,Color("897860")*tone,h*.009,true)
  c.draw_arc(center,r*.93,a-.19,a+.19,8,Color(LICHEN,.43+.45*lift)*tone,h*.005,true)
  var tip:=ray*h*(.112-.023*absf(i)+.04*lift)
  FX.spike(c,root,tip,h*.032,SHALE*tone)
  FX.spike(c,root,tip*.88,h*.018,Color("a49478")*tone)
  FX.star(c,root,a,h*.029,h*.009,LICHEN*tone)
  if i==-2:
   for j:int in 3:
    var hook:=root+Vector2(-.034*j,.022*j)*h
    var charm:=hook+Vector2(-.032*lift,.23-.045*j)*h
    c.draw_line(hook,charm,Color("99836a")*tone,h*.006,true)
    FX.spike(c,charm,Vector2.DOWN*h*.085,h*.018,Color("d4c6a4")*tone)
    c.draw_circle(charm,h*.012,LICHEN*tone)

static func meteors(c:Node2D,p:Vector2,u:float,charge:float,hit:float,side:float)->void:
 for i:int in range(-1,2):
  var base:=p+Vector2(i*.43,0.)*u
  if charge<1.:
   var fall:float=clampf((charge-.49-.055*absf(i))/(.51-.055*absf(i)),0.,1.)
   if fall<=0.: continue
   var r:float=u*(.173-.052*absf(i))*smoothstep(0.,.18,fall)
   var path:=Vector2(-side*.91+i*.37,-4.65)
   var head:=base+path*(1.-fall*fall)*u+Vector2.UP*r
   var tail:=path.normalized()*r*(3.+fall*5.)
   FX.spike(c,head,tail,r*1.35,Color(LICHEN,.37))
   FX.spike(c,head,tail*.76,r*.78,LICHEN)
   FX.spike(c,head,tail*.51,r*.48,EMBER)
   c.draw_circle(head,r*1.14,EMBER)
   c.draw_circle(head,r,SHALE)
   for k:int in 5:
    var ray:=Vector2.from_angle(k*TAU/5.+i+fall*4.)
    FX.spike(c,head+ray*r*.43,ray*r*.68,r*.39,Color("766155") if k%2 else Color("51444a"))
   FX.star(c,head,fall*4.,r*.77,r*.12,LICHEN)
  else:
   var fade:float=1.-smoothstep(.7,1.,hit)
   for k:int in range(-1,2):
    var ray:=Vector2(.18*k,.11 if k==0 else -.074)*u
    var joint:=base+ray
    var end:=joint+ray.rotated(.65)*.85
    c.draw_line(base,joint,Color(SHALE,fade),u*.054,true)
    c.draw_line(joint,end,Color(SHALE,fade),u*.036,true)
    c.draw_line(base,joint,Color(LICHEN,fade),u*.014,true)
    var chip:=base+Vector2(.23*k*hit,-(.32+.19*absf(k))*4.*hit*(1.-hit))*u
    FX.spike(c,chip,Vector2(.05*k,-.106)*u,u*.048,Color(SHALE,fade))
   var flash:float=1.-smoothstep(0.,.6,hit)
   FX.star(c,base,-PI*.5,u*.53*flash,u*.063*flash,Color(EMBER,flash))

extends "res://scripts/rival_mesh.gd"

# V16. Espacio de la ilustración, con el origen en la losa entre los dos pares.
const ART=preload("res://art/conceptos/Roedor_del_Osario_Enemigo_v16.png")
const TURN_ART=preload("res://art/conceptos/Roedor_giro.png")
const MeshLayer=preload("res://scripts/rival_mesh.gd")
const TURN_CELLS:=[Rect2(16,65,842,565),Rect2(862,65,700,565),Rect2(1567,65,600,565)]
const Motion=preload("res://scripts/rival_motion.gd")
const Move=Motion.Tactics.Move
const SCALE:=885./Motion.Tactics.RAT_SCALE
const BASE:=Vector2(1070,698)
const CELL:=Rect2(0,0,1983,698)
const HINGE:=Vector2(1660,578)
const EAR:=Vector2(1530,398)
const EYE:=Vector2(1689,470)
const FANG:=Vector2(1769,605)
const PAWS:=[Vector2(708,698),Vector2(907,685),Vector2(1310,698),Vector2(1510,685)]
var pixels:=PackedVector2Array()
var limbs:=PackedInt32Array()
var paws:=PackedVector2Array(PAWS)
var offsets:=PackedVector2Array(PAWS)
var skull:Transform2D
var jaw:Transform2D
var eye:Vector2
var tooth:Vector2
var lower_tooth:Vector2
var opening:float
var chin:Vector2
var shine:float
var flick:float
var blink:float
var flash:float
var crown:Vector2
var views:Array[MeshLayer]=[]
var view:MeshLayer
var tail_indices:=PackedInt32Array()

# Las tres vistas comparten la línea de las plantas. La cabeza atraviesa
# el eje antes de que las ancas terminen de cambiar de apoyo.
func build_views()->void:
 for rect:Rect2 in TURN_CELLS:
  var layer:=MeshLayer.new(rect,Vector2(rect.size.x*.5,562.),SCALE,TURN_ART,10,8)
  for y:int in range(9):
   for x:int in range(11):
    layer.vertex(Vector2(x*10.,y*12.5))
    if x==10 or y==8: continue
    var a:=11*y+x
    layer.indices.append_array(PackedInt32Array([a,a+1,a+11,a+11,a+1,a+12]))
  layer.posed=layer.points.duplicate()
  views.append(layer)

func pose_turn(m:Motion,angle:float,spring:float)->void:
 var index:int=2 if angle<.18 else (1 if angle<.46 else 0)
 view=views[index]
 var width:float=605.+620.*angle
 var height:float=565.
 var drift:float=angle-[.592,.32,0.][index]
 var sway:float=drift*355.
 var mirror:float=m.facing if index==2 else 1.
 for i:int in range(view.points.size()):
  var pt:Vector2=view.points[i]*SCALE
  var x:float=pt.x/view.cell.size.x
  var y:float=pt.y/562.
  var face:float=smoothstep(-.86,-.4,y)*(1.-smoothstep(-.18,0.,y))
  var step:float=smoothstep(-.24,0.,y)
  var lateral:float=mirror*x*width+angle*64.+face*sway
  var rise:float=step*maxf(0.,-spring*mirror*x)*62.
  # Cargar las patas delanteras y recuperar la altura al salir del cruce.
  var settle:=spring*height*.036*y
  view.posed[i]=Vector2(lateral,y*height-rise+settle)/SCALE
 crown=Vector2(0.,-height/SCALE)
 eye=Vector2(93.+angle*500.,-height*.34)/SCALE
 tooth=Vector2(angle*770.,-height*.17)/SCALE
 chin=Vector2(tooth.x,-height*.075/SCALE)

func _init()->void:
 super(CELL,BASE,SCALE,ART,0,0)
 build_views()
 # Dos bordes independientes a lo largo de la boca y entre las cuatro plantas.
 # Las divisiones inferiores siguen el hueco entre los dedos, que es oblicuo.
 var xs:Array[int]=[0,60,130,200,270,340,410,470,510,550,590,630,675,720,770,830,910,1000,1090,1160,1220,1260,1300,1350,1400,1450,1500,1540,1580,1620,1660,1690,1720,1755,1780,1810,1850,1910,1983]
 var ys:Array[int]=[70,150,240,290,330,365,405,455,510,545,562,578,590,606,620,640,660,685,702]
 var lookup:Dictionary={}
 var distant:=PackedInt32Array()
 for row:int in range(ys.size()-1):
  for col:int in range(xs.size()-1):
   var x:int=xs[col]
   var y:int=ys[row]
   if (x<410 and y<455) or (x>=1580 and y<240): continue
   var part:int=-1
   if x>=1660 and x<1755 and y>=578: part=4
   elif y>=606 and x>=550 and x<1580:
    part=(0 if x<720 else 1) if x<1000 else (2 if x<1300 else 3)
   for corner:int in [0,1,2,2,1,3]:
    var ix:int=xs[col+corner%2]
    var iy:int=ys[row+corner/2]
    var key:=Vector3i(ix,iy,part)
    if not lookup.has(key):
     lookup[key]=points.size()
     var p:=Vector2(ix,iy)
     if ix>=675 and ix<=910: p.x+=70.*smoothstep(606.,660.,iy)
     if ix>=1160 and ix<=1500: p.x+=108.*smoothstep(606.,670.,iy)
     pixels.append(p)
     vertex(p*100./CELL.size)
     limbs.append(part)
    # La pata del fondo pasa por detrás del muslo al cruzarse.
    if part==1 or part==3: distant.append(lookup[key])
    else: indices.append(lookup[key])
    if x<550: tail_indices.append(lookup[key])
 distant.append_array(indices)
 indices=distant
 posed=points.duplicate()
 active=true

# La huella se calcula en el suelo. Restar el desplazamiento del cuerpo
# mantiene la planta fija durante el apoyo, incluso en una mordida corta.
static func ground_step(move:int,i:int,f:float,distance:float,progress:float)->Vector2:
 var fore:bool=i>=2
 var far:bool=i%2==1
 var lag:float=1.6 if far else 0.
 var length:float=distance*SCALE
 var advance:float=length*progress
 if move==Move.RUSH:
  # Tres cambios de diagonal. El último par recoge el impulso al frenar.
  var second:bool=i==1 or i==2
  var u:float=progress*5.+smoothstep(23.,33.,f)
  var swing:float=clampf(u-(1. if second else 0.),0.,5.)
  var cycle:float=minf(2.,floorf(swing*.5))
  var t:float=minf(1.,swing-2.*cycle)
  var mark:float=2.*cycle+(1. if second else 0.)
  var start:float=clampf((mark-.5)/5.,0.,1.) if cycle>0. else 0.
  var end:float=minf(1.,(mark+1.5)/5.)
  var lift:float=sin(PI*t)*smoothstep(0.,.85,distance)
  # El último apoyo cae bajo el hombro adelantado. Levantar la pata
  # al devolverla al reposo en vez de arrastrarla sobre la losa.
  var reset:float=smoothstep(38.,43.,f) if second else smoothstep(33.,38.,f)
  var lead:float=lerpf(start,end,smoothstep(0.,1.,t))
  var settle:float=sin(PI*reset)
  return Vector2((length+100.)*lead-advance-100.*reset,-lift*(68. if fore else 52.)-45.*settle)
 if fore:
  if move==Move.SWEEP:
   var up:float=smoothstep(12.+lag,20.+lag,f)
   var down:float=smoothstep(30.+lag,36.+lag,f)
   return Vector2(length*smoothstep(12.+lag,23.,f)-advance+45.*(up-down),-(up-down)*(177. if far else 201.))
  var plant:float=smoothstep(12.5+lag,21.+lag,f)
  var reset:float=smoothstep(31.+lag*2.,37.+lag*2.,f)
  return Vector2(length*plant-advance+59.*(plant-reset),-sin(PI*plant)*(38. if move==Move.LOW else 66.)-37.*sin(PI*reset))
 # Las ancas se acercan antes del empuje. Una sostiene mientras la otra avanza.
 var gather:float=smoothstep(3.+lag*3.,8.+lag*3.,f)
 var take:float=.28
 var recover:float=smoothstep(15.+lag*4.,21.+lag*4.,f)
 var reset:float=smoothstep(35.+lag*2.,41.+lag*2.,f)
 var carry:float=(recover-reset)*52.*smoothstep(0.,.32,distance)
 var height:float=sin(PI*gather)*29.+sin(PI*recover)*54.
 return Vector2(length*(take*gather+(1.-take)*recover)-advance+carry,-height*smoothstep(0.,.32,distance)-35.*sin(PI*reset))

func position_skin(m:Motion)->void:
 var t:float=m.seconds
 var frame:float=m.strike_pose(true)
 var biting:bool=frame>0. or m.state==Motion.State.ATTACK
 var strength:float=m.strike_weight()
 var move:int=m.hunt_move if biting else -1
 var reach:float=smoothstep(14.,23.,frame)*(1.-smoothstep(32.,41.,frame))
 var leap:float=m.effort.x if move==Move.POUNCE else 0.
 var rear:float=reach if move==Move.SWEEP else 0.
 var jump:bool=move==Move.POUNCE
 var coil:float=smoothstep(3.,9.,frame)*(1.-smoothstep(10.5,12.8,frame)) if jump else 0.
 var thrust:float=smoothstep(10.5,13.8,frame)*(1.-smoothstep(14.,18.,frame)) if jump else 0.
 var catch:float=smoothstep(17.,22.,frame)*(1.-smoothstep(23.,32.,frame)) if jump else 0.
 var land:float=smoothstep(22.,28.,frame)*(1.-smoothstep(28.,36.,frame)) if jump else 0.
 var load_up:float=smoothstep(3.,12.,frame)*(1.-smoothstep(14.,20.,frame))
 var recoil:float=sin(PI*smoothstep(31.,40.,frame))
 var low:float=reach if move==Move.LOW else 0.
 var snap:float=reach if move==Move.CUT else 0.
 var brake:float=smoothstep(19.,23.,frame)*(1.-smoothstep(29.,38.,frame)) if move==Move.RUSH else 0.
 var chase:float=smoothstep(8.,13.,frame)*(1.-smoothstep(19.,23.,frame)) if move==Move.RUSH else 0.
 var stride_wave:float=sin(TAU*m.bite_progress*2.5)*chase
 var compression:float=sin(PI*smoothstep(21.,34.,frame))
 var spring_back:float=sin(PI*smoothstep(32.,43.,frame))
 var alarm:float=m.live.alert if m.live!=null else 0.
 var fatigue:float=m.live.fatigue if m.live!=null else 0.
 var hurt:float=maxf(m.intensity,m.shock)
 var calm:float=(1.-m.weight)*(1.-smoothstep(0.,6.,frame))*(1.-hurt)
 var sniff:float=Motion.Homunculus.pulse(t,3.8,.14,.27)*calm
 var breath:float=sin(t*4.8+.28*sin(3.*t))*(1.+.5*fatigue)
 var beat:float=m.paw_phase*TAU
 var walk:float=m.paw_weight*(1.-smoothstep(0.,5.,frame))
 var bounce:float=cos(beat*2.-.7)*walk+stride_wave
 var gallop:float=m.run*walk*(1.-m.pivot)
 var surge:float=sin(beat-.4)*gallop+stride_wave
 var exit_turn:bool=m.live!=null and m.live.turn_rate*m.facing>0.
 var spring:float=sin(PI*m.pivot)*(1. if exit_turn else -1.)
 var pose:Vector4=m.articulation
 var drive:float=pose.x*10.-hurt*82.-m.pivot*94.+surge*11.+spring*31.
 var pitch:float=deg_to_rad(pose.y)+.043*breath*calm+.07*sniff-.14*hurt
 var dip:float=clampf(m.balance.z*520.,-78.,34.)+bounce*11.+m.pivot*32.-spring*13.
 var lift:float=rear*103.+leap*30.+thrust*50.+snap*20.
 var push:float=sin(PI*smoothstep(12.,24.,frame)) if move in [Move.LOW,Move.CUT,Move.SWEEP] else 0.
 var pelvis_y:float=23.*load_up-21.*push+21.*compression-14.*spring_back
 if jump: pelvis_y=48.*coil+15.*thrust-65.*catch+35.*land
 if move==Move.RUSH: pelvis_y=22.*load_up+22.*stride_wave+32.*brake
 dip+=coil*38.+land*36.+low*14.+brake*13.-recoil*12.
 # La nuca recoge el tirón tras cerrar, antes de que el tronco vuelva a reposo.
 if move==Move.CUT: pitch-=.16*recoil
 if move==Move.LOW: pitch-=.075*recoil
 var nod:float=8.*sin(t*23.)*sniff-9.*breath*calm+9.*alarm*calm
 var shift:=Vector2(drive+sniff*12.,minf(24.,nod+dip*.45-lift-54.*hurt-45.*catch))
 # El cuello y el tórax comparten el mismo pivote. La inclinación cambia
 # la altura de la grupa, nunca la distancia entre cadera y hombros.
 var root:=Vector2(1430,475)
 if biting:
  shift.x*=.70 if drive<0. else 1.
  # El apoyo final lleva tórax e incisivos juntos al borde del contacto.
  shift.x+=.16*SCALE*reach
  shift.y+=10.*compression-12.*spring_back-31.*rear
 var tilt:float=atan2(shift.y-pelvis_y,710.)
 var mix:float=smoothstep(0.,4.,frame)*(1.-smoothstep(42.,47.,frame))
 # Una sola oscilación del centro de masa por apoyo. El hombro y
 # la pelvis basculan alrededor del centro sin cambiar de distancia.
 var stride_pitch:float=sin(beat-.55)*walk*lerpf(.009,.016,m.run)
 var level:float=lerpf(clampf(m.balance.z*520.,-34.,24.)-11.*breath,4.-3.*breath,walk)
 level+=bounce*lerpf(5.,8.,m.run)+m.pivot*23.-spring*8.+hurt*43.
 var rest:=Vector2(clampf(m.balance.y*200.,-17.,17.)+surge*6.,level)
 rest+=(root-Vector2(1030,390)).rotated(stride_pitch)-(root-Vector2(1030,390))
 var shoulder_socket:Vector2=rest.lerp(shift,mix)
 var rotation:float=lerpf(stride_pitch,tilt,mix)
 var trunk:=Transform2D(rotation,root+shoulder_socket-root.rotated(rotation))
 # El hocico sigue el paso con menos rebote que el hombro.
 if not biting:
  shift=shift.lerp(Vector2(rest.x+8.*m.run,level*.62+3.*sin(beat-.9)),walk*(1.-m.pivot)*(1.-hurt))
  pitch=lerpf(pitch,stride_pitch*.55+.012*sin(beat-.9),walk*(1.-m.pivot)*(1.-hurt))
 # El hocico apunta antes del contacto. La mandíbula se queda abierta
 # durante el avance y cierra por debajo de los incisivos superiores.
 var long_bite:=jump or move==Move.RUSH
 var snap_start:=21.45 if long_bite else 19.65
 var spread:=smoothstep(11. if jump else 8.,19. if long_bite else 16.,frame)
 var lock:=smoothstep(snap_start,23.,frame)
 var release:=smoothstep(32.,37.,frame)
 var engage:=spread*(1.-smoothstep(37.,45.,frame))
 opening=engage*(1.-lock+.52*release)
 pitch-=opening*.16
 skull=Transform2D(pitch,root+shift-root.rotated(pitch))
 var gape:float=deg_to_rad(clampf(pose.z*1.55-16.+2.7*breath*calm,-32.,21.))
 var slide:=17.*smoothstep(.0,.56,-gape)
 gape=lerpf(gape,-.38,engage)+1.34*opening
 slide=lerpf(slide,23.,engage)+28.*opening
 jaw=skull*Transform2D(gape,HINGE-HINGE.rotated(gape)+Vector2(slide,0.))
 tooth=(skull*FANG-BASE)/SCALE
 lower_tooth=(jaw*Vector2(1744,591)-BASE)/SCALE
 chin=(jaw*Vector2(1740,628)-BASE)/SCALE
 eye=(skull*EYE-BASE)/SCALE
 shine=m.flare
 flash=smoothstep(20.,23.,frame)*(1.-smoothstep(23.,31.,frame)) if m.state==Motion.State.ATTACK else 0.
 blink=Motion.Homunculus.pulse(t,4.6,.68,.035)*calm
 flick=deg_to_rad(pose.w)*.56+.21*sin(34.*t)*Motion.Homunculus.pulse(t,3.1,.42,.13)*calm
 flick+=.19*gallop+.28*m.pivot+.17*thrust-.14*land
 # Apoyo diagonal, balance invertido al retroceder y recepción delantera antes de posar las ancas.
 for i:int in range(4):
  var fore:bool=i>=2
  var phase:float=fposmod(beat/TAU+(.5 if i==1 or i==2 else 0.),1.)
  var path:Vector3=preload("res://scripts/rival_rig.gd").foot_path(phase,m.step.z)
  var foot:=Vector2(path.x*m.paw_stride*m.step.z*SCALE,-path.y*(44.+23.*m.run))*m.paw_weight
  # El primer par amortigua la caída. El segundo termina el vuelo
  # después del contacto y recoge el peso debajo de la cadera.
  var lag:float=0. if i%2==0 else .85
  var f:float=frame-lag
  if biting:
   foot*=1.-smoothstep(0.,5.,frame)
   if jump:
    if fore:
     var fold:float=smoothstep(10.,15.,f)*(1.-smoothstep(16.,21.8,f))
     var plant:float=smoothstep(16.,22.,f)
     var settle:float=smoothstep(32.+lag*4.,38.+lag*4.,frame)
     foot+=Vector2(-58.*fold+82.*(plant-settle)+32.*thrust,-106.*fold-32.*thrust-42.*sin(PI*settle))
    else:
     var tuck:float=smoothstep(14.,20.,f)*(1.-smoothstep(23.,31.,f))
     foot+=Vector2(-106.*thrust+62.*tuck,-73.*tuck-24.*leap)
   else:
    foot+=ground_step(move,i,frame,m.bite_distance,m.bite_progress)*strength
  # Frena con las delanteras abiertas. Las ancas recogen primero y
  # las delanteras marcan la salida hacia la nueva dirección.
  foot*=1.-m.pivot
  foot.x+=m.pivot*(41. if fore else 55.)+spring*(53. if fore else -32.)
  foot.y-=absf(spring)*(54. if fore==exit_turn else 9.)
  offsets[i]=foot
  paws[i]=(PAWS[i]+foot-BASE)/SCALE
 var angle:float=absf(m.live.heading) if m.live!=null else 1.
 view=null
 var turn:float=1.-.48*m.pivot
 eye.x*=turn
 tooth.x*=turn
 chin.x*=turn
 for i:int in range(4): paws[i].x*=turn
 var weight:float=m.weight
 crown=(trunk*Vector2(BASE.x,105)-BASE)/SCALE
 for i:int in range(pixels.size()):
  var p:Vector2=pixels[i]
  var part:int=limbs[i]
  var q:Vector2=trunk*p
  if p.x<590.:
   var tail:float=1.-smoothstep(0.,575.,p.x)
   q.x=lerpf(q.x,p.x,tail)
   var wave:float=sin(5.*t+p.x*.013)+.48*sin(beat+p.x*.009)*weight
   q.y=lerpf(q.y,p.y-14.*tail+wave*23.*tail-45.*leap*tail,smoothstep(0.,.52,tail))
   var trail:float=smoothstep(14.,22.,frame-tail*2.)*(1.-smoothstep(25.,36.,frame-tail*2.)) if jump else 0.
   var lag:float=frame-3.5*tail
   var counter:float=sin(PI*smoothstep(11.,34.,lag)) if biting else 0.
   q.y-=tail*(trail*122.+coil*52.+low*48.+brake*69.+snap*30.+recoil*32.+counter*46.)
   q.x-=tail*counter*28.
   q.x+=tail*(coil*48.-thrust*48.+trail*48.)
   q.x-=tail*13.*sin(4.*t+p.x*.008)
   # La punta traza un arco por encima de las ancas al invertir la marcha.
   q.y-=tail*(245.*m.pivot+74.*spring+32.*gallop)
   q.x+=tail*(351.*m.pivot+135.*spring)
   # Ocultar la punta tras la pelvis antes de que cambie el perfil.
   q.x=lerpf(BASE.x,q.x,smoothstep(.04,.40,angle))
  if p.x>=1160.:
   var head:Vector2=skull*p
   if part==4: head=head.lerp(jaw*p,smoothstep(1660.,1715.,p.x))
   elif p.x<1620. and p.y<455.:
    var ear:float=(1.-smoothstep(320.,450.,p.y))*smoothstep(1370.,1450.,p.x)*(1.-smoothstep(1530.,1620.,p.x))
    head+=((p-EAR).rotated(flick)-(p-EAR))*ear
   q=q.lerp(head,smoothstep(1330.,1550.,p.x))
  # El vientre entre ambos pares no hereda la posición de las patas.
  # El muslo acompaña el paso y sólo los dedos reciben todo el recorrido.
  if p.y>436. and p.x>=550. and p.x<1620.:
   var fore:bool=p.x>=1000.
   var pair:int=2 if fore else 0
   # La cara visible del muslo acompaña sólo a la pata cercana.
   # La lejana tiene su propio tobillo, oculto bajo el borde del pelo.
   var support:Vector2=offsets[pair]
   var limb:float=smoothstep(1090.,1210.,p.x)*(1.-smoothstep(1270.,1500.,p.x)) if fore else smoothstep(510.,590.,p.x)*(1.-smoothstep(675.,1000.,p.x))
   var joint:float=smoothstep(427.,627.,p.y) if fore else smoothstep(410.,612.,p.y)
   if part==1 or part==3:
    support=offsets[part]
    limb=1.
    joint=1.
    # La raíz sigue el tórax aunque el pie se adelante al hocico.
    # Mantener el talón bajo el pelo cuando las patas se cruzan.
    var anchor:Vector2=trunk*p-p
    anchor.x+=clampf((support.x-anchor.x)*.42,-44.,44.)
    anchor.y=minf(anchor.y-(52. if fore else 35.),support.y-12.)
    support=anchor.lerp(support,smoothstep(606.,655.,p.y))
   elif part==0 or part==2:
    limb=lerpf(limb,1.,smoothstep(606.,645.,p.y))
   var bend:float=joint*limb
   q=q.lerp(p+support,bend)
   # Recoger el codo hacia atrás y la rodilla hacia delante en la fase aérea.
   q.x+=(-1. if fore else 1.)*maxf(0.,-support.y)*bend*(1.-bend)*walk
   q.y=minf(q.y,p.y+maxf(0.,658.-p.y)*.64)
  q.x=BASE.x+(q.x-BASE.x)*turn
  posed[i]=(q-BASE)/SCALE
 if angle<.73 and m.pivot>.15: pose_turn(m,angle,spring)

func visible_mesh()->MeshLayer:
 return view if view!=null else self

func visible_sheet()->Texture2D:
 return TURN_ART if view!=null else ART

func draw(c:Node2D,tint:Color,shadow:=false)->void:
 var pigment:=PackedColorArray([tint*Color(1.11,1.14,1.19)])
 if opening>.01 and not shadow and view==null:
  # Fondo de la mejilla entre los dos bordes independientes de la boca.
  var corner:=(skull*Vector2(1676,574)-BASE)/SCALE
  var palate:=(skull*Vector2(1735,562)-BASE)/SCALE
  var gum:=(jaw*Vector2(1719,610)-BASE)/SCALE
  var lip:=(jaw*Vector2(1689,599)-BASE)/SCALE
  c.draw_colored_polygon(PackedVector2Array([corner,palate,palate.lerp(gum,.45)-Vector2(.023,0),gum,lip]),Color(.13,.035,.06,opening)*tint)
  c.draw_colored_polygon(PackedVector2Array([corner,lip.lerp(gum,.65)-Vector2(0,.026),gum,lip]),Color(.49,.14,.19,opening)*tint)
 if shadow:
  for i:int in range(posed.size()): colors[i]=Color(.25-.5*posed[i].y,0,0,tint.a)
  pigment=colors
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),indices if view==null else tail_indices,posed,pigment,
  floor_uv if shadow else uv,PackedInt32Array(),PackedFloat32Array(),ART.get_rid())
 if view!=null:
  if shadow:
   for i:int in range(view.posed.size()): view.colors[i]=Color(.25-.5*view.posed[i].y,0,0,tint.a)
   pigment=view.colors
  RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),view.indices,view.posed,pigment,
   view.floor_uv if shadow else view.uv,PackedInt32Array(),PackedFloat32Array(),TURN_ART.get_rid())
  return
 if shadow: return
 var rim:=Vector2(.019,.007).rotated(skull.get_rotation())
 if blink>.01: c.draw_line(eye-rim,eye+rim,Color(.07,.04,.05,blink),.021)
 if shine>.01:
  for i:int in range(1,5):
   c.draw_line(eye-rim*i,eye+rim,Color(1.,.1,.025,.13*shine),.009*i)
  c.draw_line(eye-rim,eye+rim,Color(1.,.72,.24,shine),.008)
 if flash>.01:
  # Dos reflejos cortos en el esmalte convergen sobre la mordida.
  for dir:float in [-1.,1.]:
   var axis:=Vector2(-.063,.043*dir)*flash
   c.draw_colored_polygon(PackedVector2Array([tooth+axis,tooth+Vector2(.015,0),tooth+Vector2(-.01,.012*dir)]),Color(1.,.88,.67,.85*flash))

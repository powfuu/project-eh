extends RefCounted

const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move
# Tintes de tinta por entrada del libro, en el mismo orden que las poses.
const INK:Array[Color]=[
 Color("fff3db"),Color("e9decd"),Color("d4e4dc"),Color("ebe6ff"),Color("c4dcff"),Color("ffc7bd"),
 Color("dbcdf9"),Color("efecff"),Color("c4ddcb"),Color("fdd3be"),Color("ffe5bf"),Color("ddd0c8"),
 Color("c0edff"),Color("cfebff"),Color("e4e6d3"),Color("ffded4"),Color("c6d3ef"),Color("b4e8e4"),
 Color("f5c2d4"),Color("e4ddfa"),Color("f8e5bb"),Color("ffe1ad"),Color("ffd4ad"),Color("ffe8ca")]
const MARK:Array[Color]=[
 Color("e6c997"),Color("ce9676"),Color("b6ce91"),Color("df776d"),Color("b2caff"),Color("dd5359"),
 Color("9bdef0"),Color("d1b8ed"),Color("9db795"),Color("ed8962"),Color("e5ad68"),Color("be6459"),
 Color("a4ddfa"),Color("bef5fd"),Color("b7d5c9"),Color("ec7c74"),Color("beb5e4"),Color("5fdacb"),
 Color("ef9fb0"),Color("f8dfbb"),Color("ddb765"),Color("f1c474"),Color("ff853e"),Color("ef515e")]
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

static func attack(canvas:Node2D,e:Dictionary,id:int,p:Vector2,unit:float,impact:float,finish:float)->void:
 var move:int=e.move
 var shape:Vector4=Tactics.SHAPE[move]
 var ink:Color=MARK[id]
 var wind:float=clampf(e.clock/impact,0.,1.)
 var hit:float=clampf((e.clock-impact)/(finish-impact),0.,1.)
 var strength:float=smoothstep(0.,.36,wind)*(1.-smoothstep(.72,1.,hit))
 if strength<=0.: return
 var radius:float=shape.x*unit
 var spark:Color=ink.lerp(Color("fff4db"),.5*smoothstep(.82,1.,wind))
 if Tactics.marked(move):
  var center:Vector2=p+Vector2((e.mark-e.x)*unit,-2.)
  canvas.draw_line(center-Vector2(radius,0),center+Vector2(radius,0),Color(ink,.52*strength),3.,true)
  # Cada conjuro conserva su centro hasta que termina la ventana de daño.
  var rise:float=shape.y*unit*sin(PI*hit)
  if id==6 or id==20:
   var orbit:float=radius*(1.-wind*.74)
   for n:int in range(3 if id==6 else 5):
    var theta:float=wind*PI+TAU*n/(3. if id==6 else 5.)
    var mote:=center+Vector2(cos(theta)*orbit,-unit*(.26+.54*wind+.12*sin(theta)))
    var start:Vector2=center+Vector2(cos(theta)*radius,0)
    canvas.draw_line(start,mote,Color(ink,.55*strength),1.3,true)
    canvas.draw_circle(mote,3.,Color(spark,strength),true,-1,true)
  if id==21:
   for j:int in [-1,1]:
    var point:Vector2=center+Vector2(j*radius*.68,-unit*(1.9-.5*wind))
    canvas.draw_line(point,point+Vector2(-j*radius*.51,unit*(.22+hit)),Color(spark,strength),3.,true)
  if move==Move.ERUPTION:
   for j:int in range(12):
    var phase:float=fposmod(wind+j*.38197,1.)
    var at:Vector2=center+Vector2(radius*cos(j*2.4)*(.95-.62*phase),-phase*unit*.65-rise*.78)
    canvas.draw_line(at,at+Vector2(2.,-6.),Color(spark,strength*sin(PI*phase)),2.,true)
  var count:int=7 if move==Move.ERUPTION else (5 if id==8 else 3)
  for i:int in range(count):
   var f:float=2.*i/(count-1)-1.
   var at:=center+Vector2(f*radius*.91,0)
   var h:float=(.04+.12*wind)*unit+rise*(1.-absf(f)*.38)
   var tip:=at+Vector2(f*h*.15+(.18*h*sin(6.*hit+i) if id==8 else 0.),-h)
   var edge:=Vector2(radius*.13,0)*wind
   canvas.draw_colored_polygon(PackedVector2Array([at-edge,tip,at+edge]),Color(ink,strength*.76))
   canvas.draw_line(at,tip,Color(spark,strength),1.7,true)
  return
 var dir:float=e.side
 var low:bool=move==Move.FROST or move==Move.SLAM or move==Move.LOW
 var from:Vector2=p-Vector2(0,(.12 if low else 1.04+e.lift)*unit)
 var tip:Vector2=from+Vector2(dir*radius,0)
 var cue:Vector2=from.lerp(tip,.42)
 var stroke:=Vector2(dir,-.48).normalized()
 var gleam:float=smoothstep(.35,1.,wind)*(1.-smoothstep(0.,.42,hit))
 if gleam>0.:
  canvas.draw_line(cue-stroke*16.*gleam,cue+stroke*16.*gleam,Color(spark,gleam),1.5,true)
  canvas.draw_circle(cue,3.*gleam,Color(spark,gleam),true,-1,true)
 if move==Move.RUSH and hit==0.:
  for i:int in range(4):
   var lead:=Vector2(dir*unit*wind*.38,0)
   var start:=p-Vector2(dir*unit*(.45+i*.14),unit*(.18+i*.16))
   canvas.draw_line(start,start+lead,Color(ink,wind*.64),1.6,true)
 if low or move==Move.REAP:
  var left:Vector2=from-Vector2(dir*radius,0) if move==Move.REAP else from
  canvas.draw_line(left,tip,Color(ink,.32*strength),2.,true)
  if hit>0. and (move==Move.LOW or move==Move.REAP):
   var sweep:float=sin(PI*hit)
   canvas.draw_line(left,tip,Color(spark,sweep*.85),3.,true)
   canvas.draw_line(left+Vector2.UP*8.,tip,Color(ink,sweep*.5),2.,true)
  elif hit>0.:
   for i:int in range(9):
    var at:Vector2=left.lerp(tip,(i+.5)/9.)
    var h:float=unit*shape.y*sin(PI*hit)*(.62+.28*sin(i*7.))
    var peak:=at+Vector2(dir*h*.32,-h)
    if move==Move.FROST:
     canvas.draw_colored_polygon(PackedVector2Array([at-Vector2(6,0),peak,at+Vector2(6,0)]),Color(ink,strength*.65))
    canvas.draw_line(at,peak,Color(spark,strength*.83),2.,true)
 elif hit>0.:
  if move==Move.THRUST or move==Move.RUSH:
   canvas.draw_line(from,tip,Color(ink,.38*strength),6.,true)
   canvas.draw_line(from.lerp(tip,hit),tip,Color(spark,strength),2.,true)
  else:
   var angle:float=lerpf(-1.1,.85,hit)
   if dir<0.: angle=PI-angle
   canvas.draw_arc(from,radius,angle-dir*.85,angle,18,Color(ink,strength*.72),2.3,true)

extends RefCounted

# Both atlases use one unit per portrait pixel, measured from the eyes.
# Anatomy belongs to the lineage. Ears, horns, dyes and face sliders remain independent.
enum { HUMAN, ELF, GOBLIN, DEMON, MOON, ORC }
# Outer eye lift, eye opening, jaw flare, nose projection in profile.
const BONES:=[
 Vector4.ZERO,Vector4(.115,-.06,-.068,1.),Vector4(.23,.18,-.127,14.),
 Vector4(.225,-.10,.035,3.),Vector4(.09,.12,-.083,-2.),Vector4(.105,-.145,.175,-4.)]
const BUILD:=[0.,-.032,.028,.052,-.04,.105]
const MUSCLE:=[0.,-.035,.008,.072,-.05,.17]
const Horns:=preload("res://scripts/female_horns.gd")
const ORIGIN:=Vector2(312,236)
const INK:="#301c27"

static func shape(a:Array)->Vector4:
 var v:Vector4=BONES[a[26]]
 v.y+=(a[22]-50)*.005
 v.z+=(a[20]-50)*.003
 return v

static func path(d:String,fill:String,stroke:String="none",width:float=1.5)->String:
 return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"/>'%[d,fill,stroke,width]

static func gradient(id:String,colors:Array,vertical:bool=false)->String:
 var s:='<linearGradient id="%s" x1="0" x2="%s" y1="0" y2="%s">'%[id,0 if vertical else 1,1 if vertical else 0]
 for i:int in range(colors.size()):
  s+='<stop offset="%s" stop-color="#%s"/>'%[float(i)/(colors.size()-1),Color(colors[i]).to_html(false)]
 return s+'</linearGradient>'

static func color(c:Color)->String:
 return "#"+c.to_html(false)

static func tint(d:String,fill:String,opacity:float)->String:
 return '<g opacity="%s">'%opacity+path(d,fill)+'</g>'

static func defs(skin:Color)->String:
 var warm:=skin.lerp(Color("bd4140"),.22)
 var blush:=warm.darkened(.17)
 return ('<defs>'+gradient("rim",[warm.darkened(.14),skin,skin.lightened(.13),warm,blush],true)
  +gradient("bowl",[blush.darkened(.36),blush,warm.lightened(.04),blush.darkened(.16),skin.darkened(.24)])
  +gradient("fold",[skin.darkened(.12),warm,skin.lightened(.22),blush],true)
  +gradient("hollow",[blush.darkened(.52),blush.darkened(.23),blush,skin],true)
  +gradient("coal",["201929","502932",warm.darkened(.28),warm],true)
  +gradient("metal",["603538","ffc471","fff6c1","bd7b51","603742"])
  +gradient("ivory",["b98060","fff5d8","fffdf2","e7c8a9","a56452"])+'</defs>')

# The outside edge of each foreground lock, in local ear coordinates.
# An open temple exposes the whole lobe. The asymmetric fade exposes only one.
const OPEN:="M-20 -40 V80"
const WAVE:="M9 -40 Q17 1 4 17 L9 11 Q6 19 -3 25 L0 21 Q-5 30 -9 36 V80"
const FRINGE:="M10 -40 Q15 -2 7 23 L11 16 Q8 28 2 34 L5 32 Q2 41 -1 46 V80"
const FRONT_LOCK:=[WAVE,OPEN,FRINGE,"M6 -40 Q12 5 5 22 L9 17 Q7 27 3 35 L5 31 Q5 37 2 47 V80",
 FRINGE,"M7 -40 Q14 -6 4 24 L6 18 Q2 34 -4 42 V80",
 "M10 -40 Q13 -2 1 16 L6 10 Q0 20 -8 26 L-5 25 Q-9 33 -13 37 V80",
 "M8 -40 Q12 -6 1 13 L3 8 Q0 16 -6 21 L-4 18 Q-6 28 -12 34 V80",OPEN,OPEN,OPEN]
const SIDE_LOCK:=[
 "M4 -40 Q3 -3 11 13 L11 9 Q13 22 17 26 Q9 21 3 12 L1 8 Q3 23 -4 41 V80",OPEN,
 "M-5 -40 C-4 -9 5 0 11 26 Q6 15 -2 3 V80",
 "M4 -40 Q4 -7 5 22 L3 15 Q3 35 6 49 L4 41 L5 80",
 "M-6 -40 Q-6 -16 4 0 Q14 15 19 40 Q12 18 0 -2 L-5 3 V80",
 "M-2 -40 Q-5 -8 5 38 L0 21 L-8 43 V80",
 "M7 -40 C5 -11 12 6 17 12 L14 4 Q17 11 23 15 Q15 13 9 8 Q8 17 0 24 L2 17 Q0 25 -4 32 V80",
 "M-7 -40 Q-5 6 15 24 Q3 19 -4 5 V80",OPEN,OPEN,OPEN]

static func ear(kind:int,skin:Color,side:bool,cut:int,left:bool,length:float=1.)->String:
 var lock:String=SIDE_LOCK[cut] if side else FRONT_LOCK[cut]
 if not side and left and cut==1: lock=WAVE
 var line:=color(skin.darkened(.68).lerp(Color(INK),.46))
 var shade:=color(skin.darkened(.47).lerp(Color("752937"),.19))
 var light:=color(skin.lightened(.48))
 var edge:String
 var bowl:String
 var ridge:String
 var highlight:String
 var accent:=""
 # All five outlines wrap the painted helix and return to the same jaw seam.
 match kind:
  ELF:
   edge="C22 -22 52 -33 84 -62 C74 -35 58 -12 40 4 Q33 10 28 20"
   bowl="C23 -15 53 -31 74 -50 Q51 -14 29 1"
   ridge="Q43 -14 64 -39 Q46 -16 25 -9"
   highlight="M10 -10 Q46 -25 78 -56"
   accent=path("M7 32 Q12 36 7 44 Q3 38 7 32Z","url(#metal)",shade,.7)
   accent+=path("M7 41 L10 48 7 54 4 48Z","#82dfc4",line,.8)
  GOBLIN:
   edge="C28 -28 68 -14 111 -40 Q99 -21 77 -11 L83 -11 C67 2 41 6 28 20"
   bowl="C27 -19 61 -12 98 -32 Q74 -12 29 1"
   ridge="C48 -11 59 -12 80 -24 Q53 -13 25 -9"
   highlight="M9 -11 C30 -24 72 -15 105 -36"
   accent=path("M36 9 Q41 9 42 13 L47 10 Q46 5 42 5Z","url(#metal)",line,.8)
   var hoop:="M17 29 C25 30 18 53 9 47 Q4 44 8 40"
   accent+=path(hoop,"none",line,4.3)+path(hoop,"none","url(#metal)",2.6)
  DEMON:
   edge="C23 -21 49 -28 74 -57 Q71 -38 54 -19 L62 -21 Q56 -11 42 -3 L47 -4 Q41 6 28 20"
   bowl="Q43 -23 67 -46 Q54 -19 29 1"
   ridge="Q49 -18 57 -34 Q42 -15 25 -9"
   highlight="M10 -10 Q46 -26 68 -50"
   accent=tint("M34 -24 Q55 -34 74 -57 Q71 -38 54 -19 L62 -21 Q56 -11 43 -5 Q55 -19 53 -21 L47 -16 Q57 -29 59 -37Z","url(#coal)",.94)
   accent+=path("M8 32 Q13 31 12 35 Q11 39 7 39 Q4 35 8 32Z","#f48c45",line,.95)
   accent+=path("M8 33 L10 34 7 36Z","#fffacd")
  MOON:
   edge="C26 -21 60 -34 99 -81 C84 -42 56 -17 40 3 Q32 12 28 20"
   bowl="Q63 -32 88 -64 Q56 -20 29 1"
   ridge="Q52 -22 77 -51 Q55 -23 25 -9"
   highlight="M11 -10 Q61 -33 92 -72"
   accent=path("M9 33 L12 37 9 41 6 37Z M9 41 L9 52","#e8fbff","#57496f",1.)
   accent+=path("M11 49 C-2 53 5 68 15 61 Q5 60 11 49Z","#ddfaff","#584676",.75)
   accent+=path("M33 8 Q57 12 70 -29 Q55 15 33 10Z","#e8fcff","#73679b",.45)
  ORC:
   edge="C24 -23 29 -15 45 -21 L49 -16 L50 -22 Q59 -24 66 -32 Q65 -11 50 0 L43 -1 L46 3 Q35 10 28 20"
   bowl="Q22 -15 37 -10 Q53 -13 60 -22 Q50 -5 29 1"
   ridge="Q44 -9 53 -14 Q46 -9 25 -9"
   highlight="M10 -10 Q18 -18 34 -16"
   accent=path("M31 12 Q36 10 38 15 L44 10 Q42 5 37 6Z M22 23 Q27 21 29 26 L34 20 Q32 16 28 17Z","url(#metal)",line,.9)
   var hoop:="M13 33 C18 45 4 56 3 41"
   accent+=path(hoop,"none",line,5.)+path(hoop,"none","url(#metal)",3.2)
 var start:="M-2 -1 Q4 -14 12 -15 " if side else "M0 -3 Q6 -13 12 -15 "
 var lobe:=" C21 34 10 50 -2 40" if side else " C20 33 5 46 -11 42"
 var outline:=start+edge+lobe
 var s:=path(outline,"url(#rim)",line,1.45)
 # In profile the tragus opens onto the cheek. From the front it is behind it.
 if not side:
  s+=path("M0 -3 Q-4 23 -11 42 Q-1 38 5 27 Q-2 14 0 -3Z","url(#hollow)")
  s+=path("M0 -5 Q-4 23 -12 44","none",line,1.45)
 s+=path("M4 5 Q6 -5 13 -8 "+bowl+" C18 9 21 18 8 29 Q8 18 4 15Z","url(#bowl)",shade,.85)
 s+=path("M6 4 Q9 -4 16 -4 Q26 -3 16 4 Q10 9 16 12 Q19 21 7 29 Q9 22 4 20 Q0 16 6 12 Q8 9 6 4Z","url(#hollow)")
 s+=path("M7 9 Q16 7 17 -2 Q21 -1 27 -6 "+ridge+" Q18 -6 14 -7 Q22 -4 12 3Z","url(#fold)")
 s+=path("M20 -2 Q32 -8 23 1 Q18 6 16 16 Q15 8 12 9Z","url(#fold)")
 s+=path("M15 22 Q16 17 23 10 Q21 17 15 22Z M7 12 Q2 14 4 19 Q6 15 10 16Z",shade)
 s+=path("M1 22 Q1 15 8 16 Q11 17 7 20 Q5 22 8 28 Q4 27 1 22Z","url(#fold)")
 s+=path(highlight,"none",light,1.1)
 s+=tint("M4 2 Q5 -8 14 -10 Q5 -4 4 2Z M11 7 Q15 4 16 0 Q17 4 11 7Z M9 31 Q16 28 21 20 Q15 31 9 31Z",light,.74)
 if side:
  # Carry the warm light on the cheek through the open edge of the concha.
  s+='<defs><linearGradient id="cheek"><stop stop-color="%s" stop-opacity="0"/><stop offset=".24" stop-color="%s"/><stop offset="1" stop-color="%s" stop-opacity="0"/></linearGradient></defs>'%[color(skin),color(skin),color(skin)]
  s+=path("M-2 -2 Q6 0 9 13 L6 31 Q11 39 -2 40 Q-10 15 -2 -2Z","url(#cheek)")
  s+=tint("M-1 -2 Q4 6 4 10 Q4 3 -1 -2Z M4 42 Q0 42 -3 39 Q1 44 4 42Z",shade,.72)
  s+=path("M1 22 Q3 17 7 18 Q9 19 6 22 Q4 27 8 29 Q3 29 1 22Z","url(#fold)")
 s+=accent
 var clips:=""
 if lock!=OPEN:
  # Use a clipped recess so dyed locks cross the root without tinting the ear.
  var id:="left" if left else "right"
  clips='<defs><clipPath id="lock%s"><path d="%s H132 V-110 H-20 V-40Z"/></clipPath>'%[id,lock]
  clips+='<clipPath id="ear%s"><path d="%sZ"/></clipPath></defs>'%[id,outline]
  s+='<g clip-path="url(#ear%s)">'%id
  for size:float in [10.,6.,2.]:
   s+='<g opacity=".19">'+path(lock,"none","#261325",size)+'</g>'
  s+='</g>'
  s='<g clip-path="url(#lock%s)">'%id+s+'</g>'
 var offset:=-91. if side else (-78. if left else 78.)
 var stretch:=-1.34 if side else (-1. if left else 1.)
 var lift:=1.12 if side else 1.
 return '<g transform="translate(%s 0) scale(%s %s)">'%[offset,stretch*length,lift*length]+clips+s+'</g>'

static func detail(kind:int,side:bool,skin:Color)->String:
 var shade:=color(skin.darkened(.48))
 var s:=""
 match kind:
  ELF:
   s=tint("M31 16 Q50 22 61 10 Q54 21 41 21 L47 25Z","#a65735",.75)
   s+=path("M45 20 L48 23 45 28 43 23Z","url(#metal)",shade,.55)
  GOBLIN:
   # Fine, scattered freckles in the shadow of the lower lid.
   s+=tint("M33 18 Q43 22 57 13 Q50 22 33 18",shade,.72)
   for spot:Vector3 in [Vector3(49,25,1.8),Vector3(42,28,1.2),Vector3(33,25,1.),Vector3(53,21,.85),Vector3(39,23,.7),Vector3(29,31,1.3),Vector3(45,34,.85),Vector3(56,27,1.),Vector3(21,29,.7)]:
    s+='<circle cx="%s" cy="%s" r="%s" fill="%s" opacity=".8"/>'%[spot.x,spot.y,spot.z,shade]
   s+=path("M36 25 l2 -2 1 2 -2 1Z M48 32 l3 -1 -2 3Z",color(skin.lightened(.46)))
  DEMON:
   s+=tint("M30 14 Q49 19 63 7 Q59 16 48 19 L51 17 Q41 19 30 14Z M60 17 Q57 23 49 25 L52 21Z M48 21 L40 27 43 22Z M54 26 L46 36 48 29Z M43 30 L40 35 40 31Z","url(#coal)",.94)
   s+=path("M42 17 Q55 16 60 11 Q54 17 42 17Z M55 20 L57 19 52 23Z M49 29 L51 28 48 32Z","#ff9a4a")
   s+=path("M44 17 L51 16 53 16 49 17Z","#fff2a1")
  MOON:
   s=path("M32 17 Q50 22 60 11 Q53 22 32 17 M44 22 Q36 39 55 34 Q37 44 44 22Z","#ebeaff")
   s+=path("M51 19 L52 25 57 26 52 27 51 32 50 27 46 26 50 25Z M34 23 l2 3 -2 2 -2 -2Z M30 31 l1.6 1.6 -1.6 1.6 -1.6 -1.6Z","#e2ffff")
  ORC:
   s=tint("M29 15 Q49 18 61 9 L52 19 56 19 45 31 49 21 36 23Z M56 26 L47 40 49 32Z",shade,.83)
 if side: return '<g transform="translate(33 3) scale(-.84 1)">'+s+'</g>'
 return s

# One side of the dental arch. The upper lip occludes the neck of a canine,
# while the lower lip curls around the foot of an upward-pointing tusk.
static func canine(kind:int)->String:
 var s:=""
 match kind:
  ORC:
   s=path("M10 3 Q18 1 20 -14 C23 -9 24 0 20 4 Q16 7 10 3Z","url(#ivory)",INK,.95)
   s+=path("M14 3 Q20 -1 20 -9 Q22 0 14 3Z","#fffdf1")
   s+=path("M10 3 Q16 6 22 1 Q18 8 10 3Z","#562a2d")
  DEMON:
   s=path("M9 0 Q13 -2 16 -1 C16 3 14 8 12 11 Q12 6 9 0Z","url(#ivory)",INK,.88)
   s+=path("M11 1 L14 0 13 6Z","#fffbed")
  GOBLIN:
   s=path("M6 0 L10 0 8 4Z M11 0 Q14 -2 18 -2 Q17 4 13 9 Q14 5 11 0Z","url(#ivory)",INK,.85)
   s+=path("M13 1 L16 0 14 5Z","#fffbed")
 return s

# The painted lip sits slightly higher on the tied and shoulder-length cuts.
const LIPS:=[61.,61.,61.,57.,57.,58.,59.,62.,61.,64.,65.]

static func mouth(kind:int,cut:int,side:bool,jaw:float,skin:Color)->String:
 var lip:=skin.lerp(Color("983441"),.44)
 var shade:=color(lip.darkened(.42))
 var s:=""
 if side:
  var y:=62. if kind!=ORC else 65.
  # The profile faces right. Follow the lateral projection of the lower jaw.
  var x:=3.+jaw*8.
  s+=tint("M0 -1 Q10 1 21 -3 L20 4 Q11 9 0 -1Z",color(lip),.77)
  s+=path("M-1 -2 Q7 0 22 -2 Q19 2 14 3 Q7 2 -1 -2Z",INK)
  if kind==ORC:
   s+='<g transform="translate(-1 0)">'+canine(kind)+'</g>'
  else:
   s+='<g transform="translate(27 0) scale(-1 1)">'+canine(kind)+'</g>'
   s+=path("M0 -2 Q9 0 22 -2 Q12 1 0 -2Z",shade)
  return '<g transform="translate(%s %s)">'%[x,y]+s+'</g>'
 var y:float=LIPS[cut]+(-2. if kind==GOBLIN else 1. if kind==ORC else 0.)
 var width:=1.+jaw*.52
 s+=tint("M-21 -3 C-10 -2 -6 -6 0 -3 C6 -6 10 -2 21 -3 Q0 16 -21 -3Z",color(lip),.78)
 s+=path("M-23 -4 Q-12 -1 0 -2 Q12 -1 23 -4 Q12 4 0 4 Q-12 4 -23 -4Z",INK)
 s+=tint("M-9 3 Q0 0 9 3 Q0 5 -9 3Z","#ba5158",.72)
 s+=path("M-8 5 Q0 7 9 5 Q1 9 -8 5Z",color(lip.lightened(.42)))
 s+=path("M-4 5 L2 5 0 6Z","#ffe2cb")
 var fang:=canine(kind)
 s+=fang+'<g transform="scale(-1 1)">'+fang+'</g>'
 if kind!=ORC:
  s+=path("M-24 -4 Q-12 -2 0 -2 Q12 -2 24 -4 Q14 -1 0 0 Q-14 -1 -24 -4Z",shade)
 return '<g transform="translate(1 %s) scale(%s 1)">'%[y,width]+s+'</g>'

static func render(a:Array,side:bool,scale:float,hood:bool=false,mfu:bool=false)->Image:
 var kind:int=a[26]
 var ears:int=a[30]
 var horns:int=a[31]
 if not kind and not ears and not horns: return null
 var skin:=Color8(a[27],a[28],a[29])
 var jaw:=shape(a).z
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="544" height="364" viewBox="-312 -236 544 364">'+defs(skin)
 var half:=detail(kind,side,skin)
 svg+=half
 if not side: svg+='<g transform="scale(-1 1)">'+half+'</g>'
 if not a[10] and kind in [GOBLIN,DEMON,ORC]:
  var lips:String=mouth(kind,a[4],side,jaw,skin)
  if mfu:
   var shift:=Vector2(25,37) if side else Vector2(0,69.-LIPS[a[4]])
   lips='<g transform="translate(%s %s)">'%[shift.x,shift.y]+lips+'</g>'
  svg+=lips
 if ears:
  var length:float=.77+.0046*a[41] if mfu and a.size()>41 else 1.
  svg+=ear(ears,skin,side,a[4],false,length)
  if not side: svg+=ear(ears,skin,false,a[4],true,length)
 if horns:
  var span:float=.8+.004*a[42] if mfu and a.size()>42 else 1.
  var horn:=Horns.horn(horns-1,a[4],side,skin,hood,span)
  svg+=horn
  if not side: svg+='<g transform="scale(-1 1)">'+horn+'</g>'
 if not side:
  var height:=roundi((a[21]-50)*.135)
  if kind==ORC:
   svg+='<g transform="translate(0 %d)">'%height+path("M-12 38 Q-8 35 -4 41 L-9 40Z M12 38 Q8 35 4 41 L9 40Z","#"+skin.darkened(.68).to_html(false))
   svg+=path("M-6 39 C-11 53 11 53 6 39","none",INK,3.8)+path("M-6 39 C-11 53 11 53 6 39","none","url(#metal)",2.6)+'</g>'
  if kind==GOBLIN:
   svg+='<g transform="translate(0 %d)">'%height+tint("M-8 42 Q-4 43 -2 46 Q-6 46 -8 42Z M7 42 Q4 43 2 46 Q6 46 7 42Z",color(skin.darkened(.5)),.76)+'</g>'
 elif kind==ORC:
  var ring:="M28 39 Q24 49 34 47 L36 43"
  svg+='<g transform="translate(0 %s)">'%((a[21]-50)*.094)+path(ring,"none",INK,3.6)+path(ring,"none","url(#metal)",2.6)+'</g>'
 var image:=Image.new()
 var error:=image.load_svg_from_string(svg+'</svg>',scale)
 assert(error==OK)
 return image

static func paint(dst:Image,anchor:Vector2,a:Array,side:bool,scale:float,hood:bool=false)->void:
 var layer:=render(a,side,scale,hood)
 if layer:
  var bounds:=layer.get_used_rect()
  dst.blend_rect(layer,bounds,bounds.position+Vector2i((anchor-ORIGIN*scale).round()))

# Model space starts at the sacrum, in the same units as FemaleMotion.
# The two curves share a tangent. Running straightens the trailing segment,
# while landing and rolling bring the barb back towards the hip.
static func tail(c:Node2D,skin:Color,tint:Color,time:float=0.,speed:float=0.,jump:float=0.,fold:float=0.)->void:
 var wave:=sin(time*2.3)
 var recoil:=sin(time*2.3-1.15)
 var mid:=Vector2(-480.-89.*speed,345.+32.*wave-192.*speed-288.*fold)
 var tangent:=Vector2(-215.,-65.+50.*wave-61.*speed-110.*fold)
 var root:=Vector2(-207.,50.+137.*speed)
 var end:=Vector2(-618.-255.*speed+38.*wave,-99.+151.*speed+84.*recoil+131.*jump-206.*fold)
 var last:=Vector2(-141.,-79.).lerp(Vector2(-178.,-12.),speed)
 var vertices:=PackedVector2Array()
 var colors:=PackedColorArray()
 var triangles:=PackedInt32Array()
 var ink:=Color("211624")
 var shade:=skin.darkened(.46)
 var light:=skin.lightened(.23)
 const STEPS:=36
 for i:int in range(STEPS+1):
  var t:=float(i)/STEPS
  var p:Vector2
  var axis:Vector2
  if t<.5:
   p=Vector2.ZERO.bezier_interpolate(root,mid-tangent,mid,t*2.)
   axis=Vector2.ZERO.bezier_derivative(root,mid-tangent,mid,t*2.)
  else:
   p=mid.bezier_interpolate(mid+tangent,end-last,end,t*2.-1.)
   axis=mid.bezier_derivative(mid+tangent,end-last,end,t*2.-1.)
  var n:=axis.normalized().orthogonal()*lerpf(32.,12.,sqrt(t))
  var ring:=i in [30,33]
  if ring: n*=1.24
  var band:=[ink,shade,skin,light,ink] if not ring else [ink,Color("683535"),Color("dc9955"),Color("ffdc86"),ink]
  for j:int in range(5):
   vertices.append(p+n*[-1.,-.76,.13,.61,1.][j])
   colors.append(tint*band[j])
   if i and j:
    var k:=vertices.size()-1
    triangles.append_array(PackedInt32Array([k-6,k-5,k,k,k-1,k-6]))
 RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),triangles,vertices,colors)
 var tip:=Transform2D(last.angle(),end)
 c.draw_colored_polygon(tip*PackedVector2Array([Vector2(-23,-58),Vector2(45,-38),Vector2(136,0),Vector2(45,38),Vector2(-23,58),Vector2(-5,0)]),ink*tint)
 c.draw_colored_polygon(tip*PackedVector2Array([Vector2(-11,-45),Vector2(108,0),Vector2(-11,44),Vector2(15,0)]),Color("644153")*tint)
 c.draw_colored_polygon(tip*PackedVector2Array([Vector2(0,-29),Vector2(94,0),Vector2(15,0)]),skin*tint)
 c.draw_colored_polygon(tip*PackedVector2Array([Vector2(15,0),Vector2(54,-7),Vector2(94,0),Vector2(54,7)]),Color("ff9944")*tint)

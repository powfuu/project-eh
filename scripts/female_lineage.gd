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

static func defs(skin:Color)->String:
 var flush:=skin.lerp(Color("921c34"),.22)
 return ('<defs>'+gradient("rim",[skin.darkened(.29),skin,skin.lightened(.18),skin.darkened(.14)],true)
  +gradient("inner",[flush.darkened(.43),flush.darkened(.08),skin.darkened(.4)])
  +gradient("horn",["100f1b","473649","1d1827","5f4553","251829","110e17"],true)
  +gradient("metal",["68403b","f0b765","fff6c1","a66a41","563541"])
  +gradient("ivory",["aa7256","fff6d8","ffe2a4","c6926a"])+'</defs>')

# Ear paths share the tragus at (0, 0). The profile foreshortens the face
# and exposes the full length of the ear behind the temple.
static func ear(kind:int,skin:Color)->String:
 var edge:String
 var bowl:String
 var fold:String
 var rim:String
 var accent:=""
 var dark:="#"+skin.darkened(.56).to_html(false)
 match kind:
  ELF:
   edge="M0 -7 C16 -22 44 -26 91 -85 C82 -57 72 -29 39 -5 C21 7 26 31 8 30 Q1 29 0 17"
   bowl="M5 -1 C14 -14 42 -20 81 -69 Q60 -31 31 -8 Q12 6 13 19 Q5 14 5 -1"
   fold="M7 12 Q9 0 22 -6 Q17 -6 15 -13 Q26 -10 46 -29 Q33 -10 21 -4 Q12 4 14 20"
   rim="M6 -7 Q48 -27 83 -73"
   accent=path("M9 22 L13 27 9 44 5 27Z","url(#metal)",INK,1.)+path("M9 28 L10 33 9 39 7 33Z","#87ffcc")
  GOBLIN:
   edge="M0 -11 C22 -29 63 -23 124 -39 Q107 -21 96 -20 L100 -16 C59 15 37 10 20 29 Q6 45 0 18"
   bowl="M4 -5 C29 -22 70 -19 106 -31 Q69 -7 45 0 Q23 6 15 23 Q7 19 4 -5"
   fold="M6 17 Q16 10 8 -5 Q19 -3 25 -11 Q24 -4 40 -8 L78 -21 Q53 -4 33 -3 Q20 -1 15 20"
   rim="M4 -10 C30 -26 73 -20 115 -36"
   accent=path("M29 15 C37 28 24 47 15 36 Q9 31 15 25","none",INK,5.7)+path("M29 15 C37 28 24 47 15 36 Q9 31 15 25","none","url(#metal)",3.8)
   accent+=path("M43 7 Q50 10 48 15 L54 12 Q54 6 50 4Z","url(#metal)",INK,.95)
  DEMON:
   edge="M0 -7 Q49 -36 84 -73 Q84 -53 65 -29 L73 -29 Q65 -17 44 -9 L55 -10 Q41 6 24 8 L30 11 Q10 52 0 18"
   bowl="M4 -2 Q40 -21 76 -60 C59 -21 21 -10 12 19 Q4 12 4 -2"
   fold="M5 10 Q12 3 8 -6 Q16 -1 27 -12 Q30 -15 25 -18 L50 -34 Q37 -18 21 -10 Q11 3 13 19"
   rim="M7 -9 Q51 -37 76 -62"
   accent=path("M49 -42 Q66 -53 84 -73 Q82 -55 65 -29 L73 -29 Q67 -19 45 -10 L57 -26 46 -22 66 -51Z","url(#horn)",INK,1.)
   accent+=path("M12 19 L19 15 16 24 9 30Z","#ff9c52",INK,1.)
  MOON:
   edge="M0 -8 C16 -24 61 -26 111 -99 C98 -55 75 -24 40 -7 C20 7 22 36 7 31 Q0 28 0 17"
   bowl="M5 -3 Q12 -12 35 -20 Q74 -39 100 -78 C76 -28 18 -15 12 19 Q6 13 5 -3"
   fold="M6 15 Q10 8 9 -5 Q21 -4 28 -12 L22 -15 Q39 -14 63 -34 Q45 -13 21 -6 Q13 1 12 20"
   rim="M5 -7 Q65 -29 101 -83"
   accent=path("M9 23 L14 29 10 35 6 29Z M10 34 L10 48","#d6faff","#4c446a",1.3)
   accent+=path("M10 45 C-4 54 7 73 19 60 Q5 61 10 45Z","#dbf7ff","#584676",1.1)
   accent+=path("M28 0 Q54 9 73 -33 Q55 13 28 2Z M41 -10 L38 -1 34 -4 39 -13Z","#fefbff","#9177ba",.7)
  ORC:
   edge="M0 -9 Q9 -21 33 -20 L39 -15 L41 -21 Q54 -21 71 -35 Q70 -12 56 -2 L50 -4 52 2 Q41 17 26 29 C15 39 5 32 0 21"
   bowl="M5 -2 Q12 -14 36 -11 Q45 -9 63 -24 Q53 -5 39 0 Q29 3 19 21 Q6 20 5 -2"
   fold="M5 12 Q23 7 12 -5 L21 -4 Q19 -11 31 -10 Q25 -6 29 -5 L47 -11 Q37 -3 25 0 L17 20"
   rim="M6 -10 Q14 -18 32 -17 L39 -13"
   accent=path("M48 4 Q61 0 54 14 L45 21 Q45 12 37 12Z M30 17 Q40 17 41 25 L34 31 Q32 26 25 25Z","url(#metal)",INK,1.3)
   accent+=path("M21 25 C24 50 4 47 8 31","none",INK,7.)+path("M21 25 C24 50 4 47 8 31","none","url(#metal)",4.3)
 var light:="#"+skin.lightened(.45).to_html(false)
 return path(edge,"url(#rim)",INK,2.)+path(bowl,"url(#inner)",dark,1.)+path(fold,"url(#rim)",dark,.85)+path(rim,"none",light,1.35)+accent

# A pair of recurved ram horns. Raised growth rings turn with the curve.
static func ram()->String:
 var s:='<ellipse cx="5" cy="6" rx="22" ry="13" fill="#190c1b" fill-opacity=".4"/>'
 s+=path("M-12 -6 L-19 6 -9 4 -11 17 -1 10 5 23 10 11 22 17 20 9 30 10 21 -4Z","url(#horn)",INK,1.3)
 s+=path("M-12 0 L-8 1 -12 5Z M1 5 L9 6 5 16Z M14 6 L18 9 19 13Z","#b65246")
 s+=path("M-12 -6 C-2 -57 66 -98 102 -58 C129 -29 102 8 71 -7 Q99 -11 87 -33 C72 -53 37 -30 24 10 Q5 19 -12 -6Z","url(#horn)","#120f19",3.)
 s+=path("M-6 -11 Q42 -83 88 -56 Q42 -69 12 4Z","#241f30")
 s+=path("M9 -35 Q64 -94 101 -54 Q65 -88 9 -35Z M94 -41 Q107 -21 87 -12 Q103 -22 94 -41Z","#a98b99")
 for ridge:String in ["M-9 -16 Q14 -15 29 1","M2 -32 Q25 -30 36 -12","M17 -47 Q39 -42 46 -22","M35 -60 Q54 -54 58 -32","M57 -70 Q72 -61 72 -38","M81 -71 Q94 -60 84 -36","M104 -54 Q107 -48 90 -30","M110 -29 Q104 -22 89 -22"]:
  s+=path(ridge,"none","#160e1a",3.3)+'<g transform="translate(0 -1.5)">'+path(ridge,"none","#765568",1.)+'</g>'
 s+=path("M-10 -10 Q13 -10 26 7 L24 11 Q6 -2 -12 -4Z","url(#metal)",INK,1.1)
 return s

static func detail(kind:int,side:bool,skin:Color)->String:
 var shade:="#"+skin.darkened(.54).to_html(false)
 var s:=""
 match kind:
  ELF:
   s=path("M31 16 Q50 22 61 10 Q54 21 41 21 L47 25Z","#bd6e47")
   s+=path("M45 20 L49 23 45 29 42 23Z","url(#metal)",shade,.55)
  GOBLIN:
   s=path("M33 18 Q43 22 57 13 Q48 23 33 18 M43 27 l4 -3 2 3 -5 3Z M36 32 l3 -2 1 3 -3 1Z M52 22 l3 -1 1 2 -4 1Z",shade)
   s+=path("M36 25 l2 -2 1 2 -2 1Z M48 32 l3 -1 -2 3Z","#"+skin.lightened(.46).to_html(false))
  DEMON:
   s=path("M27 15 Q51 18 63 5 L58 26 50 31 49 24 38 29 43 23Z M56 31 L51 46 46 48 49 35Z M46 32 L38 43 35 38Z","url(#horn)",shade,.65)
   s+=path("M32 17 L52 19 59 13 53 22Z M53 25 L57 23 53 29Z M50 36 L54 33 51 41Z","#ff8440")
   s+=path("M40 18 L50 18 53 17 50 20Z","#fff2a1")
  MOON:
   s=path("M32 17 Q50 22 60 11 Q53 22 32 17 M44 22 Q36 39 55 34 Q37 44 44 22Z","#ebeaff")
   s+=path("M51 19 L52 25 57 26 52 27 51 32 50 27 46 26 50 25Z M34 23 l2 3 -2 2 -2 -2Z M30 31 l1.6 1.6 -1.6 1.6 -1.6 -1.6Z","#e2ffff")
  ORC:
   s=path("M29 15 Q49 18 61 9 L52 19 56 19 45 31 49 21 36 23Z M56 26 L47 40 49 32Z",shade)
 if side: return '<g transform="translate(33 3) scale(-.84 1)">'+s+'</g>'
 return s

static func teeth(kind:int,side:bool,jaw:float,skin:Color)->String:
 var shade:="#"+skin.darkened(.62).to_html(false)
 var s:=""
 if kind==ORC:
  # Lower tusks emerge from the lip, in front of the upper jaw.
  s+=path("M-18 2 Q-6 7 3 -3 L3 4 Q-6 10 -18 2Z",shade)
  s+=path("M-5 5 Q6 0 7 -22 Q16 0 6 7 Q0 11 -5 5Z","url(#ivory)",INK,1.2)
  s+=path("M0 5 Q6 0 7 -13 Q7 2 0 5Z","#fff9e0")
 elif kind in [GOBLIN,DEMON]:
  s+=path("M-16 0 Q-5 0 6 -4 L3 -1 Q-6 5 -16 0Z",shade)
  s+=path("M-5 0 L3 -2 Q3 6 -1 11Z","url(#ivory)",INK,1.)
  if kind==GOBLIN: s+=path("M6 -4 L10 -6 8 3Z","url(#ivory)",INK,.85)
 var x:=17.+jaw*12.
 if side:
  x=16.+jaw*12.
  if kind==GOBLIN: x-=4.
  if kind==ORC: x-=3.
 return '<g transform="translate(%s %s)">%s</g>'%[x,61 if side else 57,s]

static func render(a:Array,side:bool,scale:float,hood:bool=false)->Image:
 var kind:int=a[26]
 var ears:int=a[30]
 var horns:bool=kind==DEMON and a[31]==1
 if not kind and not ears: return null
 var skin:=Color8(a[27],a[28],a[29])
 var jaw:=shape(a).z
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="544" height="364" viewBox="-312 -236 544 364">'+defs(skin)
 var half:=detail(kind,side,skin)
 if not a[10]: half+=teeth(kind,side,jaw,skin)
 if ears:
  var root:=Vector2(-94,1) if side else Vector2(76,0)
  if side and hood: root.x-=26.
  # The root wraps around the original lobe. The outer rim starts
  # higher on the skull in profile than in the frontal projection.
  var base:="M2 -9 Q10 -28 26 -18 L26 13 Q13 51 3 35 Q-2 26 3 17Z" if side else "M1 -6 L12 -11 22 17 Q14 39 5 35 Q-2 30 1 17Z"
  var concha:=path(base,"url(#rim)")
  concha+=path("M0 -7 Q-5 -3 0 6 L-2 15 Q-2 25 6 29 Q-2 18 5 12 L5 3Z","url(#inner)")
  if side: concha+=path("M0 -8 Q11 -29 25 -17 M0 30 Q4 49 15 38 L24 27","none",INK,1.3)
  half+='<g transform="translate(%s %s) scale(%s 1)">'%[root.x,root.y,-1.34 if side else 1.]+concha+ear(ears,skin)+'</g>'
 if horns:
  var temple:=Vector2(-61,-85) if side else Vector2(57,-76)
  if a[4]>=8: temple.y+=11.
  half+='<g transform="translate(%s %s) scale(%s 1.18)">'%[temple.x,temple.y,-1.52 if side else 1.]+ram()+'</g>'
 svg+=half
 if not side:
  svg+='<g transform="scale(-1 1)">'+half+'</g>'
  var height:=roundi((a[21]-50)*.135)
  if kind==ORC:
   svg+='<g transform="translate(0 %d)">'%height+path("M-12 38 Q-8 35 -4 41 L-9 40Z M12 38 Q8 35 4 41 L9 40Z","#"+skin.darkened(.68).to_html(false))
   svg+=path("M-6 39 C-11 53 11 53 6 39","none",INK,3.8)+path("M-6 39 C-11 53 11 53 6 39","none","url(#metal)",2.6)+'</g>'
  if kind==GOBLIN:
   svg+='<g transform="translate(0 %d)">'%height+path("M-7 39 L0 46 7 39 3 45 0 48 -4 45Z","#"+skin.darkened(.45).to_html(false))+'</g>'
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

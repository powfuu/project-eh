extends RefCounted

# A horn grows along two tangent cubics. The same cross sections describe
# the outline, the lengthwise grain and the curved edges of the growth rings.
const SPINES:=[
 [Vector2(14,-43),Vector2(65,-83),Vector2(87,-51),Vector2(105,-25),Vector2(84,-8),Vector2(65,-16)],
 [Vector2(6,-19),Vector2(12,-44),Vector2(25,-62),Vector2(38,-80),Vector2(58,-90),Vector2(78,-110)],
 [Vector2(13,-22),Vector2(24,-53),Vector2(15,-79),Vector2(6,-105),Vector2(-13,-116),Vector2(-30,-125)]]
# Root, crest, backlight, ridge highlight and inner shadow.
const PALETTES:=[
 ["281620","493348","966574","e0b099","130e1c"],
 ["431c28","8a4036","d87542","ffc684","260f1b"],
 ["70443e","dea977","ffdda8","fff5d5","492534"]]
const TEMPLES:=[Vector2(67,-96),Vector2(64,-91),Vector2(65,-96),Vector2(62,-94),
 Vector2(63,-93),Vector2(62,-94),Vector2(67,-98),Vector2(63,-91),
 Vector2(56,-76),Vector2(56,-93),Vector2(59,-80)]
const RADII:=[22.,20.,18.]
const RINGS:=[10,15,7]
const STEPS:=40

static func stroke(d:String,fill:String,ink:String="none",width:float=1.,opacity:float=1.)->String:
 return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s" opacity="%s" stroke-linecap="round" stroke-linejoin="round"/>'%[d,fill,ink,width,opacity]

static func point(p:Vector2)->String:
 return "%.2f %.2f "%[p.x,p.y]

static func section(spine:Array,t:float,style:int)->Transform2D:
 var k:=0 if t<.58 else 3
 var u:=t/.58 if not k else (t-.58)/.42
 var start:=Vector2.ZERO if not k else Vector2(spine[2])
 var center:=start.bezier_interpolate(spine[k],spine[k+1],spine[k+2],u)
 var axis:=start.bezier_derivative(spine[k],spine[k+1],spine[k+2],u).normalized()
 var radius:float=RADII[style]*pow(1.-t,[.83,1.08,.94][style])
 radius*=1.+(.04 if style==1 else .018)*cos(t*TAU*RINGS[style])*(1.-t)
 return Transform2D(axis.orthogonal()*radius,axis*radius,center)

static func across(frame:Transform2D,u:float)->Vector2:
 return frame*Vector2(u,-.28*(1.-u*u))

static func strip(frames:Array[Transform2D],low:float,high:float)->String:
 var d:="M"
 for i:int in range(STEPS+1): d+=point(across(frames[i],low))
 for i:int in range(STEPS-1,-1,-1): d+=point(across(frames[i],high))
 # Close along the bowed base, even on the widest strip.
 for i:int in range(1,9): d+=point(across(frames[0],lerpf(high,low,i/9.)))
 return d+"Z"

static func shaft(style:int)->String:
 var colors:Array=PALETTES[style]
 var spine:Array=SPINES[style]
 var frames:Array[Transform2D]=[]
 for i:int in range(STEPS+1): frames.append(section(spine,float(i)/STEPS,style))
 var s:=stroke(strip(frames,-1.,1.),"#"+colors[0],"#201320",2.3)
 # The brightest plane faces the crown. Narrow fibres carry the light
 # around the turn, where a flat screen-space gradient would break.
 for band:Vector4 in [Vector4(-1.,-.91,2,.56),Vector4(-.91,-.58,4,.7),Vector4(-.59,0,4,.27),
  Vector4(-.06,.96,1,1.),Vector4(.12,.87,2,.38),Vector4(.28,.71,2,.46),Vector4(.38,.62,3,.26),
  Vector4(.47,.52,3,.5),Vector4(.78,.93,0,.33),Vector4(.92,1.,4,.58)]:
  var fill:String="#"+colors[int(band.z)]
  s+=stroke(strip(frames,band.x,band.y),fill,fill,.56,band.w)
 var rings:int=RINGS[style]
 for i:int in range(1,rings-1):
  var t:=float(i)/rings
  var f:=section(spine,t,style)
  var relief:=(1.-t)*(.92 if style!=2 else .55)
  var ridge:="M"+point(f*Vector2(-1,0))+"Q"+point(f*Vector2(0,-.52))+point(f*Vector2(1,0))
  s+=stroke(ridge,"none","#"+colors[4],3.7*relief,.72)
  var light:="M"+point(f*Vector2(-.34,-.16))+"Q"+point(f*Vector2(.29,-.29))+point(f*Vector2(.96,.04))
  s+=stroke(light,"none","#"+colors[3],1.45*relief,.65)
  if i%2==1:
   var flake:="M"+point(f*Vector2(.25,-.2))+"L"+point(f*Vector2(.29,.10))+point(f*Vector2(.32,-.22))
   s+=stroke(flake,"#"+colors[3],"none",0.,.66)
 return s

static func horn(style:int,cut:int,side:bool,skin:Color,hood:bool,span:float=1.)->String:
 var temple:Vector2=TEMPLES[cut]
 if side: temple=Vector2(-67 if cut<8 else -60,temple.y-4)
 if hood: temple=Vector2(-55,-74)
 var covered:=cut not in [8,10]
 var scale_x:float=-1.24 if side else 1.
 var colors:Array=PALETTES[style]
 var shade:="#"+skin.darkened(.44).lerp(Color(colors[4]),.36).to_html(false)
 var warm:="#"+skin.lerp(Color(colors[0]),.24).to_html(false)
 var glint:="#"+skin.lightened(.23).to_html(false)
 var s:='<g transform="translate(%s %s) scale(%s %s)">'%[temple.x,temple.y,scale_x*span,span]
 # Align the shadow and the raised skin at the root with the first cross section.
 var axis:Vector2=SPINES[style][0]
 var socket:='<g transform="rotate(%s) scale(%s)">'%[90.+rad_to_deg(axis.angle()),RADII[style]/22.]
 s+='<defs><radialGradient id="depth"><stop stop-color="#1b0c1a" stop-opacity=".85"/><stop offset=".56" stop-color="#1b0c1a" stop-opacity=".52"/><stop offset="1" stop-color="#1b0c1a" stop-opacity="0"/></radialGradient></defs>'
 s+=socket+'<ellipse cy="1" rx="30" ry="15" fill="url(#depth)" opacity=".42"/></g>'
 if covered:
  # Narrow tapered openings retain the original dyed hair across the base.
  var edge:="M-27 -8 Q-19 -12 -11 -3 L-15 -11 Q-6 -9 0 2 L-2 -5 Q6 -2 12 6 Q13 3 9 -3 Q20 1 27 15"
  if side: edge="M-30 -8 Q-17 -12 -10 -5 L-12 -9 Q-5 -7 2 2 Q0 -3 -4 -8 Q7 -5 13 4 L11 -2 Q22 4 28 14"
  if cut==9: edge="M-29 -6 Q-21 -10 -14 -7 L-14 -9 Q-10 -8 -9 -5 L-8 -7 Q3 -6 9 2 L8 0 Q15 2 29 16"
  s+='<defs><clipPath id="socket"><path d="'+edge+' H134 V-150 H-50 V-19Z"/></clipPath></defs>'
  s+='<g clip-path="url(#socket)">'+shaft(style)+'</g>'
  s+=socket+'<ellipse cy="-1" rx="26" ry="13" fill="url(#depth)" opacity=".43"/></g>'
 else:
  s+=socket+stroke("M-24 0 Q-17 10 -4 9 Q16 10 24 0 L21 -5 -21 -5Z",shade)+'</g>'
  s+=shaft(style)
  s+=socket+'<ellipse cy="-3" rx="25" ry="17" fill="url(#depth)" opacity=".61"/>'
  s+=stroke("M-25 3 Q-24 0 -21 -7 Q-19 3 -12 4 L-14 -3 Q-9 5 -4 5 L-4 3 Q9 9 19 1 L22 -7 Q23 2 25 4 Q19 5 14 9 Q3 14 -14 9 Q-18 5 -25 3Z",warm)
  s+=stroke("M-20 1 Q-17 5 -9 6 L-11 3 Q-6 7 1 7 Q-15 9 -20 1Z M11 7 Q19 5 21 1 Q19 7 11 7Z",glint,"none",0.,.66)
  s+=stroke("M-22 2 Q-15 10 -6 10 Q-14 11 -22 2Z M12 9 Q19 6 22 2 Q18 8 12 9Z",shade,"none",0.,.54)
  s+=stroke("M-24 10 Q-18 8 -14 10 Q-19 9 -24 10Z M-18 15 Q-16 12 -9 12 Q-15 13 -18 15Z M5 11 Q16 8 22 12 Q14 10 5 11Z",shade,"none",0.,.53)+'</g>'
 return s+'</g>'

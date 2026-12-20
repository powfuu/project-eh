extends RefCounted

# Local coordinates are relative to the visible eye in the female skeleton.
const Lineage=preload("res://scripts/female_lineage.gd")
const INK:="#26141e"
const EYES:=[Vector2i(267,202),Vector2i(625,202),Vector2i(1007,202),Vector2i(267,553),Vector2i(633,553),Vector2i(1007,553),Vector2i(279,912),Vector2i(635,912),Vector2i(1004,911),Vector2i(283,1275),Vector2i(636,1275)]
const ROWS:=[0,362,728,1083,1448]

static func path(d:String,fill:String,stroke:String="none",width:float=1.5)->String:
 return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"/>'%[d,fill,stroke,width]

static func hex(c:Color)->String:
 return "#"+c.to_html(false)

static func portrait(atlas:Image,a:Array,skin:Color,hair:Color,brow:Color,iris:Color,beard:Color,hood:bool,scale:float)->Image:
 var cut:int=a[4]
 var row:=cut/3
 var origin:=Vector2i(cut%3*362,ROWS[row])
 var region:=Rect2i(origin,Vector2i(362,ROWS[row+1]-origin.y))
 var eye:Vector2i=EYES[cut]-origin
 var pic:=atlas.get_region(region)

 # The long ponytail ends flush with the atlas crop. Taper each lock separately.
 if cut==5:
  for x:int in range(25,102):
   var u:=float(x-25)
   var tip:=329.+21.*absf(sin(u*.103))+8.*sin(u*.247)
   for y:int in range(305,361):
    var strand:=pic.get_pixel(x,y)
    strand.a*=1.-smoothstep(tip-2.,tip,float(y))
    pic.set_pixel(x,y,strand)

 var tint:=skin/Color8(250,227,208)
 var roots:bool=a[34]==1
 var palette:Array=preload("res://scripts/game.gd").HAIR
 var custom:bool=roots or a[33]<palette.size()
 var streak:=preload("res://scripts/creator_front.gd").hair_color(palette,a[33]) if custom else Color.TRANSPARENT
 var neutral:bool=a[5]==1
 var base:=hair.darkened(.87)
 var gloss:=hair.lightened(.45)
 var brow_slope:float=[0.0,-.17,.22,0.0][a[8]]
 var eye_y:float=[0.,-.19,.18][a[6]]
 var kind:int=a[26]
 var bones:=Lineage.shape(a)
 var eye_size:float=bones.y
 var jaw:float=bones.z
 var nose:float=(a[21]-50)*.22/1.4
 var miniature:=scale<1
 var divisor:=3 if miniature else 1
 if miniature:
  pic.resize(121,roundi(pic.get_height()/3.0),Image.INTERPOLATE_BILINEAR)
 var bounds:=pic.get_used_rect()
 for y:int in range(bounds.position.y,bounds.end.y):
  var dy:=y*divisor-eye.y
  for x:int in range(bounds.position.x,bounds.end.x):
   var dx:=x*divisor-eye.x
   if hood and dx< -155:
    pic.set_pixel(x,y,Color.TRANSPARENT)
    continue
   var pixel:=pic.get_pixel(x,y)
   if not miniature and dx> -65 and dy> -56 and dy<133:
    var sx:=float(dx)
    var sy:=float(dy)
    # Keep the inner corner under the fringe. Project the iris into the
    # visible white of the eye and level the upper lid towards the temple.
    var lid:float=dy-dx*.17
    var lens:float=(1.-smoothstep(8.,34.,absf(dx)))*(1.-smoothstep(6.,21.,absf(lid)))
    sx-=(dx*eye_size+minf(0.,dx-5.)*.36)*lens
    sy-=(lid*(eye_size+eye_y+.07)-dx*(.11-bones.x)-1.)*lens
    # Match the front's nose height and jaw width, keeping the lips together.
    var bridge:float=smoothstep(14.,42.,dx)*(1.-smoothstep(5.,22.,absf(dy-34.)))
    sx+=(5.-bones.w)*bridge
    sy-=(nose+(4. if kind==Lineage.GOBLIN else 0.))*bridge
    var chin:float=smoothstep(50.,100.,dy)*(1.-smoothstep(106.,133.,dy))
    var contour:float=chin*(1.-smoothstep(12.,54.,absf(dx)))
    sx-=(dx+28.)*jaw*contour
    sy+=contour*(6.-jaw*18.+(6. if kind==Lineage.GOBLIN else 0.))
    if kind==Lineage.ORC:
     sx-=7.*contour
    var lip:float=smoothstep(-13.,10.,dx)*(1.-smoothstep(4.,20.,absf(dy-61.)))
    sy+=lip*(3. if kind==Lineage.GOBLIN else 5.)
    var arch:float=(1.0-smoothstep(5,15,absf(dy+31)))*(1.0-smoothstep(13,40,absf(dx)))
    sy+=arch*(dx*(brow_slope-bones.x)-((dy+31)*.32 if a[8]==3 else 0.0))
    sx=clampf(sx+eye.x,0,360)
    sy=clampf(sy+eye.y,0,pic.get_height()-2)
    var ix:=int(sx)
    var iy:=int(sy)
    var top:=atlas.get_pixel(origin.x+ix,origin.y+iy).lerp(atlas.get_pixel(origin.x+ix+1,origin.y+iy),sx-ix)
    var low:=atlas.get_pixel(origin.x+ix,origin.y+iy+1).lerp(atlas.get_pixel(origin.x+ix+1,origin.y+iy+1),sx-ix)
    pixel=top.lerp(low,sy-iy)
    pic.set_pixel(x,y,pixel)
   if pixel.a<.01: continue
   var col:=pixel
   var eye_region:bool=abs(dx+7)<22 and absf(dy-dx*.17)<15
   var flesh:float=smoothstep(.25,.55,pixel.r)*smoothstep(.018,.105,pixel.r-pixel.b)
   if cut!=8:
    var hair_zone:=maxf(smoothstep(25.,40.,-dx),smoothstep(39.,59.,-dy))
    flesh*=lerpf(1.,smoothstep(.025,.10,pixel.r-pixel.g),hair_zone)
   if eye_region and minf(pixel.g,pixel.b)>pixel.r+.006:
    var pupil:=smoothstep(.006,.045,minf(pixel.g,pixel.b)-pixel.r)
    var lens_color:Color=(iris*minf(1.35,pixel.g*1.35)).lerp(Color.WHITE,smoothstep(.76,1.,pixel.g))
    if a[7]!=7: col=pixel.lerp(lens_color,pupil)
    if kind in [Lineage.GOBLIN,Lineage.DEMON,Lineage.MOON]:
     var glint:=smoothstep(.72,.96,pixel.g)
     var gleam:Color=(iris*(.54+pixel.g)).lerp(Color.WHITE,glint)
     if kind==Lineage.MOON: gleam=gleam.lerp(Color(.76,.97,1.),.38)
     else:
      var slit:=absf(dx+1.)+.17*absf(dy+1.)
      gleam=Color(.08,.035,.075).lerp(gleam,smoothstep(1.7,3.45,slit)+glint*.25)
     col=col.lerp(gleam,pupil)
   elif eye_region and kind in [Lineage.GOBLIN,Lineage.DEMON] and pixel.r-pixel.b<.12:
    var white:=Color(.16,.065,.115) if kind==Lineage.DEMON else Color(.98,.85,.46)
    col=pixel.lerp(white,smoothstep(.56,.85,pixel.g)*(1.-smoothstep(.02,.12,pixel.r-pixel.b)))
   elif not eye_region or pixel.r-pixel.b>.12:
    if (not neutral or custom or a[25]!=15) and (dx< -24 or dy< -15 or dx>12) and flesh<1.0:
     var v:=pixel.g
     # Keep warm antialiased skin boundaries and dark ink out of the hair highlights.
     var coverage:=smoothstep(.045,.105,v)*(1.-smoothstep(.031,.077,pixel.r-pixel.g))*(1.-smoothstep(.42,.58,v))
     var strand:=pixel if neutral else base.lerp(hair,smoothstep(.02,.185,v)).lerp(gloss,smoothstep(.17,.5,v))
     if not custom: strand*=1.+(a[25]-15)*.01*smoothstep(.09,.34,v)
     if roots:
      var radius:=Vector2((dx+84)*.82,dy+151).length()
      var weight:float=(1.-smoothstep(32.,134.,radius))*a[25]*.01
      var root_color:=streak.darkened(.87).lerp(streak,smoothstep(.02,.185,v)).lerp(streak.lightened(.45),smoothstep(.17,.5,v))
      strand=(pixel if neutral else strand).lerp(root_color,weight)
     elif custom:
      var highlight:float=smoothstep(.115,.245,v)*a[25]*.01
      strand=(pixel if neutral else strand).lerp(streak.lightened(.24*smoothstep(.27,.5,v)),highlight)
     col=pixel.lerp(strand,coverage*smoothstep(.80,.97,pixel.a)*(1.-flesh))
    if flesh>0:
     col=col.lerp(pixel*tint,flesh)
   if abs(dx)<30 and abs(dy+31)<13 and pixel.g<.4:
    # Only recolor strokes bounded by skin above and below the brow.
    var step_y:=maxi(1,9/divisor)
    var above:=atlas.get_pixel(origin.x+x*divisor,origin.y+(y-step_y)*divisor)
    var below:=atlas.get_pixel(origin.x+x*divisor,origin.y+(y+step_y)*divisor)
    if above.r>.54 and below.r>.54 and above.r-above.b>.06 and below.r-below.b>.06:
     col=pixel if a[12]==1 else brow*(.34+pixel.g)
   if col!=pixel: pic.set_pixel(x,y,Color(col,pixel.a))
 var image:=Image.create(roundi(360*scale),roundi(420*scale),false,Image.FORMAT_RGBA8)
 var factor:=.76*scale
 pic.fix_alpha_edges()
 pic.resize(roundi(pic.get_width()*factor*divisor),roundi(pic.get_height()*factor*divisor),Image.INTERPOLATE_BILINEAR)
 var dest:=Vector2i((Vector2(270,170)*scale-Vector2(eye)*factor).round())
 var neck:=Image.new()
 var tone:=skin
 var neck_svg:='<svg xmlns="http://www.w3.org/2000/svg" width="360" height="420" viewBox="-270 -170 360 420">'
 neck_svg+=path("M-101 74 L-54 77 Q-55 104 -49 124 L-105 124 Q-99 103 -101 74Z",hex(tone),INK,1)
 neck_svg+=path("M-94 86 L-57 90 L-54 110Z",hex(tone.darkened(.24)))
 var ok:=neck.load_svg_from_string(neck_svg+"</svg>",scale)
 assert(ok==OK)
 image.blend_rect(neck,neck.get_used_rect(),neck.get_used_rect().position)
 image.blend_rect(pic,Rect2i(Vector2i.ZERO,pic.get_size()),dest)
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="360" height="420" viewBox="-270 -170 360 420">'
 if a[10]:
  var length:float=[0,24,0,9,65,21,31,43,4,19,0,48][a[10]]
  if a[10] in [2,5,9]: svg+=path("M24 33 Q6 27 -7 43 Q4 35 23 36Z",hex(beard))
  if a[10]!=2: svg+=path("M-64 39 Q-26 71 20 57 L%s %s Q-31 81 -64 39Z"%[16-length*.2,72+length],hex(beard))
  if a[10]==10: svg+=path("M-70 -8 L-51 49 L-68 33Z",hex(beard))
  var overlay:=Image.new()
  var error:=overlay.load_svg_from_string(svg+"</svg>",scale)
  assert(error==OK)
  image.blend_rect(overlay,overlay.get_used_rect(),overlay.get_used_rect().position)
 return image

# Layers in the same 853 x 1843 coordinate system as the animated joints.
static func clothes(armor:bool)->Dictionary:
 var cloth:="#413049" if armor else "#633f46"
 var fold:="#241d33" if armor else "#37242e"
 var hem:="#785333" if armor else "#aa9473"
 var trim:="#d7b87d" if armor else "#d2c7b1"
 var metal:="#77788a" if armor else "#a5a4ad"
 var parts:Dictionary={}
 if armor:
  parts[1]=path("M531 44 Q425 -36 318 67 Q265 165 258 293 L368 343 L439 300 Q309 256 531 44Z",cloth,INK,4)+path("M312 272 Q326 122 531 44 Q361 144 370 268 L431 302Z",fold)+path("M317 265 Q332 124 530 46","none",trim,5)
  parts[12]=path("M260 281 Q380 260 500 351 L479 393 Q367 346 260 281Z",fold,INK,3)
 parts[2]=path("M360 300 Q416 285 478 332 L521 402 C624 497 612 548 534 590 Q480 689 528 809 L504 890 Q389 916 261 862 Q242 821 304 722 Q324 660 267 471 Q243 350 360 300Z",cloth,INK,4)
 parts[2]+=path("M284 451 Q361 641 562 565 L520 603 Q461 632 382 610 L475 650 L319 627 L342 738 L280 786 Q323 692 284 451",fold)
 parts[2]+=path("M412 476 Q497 414 548 462 L524 451 Q480 448 412 476 M391 579 Q478 604 518 586 L483 601Z","#95626a")
 parts[2]+=path("M291 747 Q392 782 503 748 L521 805 Q412 851 263 815Z","#35212a",INK,4)+path("M466 767 L501 761 L510 800 L474 807Z","none",trim,7)
 for y:int in [647,699]:
  parts[2]+='<circle cx="451" cy="%s" r="8" fill="%s" stroke="#291828" stroke-width="2"/>'%[y,metal]
 if armor:
  parts[2]+=path("M339 355 L507 376 Q612 472 590 540 L515 620 L328 583Z",metal,INK,4)+path("M387 413 L544 425 L581 485 L525 444Z","#d9d6d2")+path("M342 497 Q489 617 588 533 L515 616 L330 579Z","#4d495e")+path("M368 579 L510 609 L559 552","none",trim,6)
 parts[11]=path("M353 279 L385 248 L456 293 L482 273 L499 337 L534 396 L470 364 L351 386 L305 338Z",hem,INK,3)+path("M373 279 L468 357 L480 282 L477 366 L363 327Z","#68574e")
 parts[7]=path("M256 459 Q222 329 360 328 Q461 335 397 442 Q337 484 256 459Z",cloth,INK,2)
 parts[6]='<defs><linearGradient id="silk"><stop stop-color="#422935"/><stop offset=".32" stop-color="#76525a"/><stop offset=".73" stop-color="#593a44"/><stop offset="1" stop-color="#34212e"/></linearGradient></defs>'
 parts[6]+=path("M253 457 Q337 465 408 418 Q383 554 364 602 Q386 629 354 675 L275 679 Q230 633 252 597 Q265 529 253 457Z","url(#silk)",INK,2)
 parts[6]+=path("M256 459 Q353 469 401 432 Q360 478 268 493Z M254 602 Q284 564 348 611 Q291 586 254 611 M266 630 Q324 593 368 624 Q316 610 266 630",fold)
 parts[9]=path("M261 633 Q305 578 368 620 L388 802 L279 802Z",cloth,INK,3)
 var guard:=path("M251 643 Q308 592 378 621 L399 868 L303 883Z",metal,INK,4)+path("M265 656 L311 650 L349 872 L308 872Z","#595565")+path("M311 644 L339 642 L370 844 L341 766Z","#ebe8e5")+path("M257 673 Q319 630 380 647 M304 864 L395 849","none",trim,6)
 parts[4]=guard+path("M303 873 L395 858 L418 938 L382 982 L315 962Z",fold,INK,4)
 parts[9]+=guard
 return parts

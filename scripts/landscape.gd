extends RefCounted

const Valley=preload("res://scripts/bell_valley.gd")
const Motion=preload("res://scripts/world_motion.gd")
const Atlas=preload("res://scripts/territories.gd")
const TREES=preload("res://art/mundo/Arboles.png")
const GROUND=preload("res://art/mundo/Calzadas.png")
const SITES=preload("res://art/mundo/Hitos.png")
const PEOPLE=preload("res://art/mundo/Viajeros.png")
const CUT:=[Rect2(0,0,573,497),Rect2(599,1,345,496),Rect2(970,0,566,495),Rect2(38,595,486,362),Rect2(571,505,366,501),Rect2(980,517,540,475)]
const VIEWS:=[
 preload("res://art/mundo/Horizonte0.png"),
 preload("res://art/mundo/Horizonte1.png"),
 preload("res://art/mundo/Horizonte2.png"),
 preload("res://art/mundo/Horizonte3.png"),
 preload("res://art/mundo/Horizonte4.png"),
 preload("res://art/mundo/Horizonte5.png"),
 preload("res://art/mundo/Horizonte6.png"),
 preload("res://art/mundo/Horizonte7.png"),
 preload("res://art/mundo/Horizonte8.png"),
 preload("res://art/mundo/Horizonte9.png"),
 preload("res://art/mundo/Horizonte10.png"),
 preload("res://art/mundo/Horizonte11.png"),
 preload("res://art/mundo/Horizonte12.png"),
 preload("res://art/mundo/Horizonte13.png"),
 preload("res://art/mundo/Horizonte14.png"),
 preload("res://art/mundo/Horizonte15.png"),
 preload("res://art/mundo/Horizonte16.png"),
 preload("res://art/mundo/Horizonte17.png"),
 preload("res://art/mundo/Horizonte18.png")
]
const RUINS=preload("res://art/mundo/Vestigios.png")
const RELICS=preload("res://art/mundo/Reliquias.png")
const PROPS:=[Rect2(5,89,502,323),Rect2(518,65,498,348),Rect2(1025,4,511,422),Rect2(120,438,283,584),Rect2(531,421,433,595),Rect2(1028,507,508,485)]
# Tall silhouette, small roadside detail, landmark spacing per district.
const DECOR:=[
 [],[0,6,26],[0,6,48],[1,7,12],[0,7,17],[10,6,24],[0,9,24],[0,8,26],[1,7,31],
 [2,10,26],[2,9,23],[2,8,14],[2,9,24],[3,10,37],[3,11,26],[3,9,27],[3,10,16],
 [4,7,39],[4,9,30],[4,10,16],[0,8,27],[5,6,21],[5,9,23],[10,11,26],[10,9,18]
]
const MIST:=Color("0a101d")
const SUN:=Color("ffe5a7")
const ICE:=Color("86f7ff")

static func panorama(s:Node2D,index:int,scroll:float,y:float,tone:Color,joining:bool=false,west:bool=false)->void:
 if index==0 and y<=0.:
  Valley.draw(s,y,tone,joining,west)
  return
 if y<=0.:
  s.stage_ink.set_shader_parameter(&"east_profile" if joining else &"west_profile",index if index<24 else 0)
 var sheet:Texture2D=VIEWS[index/2]
 var half:=sheet.get_height()*.5
 var src:=Rect2(0,half*(index%2)+6,sheet.get_width(),half-12.)
 var height:float=740. if y>0. else 694.
 var width:=maxf(1610.,src.size.x/src.size.y*height)
 var base:=floori(scroll/width)
 for i:int in range(base,base+2):
  var px:=i*width-scroll
  if px>=1600.: continue
  var dst:=Rect2(px,y,width+.6,height)
  var reverse:bool=posmod(i,2)==1
  if y>0.:
   if reverse: dst.size.x*=-1
   s.canvas.draw_texture_rect_region(sheet,dst,src,tone)
   continue
  var x0:float=1. if reverse else 0.
  var x1:float=1.-x0
  var band:float=6. if west else 4. if joining else 2.
  var y0:float=src.position.y/sheet.get_height()-band
  var y1:float=src.end.y/sheet.get_height()-band
  var corners:=PackedVector2Array([dst.position,Vector2(dst.end.x,y),dst.end,Vector2(px,dst.end.y)])
  var uv:=PackedVector2Array([Vector2(x0,y0),Vector2(x1,y0),Vector2(x1,y1),Vector2(x0,y1)])
  s.draw_colored_polygon(corners,tone,uv,sheet)

func view_at(r:RefCounted,area:int,x:float)->int:
 var district:RefCounted=r.world[area]
 var sector:int=clampi(floori(3.*(x-district.origin)/district.data[2]),0,2)
 return Atlas.view(area,sector)

func draw(s:Node2D)->void:
 var g:Node=s.game
 var r:RefCounted=g.realm
 if r.world.is_empty(): return
 var x:float=g.cam.x
 var area:int=maxi(1,r.area_at(x))
 var current:RefCounted=r.world[area]
 var entrance:float=x-r.THRESHOLD
 var entry:bool=entrance<17.
 var reveal:float=smoothstep(-17.,12.,entrance) if entry else 1.
 var depth:float=g.cam.y-r.elevation(x)-g.camera_height()
 var floor_y:float=643.+depth*60.
 var scroll:float=entrance*15.
 var top:float=minf(-1.,floor_y-660.)
 var edge:float=current.origin
 var left:int=current.west
 var right:int=area
 if x>current.origin+current.data[2]*.5:
  edge+=current.data[2]
  left=area
  right=current.east
 var joining:bool=left>0 and right>0 and absf(x-edge)<14.
 var weight:float=smoothstep(-12.,12.,x-edge)
 var indoor:float=float(area>=Atlas.FIRST_VAULT)
 if joining: indoor=lerpf(float(left>=Atlas.FIRST_VAULT),float(right>=Atlas.FIRST_VAULT),weight)
 var weather:Color=Color.WHITE.lerp(s.WEATHER_LIGHT[s.climate()],s.weather_strength*.55)
 var outdoor:Color=s.daylight*weather*Color.WHITE.lerp(Color("99aecf"),s.dusk)
 var tone:Color=outdoor.lerp(Color.WHITE.lerp(s.daylight,.14),indoor)
 tone=tone.lerp(Color.WHITE,s.atmosphere.flash*.45)
 var view:int=view_at(r,area,x)
 s.stage_ink.set_shader_parameter(&"land_scroll",scroll)
 s.stage_ink.set_shader_parameter(&"refuge_edge",entry)
 if entry:
  # Cerrar el último arco sobre su pilar, donde la piedra oculta la unión.
  var pillar:float=clampf(s.chapel.position.x+s.chapel.EAST_PILLAR*s.chapel.scale.x,0.,1600.)
  s.chapel_bounds.size.x=pillar
  s.chapel_bounds.visible=pillar>0.
  s.stage_ink.set_shader_parameter(&"chapel_edge",pillar)
  s.stage_ink.set_shader_parameter(&"land_edge",pillar)
  panorama(s,0,scroll,top,tone,true)
 elif joining:
  panorama(s,view_at(r,left,x),scroll,top,tone,false,true)
  s.stage_ink.set_shader_parameter(&"land_edge",800.+(edge-x)*100.)
  panorama(s,view_at(r,right,x),scroll,top,tone,true)
 elif Atlas.vault(area):
  var rooms:Array=Atlas.VAULTS[area-Atlas.FIRST_VAULT][3]
  var distance:float=(x-current.origin)*3./current.data[2]
  var boundary:int=clampi(roundi(distance),1,2)
  var delta:float=(distance-boundary)*current.data[2]/3.
  if absf(delta)<10.:
   s.stage_ink.set_shader_parameter(&"land_edge",800.-delta*100.)
   panorama(s,rooms[boundary-1],scroll,top,tone,false,true)
   panorama(s,rooms[boundary],scroll,top,tone,true)
  else:
   panorama(s,rooms[clampi(floori(distance),0,2)],scroll,top,tone)
 else:
  panorama(s,view,scroll,top,tone)
 var valley:float=reveal*(1.-smoothstep(-12.,12.,x-r.world[1].origin-r.world[1].data[2])) if area==1 or (joining and left==1) else 0.
 s.wash(Rect2(0,0,1600,360),Color(Color("040813"),.51*reveal-.36*valley),Color("05051300"))
 s.wash(Rect2(0,floor_y-310,1600,400),Color(MIST,0),Color(MIST,.66*reveal-.45*valley))
 if joining:
  Motion.nature(s,view_at(r,left,x),floor_y,1.-weight)
  Motion.nature(s,view_at(r,right,x),floor_y,weight)
 else: Motion.nature(s,view,floor_y,reveal)
 if valley>0.: Valley.air(s,floor_y,valley)
 if not entry: s.atmosphere.layer(s,false)
 var first:int=maxi(1,r.area_at(x-50.))
 var region:int=first
 while region>0:
  var district:RefCounted=r.world[region]
  if district.origin>x+50.: break
  vegetation(s,region,district.origin,tone,floor_y)
  Motion.fixtures(s,view_at(r,region,x),floor_y,tone,district.origin,district.data[2])
  if not Atlas.inn(region): scenery(s,region,tone,district.origin,district.points)
  region=district.east
 trail(s,tone)
 if not entry: s.draw_tracks()
 s.wash(Rect2(0,680,1600,220),Color("03050b00"),Color(Color("03050b"),.92*reveal-.52*valley))
 region=first
 while region>0:
  var district:RefCounted=r.world[region]
  if district.origin>x+13.: break
  for site:Dictionary in district.points:
   if absf(site.x-x)<=13. and r.active(site): landmark(s,site,tone)
  region=district.east

func vegetation(s:Node2D,id:int,shift:float,tone:Color,level:float)->void:
 if id>=Atlas.FIRST_VAULT: return
 var tree:int=Atlas.LAND[id][5]
 if tree<0: return
 if id==1:
  grove(s,tree,tone,.72,35.,5.2,level-27,id,shift)
  return
 var thick:bool=id in [2,7,10,21]
 grove(s,tree,tone,.49,9.3 if thick else 20.1,3.8,level-61,id,shift)
 grove(s,tree,tone,.84,13.3 if thick else 29.6,7.6 if thick else 5.85,level-27,id,shift)

func foreground(s:Node2D)->void:
 var r:RefCounted=s.game.realm
 if r.world.is_empty(): return
 var x:float=s.game.cam.x
 var left:int=maxi(1,r.area_at(x-12.))
 var right:int=maxi(1,r.area_at(x+12.))
 var reveal:float=smoothstep(-17.,12.,x-r.THRESHOLD)
 if left==right:
  Motion.foreground(s,view_at(r,left,x),reveal)
 else:
  var blend:float=smoothstep(-12.,12.,x-r.world[right].origin)
  Motion.foreground(s,view_at(r,left,x),1.-blend)
  Motion.foreground(s,view_at(r,right,x),blend)

func grove(s:Node2D,tree:int,tone:Color,rate:float,pitch:float,height:float,level:float,id:int,shift:float)->void:
 var x:float=(s.game.cam.x-shift)*rate
 var u:float=s.u
 var index:=floori(x/pitch)
 var stamp:float=s.clock
 for k:int in range(index-2,index+4):
  var n:float=sin(k*82.71+rate*30+id)
  var at:float=k*pitch+n*pitch*.25+pitch*.27
  if at<0. or at>=Atlas.LAND[id][2]*rate: continue
  var px:float=800+(at-x)*u
  if px< -480 or px>2080: continue
  var size:float=height*u*(1.+.26*n)
  var depth:float=s.game.realm.elevation(at/rate+shift)*rate
  var foot:float=level-depth*u+s.game.realm.elevation(s.game.cam.x)*rate*u
  var cell:=Vector2(tree%3,tree/3)
  var wind:float=(sin(stamp*1.6+at)+.32*sin(stamp*3.+n))*(.012+.022*s.breeze())
  var tint:Color=tone*Color("939da9" if rate<.6 else "b4b1b8")
  # Root stays fixed. The crown bends farther than the lower branches.
  var last:=Vector2(px,foot)
  var half:=Vector2(size*.5,0.)
  for step:int in range(1,9):
   var t:=step/8.
   var next:=Vector2(px+wind*size*t*t,foot-size*t)
   var uv:=Vector2(cell.x/3.,(cell.y+1.-t)*.5)
   var du:=Vector2(1./3.,0)
   var dv:=Vector2(0,1./16.)
   s.draw_colored_polygon(PackedVector2Array([next-half,next+half,last+half,last-half]),tint,PackedVector2Array([uv,uv+du,uv+du+dv,uv+dv]),TREES)
   last=next

func trail(s:Node2D,tone:Color)->void:
 var r:RefCounted=s.game.realm
 var index:int=floori(s.game.cam.x-r.THRESHOLD)
 var tint:Color=tone*Color("e4dfe2")
 for i:int in range(maxi(-1,index-13),index+14):
  var x:float=r.THRESHOLD+i
  var a:Vector2=s.pos(x,0.)
  var b:Vector2=s.pos(x+1.,0.)
  b.x+=.35
  var west:int=maxi(1,r.area_at(x-4.))
  var east:int=maxi(1,r.area_at(x+4.))
  var left:int=-1 if west==1 else r.world[west].data[4]
  var right:int=-1 if east==1 else r.world[east].data[4]
  var boundary:float=r.world[east].origin-r.THRESHOLD
  var n:int=i
  var u0:float=absf(posmod(n,36)/18.-1.)
  var u1:float=absf(posmod(n+1,36)/18.-1.)
  var mix_a:float=smoothstep(-4.,4.,i-boundary) if left!=right else 0.
  var mix_b:float=smoothstep(-4.,4.,i+1.-boundary) if left!=right else 0.
  if i==-1:
   pavement(s,a,b,u0,u1,left,Color(tint,0.),tint)
  elif mix_a<1.: pavement(s,a,b,u0,u1,left,tint,tint)
  if mix_b>0.: pavement(s,a,b,u0,u1,right,Color(tint,mix_a),Color(tint,mix_b))

const VALLEY_LEVELS:=[-118.,-62.,116.,465.]
const VALLEY_BANDS:=[.001,.25,.71,.999]
const LEVELS:=[-79.,-31.,185.,465.]
const BANDS:=[.006,.046,.244,.006]

func pavement(s:Node2D,a:Vector2,b:Vector2,u0:float,u1:float,ground:int,ca:Color,cb:Color)->void:
 var levels:Array=VALLEY_LEVELS if ground==-1 else LEVELS
 var texture:Texture2D=Valley.ROAD if ground==-1 else GROUND
 for row:int in 3:
  var top:=Vector2(0,levels[row])
  var bottom:=Vector2(0,levels[row+1]+.4)
  var v0:float=VALLEY_BANDS[row] if ground==-1 else ground*.25+BANDS[row]
  var v1:float=VALLEY_BANDS[row+1] if ground==-1 else ground*.25+BANDS[row+1]
  var vertices:=PackedVector2Array([a+top,b+top,b+bottom,a+bottom])
  var colors:=PackedColorArray([Color(ca,0.) if row==0 else ca,Color(cb,0.) if row==0 else cb,cb,ca])
  var uv:=PackedVector2Array([Vector2(u0,v0),Vector2(u1,v0),Vector2(u1,v1),Vector2(u0,v1)])
  s.draw_polygon(vertices,colors,uv,texture)

static func site(s:Node2D,i:int,p:Vector2,h:float,col:Color)->void:
 var src:Rect2=CUT[i]
 var w:=h*src.size.x/src.size.y
 s.canvas.draw_texture_rect_region(SITES,Rect2(p-Vector2(w*.5,h),Vector2(w,h)),src,col)

func landmark(s:Node2D,p:Dictionary,tone:Color)->void:
 var pos:Vector2=s.pos(p.x,0)
 var time:float=s.clock
 var breath:=cos(time*2.7+p.x)
 var u:float=s.u
 var soft:=tone.lerp(Color.WHITE,.43)
 var base:=pos-Vector2(0,8)
 s.draw_texture_rect(s.glow,Rect2(base-Vector2(128,18),Vector2(256,36)),false,Color("060511df"))
 match p.kind:
  "stairs":
   site(s,0,base,3.8*u,soft)
   s.shine(base-Vector2(0,135.),120.+breath*14.,Color("b89bff7d"))
  "vault","road":
   var gate:bool=p.kind=="vault"
   var arch:bool=p.value==0 or p.value>=Atlas.FIRST_INN or p.area>=Atlas.FIRST_INN
   site(s,2 if gate else 0 if arch else 4,base,(4.8 if gate or arch else 2.67)*u,soft)
   var lamp:=base+Vector2(0,-3.3)*u if gate or arch else base+Vector2(.71,-1.55)*u
   s.shine(lamp,88.+breath*8.,Color(Color("ff5642") if gate else SUN,.53))
   if gate or arch:
    for side:int in [-1,1]:
     var side_light:=base+Vector2(side*1.76,-1.34)*u
     Motion.flame(s,side_light,32.,time+side,s.breeze())
     s.box(Rect2(side_light-Vector2(12.,0.),Vector2(24,7)),Color("2a1c24"))
   else: Motion.sparks(s,lamp,p.x,SUN,60.)
  "fire":
   var live:bool=p.key in s.game.realm.stones
   site(s,1,base,3.54*u,soft if live else soft*Color("878696"))
   var jewel:=base-Vector2(0,u*2.03)
   s.shine(jewel,116.+breath*23.,Color(ICE,.74 if live else .28))
   Motion.sparks(s,jewel,p.x,ICE,140. if live else 62.)
   if live: s.draw_campfire(p.x)
  "chest":
   site(s,3,pos+Vector2(0,2),u*.85,soft)
   s.shine(pos-Vector2(0,36),51.+9.*breath,Color(SUN,.51))
   Motion.sparks(s,base-Vector2(0,40),p.x,SUN,71.)
  "grave":
   s.shine(base,158.+breath*19.,Color(ICE,.7))
   for j:int in 10: s.diamond(base-Vector2(sin(j*41.+time)*29.,fposmod(time*36.+j*17.,135.)),4.,ICE)
  "npc":
   var job:int=p.value
   if job in [0,2,3] and p.area<Atlas.FIRST_INN:
    var stall:=base+Vector2(108,-19)
    site(s,5,stall,3.7*u,tone)
    var lantern:=stall+Vector2(1.48,-2.62)*u
    Motion.suspended(s,lantern,0,49.,p.x,tone)
    Motion.sparkle(s,stall+Vector2(-.5,-1.62)*u,4.+breath*3.,ICE)
   var h:float=(2.51+.014*breath)*u
   var source:=Rect2(512*(job%3),512*(job/3),512,512)
   s.draw_texture_rect_region(PEOPLE,Rect2(pos-Vector2(h*.5,h),Vector2.ONE*h),source,soft)

func scenery(s:Node2D,id:int,tone:Color,shift:float,sites:Array[Dictionary])->void:
 var r:RefCounted=s.game.realm
 var decor:Array
 if Atlas.vault(id) or id>=Atlas.FIRST_DEPTH:
  var chamber:int=view_at(r,id,s.game.cam.x)
  decor={24:[1,9,18],25:[8,8,15],26:[10,11,19],27:[0,9,17],29:[10,9,24],30:[10,9,24],31:[7,8,14],37:[3,9,24]}[chamber]
 else:
  decor=DECOR[id]
 for layer:int in 2:
  var pitch:float=decor[2] if layer==0 else 7.6
  var unit:int=decor[layer]
  var index:=floori((s.game.cam.x-shift)/pitch)
  for step:int in range(index-2,index+3):
   var seed_value:=sin(step*389.432+id*57.64+layer*3.41)
   var x:=pitch*(step+.48+.31*seed_value)
   if absf(x+shift-s.game.cam.x)>13.: continue
   if x<0. or x>=r.world[id].data[2]: continue
   var hidden:=false
   for point:Dictionary in sites:
    if absf(point.x-x-shift)<(3.1 if layer==0 else 1.65):
     hidden=true
     break
   if hidden: continue
   var base:Vector2=s.pos(x+shift,.62 if not layer else .38)
   var h:float=[4.1,2.85,3.2,4.6,3.7,4.5,.57,.99,1.3,1.86,3.18,1.3][unit]
   h*=s.u*(1.+.19*seed_value)
   var src:Rect2=PROPS[unit-6] if unit>=6 else Rect2(512*(unit%3)+2,512*(unit/3),508,508)
   var w:=h*src.size.x/src.size.y
   var tint:=tone*Color("b1aab2" if layer==0 else "cac9c1")
   if unit==8 and layer==0: h*=2.6; w*=2.6
   var rect:=Rect2(base-Vector2(w*.5,h),Vector2(w,h))
   if unit==6 or unit==10:
    Motion.ripple(s,RELICS,src,rect,tint,x,unit==10)
   else: s.draw_texture_rect_region(RELICS if unit>=6 else RUINS,rect,src,tint)
   if unit==9: Motion.flame(s,base-Vector2(0,h*.76),h*.35,x,s.breeze())
   if unit==8 or unit==11: Motion.sparks(s,base-Vector2(0,h*.5),x,ICE if unit==8 else SUN,h)
   if unit in [8,9,11]:
    var flicker:float=sin(s.clock*6.+x)*.055+sin(s.clock*11.)*.05
    s.shine(base-Vector2(0,h*(.78 if unit==9 else .43)),116.,Color(ICE if unit==8 else Color("ff8140"),.41+flicker))

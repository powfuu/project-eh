extends RefCounted

const Atlas=preload("res://scripts/territories.gd")
const TREES=preload("res://art/mundo/Arboles.png")
const GROUND=preload("res://art/mundo/Caminos.png")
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

static func panorama(s:Node2D,index:int,scroll:float,y:float,tone:Color)->void:
 var sheet:Texture2D=VIEWS[index/2]
 var half:=sheet.get_height()*.5
 var src:=Rect2(0,half*(index%2)+6,sheet.get_width(),half-12.)
 var width:=maxf(2220.,src.size.x/src.size.y*740.)
 var base:=floori(scroll/width)
 for i:int in range(base,base+2):
  var px:=i*width-scroll
  if px>=1600.: continue
  var dst:=Rect2(px,y,width+.6,740.)
  if posmod(i,2): dst.size.x*=-1
  s.canvas.draw_texture_rect_region(sheet,dst,src,tone)

func draw(s:Node2D)->void:
 var g:Node=s.game
 var r:RefCounted=g.realm
 var id:int=r.id
 var indoor:=id>=Atlas.FIRST_VAULT
 var tone:Color=Color.WHITE.lerp(s.daylight,.14 if indoor else .82)
 tone=tone.lerp(Color.WHITE,s.atmosphere.flash*.45)
 var depth:float=g.cam.y-r.elevation(g.cam.x)-g.camera_height()
 var floor_y:float=643.+depth*60.
 var scroll:float=g.cam.x*11.+(id*199)%680
 var top:float=minf(-1.,floor_y-694.)
 if Atlas.vault(id):
  var rooms:Array=Atlas.VAULTS[id-Atlas.FIRST_VAULT][3]
  var distance:float=g.x*3./r.data[2]
  var room:=clampi(floori(distance+.06),0,2)
  if room>0 and distance<room+.06:
   panorama(s,rooms[room-1],scroll,top,tone)
   tone.a=smoothstep(room-.06,room+.06,distance)
  panorama(s,rooms[room],scroll,top,tone)
  tone.a=1.
 else:
  panorama(s,Atlas.view(id,0),scroll,top,tone)
 s.wash(Rect2(0,0,1600,360),Color("04081383"),Color("05051300"))
 s.wash(Rect2(0,floor_y-310,1600,400),Color(MIST,0),Color(MIST,.84))
 s.atmosphere.layer(s,false)
 var tree:int=r.data[5]
 if tree>=0:
  var thick:bool=id in [2,7,10,21]
  grove(s,tree,tone,.49,9.3 if thick else 20.1,3.8,floor_y-61)
  grove(s,tree,tone,.84,13.3 if thick else 29.6,7.6 if thick else 5.85,floor_y-27)
 if not Atlas.inn(id): scenery(s,id,tone)
 trail(s,r.data[4],tone)
 s.draw_tracks()
 s.wash(Rect2(0,680,1600,220),Color("03050b00"),Color("03050bea"))
 for p:Dictionary in r.points:
  if absf(p.x-g.cam.x)>13. or not r.active(p): continue
  landmark(s,p,tone)
 motes(s,tree,indoor)

func grove(s:Node2D,tree:int,tone:Color,rate:float,pitch:float,height:float,level:float)->void:
 var x:float=s.game.cam.x*rate
 var u:float=s.u
 var index:=floori(x/pitch)
 var stamp:float=s.clock
 for k:int in range(index-2,index+4):
  var n:float=sin(k*82.71+rate*30+s.game.tile)
  var at:float=k*pitch+n*pitch*.25+pitch*.27
  var px:float=800+(at-x)*u
  if px< -480 or px>2080: continue
  var size:float=height*u*(1.+.26*n)
  var depth:float=s.game.realm.elevation(at/rate)*rate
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

func trail(s:Node2D,ground:int,tone:Color)->void:
 var index:=floori(s.game.cam.x*2)
 var t:Color=tone*Color("c4bec7")
 var start:float=ground*.25+.018
 for i:int in range(index-21,index+22):
  var a:Vector2=s.pos(i*.5,0)
  var b:Vector2=s.pos(i*.5+.5,0)
  b.x+=.45
  var x0:=absf(posmod(i,48)/24.-1.)
  var x1:=absf(posmod(i+1,48)/24.-1.)
  var vertices:=PackedVector2Array()
  var color:=PackedColorArray()
  var uv:=PackedVector2Array()
  var levels:=[-82.,-33.,108.,273.,476.]
  var band:=[.0,.042,.207,.042,.207]
  for row:int in 4:
   vertices.clear()
   color.clear()
   uv.clear()
   var top:=Vector2(0,levels[row])
   var bottom:=Vector2(0,levels[row+1]+.5)
   var v0:float=start+band[row]
   var v1:float=start+band[row+1]
   vertices.append_array(PackedVector2Array([a+top,b+top,b+bottom,a+bottom]))
   var c:=Color(t,0.) if row==0 else t
   color.append_array(PackedColorArray([c,c,t,t]))
   uv.append_array(PackedVector2Array([Vector2(x0,v0),Vector2(x1,v0),Vector2(x1,v1),Vector2(x0,v1)]))
   s.draw_polygon(vertices,color,uv,GROUND)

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
   var arch:bool=p.value==0 or p.value>=Atlas.FIRST_INN or s.game.tile>=Atlas.FIRST_INN
   site(s,2 if gate else 0 if arch else 4,base,(4.8 if gate or arch else 2.67)*u,soft)
   var lamp:=base+Vector2(0,-3.3)*u if gate or arch else base+Vector2(.71,-1.55)*u
   s.shine(lamp,88.+breath*8.,Color(Color("ff5642") if gate else SUN,.53))
  "fire":
   var live:bool=p.key in s.game.realm.stones
   site(s,1,base,3.54*u,soft if live else soft*Color("878696"))
   var jewel:=base-Vector2(0,u*2.03)
   s.shine(jewel,116.+breath*23.,Color(ICE,.74 if live else .28))
   if live: s.draw_campfire(p.x)
  "chest":
   site(s,3,pos+Vector2(0,2),u*.85,soft)
   s.shine(pos-Vector2(0,36),51.+9.*breath,Color(SUN,.51))
  "grave":
   s.shine(base,158.+breath*19.,Color(ICE,.7))
   for j:int in 10: s.diamond(base-Vector2(sin(j*41.+time)*29.,fposmod(time*36.+j*17.,135.)),4.,ICE)
  "npc":
   var job:int=p.value
   if job in [0,2,3] and s.game.tile<Atlas.FIRST_INN:
    site(s,5,base+Vector2(108,-19),3.7*u,tone)
   var h:float=(2.51+.014*breath)*u
   var source:=Rect2(512*(job%3),512*(job/3),512,512)
   s.draw_texture_rect_region(PEOPLE,Rect2(pos-Vector2(h*.5,h),Vector2.ONE*h),source,soft)

func scenery(s:Node2D,id:int,tone:Color)->void:
 var r:RefCounted=s.game.realm
 var decor:Array
 if Atlas.vault(id) or id>=Atlas.FIRST_DEPTH:
  var chamber:=Atlas.view(id,r.sector(s.game.x))
  decor={24:[1,9,18],25:[8,8,15],26:[10,11,19],27:[0,9,17],29:[10,9,24],30:[10,9,24],31:[7,8,14],37:[3,9,24]}[chamber]
 else:
  decor=DECOR[id]
 for layer:int in 2:
  var pitch:float=decor[2] if layer==0 else 7.6
  var unit:int=decor[layer]
  var index:=floori(s.game.cam.x/pitch)
  for step:int in range(index-2,index+3):
   var seed_value:=sin(step*389.432+id*57.64+layer*3.41)
   var x:=pitch*(step+.48+.31*seed_value)
   if absf(x-s.game.cam.x)>13.: continue
   var hidden:=false
   for point:Dictionary in r.points:
    if absf(point.x-x)<(3.1 if layer==0 else 1.65):
     hidden=true
     break
   if hidden: continue
   var base:Vector2=s.pos(x,.62 if not layer else .38)
   var h:float=[4.1,2.85,3.2,4.6,3.7,4.5,.57,.99,1.3,1.86,3.18,1.3][unit]
   h*=s.u*(1.+.19*seed_value)
   var src:Rect2=PROPS[unit-6] if unit>=6 else Rect2(512*(unit%3)+2,512*(unit/3),508,508)
   var w:=h*src.size.x/src.size.y
   var tint:=tone*Color("b1aab2" if layer==0 else "cac9c1")
   if unit==8 and layer==0: h*=2.6; w*=2.6
   s.draw_texture_rect_region(RELICS if unit>=6 else RUINS,Rect2(base-Vector2(w*.5,h),Vector2(w,h)),src,tint)
   if unit in [8,9,11]:
    var flicker:float=sin(s.clock*6.+x)*.055+sin(s.clock*11.)*.05
    s.shine(base-Vector2(0,h*(.78 if unit==9 else .43)),116.,Color(ICE if unit==8 else Color("ff8140"),.41+flicker))

func motes(s:Node2D,tree:int,inside:bool)->void:
 var tone:=Color("ffb890") if inside else ICE if tree in [2,4] else Color("ffc384") if tree==3 else SUN
 for i:int in 46:
  var age:float=s.clock*(.3+.04*(i%6))
  var x:=fposmod(i*717.1+sin(age+i)*22.-s.game.cam.x*(32+i%7*9)+age*17.,1700.)-50.
  var y:=fposmod(i*134.363-age*41.,710.)
  var a:=.34+.31*sin(age*2+i)
  s.shine(Vector2(x,y),11.,Color(tone,a*.52))
  s.diamond(Vector2(x,y),1.2+i%4*.52,Color(tone,a))

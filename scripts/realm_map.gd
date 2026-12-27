extends RefCounted

const Atlas=preload("res://scripts/territories.gd")
const Realm=preload("res://scripts/realm.gd")
const Art=preload("res://scripts/landscape.gd")
const PLATE=preload("res://art/mundo/AtlasEchoesOfDawn.png")
const GOLD:=Color("f6dda0")
const ICE:=Color("98ebed")
const PALE:=Color("d4cfc5")
const RED:=Color("f18d77")
const INK:=Color("08080b")
const LINE:=Color("eae1cf58")

func color(p:Dictionary,r:Realm)->Color:
 match p.kind:
  "lost_soul": return GOLD
  "vault": return RED
  "stairs": return Color("cda4ff")
  "npc": return Color("c6e19c")
  "grave": return ICE
  "fire": return ICE if p.key in r.stones else Color("afabb8")
 return PALE

# La escala es lineal en metros. Las marcas se desplazan con el terreno.
const HUB:=Vector2(800,50)
const RANGE_PX:=184.0
const FLAME:=preload("res://art/LlamaAlma.svg")
const PEARL:=Color("fff6df")

func edge_alpha(dx:float)->float:
 return 1.0-smoothstep(RANGE_PX-20.0,RANGE_PX,absf(dx))

func draw_axis(s:Node2D,unit:float)->void:
 var g:Node=s.game
 var c:Node2D=s.canvas
 var facing:float=s.ui.slide(&"compass_turn",Rect2(g.side,0,0,0),0.17).position.x
 var pulse:float=0.5+0.5*sin(s.clock*2.35)
 var movement:float=s.ui.weight(&"compass_walk",g.moving!=0)
 c.draw_texture_rect(s.glow,Rect2(HUB-Vector2(304,40),Vector2(608,80)),false,Color(INK,0.42))
 for sign_x:int in [-1,1]:
  var weight:float=(1.0+sign_x*facing)*0.5
  var left:float=HUB.x-196 if sign_x<0 else HUB.x+17
  var light:=Color(PALE.lerp(GOLD,weight),0.40+0.28*weight)
  var dim:=Color(light,0.025)
  var hairline:float=maxf(1.0,1.0/s.get_screen_transform().get_scale().x)
  s.wash(Rect2(left,HUB.y+0.5-hairline*0.5,179,hairline),dim if sign_x<0 else light,light if sign_x<0 else dim,false)
  if movement>0.0 and weight>0.0:
   var trail:=HUB+Vector2(sign_x*41,0)
   c.draw_texture_rect(s.glow,Rect2(trail-Vector2(39,5),Vector2(78,10)),false,Color(GOLD,0.28*weight*movement))
  var end:=HUB+Vector2(sign_x*206,0)
  s.shine(end,25,Color(INK,0.57))
  s.heading(s.tr("O") if sign_x<0 else s.tr("E"),end+Vector2(-13,5),15,Color.WHITE,26,1)
 var step:float=5.0 if g.tile==0 else 10.0
 var reach:float=RANGE_PX/unit
 var limits:Vector2=g.atlas.bounds()
 for i:int in range(ceili(maxf(limits.x,g.x-reach)/step),floori(minf(limits.y,g.x+reach)/step)+1):
  var dx:float=(i*step-g.x)*unit
  var opacity:float=edge_alpha(dx)*smoothstep(17,38,absf(dx))
  var at:=HUB+Vector2(dx,0.5)
  c.draw_line(at,at+Vector2.DOWN*3.5,Color(PEARL,0.48*opacity),1.0,true)
 # Aguja de dos facetas. Al girar se pliega sobre su eje sin dar una vuelta completa.
 s.shine(HUB,21,Color(INK,0.72))
 s.shine(HUB,18+3*pulse,Color(Color.WHITE,0.21+0.10*pulse))
 var dir:=Vector2.RIGHT*facing*(1.0+0.13*movement)
 var tip:=HUB+dir*11
 var tail:=HUB-dir*8
 var notch:=HUB-dir*3
 if absf(facing)>0.025:
  c.draw_colored_polygon(PackedVector2Array([tail+Vector2.UP*6,tip,notch]),Color.WHITE)
  c.draw_colored_polygon(PackedVector2Array([tail+Vector2.DOWN*6,tip,notch]),Color.WHITE)
 else:
  s.diamond(HUB,5,Color.WHITE)

func draw_site(s:Node2D,dx:float,kind:String,tint:Color)->void:
 var alpha:float=edge_alpha(dx)
 if alpha<=0.0: return
 var at:=HUB+Vector2(dx,-14)
 var pulse:float=0.5+0.5*sin(s.clock*2.6)
 s.shine(at,14,Color(INK,0.72*alpha))
 if kind=="fire":
  var height:float=14+1.5*pulse
  s.shine(at,17,Color(tint,alpha*(0.25+0.23*pulse)))
  s.canvas.draw_texture_rect(FLAME,Rect2(at-Vector2(5,height-6),Vector2(10,height)),false,Color(tint,alpha))
 elif kind=="lost_soul":
  s.shine(at,10,Color(tint,alpha*(0.3+0.3*pulse)))
  s.diamond(at,3.4,Color(tint,alpha*0.84))
 elif kind=="npc":
  s.canvas.draw_circle(at+Vector2.UP*2.5,1.9,Color(tint,alpha),true,-1,true)
  s.canvas.draw_arc(at+Vector2.DOWN*4,3.5,PI+0.18,TAU-0.18,12,Color(tint,alpha),1.6,true)
 else:
  s.diamond(at,5.5,Color(tint,alpha))

static var _threat_border:=PackedVector2Array([Vector2(-7,-5),Vector2(0,-2),Vector2(7,-5),Vector2(0,6)])
static var _threat_left:=PackedVector2Array([Vector2(-5,-3),Vector2(0,-0.75),Vector2(0,4.5)])
static var _threat_right:=PackedVector2Array([Vector2(5,-3),Vector2(0,-0.75),Vector2(0,4.5)])

func draw_threat(s:Node2D,enemy:Dictionary,dx:float)->void:
 var alpha:float=edge_alpha(dx)
 if enemy.hp<=0 or alpha<=0.0: return
 var close:float=1.0-smoothstep(1.5,9.0,absf(enemy.x-s.game.x))
 var locked:bool=is_same(enemy,s.game.focus_enemy)
 var at:=HUB+Vector2(dx,12)
 var pulse:float=0.5+0.5*sin(s.clock*5.0)
 var size:float=0.85+0.15*close+(0.18 if locked else 0.0)
 s.shine(at,14,Color(INK,0.62*alpha))
 s.shine(at,13+5*close,Color(RED,alpha*close*(0.24+0.32*pulse)))
 var tint:Color=RED.lerp(PEARL,0.5 if locked else 0.0)
 var c:Node2D=s.canvas
 c.draw_set_transform(at,0.0,Vector2.ONE*size)
 c.draw_colored_polygon(_threat_border,Color(INK,alpha))
 c.draw_colored_polygon(_threat_left,Color(tint,alpha))
 c.draw_colored_polygon(_threat_right,Color(tint.darkened(0.25),alpha))
 c.draw_set_transform(Vector2.ZERO)

func compass(s:Node2D)->void:
 var g:Node=s.game
 var r:Realm=g.realm
 var refuge:bool=g.tile==0
 var unit:float=RANGE_PX/(16.0 if refuge else 42.0)
 draw_axis(s,unit)
 if refuge:
  draw_site(s,(g.CAMP_X-g.x)*unit,"fire",GOLD)
  for i:int in g.PEOPLE.size():
   if g.resident_visible(i): draw_site(s,(g.PEOPLE[i]-g.x)*unit,"npc",PEARL)
  for section:Array in g.Atlas.REFUGE.areas:
   var dx:float=(section[0]-g.x)*unit
   if absf(dx)<RANGE_PX:
    s.diamond(HUB+Vector2(dx,0),3.7,Color(PALE,edge_alpha(dx)*smoothstep(14,26,absf(dx))*0.72))
 for p:Dictionary in r.points:
  var dx:float=(p.x-g.x)*unit
  if absf(dx)<RANGE_PX and r.active(p):
   draw_site(s,dx,p.kind,color(p,r))
 for e:Dictionary in g.foes:
  draw_threat(s,e,(e.x-g.x)*unit)
 var area:String=""
 if not refuge:
  area=r.data[7].split("|")[r.sector(g.x)]
  if g.x>=r.farm.x and g.x<=r.farm.y and r.farm.y>0: area=s.tr("Coto de caza")
 if g.atlas.pins.has(g.atlas.region):
  var dx:float=g.atlas.pins[g.atlas.region]-g.x
  var pin:=HUB+Vector2(clampf(dx*unit,-RANGE_PX,RANGE_PX),-30)
  var pulse:float=0.5+0.5*sin(s.clock*3.0)
  s.shine(pin,16,Color(INK,0.8))
  s.shine(pin,14+5*pulse,Color(GOLD,0.35+0.25*pulse))
  s.diamond(pin,6.5,GOLD)
  if refuge:
   if absf(dx)>g.Atlas.ARRIVAL_RADIUS: area="%.1f m"%absf(dx)
  else: area+="   ·   %.0f m"%absf(dx)
 if not area.is_empty():
  s.canvas.draw_texture_rect(s.glow,Rect2(622,61,356,46),false,Color(INK,0.48))
  s.middle(area,Vector2(800,89),16 if refuge else 18,GOLD if refuge else PEARL,true)
 var target:=r.marker(g.x)
 if is_finite(target):
  var side:=1 if target>g.x else -1
  var at:=HUB+Vector2(side*(225+1.5*sin(s.clock*3.0)),0)
  s.canvas.draw_polyline(PackedVector2Array([at+Vector2(0,-5),at+Vector2(side*6,0),at+Vector2(0,5)]),GOLD,1.5,true)
  s.middle("%s   ·   %.0f m"%[Atlas.zone(r.next_exit)[0],absf(target-g.x)],Vector2(800,89 if area.is_empty() else 111),17,GOLD,true)
 if refuge: return
 if r.arrival>0 and g.hint().is_empty():
  var alpha:=smoothstep(0.,.65,r.arrival)*(1.-smoothstep(2.94,3.4,r.arrival))
  s.rule(Vector2(800,820),502.*alpha,Color(GOLD,alpha*.8))
  s.middle(r.data[0].to_upper(),Vector2(800,803+10*(1-alpha)),34,Color(Color.WHITE,alpha),true)
  s.diamond(Vector2(800,820),5,Color(GOLD,alpha))

func draw(s:Node2D)->void:
 var g:Node=s.game
 var r:Realm=g.realm
 var offset:Vector2=g.atlas_offset()
 var mouse:Vector2=s.get_viewport().get_mouse_position()-offset
 if not r.mouse_active: mouse=Vector2(-900,-900)
 s.canvas.draw_set_transform(offset)
 s.box(Rect2(-offset,Vector2(1600,900)+offset*2),INK)
 if r.global_view: world(s,r,mouse)
 else: local(s,r,mouse)
 s.txt("Y" if g.using_pad else "Tab",Vector2(55,59),19,GOLD)
 s.middle("ZONA",Vector2(180,59),22,PALE if r.global_view else GOLD,true)
 s.middle("MUNDO",Vector2(340,59),22,GOLD if r.global_view else PALE,true)
 s.rule(Vector2(340 if r.global_view else 180,77),154.,GOLD)
 s.middle("A T L A S     /     V I G I L I A",Vector2(800,57),16,PALE,true)
 s.txt("B     Cerrar" if g.using_pad else "M   /   Esc     Cerrar",Vector2(1330,59),18,PALE,2,202)
 s.rule(Vector2(800,88),1540,LINE)
 s.canvas.draw_set_transform(Vector2.ZERO)

const Motion=preload("res://scripts/world_motion.gd")
const MAP_RECT:=Rect2(34,93,1100,740)
var last_focus:Vector2=Vector2.INF
var from_focus:Vector2
var focus_since:float=0.
var cursor:Vector2
var view_code:=-1
var preview_since:=0.

func follow(to:Vector2,time:float)->Vector2:
 if not last_focus.is_finite(): cursor=to
 if last_focus!=to:
  from_focus=cursor
  last_focus=to
  focus_since=time
 cursor=from_focus.lerp(to,1.-pow(1.-clampf((time-focus_since)/.165,0.,1.),3.))
 return cursor

func highlight(s:Node2D,at:Vector2,radius:float)->void:
 var time:float=s.clock
 s.shine(at,radius*2.35,Color(GOLD,.47))
 for j:int in 4:
  var heading:=time*.7+j*PI*.5
  var r:=radius+1.6*sin(time*4.)
  s.canvas.draw_arc(at,r,heading-.49,heading+.49,14,INK,4.,true)
  s.canvas.draw_arc(at,r,heading-.49,heading+.49,14,GOLD,2.,true)
  s.diamond(at+Vector2.from_angle(heading+PI*.25)*r,3.8,Color.WHITE)

func node(s:Node2D,at:Vector2,id:int,tint:Color,focus:bool)->void:
 var radius:float=14. if focus else 11.
 var c:Node2D=s.canvas
 var rim:Color=GOLD if focus else Color("ad9877")
 s.shine(at,24.,Color(INK,.84))
 s.diamond(at,radius+6.,INK)
 s.diamond(at,radius+4.,rim)
 c.draw_circle(at,radius+1.,INK,true,-1,true)
 c.draw_arc(at,radius,0,TAU,40,rim,1.25,true)
 if focus: c.draw_circle(at,radius-2.,Color(GOLD,.18),true,-1,true)
 if Atlas.vault(id):
  c.draw_arc(at+Vector2(0,2),5.,PI,TAU,16,tint,2.,true)
  for sign_x:int in [-1,1]:
   c.draw_line(at+Vector2(sign_x*5,2),at+Vector2(sign_x*5,6),tint,2.,true)
  s.diamond(at+Vector2(0,3),3.,tint)
 elif id in Atlas.TOWNS:
  s.box(Rect2(at+Vector2(-5,-2),Vector2(10,7)),tint)
  for k:int in 3: s.box(Rect2(at+Vector2(-5+k*4,-5),Vector2(2,5)),tint)
  s.box(Rect2(at+Vector2(-1,1),Vector2(2,4)),INK)
 else:
  s.diamond(at,radius*.7,tint)
  if id!=0: s.diamond(at,radius*.32,INK)

func weather(s:Node2D)->void:
 var t:float=s.clock
 # Sea glints, volcanic cinders and birds drift at different speeds.
 for i:int in 42:
  var at:=Vector2(60+posmod(59*i,164),674+posmod(79*i,137))
  var wave:=sin(t*2.3+float(i)*7.3)
  s.canvas.draw_line(at,at+Vector2(9.+8.*wave,1),Color(ICE,.33+.3*wave),1.6,true)
  if i%4==0: Motion.sparkle(s,at,4.*wave,Color.WHITE)
 for i:int in 30:
  var age:=fposmod(t*.24+i*.643,1.)
  var at:=Vector2(940.+posmod(i*43,149)+sin(t+i)*11.,315.-age*176.)
  s.diamond(at,3.*sin(PI*age),Color("ffb55e"))
 var x:=fposmod(t*54.,1240.)
 Motion.flock(s,Vector2(x,217.+sin(t*.72)*28.),t,8.,Color(INK,smoothstep(130.,210.,x)*(1.-smoothstep(1060.,1120.,x))),5)
 for i:int in 8:
  Motion.sparkle(s,Vector2(110.+posmod(47*i,150),196.+posmod(181*i,105)),5.*sin(t*1.9+i),ICE)

# The refuge plate is painted at a 1600 × 900 reference size. Keep the fixtures
# attached to the masonry when the player drags or magnifies the plan.
func refuge(s:Node2D,origin:Vector2,scale_by:Vector2,offset:Vector2)->void:
 var t:float=s.clock
 for i:int in 32:
  var p:=Vector2(posmod(i*239,1560)+20.,46.+posmod(i*71,161))
  var star:=origin+p*scale_by
  if star.x<0. or star.x>1600. or star.y<0. or star.y>900.: continue
  Motion.sparkle(s,star,(2.3+1.9*sin(t*2.+i))*minf(1.,scale_by.x),Color.WHITE)
 var forge:=origin+Vector2(1367,481)*scale_by
 var shrine:=origin+Vector2(1039,419)*scale_by
 var chimney:=origin+Vector2(1426,243)*scale_by
 if forge.x<1850 and forge.x> -250:
  s.shine(forge,112.*scale_by.x,Color("ff8638",.54+.15*sin(t*7.)))
  Motion.flame(s,forge,23.*scale_by.y,2.)
  Motion.sparks(s,forge,3.,GOLD,55.*scale_by.y)
  for i:int in 8:
   var age:=fposmod(t*.29+i*.125,1.)
   var pos:=chimney+Vector2(92.*age+12.*sin(t*2.+i*.72),-147.*age)*scale_by
   Motion.cloud(s,pos,(34.+105.*age)*scale_by.x,Color(PALE,.24*(1.-age)))
 if shrine.x<1740 and shrine.x> -140:
  for i:int in 3: Motion.flame(s,shrine+Vector2((i-1)*10,0)*scale_by,15.*scale_by.y,i*2.)
 var anchor:=origin+Vector2(326,299)*scale_by
 if anchor.x>=-100.*scale_by.x and anchor.x<1600.+100.*scale_by.x:
  s.canvas.draw_set_transform(anchor,0.,scale_by)
  # The articulated bell sets its own transform, so restore the menu afterwards.
  Motion.suspended(s,Vector2.ZERO,2,114.,-PI*.5,Color("b1aac7"),anchor,scale_by)
  s.canvas.draw_set_transform(offset)

func preview(s:Node2D,selected:int)->void:
 var t:float=s.clock
 if selected!=view_code:
  preview_since=t
  view_code=selected
 var fade:=smoothstep(0.,.2,t-preview_since)
 var view:=Atlas.view(selected,1)
 var tex:Texture2D=Art.VIEWS[view/2] if selected else s.REFUGE_PLATE
 if selected==1: tex=Art.Valley.VISTAS[1]
 var src:=tex.get_size()*Vector2(1.,.5 if selected>1 else 1.)
 var width:=minf(src.x,src.y*1.95)
 var offset:=(src.x-width)*(.5+.32*sin(t*.17))
 var rect:=Rect2(1159,96,415,230)
 s.canvas.draw_texture_rect_region(tex,rect,Rect2(offset,src.y*(view%2)+6,width,src.y-12),Color(Color.WHITE,.58+.42*fade))
 if not selected:
  var scale_by:=rect.size/Vector2(width,src.y-12)
  refuge(s,rect.position-Vector2(offset,6)*scale_by,scale_by*src/Vector2(1600,900),s.game.atlas_offset())
 for j:int in 14:
  var age:=fposmod(t*.18+j*.36,1.)
  Motion.sparkle(s,Vector2(1185+posmod(87*j,359),300.-age*154.),sin(PI*age)*3.,GOLD)
 s.wash(Rect2(1159,192,415,135),Color(INK,0),INK)

# Both directions share the same curve, including the highlighted connection.
var roads:Dictionary[Vector2i,PackedVector2Array]={}
var highway_widths:PackedFloat32Array=PackedFloat32Array()

func _init()->void:
 var total:float=0.
 for id:int in Atlas.TERRAIN:
  if id!=0: total+=Atlas.zone(id)[2]
 for id:int in Atlas.TERRAIN:
  highway_widths.append(26. if id==0 else 1040.*Atlas.zone(id)[2]/total)
 for id:int in Atlas.FIRST_INN:
  for link:int in Atlas.neighbors(id):
   if link<=id or link>=Atlas.FIRST_INN: continue
   var a:Vector2=Realm.map_pos(id)
   var b:Vector2=Realm.map_pos(link)
   var bend:Vector2=(b-a).orthogonal().normalized()*minf(24.,a.distance_to(b)*.14)
   var path:PackedVector2Array=PackedVector2Array()
   for j:int in 33:
    path.append(a.bezier_interpolate(a.lerp(b,.32)+bend,a.lerp(b,.68)-bend*.35,b,j/32.))
   roads[Vector2i(id,link)]=path
   path=path.duplicate()
   path.reverse()
   roads[Vector2i(link,id)]=path

func highway(s:Node2D,r:Realm)->void:
 var cursor_x:float=51.
 var player_x:float=-1.
 var c:Node2D=s.canvas
 var band:Rect2=Rect2(40,774,1088,54)
 s.wash(band,Color("08080bd8"),INK)
 s.inventory_surface(band)
 for index:int in Atlas.TERRAIN.size():
  var id:int=Atlas.TERRAIN[index]
  var visited:bool=id in r.visited
  var width:float=highway_widths[index]
  var active:bool=r.selected==id
  if index>0:
   var prev:int=Atlas.TERRAIN[index-1]
   if roads.has(Vector2i(prev,id)) and (not r.travel_filter or (visited and prev in r.visited)) and r.selected!=prev and not active:
    var path:PackedVector2Array=roads[Vector2i(prev,id)]
    c.draw_polyline(path,Color("0d0b10bf"),3.,true)
    c.draw_polyline(path,Color(GOLD,.82 if visited and prev in r.visited else .37),1.25,true)
  var center:Vector2=Vector2(cursor_x+width*.5,801)
  var ink:Color=GOLD if active else PALE if visited else Color("807a71")
  var segment:Rect2=Rect2(cursor_x+1,784,width-2,34)
  if active:
   s.wash(segment,Color(GOLD,.24),Color(GOLD,.04))
   s.rule(center+Vector2(0,17),width,GOLD)
  c.draw_line(Vector2(cursor_x,801),Vector2(cursor_x+width,801),Color(ink,.85 if visited else .23),2. if active else 1.,true)
  if id<Atlas.FIRST_INN and (visited or not r.travel_filter):
   var size:float=10. if active else 7. if id in Atlas.TOWNS or id==0 else 5.
   s.diamond(center,size+2.,INK)
   s.diamond(center,size,ink)
   if not visited or id in Atlas.TOWNS: s.diamond(center,size*.55,INK)
  if r.id==id:
   var bounds:Vector2=s.game.atlas.bounds()
   player_x=cursor_x+width*inverse_lerp(bounds.x,bounds.y,s.game.x)
  cursor_x+=width
 if player_x>=0.:
  var tip:Vector2=Vector2(player_x,784.+sin(s.clock*3.)*1.5)
  c.draw_line(tip,Vector2(player_x,815),INK,3.)
  c.draw_line(tip,Vector2(player_x,815),Color.WHITE,1.25,true)
  s.diamond(tip,7.,INK)
  s.diamond(tip,5.,Color.WHITE)

func world(s:Node2D,r:Realm,mouse:Vector2)->void:
 var selected:=r.selected
 var region:=Atlas.zone(selected)
 var time:float=s.clock
 var gamepad:bool=s.game.using_pad
 s.inventory_surface(Rect2(1159,96,415,737))
 s.rule(Vector2(800,841),1530,LINE)
 s.canvas.draw_texture_rect(PLATE,MAP_RECT,false,Color("d9d8e6"))
 weather(s)
 s.wash(Rect2(34,93,1100,95),Color("0c0b10ab"),Color("05051200"))
 s.wash(Rect2(34,728,1100,106),Color("07070c00"),Color("07070cc2"))
 highway(s,r)
 s.box(MAP_RECT,Color.TRANSPARENT,LINE)
 var current:=Atlas.parent(r.id)
 var hover:=-1
 var next:Array[int]=Atlas.neighbors(selected)
 for link:int in next:
  if link>=Atlas.FIRST_INN or (r.travel_filter and not link in r.visited): continue
  var path:PackedVector2Array=roads[Vector2i(selected,link)]
  var seal:=Atlas.seal(selected,link)
  var blocked:=seal!=0 and not seal in r.cleared
  var tint:=RED if blocked else GOLD
  s.canvas.draw_polyline(path,Color("0c0b16c4"),4.,true)
  if blocked:
   for j:int in range(0,32,2):
    s.canvas.draw_line(path[j],path[j+1],tint,2.,true)
  else:
   s.canvas.draw_polyline(path,tint,1.9,true)
   var phase:float=fposmod(time*.42,1.)*32.
   var step:int=int(phase)
   var star:Vector2=path[step].lerp(path[step+1],phase-step)
   s.shine(star,16.,Color(GOLD,.88))
   s.diamond(star,4.,Color.WHITE)
 for i:int in Atlas.FIRST_INN:
  var at:=Realm.map_pos(i)
  if r.travel_filter and not i in r.visited: continue
  if at.distance_to(mouse)<23: hover=i
  var tint:=Color("f1e4c5") if r.first_fire(i)>=0 else RED if Atlas.vault(i) else Color("908d92")
  node(s,at,i,GOLD if i==selected else tint,i in [selected,hover])
  if not r.grave.is_empty() and Atlas.parent(r.grave.id)==i:
   s.shine(at,40.,Color(ICE,.88))
   s.diamond(at+Vector2(0,22),8.,ICE)
  if i==current:
   s.diamond(at-Vector2(0,26.+3.*sin(time*2.)),10.,INK)
   s.diamond(at-Vector2(0,26.+3.*sin(time*2.)),7.,Color.WHITE)
  if i==r.goal: s.diamond(at+Vector2(18,0),7.,GOLD)
 var target:=Realm.map_pos(selected)
 var focus:=follow(target,time)
 highlight(s,focus,22.)
 var marked:=selected if hover<0 else hover
 var label:Vector2=Realm.map_pos(marked)
 label.x=clampf(label.x,184,982)
 label.y+=-51 if label.y>174 else 54
 var name_text:String=Atlas.zone(marked)[0]
 var w:float=s.serif.get_string_size(name_text,0,-1,20).x+51.
 s.box(Rect2(label-Vector2(w*.5,22),Vector2(w,38)),Color("080711ef"),LINE)
 s.middle(name_text,label+Vector2(0,5),20,GOLD,true)
 s.rule(label+Vector2(0,16),w-14.,GOLD)
 var axis:=1359.
 preview(s,selected)
 var category:="MAZMORRA" if Atlas.vault(selected) else "POBLACIÓN" if selected in Atlas.TOWNS else "REGIÓN" if selected else "SANTUARIO"
 s.middle(category,Vector2(axis,310),15,GOLD,true)
 s.inscription(region[0],Vector2(1179,350),360,26,s.IVORY)
 var subtitle:String="Explorado" if selected in r.visited else "Por descubrir"
 if selected in r.cleared: subtitle="Guardián vencido"
 if not r.grave.is_empty() and Atlas.parent(r.grave.id)==selected: subtitle="%d almas perdidas"%r.grave.amount
 s.middle(subtitle+"   ·   %d m"%region[2],Vector2(axis,392),17,PALE)
 s.rule(Vector2(axis,405),356,LINE)
 s.middle("LB     HOGUERAS     RB" if gamepad else "Z     HOGUERAS     X",Vector2(axis,438),17,GOLD,true)
 var names:PackedStringArray=region[7].split("|")
 for i:int in names.size():
  var slot:=Realm.row(i)
  var lit:=("%d/%d"%[selected,i]) in r.stones
  var active:=i==r.waypoint
  var tint:Color=s.UI_ACCENT if lit else Color("93909c")
  s.selection_cell(slot,active,slot.has_point(mouse))
  if lit:
   s.shine(slot.position+Vector2(23,26),24.+3.*sin(time*3.),Color(tint,.34))
  s.diamond(slot.position+Vector2(23,27),8,tint)
  if not lit: s.diamond(slot.position+Vector2(23,27),5,INK)
  s.txt(names[i],slot.position+Vector2(48,34),20,GOLD if active else PALE,0,283,true)
 s.focus_frame(Realm.row(r.waypoint),&"atlas_waypoint")
 var available:=("%d/%d"%[selected,r.waypoint]) in r.stones
 s.selection_cell(Realm.TRAVEL,available,Realm.TRAVEL.has_point(mouse))
 s.ui_tile(Realm.TRAVEL,available,Realm.TRAVEL.has_point(mouse))
 var action:="A    Viajar" if gamepad else "E    Viajar"
 s.middle(r.map_notice if r.map_notice else action if available else "Hoguera sin encender",Vector2(axis,710),20,GOLD if available else PALE,true)
 s.selection_cell(Realm.ROUTE,false,Realm.ROUTE.has_point(mouse))
 var path_text:="    Borrar ruta" if r.goal!=-1 and selected in [r.id,r.goal] else "    Estás aquí" if selected==r.id else "    Trazar ruta"
 var path_key:="" if selected==r.id and r.goal==-1 else "X" if gamepad else "R"
 s.middle(path_key+path_text,Vector2(axis,773),19,PALE,true)
 s.middle("%d hogueras    /    %d guardianes"%[r.stones.size(),r.cleared.size()],Vector2(axis,824),17,PALE,true)
 var filter_key:="L3" if gamepad else "F"
 s.middle(filter_key+("    Ver todo" if r.travel_filter else "    Visitadas"),Realm.FILTER.get_center()+Vector2(0,6),18,GOLD if r.travel_filter else PALE,true)
 s.middle("Cruceta    Región          LB / RB    Hoguera          A    Viajar          X    Ruta          B    Cerrar" if gamepad else "WASD o flechas    Mover          Z / X    Hoguera          Espacio    Volver a tu región          E    Viajar          R    Ruta",Vector2(800,871),18,PALE,true)

func local(s:Node2D,r:Realm,mouse:Vector2)->void:
 var g:Node=s.game
 var a:RefCounted=g.atlas
 var area:int=r.sector(g.x)
 var view:=Atlas.view(r.id,area)
 if r.id==1:
  var tex:Texture2D=Art.Valley.VISTAS[area]
  var width:float=740.*tex.get_size().aspect()
  s.canvas.draw_texture_rect(tex,Rect2((1600.-width)*(.5+.32*sin(s.clock*.18)),93.,width,740.),false,Color("a7a3b2"))
 else: Art.panorama(s,view,300.+a.center_x+sin(s.clock*.18)*48.,93.,Color("a7a3b2"))
 if view<24 and view!=19:
  Motion.flock(s,Vector2(fposmod(s.clock*92.+484.,1680.),245.+23.*sin(s.clock)),s.clock,13.,Color("16142abb"),6)
 for i:int in 53:
  var age:=fposmod(s.clock*(.07+i%4*.014)+i*.712,1.)
  Motion.sparkle(s,Vector2(45+posmod(i*719,1500)+22.*sin(age*4.+i),733.-age*531.),sin(PI*age)*3.,ICE if view in [6,7,9,10,19,25] else GOLD)
 s.wash(Rect2(0,93,1600,410),INK,Color("0b0a1234"))
 s.wash(Rect2(0,458,1600,375),Color("0b0a1234"),INK)
 s.middle(r.data[0].to_upper(),Vector2(800,163),34,Color.WHITE,true)
 s.middle("%d m     /     × %.1f"%[r.data[2],a.zoom],Vector2(800,201),17,GOLD)
 var road:=PackedVector2Array()
 var plan:Rect2=a.PLAN
 for j:int in 361:
  var px:float=plan.position.x+j*plan.size.x/360.
  road.append(Vector2(px,455.-r.elevation(a.world_x(px))*36.))
 var contour:=road.duplicate()
 contour.append(Vector2(plan.end.x,691.))
 contour.append(Vector2(plan.position.x,691.))
 s.canvas.draw_colored_polygon(contour,Color("080914a8"))
 for i:int in range(0,360,6):
  var length:float=12.+24.*absf(sin(i*7.9))
  s.canvas.draw_line(road[i],road[i]+Vector2(-6.,length),Color("eac88235"),1.,true)
 s.canvas.draw_polyline(road,Color("0a0712cd"),9.,true)
 var progress:float=clampf((a.screen_x(g.x)-plan.position.x)/plan.size.x,0.,1.)
 if progress>0.:
  var lit:=road.slice(0,maxi(2,1+floori(progress*360.)))
  s.canvas.draw_polyline(lit,Color(GOLD,.65),5.,true)
  var pulse:float=fposmod(s.clock*.18,1.)*(lit.size()-1)
  Motion.sparkle(s,lit[floori(pulse)].lerp(lit[ceili(pulse)],fposmod(pulse,1.)),6.,GOLD)
 s.canvas.draw_polyline(road,PALE,2.,true)
 if r.farm.y>0:
  var start:=maxf(plan.position.x,a.screen_x(r.farm.x))
  var end:=minf(plan.end.x,a.screen_x(r.farm.y))
  if end>start:
   s.rule(Vector2((start+end)*.5,562.),end-start,RED)
   s.middle("Coto",Vector2((start+end)*.5,587),16,RED,true)
 var hovered:=""
 var row:=0
 var focus:=Vector2.INF
 a.targets.clear()
 for p:Dictionary in r.points:
  if not r.active(p): continue
  var px:float=a.screen_x(p.x)
  if px<plan.position.x-1 or px>plan.end.x+1: continue
  var foot:=Vector2(px,455.-r.elevation(p.x)*36)
  var at:=Vector2(px,[321,629,392,520][row%4])
  row+=1
  var tint:=color(p,r)
  var hot:=mouse.distance_to(at)<26.
  a.targets[at]=p.x
  s.canvas.draw_line(foot,at,Color(tint,.8),1.,true)
  s.diamond(foot,5.,tint)
  s.canvas.draw_circle(at,25.,Color("090b13f3"),true,-1,true)
  s.canvas.draw_arc(at,25.,0,TAU,40,GOLD if hot else tint,2 if hot else 1,true)
  if p.kind=="lost_soul":
   s.shine(at,24.0,Color(GOLD,0.32))
   s.canvas.draw_texture_rect(s.SOUL_FLAME,Rect2(at-Vector2(10,15),Vector2(20,30)),false,GOLD)
  else:
   var icon:int={"road":4,"stairs":0,"vault":2,"npc":5,"fire":1,"grave":1}[p.kind]
   Art.site(s,icon,at+Vector2(0,17),30.,Color.WHITE)
  if p.kind in ["road","fire","vault","stairs"]:
   s.middle(p.label,at+Vector2(0,-32 if at.y<450 else 49),16,tint,true)
  if hot or is_equal_approx(p.x,r.point_x) and is_finite(r.point_x):
   focus=at
   hovered="%s    ·    %s    ·    %.1f m"%[p.label,p.action,absf(p.x-g.x)]
 if focus.is_finite(): highlight(s,follow(focus,s.clock),31.)
 else: last_focus=Vector2.INF
 for e:Dictionary in r.world[r.id].foes:
  var px:float=a.screen_x(e.x)
  if e.hp>0 and px>=plan.position.x and px<=plan.end.x:
   s.diamond(Vector2(px,440.-r.elevation(e.x)*36.),6.,RED)
 for at:float in [g.x,a.pins.get(a.region,-999.),r.marker(g.x)]:
  if not is_finite(at): continue
  var px:float=a.screen_x(at)
  if px<plan.position.x or px>plan.end.x: continue
  var pos:=Vector2(px,455.-r.elevation(at)*36.)
  s.shine(pos,34.,GOLD)
  s.diamond(pos,17,INK)
  s.diamond(pos,13,Color.WHITE if at==g.x else GOLD)
 s.middle(hovered if hovered else "Selecciona un lugar con A y D" if not g.using_pad else "Selecciona un lugar con la cruceta",Vector2(800,765),22,GOLD,true)
 local_controls(s)

func local_controls(s:Node2D)->void:
 var g:Node=s.game
 if g.realm.mouse_active:
  s.middle("Clic    Marcar          Clic derecho    Borrar          Rueda    Zoom          Arrastrar    Mover          Espacio    Centrar",Vector2(800,859),18,PALE,true)
  return
 s.middle("Cruceta    Lugar y zoom          A    Marcar          X    Borrar          B    Cerrar" if g.using_pad else "A / D    Lugar          W / S    Zoom          E    Marcar          R    Borrar          Espacio    Centrar          Tab    Mundo",Vector2(800,859),18,PALE,true)

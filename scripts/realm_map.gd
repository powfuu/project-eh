extends RefCounted

const Atlas=preload("res://scripts/territories.gd")
const Realm=preload("res://scripts/realm.gd")
const Art=preload("res://scripts/landscape.gd")
const PLATE=preload("res://art/mundo/Cartografia.png")
const GOLD:=Color("f6dda0")
const ICE:=Color("98ebed")
const PALE:=Color("d4cfc5")
const RED:=Color("f18d77")
const INK:=Color("08080b")
const LINE:=Color("eae1cf58")

func color(p:Dictionary,r:Realm)->Color:
 match p.kind:
  "chest": return GOLD
  "vault": return RED
  "stairs": return Color("cda4ff")
  "npc": return Color("c6e19c")
  "grave": return ICE
  "fire": return ICE if p.key in r.stones else Color("afabb8")
 return PALE

func compass(s:Node2D)->void:
 var g:Node=s.game
 var r:Realm=g.realm
 var c:=Vector2(800,49)
 s.canvas.draw_texture_rect(s.glow,Rect2(488,4,624,119),false,Color("060615d8"))
 s.rule(c,449,Color("ffffff96"))
 for p:Dictionary in r.points:
  if not r.active(p): continue
  var x:float=(p.x-g.x)*5.
  if absf(x)>208.: continue
  var at:=c+Vector2(x,0.)
  s.diamond(at,10.,INK)
  s.diamond(at,7.,color(p,r))
 for e:Dictionary in g.foes:
  if e.hp>0 and absf(e.x-g.x)<40: s.diamond(c+Vector2((e.x-g.x)*5.,-7.),4.,RED)
 s.diamond(c,11.,INK)
 s.diamond(c,8.,Color.WHITE)
 var area:String=r.data[7].split("|")[r.sector(g.x)]
 if g.x>=r.farm.x and g.x<=r.farm.y and r.farm.y>0: area="Coto de caza"
 if g.atlas.pins.has(g.atlas.region):
  var dx:float=g.atlas.pins[g.atlas.region]-g.x
  s.diamond(c+Vector2(clampf(dx*5,-205,205),-14),8.,GOLD)
  area+="   ·   %.0f m"%absf(dx)
 s.middle(area,Vector2(800,80),19,PALE,true)
 var target:=r.marker(g.x)
 if is_finite(target):
  var side:=1 if target>g.x else -1
  var x:=800.+side*227.
  var arrow:=PackedVector2Array([Vector2(x,43),Vector2(x+side*7.,49),Vector2(x,55)])
  s.canvas.draw_polyline(arrow,GOLD,2.,true)
  s.middle("%s   ·   %.0f m"%[Atlas.zone(r.next_exit)[0],absf(target-g.x)],Vector2(800,108),17,GOLD,true)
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
 s.canvas.draw_set_transform(offset)
 s.box(Rect2(-offset,Vector2(1600,900)+offset*2),INK)
 if r.global_view: world(s,r,mouse)
 else: local(s,r,mouse)
 s.txt("Y" if g.using_pad else "Tab",Vector2(55,59),19,GOLD)
 s.middle("ZONA",Vector2(180,59),22,PALE if r.global_view else GOLD,true)
 s.middle("MUNDO",Vector2(340,59),22,GOLD if r.global_view else PALE,true)
 s.rule(Vector2(340 if r.global_view else 180,77),154.,GOLD)
 s.middle("A T L A S     /     V I G I L I A",Vector2(800,57),16,PALE,true)
 s.txt("M   /   Esc     Cerrar",Vector2(1330,59),18,PALE,2,202)
 s.rule(Vector2(800,88),1540,LINE)
 s.canvas.draw_set_transform(Vector2.ZERO)

func node(s:Node2D,at:Vector2,id:int,tint:Color,focus:bool)->void:
 var radius:=14. if focus else 10.
 if focus: s.shine(at,40.,Color(GOLD,.79))
 s.canvas.draw_circle(at,radius+2,Color("100e13ef"),true,-1,true)
 s.canvas.draw_arc(at,radius,0,TAU,32,tint,1.5,true)
 if Atlas.vault(id):
  s.canvas.draw_line(at-Vector2(4,4),at+Vector2(4,4),tint,2.,true)
  s.canvas.draw_line(at+Vector2(-4,4),at+Vector2(4,-4),tint,2.,true)
 elif id in Atlas.TOWNS:
  s.box(Rect2(at-Vector2(4,4),Vector2(8,8)),tint)
 else: s.diamond(at,radius*.7,tint)

func world(s:Node2D,r:Realm,mouse:Vector2)->void:
 var selected:=r.selected
 var region:=Atlas.zone(selected)
 var rec:=Rect2(34,93,1100,740)
 s.canvas.draw_texture_rect(PLATE,rec,false,Color("cecbc4"))
 s.wash(Rect2(34,93,1100,115),Color("0c0b10ac"),Color("05051200"))
 s.wash(Rect2(34,704,1100,129),Color("07070c00"),Color("07070cce"))
 var current:=Atlas.parent(r.id)
 var hover:=-1
 for i:int in Atlas.FIRST_INN:
  var at:=Realm.map_pos(i)
  if at.distance_to(mouse)<23: hover=i
  for link:int in Atlas.neighbors(i):
   if link<=i or link>=Atlas.FIRST_INN: continue
   var dest:=Realm.map_pos(link)
   var active:bool=selected in [i,link]
   var seal:=Atlas.seal(i,link)
   var tint:=RED if seal and not seal in r.cleared else GOLD
   s.canvas.draw_line(at,dest,Color("100e168c"),5. if active else 3.,true)
   s.canvas.draw_dashed_line(at,dest,Color(tint,1. if active else .57),2.3 if active else 1.3,7.,true)
 for i:int in Atlas.FIRST_INN:
  var at:=Realm.map_pos(i)
  var tint:=ICE if i in r.visited else RED if Atlas.vault(i) else PALE
  node(s,at,i,GOLD if i==selected else tint,i in [selected,hover])
  if not r.grave.is_empty() and Atlas.parent(r.grave.id)==i:
   s.shine(at,40.,Color(ICE,.88))
   s.diamond(at+Vector2(0,22),8.,ICE)
  if i==current:
   s.canvas.draw_arc(at,19.+sin(s.clock*3)*2.,0,TAU,44,Color.WHITE,1.8,true)
   s.diamond(at-Vector2(0,27.),6.,Color.WHITE)
 var marked:=selected if hover<0 else hover
 var label:Vector2=Realm.map_pos(marked)
 label.x=clampf(label.x,187,980)
 label.y+=-43 if label.y>160 else 47
 s.box(Rect2(label-Vector2(149,22),Vector2(298,37)),Color("080711ef"),LINE)
 s.middle(Atlas.zone(marked)[0],label+Vector2(0,4),19,GOLD,true)
 s.rule(Vector2(1358,152),356,LINE)
 s.middle("MAZMORRA" if Atlas.vault(selected) else "POBLACIÓN" if selected in Atlas.TOWNS else "REGIÓN" if selected else "SANTUARIO",Vector2(1358,133),16,GOLD,true)
 s.middle(region[0],Vector2(1358,201),26,Color.WHITE,true)
 var view:=Atlas.view(selected,1)
 var tex:Texture2D=Art.VIEWS[view/2]
 var src:=tex.get_size()*Vector2(1,.5)
 var width:=minf(src.x,src.y*2.7)
 s.canvas.draw_texture_rect_region(tex,Rect2(1186,233,346,134),Rect2((src.x-width)*.5,src.y*(view%2)+5,width,src.y-10))
 if selected==0: s.canvas.draw_texture_rect(s.REFUGE_PLATE,Rect2(1186,233,346,134),false)
 var subtitle:String="Explorado" if selected in r.visited else "Por descubrir"
 if selected in r.cleared: subtitle="Guardián vencido"
 if not r.grave.is_empty() and Atlas.parent(r.grave.id)==selected: subtitle="%d almas perdidas"%r.grave.amount
 s.middle(subtitle+"   ·   %d m"%region[2],Vector2(1358,403),18,PALE)
 s.rule(Vector2(1358,431),356,LINE)
 var names:PackedStringArray=region[7].split("|")
 for i:int in names.size():
  var slot:=Realm.row(i)
  var open:=("%d/%d"%[selected,i]) in r.stones
  var active:=i==r.waypoint
  var tint:=ICE if open else Color("96919a")
  if active or slot.has_point(mouse): s.box(slot,Color("f8efcd15"),LINE)
  s.diamond(slot.position+Vector2(24,27),7 if open else 4,tint)
  s.txt(names[i],slot.position+Vector2(48,34),20,GOLD if active else PALE,0,283,true)
 var available:=("%d/%d"%[selected,r.waypoint]) in r.stones
 s.box(Realm.TRAVEL,Color("e7d8ab1e") if available else Color("101015"),GOLD if available else LINE)
 s.middle((r.map_notice if r.map_notice else ("A    Viajar" if s.game.using_pad else "E    Viajar")) if available else "Hoguera sin encender",Vector2(1358,710),20,GOLD if available else PALE,true)
 s.box(Realm.ROUTE,Color("f7edce18") if Realm.ROUTE.has_point(mouse) else Color.TRANSPARENT,LINE)
 s.middle(("X" if s.game.using_pad else "R")+("    Borrar ruta" if selected in [r.id,r.goal] else "    Trazar ruta"),Vector2(1358,773),19,PALE,true)
 s.middle("%d hogueras    /    %d guardianes"%[r.stones.size(),r.cleared.size()],Vector2(1358,824),17,PALE,true)
 s.middle("Cruceta    Región y hoguera          A    Viajar          X    Ruta          B    Cerrar" if s.game.using_pad else "A / D    Región         Arriba / abajo    Hoguera          E    Viajar fuera de combate          ·          Cruz    Mazmorra          Cuadrado    Población",Vector2(800,870),17,PALE,true)

func local(s:Node2D,r:Realm,mouse:Vector2)->void:
 var g:Node=s.game
 var a:RefCounted=g.atlas
 var area:int=r.sector(g.x)
 var view:=Atlas.view(r.id,area)
 Art.panorama(s,view,300.+a.center_x,93.,Color("837e82"))
 s.wash(Rect2(0,93,1600,410),INK,Color("0b0a1234"))
 s.wash(Rect2(0,458,1600,375),Color("0b0a1234"),INK)
 s.middle(r.data[0].to_upper(),Vector2(800,163),34,Color.WHITE,true)
 s.middle("%d m     /     × %.1f"%[r.data[2],a.zoom],Vector2(800,201),17,GOLD)
 var road:=PackedVector2Array()
 var plan:Rect2=a.PLAN
 for j:int in 361:
  var px:float=plan.position.x+j*plan.size.x/360.
  road.append(Vector2(px,455.-r.elevation(a.world_x(px))*36.))
 s.canvas.draw_polyline(road,Color("0a0712cd"),9.,true)
 s.canvas.draw_polyline(road,PALE,2.,true)
 if r.farm.y>0:
  var start:=maxf(plan.position.x,a.screen_x(r.farm.x))
  var end:=minf(plan.end.x,a.screen_x(r.farm.y))
  if end>start:
   s.rule(Vector2((start+end)*.5,562.),end-start,RED)
   s.middle("Coto",Vector2((start+end)*.5,587),16,RED,true)
 var hovered:=""
 var row:=0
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
  var icon:int={"road":4,"stairs":0,"vault":2,"chest":3,"npc":5,"fire":1,"grave":1}[p.kind]
  Art.site(s,icon,at+Vector2(0,17),30.,Color.WHITE)
  if p.kind in ["road","fire","vault","stairs"]:
   s.middle(p.label,at+Vector2(0,-32 if at.y<450 else 49),16,tint,true)
  if hot: hovered=p.label+"    ·    "+p.action
 for e:Dictionary in g.foes:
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
 s.middle(hovered if hovered else "Clic para marcar un destino",Vector2(800,765),22,GOLD,true)
 s.middle("Cruceta    Desplazar y zoom          A    Marcar centro          X    Borrar marca          B    Cerrar" if g.using_pad else "Rueda    Zoom         Arrastrar    Desplazar         Espacio    Centrar         Clic derecho    Borrar marca",Vector2(800,859),18,PALE,true)

extends RefCounted

# World coordinates are independent of screen size and camera zoom.
const WEST_EDGE:=-17.5
const REFUGE := {
 "name":"Refugio",
 "limits":Vector2(WEST_EDGE,18.5),
 "merchant":16.5,
 "people":[5.25,3.875,8.45,12.85,-4.10],
 "areas":[[WEST_EDGE,-5.15,"Patio de las voces"],[-5.15,12.5,"Capilla"],[12.5,18.5,"Armería"]]
}
const FOREST_EDGE:=WEST_EDGE-72.
const FOREST_GATE:=FOREST_EDGE+1.
const FOREST := {
 "name":"Bosque de poniente",
 "limits":Vector2(FOREST_EDGE,WEST_EDGE),
 "areas":[[FOREST_EDGE,-65.5,"Paso de Linde"],[-65.5,-41.5,"Claro de los faroles"],[-41.5,WEST_EDGE,"Cerezos del umbral"]]
}
const REGIONS := {"refugio":REFUGE,"poniente":FOREST}
const SECTIONS:=FOREST.areas+REFUGE.areas
const PLATE_SCALE:=1.06
const PLAN := Rect2(800-620*PLATE_SCALE,170,1240*PLATE_SCALE,535)
var extent:=Vector2.ZERO
var region:String="refugio"
var pins:Dictionary={}
const HIT_RADIUS:=20.
var targets:Dictionary[Vector2,float]={}

func destination_at(point:Vector2)->float:
 var result:float=clampf(world_x(point.x),bounds().x,bounds().y)
 var nearest:float=HIT_RADIUS*HIT_RADIUS
 for center:Vector2 in targets:
  var distance:float=center.distance_squared_to(point)
  if distance<nearest:
   nearest=distance
   result=targets[center]
 return result
const ARRIVAL_RADIUS:=0.45
const MESSAGE_DURATION:=2.8
var arrival_time:=0.0

func update_arrival(player:float,dt:float)->void:
 arrival_time=maxf(0.0,arrival_time-dt)
 if not pins.has(region): return
 var distance:=absf(player-float(pins[region]))
 if distance<=ARRIVAL_RADIUS:
  pins.erase(region)
  arrival_time=MESSAGE_DURATION

func clear_pin()->void:
 pins.erase(region)
 arrival_time=0.0

var zoom:float=1.0
var center_x:float=(REFUGE.limits.x+REFUGE.limits.y)*.5
var held:=false
var dragged:=false
var origin:=Vector2.ZERO
var initial_x:=0.0

func bounds()->Vector2:
 return REGIONS[region].limits if REGIONS.has(region) else extent

func scale_px()->float:
 var limits:=bounds()
 return PLAN.size.x*zoom/(limits.y-limits.x)

func screen_x(x:float)->float:
 return PLAN.get_center().x+(x-center_x)*scale_px()

func world_x(px:float)->float:
 return center_x+(px-PLAN.get_center().x)/scale_px()

func pan(x:float)->void:
 var limits:=bounds()
 var half:=(limits.y-limits.x)/(2*zoom)
 center_x=clampf(x,limits.x+half,limits.y-half)

func magnify(factor:float,anchor:float)->void:
 var before:=world_x(anchor)
 zoom=clampf(zoom*factor,1.0,8.0)
 pan(center_x+before-world_x(anchor))

func on_plate(p:Vector2)->bool:
 return p.y>=PLAN.position.y and p.y<=PLAN.end.y and p.x>=screen_x(bounds().x)-12 and p.x<=screen_x(bounds().y)+12

func open(player:float)->void:
 targets.clear()
 held=false
 dragged=false
 pan(player)

func handle(e:InputEvent,player:float)->bool:
 if e is InputEventKey and e.pressed:
  match e.keycode:
   KEY_M,KEY_ESCAPE:
    if not e.echo: return true
   KEY_LEFT,KEY_A: pan(center_x-110/scale_px())
   KEY_RIGHT,KEY_D: pan(center_x+110/scale_px())
   KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: magnify(1.35,800)
   KEY_MINUS,KEY_KP_SUBTRACT: magnify(1/1.35,800)
   KEY_SPACE: pan(player)
   KEY_DELETE,KEY_BACKSPACE: clear_pin()
 elif e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
   if held and not dragged and origin.distance_to(e.position)<=5 and on_plate(e.position):
    arrival_time=0.0
    pins[region]=destination_at(e.position)
   held=false
   dragged=false
  elif e.pressed:
   match e.button_index:
    MOUSE_BUTTON_LEFT:
     held=on_plate(e.position)
     dragged=false
     origin=e.position
     initial_x=center_x
    MOUSE_BUTTON_RIGHT: clear_pin()
    MOUSE_BUTTON_WHEEL_UP: magnify(1.25,e.position.x)
    MOUSE_BUTTON_WHEEL_DOWN: magnify(0.8,e.position.x)
 elif e is InputEventMouseMotion and held:
  dragged=dragged or origin.distance_to(e.position)>5
  if dragged: pan(initial_x+(origin.x-e.position.x)/scale_px())
 return false

extends SceneTree

const Air:=preload("res://scripts/atmosphere.gd")
const Art:=preload("res://scripts/weather_art.gd")

func _init()->void:
 var air:=Air.new(951)
 air.build()
 var sheet:=air.sheet.get_image()
 assert(sheet.get_size()==Vector2i(512,512))
 for i:int in range(Art.CELLS.size()):
  var tile:=sheet.get_region(Rect2i(i%4*128,i/4*128,128,128))
  assert(tile.get_used_rect().has_area())
 var replay:=Air.new(951)
 for i:int in range(Air.COUNT[Air.RAIN]):
  assert(air.sample_at(i,2)==replay.sample_at(i,2))
  assert(air.sample_at(i,2)!=air.sample_at(i,3))

 # Moving objects and suspended particles must follow the same wind.
 for i:int in range(96):
  var t:=i*.23
  var velocity:=(Air.drift(t+.001)-Air.drift(t-.001))/.002
  assert(absf(velocity-Air.gust(t))<.00001)
  air.update(t,Air.GALE,0.,Vector2(800,642),Vector2.ZERO,0.)
  var pressure:=air.pressure
  air.update(t,Air.RAIN,0.,Vector2(800,642),Vector2.ZERO,0.)
  assert(is_equal_approx(pressure,air.pressure) and air.flash==0.)

 # Un golpe empuja hacia arriba y hacia ambos lados, con alcance finito.
 var strike_center:=Vector2(800.,642.)
 air.impulse(strike_center,350.,.23,1.)
 var left:=air.displacement(strike_center+Vector2.LEFT*80.)
 var right:=air.displacement(strike_center+Vector2.RIGHT*80.)
 assert(left.x<0. and right.x>0. and left.y<0. and right.y<0.)
 assert(air.displacement(strike_center+Vector2.UP*460.)==Vector2.ZERO)
 air.update(0.,Air.RAIN,1.,strike_center,Vector2.ZERO,0.)
 assert(air.impulses.is_empty())
 air.impulse(strike_center,350.,.81,1.)
 assert(air.impulses.is_empty())

 # Thunder always arrives after its own flash, even across a window boundary.
 for cycle:int in range(100):
  var start:=cycle*Air.STORM_WINDOW
  var strike:=start-air.lightning_age(start)
  assert(air.thunder_cycle(strike)==cycle-1)
  assert(air.thunder_cycle(strike+1.6)==cycle)
  air.update(strike+.001,Air.RAIN,1.,Vector2(800,642),Vector2.ZERO,0.)
  assert(air.flash>.95)

 # The pointed end reaches the same spot where the splash and ring start.
 var drop:=Vector4(.2,.8,.42,.3)
 var hit:=Vector2(510,640)
 air.update(3.,Air.RAIN,1.,Vector2(800,642),Vector2.ZERO,0.)
 air.rain(hit.x,hit.y,1.,drop,.78999,1.,true)
 assert(air.vertices.size()==4)
 var tip:=(air.vertices[1]+air.vertices[2])*.5
 assert(tip.distance_to(hit)<.1)
 air.rain(hit.x,hit.y,1.,drop,.79,1.,true)
 assert(air.vertices.size()==12 and air.indices.size()==18)
 for i:int in [4,8]:
  var origin:=(air.vertices[i]+air.vertices[i+2])*.5
  assert(origin.distance_to(hit)<.01)
 assert(air.uv.size()==air.vertices.size() and air.colors.size()==air.uv.size())
 print("Atmosphere OK")
 quit()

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
 replay.update(0.,Air.CLEAR,1.,Vector2.ZERO,hit,0.)
 replay.actor_rain(hit,200.,0)
 assert(replay.vertices.is_empty())
 var snow:=Air.new(951)
 var offset:float=snow.sample_at(0,3).w
 var contacts:=PackedVector2Array()
 for phase:float in [.25,.56,.66]:
  snow.update((1.+phase-offset)/.81,Air.SNOW,1.,Vector2.ZERO,hit,0.)
  var first:int=snow.vertices.size()
  snow.actor_precipitation(hit,200.,0)
  contacts.append((snow.vertices[first]+snow.vertices[first+2])*.5)
 var total:int=snow.vertices.size()
 assert(total>12 and total<=36)
 var settled:Vector2=contacts[1]
 assert(settled.distance_to(hit)<12.)
 assert(contacts[0].y<settled.y-20.)
 assert(settled.is_equal_approx(contacts[2]))
 # Con la silueta medida, el copo se posa sobre ella y no en un punto fijo.
 var figure:=Air.RainContact.new()
 for i:int in 3: figure.surface.append(Vector2(300.+i*40.,500.))
 var first_flake:int=snow.vertices.size()
 snow.actor_precipitation(hit,200.,0,figure)
 assert(snow.vertices.size()>first_flake)
 var resting:Vector2=(snow.vertices[first_flake]+snow.vertices[first_flake+2])*.5
 assert(resting.is_equal_approx(figure.surface[0]))
 total=snow.vertices.size()
 snow.update(1.,Air.ICE,1.,Vector2.ZERO,hit,0.)
 snow.actor_precipitation(hit,200.,0)
 assert(snow.vertices.size()==total)
 check_body_rain(hit)
 print("Atmosphere OK")
 quit()

# Cada impacto nace sobre la figura, una sola vez, y sus gotas quedan en el mundo.
func check_body_rain(crown:Vector2)->void:
 var air:=Air.new(951)
 var height:=200.
 var center:=Vector2(800,crown.y+height)
 var born:=0
 for tick:int in 240:
  air.update(5.+tick/60.,Air.RAIN,1.,center,Vector2.ZERO,0.)
  var before:int=air.next_splash
  air.actor_rain(crown,height,0)
  if tick==0: assert(air.next_splash==before,"Una figura recién llegada no acumula impactos")
  for i:int in range(before,air.next_splash):
   var at:=Vector2(air.splash_at[i].x-air.scroll,air.splash_at[i].y+air.floor_y)
   assert(absf(at.x-crown.x)<=height*.13 and at.y>=crown.y-1. and at.y<crown.y+height*.6)
   if air.splash_data[i].w>=0.: born+=1
 assert(born>4 and born<28,"La lluvia sobre una figura debe ser discreta")
 # Repetir el mismo instante, como en pausa, no crea agua nueva.
 var count:int=air.next_splash
 air.actor_rain(crown,height,0)
 assert(air.next_splash==count)
 # Tras una ausencia no llegan de golpe los impactos perdidos.
 air.update(60.,Air.RAIN,1.,center,Vector2.ZERO,0.)
 air.actor_rain(crown,height,0)
 assert(air.next_splash==count)
 # La cámara no arrastra las salpicaduras ya nacidas.
 var world:float=air.splash_at[count-1].x
 air.update(60.01,Air.RAIN,1.,center+Vector2(90,0),Vector2.ZERO,0.)
 assert(air.splash_at[count-1].x==world)
 for surface:PackedVector2Array in [PackedVector2Array([Vector2(0,9),Vector2(5,0),Vector2(9,9)]),PackedVector2Array([Vector2(9,9),Vector2(5,0),Vector2(0,9)])]:
  for n:int in 3: assert(Air.normal_at(surface,n).y<-.5)

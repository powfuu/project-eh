extends SceneTree

const Game=preload("res://scripts/game.gd")
const Wheel=Game.WeatherWheel

func _initialize()->void:
 run.call_deferred()

func key(g:Game,code:Key)->void:
 var event:=InputEventKey.new()
 event.keycode=code
 event.pressed=true
 g.get_viewport().push_input(event,true)

func pad(g:Game,button:JoyButton)->void:
 var event:=InputEventJoypadButton.new()
 event.button_index=button
 event.pressed=true
 g.get_viewport().push_input(event,true)

func click(g:Game,p:Vector2,button:MouseButton=MOUSE_BUTTON_LEFT)->void:
 var event:=InputEventMouseButton.new()
 event.position=p
 event.button_index=button
 event.pressed=true
 g.get_viewport().push_input(event,true)

func check_directions(g:Game)->void:
 var arrows:Array[Key]=[KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]
 var letters:Array[Key]=[KEY_W,KEY_D,KEY_S,KEY_A]
 var buttons:Array[JoyButton]=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT]
 for start:int in 8:
  for direction:int in 4:
   g.focus=start
   key(g,arrows[direction])
   var result:int=g.focus
   var axis:Vector2=Vector2.UP.rotated(direction*PI/2)
   var movement:Vector2=Wheel.position_of(result)-Wheel.position_of(start)
   if start==direction*2: assert(result==start)
   else: assert(movement.dot(axis)>0)
   g.focus=start
   key(g,letters[direction])
   assert(g.focus==result)
   g.focus=start
   pad(g,buttons[direction])
   assert(g.focus==result)
 g.focus=3
 key(g,KEY_LEFT)
 assert(g.focus==4)
 key(g,KEY_RIGHT)
 assert(g.focus==3)
 g.focus=0
 click(g,Wheel.position_of(0),MOUSE_BUTTON_WHEEL_DOWN)
 click(g,Wheel.position_of(0),MOUSE_BUTTON_WHEEL_DOWN)
 assert(g.focus==2)
 g.focus=0

func run()->void:
 var g:Game=preload("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.realm=Game.Realm.new()
 g.realm.build(0)
 g.spawn()
 g.weather=0
 key(g,KEY_P)
 assert(g.panel.is_empty())
 var stage:Node=g.get_node("Stage")
 var music:AudioStreamPlayer=g.get_node("RefugeMusic")
 var speed:float=Engine.time_scale
 var clock:float=stage.clock
 key(g,KEY_ESCAPE)
 await process_frame
 await process_frame
 assert(not g.world_running() and Engine.time_scale==0.0)
 assert(stage.clock==clock and stage.menu_layer.modulate.a<1.0)
 await create_timer(.36,true,false,true).timeout
 assert(stage.clock==clock and stage.menu_layer.modulate.a>0.)
 assert(music.stream_paused and g.boxes.size()==3)
 assert(g.options==[g.tr("Continuar"),g.tr("Ajustes"),g.tr("Volver a la pantalla de título")])
 g.choose(1)
 await process_frame
 await process_frame
 assert(stage.menu_layer.modulate.a<1. and stage.menu_layer.transform==Transform2D.IDENTITY)
 assert(not g.world_running() and stage.clock==clock)
 g.close_pause_panel()
 assert(g.panel=="pause" and g.focus==1)
 key(g,KEY_ESCAPE)
 assert(g.panel.is_empty())
 await process_frame
 await process_frame
 assert(stage.clock>clock and Engine.time_scale==speed and not music.stream_paused)
 key(g,KEY_V)
 assert(g.panel=="wheel" and g.options.size()==8)
 var before:float=g.elapsed
 g.auto_move=1
 g._physics_process(1.0/60.0)
 assert(g.elapsed>before and g.moving==0)
 g.auto_move=0
 check_directions(g)
 await process_frame
 click(g,Wheel.position_of(0))
 assert(g.panel=="inventory")
 g.close_pause_panel()
 assert(g.panel=="wheel")
 g.choose(7)
 assert(g.panel=="map")
 key(g,KEY_ESCAPE)
 assert(g.panel=="wheel" and g.focus==7)
 g.choose(1)
 assert(g.panel=="creator")
 key(g,KEY_ESCAPE)
 assert(g.panel=="wheel" and g.focus==1)
 g.choose(5)
 key(g,KEY_ESCAPE)
 assert(g.panel=="wheel" and g.focus==5)
 g.choose(6)
 for i:int in 4:
  assert(g.panel=="shortcuts")
  g.choose(i)
  assert(g.world_running())
  if i==3: assert(g.panel=="settings")
  else: assert(g.panel=="inventory" and g.bag_page==i+1)
  g.close_pause_panel()
  assert(g.panel=="shortcuts" and g.focus==i)
 key(g,KEY_ESCAPE)
 assert(g.panel=="wheel" and g.focus==6)
 g.choose(4)
 assert(g.panel=="weather" and g.focus==0)
 check_directions(g)
 key(g,KEY_LEFT)
 assert(g.focus==7 and g.weather==0)
 key(g,KEY_ESCAPE)
 assert(g.panel=="wheel" and g.focus==4 and g.weather==0)
 g.close_pause_panel()
 for i:int in 8:
  key(g,KEY_V)
  click(g,Wheel.position_of(4))
  var hover:=InputEventMouseMotion.new()
  hover.position=Wheel.position_of(i)
  g.get_viewport().push_input(hover,true)
  assert(g.panel=="weather" and g.focus==i and g.weather==maxi(i-1,0))
  await process_frame
  click(g,hover.position)
  assert(g.panel.is_empty() and g.weather==i)
 click(g,Vector2(1488,103))
 assert(g.panel.is_empty())
 key(g,KEY_V)
 g.choose(4)
 click(g,Wheel.CENTER,MOUSE_BUTTON_WHEEL_DOWN)
 assert(g.focus==0 and g.weather==7)
 click(g,Wheel.BACK.get_center())
 assert(g.panel=="wheel" and g.weather==7)
 g.choose(4)
 pad(g,JOY_BUTTON_DPAD_RIGHT)
 assert(g.focus==0)
 var axis:=InputEventJoypadMotion.new()
 axis.axis=JOY_AXIS_LEFT_X
 axis.axis_value=1.
 g.get_viewport().push_input(axis,true)
 assert(g.focus==2)
 pad(g,JOY_BUTTON_A)
 assert(g.weather==2 and g.panel.is_empty())
 axis.axis=JOY_AXIS_RIGHT_Y
 axis.axis_value=-1.
 g.get_viewport().push_input(axis,true)
 assert(g.panel=="wheel")
 axis.axis_value=0.
 g.get_viewport().push_input(axis,true)
 assert(not g.wheel_axis_held)
 pad(g,JOY_BUTTON_DPAD_UP)
 pad(g,JOY_BUTTON_B)
 assert(g.weather==2 and g.panel.is_empty())
 key(g,KEY_V)
 g.choose(4)
 key(g,KEY_DOWN)
 key(g,KEY_E)
 assert(g.weather==3 and g.panel.is_empty())
 pad(g,JOY_BUTTON_START)
 assert(g.panel=="pause" and Engine.time_scale==0.0)
 g.queue_free()
 await process_frame
 assert(Engine.time_scale==speed)
 # Dejar que el mezclador libere la pista al cerrar la escena en pausa.
 await create_timer(0.1,true,false,true).timeout
 print("PASS Ruedas de acciones y clima · navegación espacial, ratón, teclado y mando")
 quit()

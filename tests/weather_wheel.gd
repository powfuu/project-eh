extends SceneTree

const Game=preload("res://scripts/game.gd")
const Wheel=Game.WeatherWheel

func _initialize()->void:
 run.call_deferred()

func key(g:Game,code:Key)->void:
 var event:=InputEventKey.new()
 event.keycode=code
 event.pressed=true
 g._input(event)

func pad(g:Game,button:JoyButton)->void:
 var event:=InputEventJoypadButton.new()
 event.button_index=button
 event.pressed=true
 g._input(event)

func click(g:Game,p:Vector2,button:MouseButton=MOUSE_BUTTON_LEFT)->void:
 var event:=InputEventMouseButton.new()
 event.position=p
 event.button_index=button
 event.pressed=true
 g._input(event)

func run()->void:
 var g:Game=preload("res://scenes/Vigilia.tscn").instantiate()
 g.test_mode=true
 root.add_child(g)
 g.set_physics_process(false)
 g.realm=Game.Realm.new()
 g.realm.build(0)
 g.spawn()
 g.weather=0
 g.pause_game()
 g.choose(4)
 assert(g.panel=="weather" and g.focus==0)
 key(g,KEY_LEFT)
 assert(g.focus==7 and g.weather==0)
 key(g,KEY_ESCAPE)
 assert(g.panel=="pause" and g.focus==4 and g.weather==0)
 g.choose(0)
 for i:int in 8:
  key(g,KEY_V)
  var hover:=InputEventMouseMotion.new()
  hover.position=Wheel.position_of(i)
  g._input(hover)
  assert(g.panel=="weather" and g.focus==i and g.weather==maxi(i-1,0))
  await process_frame
  click(g,hover.position)
  assert(g.panel.is_empty() and g.weather==i)
 click(g,Vector2(1488,103))
 assert(g.panel.is_empty())
 key(g,KEY_V)
 click(g,Wheel.CENTER,MOUSE_BUTTON_WHEEL_DOWN)
 assert(g.focus==0 and g.weather==7)
 click(g,Wheel.BACK.get_center())
 assert(g.panel.is_empty() and g.weather==7)
 key(g,KEY_V)
 pad(g,JOY_BUTTON_DPAD_RIGHT)
 assert(g.focus==0)
 var axis:=InputEventJoypadMotion.new()
 axis.axis=JOY_AXIS_LEFT_X
 axis.axis_value=1.
 g._input(axis)
 assert(g.focus==2)
 pad(g,JOY_BUTTON_A)
 assert(g.weather==2 and g.panel.is_empty())
 key(g,KEY_V)
 pad(g,JOY_BUTTON_DPAD_UP)
 pad(g,JOY_BUTTON_B)
 assert(g.weather==2 and g.panel.is_empty())
 key(g,KEY_V)
 key(g,KEY_RIGHT)
 key(g,KEY_E)
 assert(g.weather==3 and g.panel.is_empty())
 g.queue_free()
 await process_frame
 print("PASS Rueda de clima · 8 opciones, pausa, ratón, teclado y mando")
 quit()

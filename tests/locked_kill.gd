extends SceneTree

const Game = preload("res://scripts/game.gd")

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var g:Game = load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.panel=""
 var event:=InputEventKey.new()
 event.physical_keycode=KEY_O
 event.keycode=KEY_O
 event.pressed=true
 for zone:int in [0,1]:
  g.tile=0
  g.spawn()
  g.tile=zone
  var near:Dictionary=g.foes[0]
  near.tile=zone
  near.x=g.x-1.
  var far:Dictionary=near.duplicate(true)
  far.x=g.x+3.
  g.foes.clear()
  g.foes.append(near)
  g.foes.append(far)
  g.focus_enemy={}
  g._unhandled_input(event)
  assert(near.hp==near.max and far.hp==far.max)
  g.toggle_target()
  g.toggle_target(true)
  assert(is_same(g.focus_enemy,far))
  g._unhandled_input(event)
  assert(far.hp==0 and near.hp==near.max)
  g._unhandled_input(event)
  assert(near.hp==near.max)
 print("PASS O con y sin objetivo en dos zonas")
 quit()

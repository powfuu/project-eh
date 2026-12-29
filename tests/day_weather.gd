extends SceneTree

const GameScript = preload("res://scripts/game.gd")
const StageScript = preload("res://scripts/stage.gd")

func _init() -> void:
 var game: GameScript = GameScript.new()
 var stage: StageScript = StageScript.new()
 stage.game = game
 assert(stage.seconds_to_phase(4) == 28 * 60)
 game.elapsed = (720.0 - game.DAY_START) * game.SECONDS_PER_WORLD_MINUTE
 stage.update_sun(0.0)
 stage.advance_weather(0.0)
 var noon: Color = stage.daylight
 game.elapsed += 180.0 * game.SECONDS_PER_WORLD_MINUTE
 stage.update_sun(0.25)
 stage.advance_weather(0.25)
 stage.advance_weather(0.25)
 var early: Color = stage.daylight
 assert(early.b < noon.b and early.b > 0.6)
 assert(stage.climate() == 2 and stage.weather_strength > 0.0 and stage.weather_strength < 1.0)
 stage.update_sun(6.0)
 stage.advance_weather(6.0)
 assert(stage.daylight.b < early.b and stage.daylight.r > stage.daylight.b)
 game.elapsed += 300.0 * game.SECONDS_PER_WORLD_MINUTE
 stage.advance_weather(0.5)
 assert(stage.climate() == 2 and stage.weather_strength < 1.0)
 stage.advance_weather(4.0)
 stage.advance_weather(4.0)
 stage.update_sun(6.0)
 assert(stage.climate() == 1 and stage.daylight.b > stage.daylight.r)
 for minute: int in range(1440):
  game.elapsed = (minute + game.DAY_LENGTH - game.DAY_START) * game.SECONDS_PER_WORLD_MINUTE
  stage.advance_weather(1.0)
  stage.update_sun(1.0)
  if game.phase_progress(game.day_phase()) > 0.05:
   assert(stage.climate() == [0,2,0,2,1][game.day_phase()])
 assert(stage.seconds_to_phase(0) == 602)
 game.elapsed = (game.DAY_LENGTH - game.DAY_START) * game.SECONDS_PER_WORLD_MINUTE
 assert(stage.seconds_to_phase(0) == 600)
 game.weather = 4
 for phase:int in game.PHASE_STARTS.size():
  game.elapsed = (game.DAY_LENGTH - game.DAY_START) * game.SECONDS_PER_WORLD_MINUTE + game.PHASE_STARTS[phase] * game.SECONDS_PER_WORLD_MINUTE - 0.25
  assert(stage.seconds_to_phase(phase) == 1)
  game.elapsed += 0.25
  assert(game.day_phase() == phase)
  assert(stage.seconds_to_phase((phase + 1) % game.PHASE_STARTS.size()) == [360,480,360,600,1080][phase])
 stage.advance_weather(5.0)
 stage.advance_weather(5.0)
 game.day_offset = 361.0
 stage.advance_weather(5.0)
 assert(stage.climate() == 4 and stage.weather_strength == 1.0)
 var before: float = game.day_minutes()
 game.open_wheel()
 game.choose(5)
 assert(game.panel == "day_phase" and game.focus == game.day_phase())
 game.close_pause_panel()
 assert(game.panel == "wheel" and game.focus == 5 and game.day_minutes() == before)
 for i: int in range(game.PHASE_HOURS.size()):
  game.open_wheel()
  game.choose(5)
  game.choose(i)
  assert(game.panel.is_empty() and game.day_minutes() == game.PHASE_HOURS[i] * 60.0)
  assert(game.weather == 4)
 var previous:float=game.day_minutes()
 game._apply_dev_environment({"pause_time":true,"time":"23:59","pause_weather":true,"weather":"0"})
 assert(game.day_minutes()==1439. and game._world_minutes()==previous)
 stage.advance_weather(10.)
 assert(stage.climate()==0 and game.weather==4)
 game._apply_dev_environment({"pause_weather":true,"weather":"1"})
 game.elapsed+=10.
 stage.advance_weather(10.)
 assert(game.day_minutes()==fposmod(previous+5.,game.DAY_LENGTH) and stage.climate()==1)
 game._apply_dev_environment({"pause_time":true,"time":"00:00"})
 stage.advance_weather(10.)
 assert(stage.climate()==4 and game.day_minutes()==0.)
 game._apply_dev_environment({"skip_intro":true,"skip_menu":true})
 assert(game.dev_weather==-1 and game.dev_minute==-1)
 # Los nodos de presentación se adoptan en _ready, que aquí no se ejecuta.
 free_fixture(stage)
 free_fixture(game)
 quit()

func free_fixture(node: Node) -> void:
 for property: Dictionary in node.get_property_list():
  if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.type == TYPE_OBJECT and property.name != "game":
   var child: Variant = node.get(property.name)
   if is_instance_valid(child) and child is Node and child != node and child.get_parent() == null:
    free_fixture(child)
 node.free()

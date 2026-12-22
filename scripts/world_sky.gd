extends Sprite2D

const CLOUDS := preload("res://art/mundo/tinta/Cielo.png")
const HOURS := [0., 4., 5.5, 8., 12., 15., 18., 20., 22., 24.]
# Cenit, horizonte, sombra y borde iluminado de las nubes.
const PALETTES := [
 [Color("101633"), Color("53567c"), Color("1b2143"), Color("798bc2")],
 [Color("24274d"), Color("967887"), Color("383451"), Color("bd91a0")],
 [Color("595981"), Color("f5b27e"), Color("564662"), Color("ffdbad")],
 [Color("44678d"), Color("f3d9b6"), Color("636782"), Color("fff0d6")],
 [Color("315b87"), Color("c3d7dc"), Color("626d8b"), Color("fff9e8")],
 [Color("515e82"), Color("f2bb8c"), Color("6b5568"), Color("ffe4bc")],
 [Color("463f68"), Color("f19a68"), Color("513951"), Color("ffba88")],
 [Color("202347"), Color("95617a"), Color("332b49"), Color("bc8194")],
 [Color("141b3e"), Color("565d89"), Color("202649"), Color("899fda")],
 [Color("101633"), Color("53567c"), Color("1b2143"), Color("798bc2")]
]
const CHANNELS := [&"zenith", &"horizon", &"cloud_shadow", &"cloud_rim"]
var galaxy: ShaderMaterial = ShaderMaterial.new()
var _colors: Array[Color] = [Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK]
var _last_time: float = -1.
var _orbit: float = 0.
@onready var _game: Node = get_parent().game

func build(noise: Texture2D) -> void:
 name = "WorldSky"
 show_behind_parent = true
 texture = CLOUDS
 galaxy.shader = preload("res://scripts/galaxy_sky.gdshader")
 galaxy.set_shader_parameter(&"air_noise", noise)
 material = galaxy
 centered = false
 scale = Vector2(1600., 900.) / CLOUDS.get_size()

func update_light(t: float, travel: float, _daylight: Color, dusk: float, mode: int, strength: float, flow: float, flash: float) -> void:
 var hour: float = _game.day_minutes() / 60.
 var factor: float = 1. if _last_time < 0. else 1. - exp(-1.6 * (t - _last_time))
 _last_time = t
 for i: int in range(1, HOURS.size()):
  if hour > HOURS[i]: continue
  var weight: float = smoothstep(HOURS[i-1], HOURS[i], hour)
  for channel: int in CHANNELS.size():
   var start: Color = PALETTES[i-1][channel]
   var target: Color = start.lerp(PALETTES[i][channel], weight)
   _colors[channel] = _colors[channel].lerp(target, factor)
   galaxy.set_shader_parameter(CHANNELS[channel], _colors[channel])
  break
 var angle: float = TAU * (hour - 6.) / 24.
 _orbit = angle if factor == 1. else lerp_angle(_orbit, angle, factor)
 galaxy.set_shader_parameter(&"orbit", Vector2(cos(_orbit), sin(_orbit)))
 galaxy.set_shader_parameter(&"parallax", .075 * tanh(travel / 2500.))
 galaxy.set_shader_parameter(&"sky_time", t)
 galaxy.set_shader_parameter(&"weather", mode)
 galaxy.set_shader_parameter(&"weather_strength", strength)
 galaxy.set_shader_parameter(&"airflow", flow)
 galaxy.set_shader_parameter(&"sheet_light", flash)
 galaxy.set_shader_parameter(&"twilight", dusk)

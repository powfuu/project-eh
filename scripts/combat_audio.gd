extends AudioStreamPlayer

const Game=preload("res://scripts/game.gd")
const Arm=preload("res://scripts/origin_weapon.gd")
const Stage=preload("res://scripts/stage.gd")
# Orden de Game.ARMS seguido del cetro, el báculo y la vara de Game.WEAPONS.
# Movimiento, contacto, guardia y resonancia del desvío.
const WEAPONS:=[
 [&"air",&"fist",&"air",.81],
 [&"axe",&"cleave",&"guard",.9],
 [&"great",&"greathit",&"great",.82],
 [&"knife",&"knifehit",&"knife",1.14],
 [&"blade",&"slash",&"steel",1.],
 [&"bow",&"arrow",&"draw",1.04],
 [&"arcane",&"rune",&"charge",1.08],
 [&"shield",&"shieldhit",&"block",.87],
 [&"gun",&"bullet",&"hammer",1.09],
 [&"katana",&"katanahit",&"katana",1.12],
 [&"abyss",&"void",&"void",.77],
 [&"blood",&"ichor",&"ichor",.94],
 [&"moon",&"moonhit",&"charge",1.06],
 [&"staff",&"staffhit",&"guard",.85],
 [&"bone",&"bonehit",&"equip",.96]]
enum { MOTION, CONTACT, GUARD, DEFLECT }
const HERO_ARM:=[Arm.AXE,Arm.GREAT,12,13,14]
const BEDS:=[&"refuge",&"fire",&"rain",&"gust"]
const LEVELS:={&"roll":-9.,&"jump":-15.,&"land":-11.,&"hurt":-3.,&"block":-5.,
 &"warn":-10.,&"evade":-5.,&"break":-10.,&"ash":-11.,&"soul":-14.,&"claw":-11.,&"maul":-10.,
 &"tick":-18.,&"page":-16.,&"potion":-12.,&"heal":-12.,&"level":-8.,&"equip":-14.,&"coin":-13.}

@onready var game:Game=get_parent() as Game
@onready var stage:Stage=game.get_node("Stage") as Stage
var samples:Dictionary[StringName,Array]={}
var previous:Dictionary[StringName,int]={}
var beds:Dictionary[StringName,AudioStreamPlayer]={}
var rng:=RandomNumberGenerator.new()
var mixer:AudioStreamPlaybackPolyphonic
var dip:=0.
var last_panel:=""
var cursor:=Vector4i.ZERO
var menu_delay:=0.
var storm_cycle:=-1
const PANT:=preload("res://audio/mfu_pant.res")
var pant_id:int=AudioStreamPlaybackPolyphonic.INVALID_ID

func _ready()->void:
 if DisplayServer.get_name()=="headless" and Engine.get_write_movie_path().is_empty():
  set_process(false)
  return
 start_audio()

func start_audio()->void:
 # list_directory también enumera los recursos remapeados en el PCK.
 for file:String in ResourceLoader.list_directory("res://audio/"):
  if file.get_extension()!="ogg": continue
  var clip:=load("res://audio/"+file) as AudioStreamOggVorbis
  var key:=file.get_basename()
  if key.right(1).is_valid_int(): key=key.left(-1)
  if not samples.has(key): samples[key]=[]
  samples[key].append(clip)
 var bank:=AudioStreamPolyphonic.new()
 bank.polyphony=24
 stream=bank
 playback_type=AudioServer.PLAYBACK_TYPE_STREAM
 volume_db=-4.5
 play()
 mixer=get_stream_playback() as AudioStreamPlaybackPolyphonic
 for key:StringName in BEDS:
  var layer:=AudioStreamPlayer.new()
  layer.stream=samples[key][0]
  layer.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
  layer.volume_db=-80.
  add_child(layer)
  beds[key]=layer
 set_process(true)

func _exit_tree()->void:
 stop()
 mixer=null
 for layer:AudioStreamPlayer in beds.values(): layer.stop()

func take(key:StringName)->AudioStreamOggVorbis:
 var options:Array=samples[key]
 var index:int=rng.randi_range(0,options.size()-1)
 if options.size()>1 and previous.get(key,-1)==index:
  index=(index+rng.randi_range(1,options.size()-1))%options.size()
 previous[key]=index
 return options[index]

func voice(key:StringName,db:float,pitch:float=1.)->void:
 if not mixer: return
 mixer.play_stream(take(key),0.,db+rng.randf_range(-.7,0.),pitch*rng.randf_range(.976,1.024))

func equipped()->int:
 var arm:int=game.combat_arm()
 return arm if arm>=0 else HERO_ARM[game.hero]

func motion(arm:int,ranged:bool)->StringName:
 if arm==Arm.PISTOL and not ranged: return &"offhand"
 return WEAPONS[arm][MOTION]

func contact(arm:int,ranged:bool)->StringName:
 if arm==Arm.PISTOL and not ranged: return &"offhandhit"
 return WEAPONS[arm][CONTACT]

func play_cue(cue:StringName,pitch:float)->void:
 if not mixer: return
 if game.is_mfu():
  match cue:
   &"step":
    voice(&"barestep",lerpf(-24.,-20.,game.run_blend),pitch)
    return
   &"jump":
    voice(&"barejump",-22.,pitch)
    return
   &"land":
    voice(&"bareland",-17.,pitch)
    return
   &"roll":
    voice(&"bareroll",-19.,pitch)
    return
 var arm:int=equipped()
 var resonance:float=WEAPONS[arm][DEFLECT]
 match cue:
  &"swing":
   voice(motion(arm,false),-8.5 if game.strong else -10.,pitch)
  &"prepare":
   var pull:StringName=&"draw" if arm==Arm.BOW else (&"hammer" if arm==Arm.PISTOL else &"charge")
   voice(pull,-15.,clampf(pitch,.61,1.26)*resonance)
  &"shot":
   voice(motion(arm,true),-3. if arm==Arm.BOW else -4.5,pitch)
  &"hit",&"heavy",&"crush",&"echo":
   var ranged:bool=game.duel.ranged
   var key:StringName=contact(arm,ranged)
   var power:bool=cue!=&"hit"
   var echo:bool=cue==&"echo"
   var db:float=-3. if power else -4.5
   var speed:float=pitch*(1.16 if echo else (.9 if power else 1.))
   # El daño a distancia es instantáneo. Separar el ataque de cuerda y el
   # del blanco unos milisegundos sin retrasar la simulación ni el destello.
   if ranged and not echo:
    var distance:float=absf(game.duel.endpoint.x-game.x)
    var delay:float=.026 if arm==Arm.PISTOL else clampf(.019*distance,.038,.079)
    get_tree().create_timer(delay).timeout.connect(voice.bind(key,db-2.,speed))
   else: voice(key,db,speed)
   if cue==&"crush":
    voice(&"critical",-7.5)
    dip=.7
   elif power and not echo and not ranged: voice(&"fist",-13.,.74)
   if game.duel.on_beat or echo: voice(&"beat",-15.,pitch*resonance)
  &"equip_weapon":
   var key:StringName=&"steel" if arm in [Arm.AXE,Arm.GREAT,Arm.DAGGER,Arm.SWORD,Arm.KATANA] else WEAPONS[arm][GUARD]
   voice(key,-12.,pitch*resonance)
  &"guard": voice(WEAPONS[arm][GUARD],-14.,resonance)
  &"parry",&"perfect":
   var perfect:bool=cue==&"perfect"
   voice(cue,0. if perfect else -2.,resonance)
   if arm in [Arm.FISTS,Arm.SHIELD,Arm.BOW,Arm.BOOK,Arm.DARK,Arm.BLOOD]:
    voice(WEAPONS[arm][CONTACT],-10.,.86)
   dip=1. if perfect else .65
  &"step": voice(&"step",lerpf(-20.,-15.,game.run_blend),pitch)
  &"bite":
   voice(&"air",-16.,pitch*1.35)
   voice(&"bonehit",-10.,pitch*1.48)
  &"enemy_blade": voice(&"blade",-10.,pitch*.88)
  &"enemy_magic": voice(&"arcane",-11.,pitch*.79)
  _: voice(cue,LEVELS[cue],pitch)

func menu(dt:float)->void:
 menu_delay=maxf(0.,menu_delay-dt)
 var panel:String=game.panel
 var next:=Vector4i(game.focus,game.slot,game.bag_page,game.stat_cursor)
 if panel=="creator": next=Vector4i(game.page,game.row,0,0)
 elif panel=="bestiary": next=Vector4i(game.folio,0,0,0)
 if panel!=last_panel:
  voice(&"page",-16.,.8 if panel.is_empty() else 1.)
  menu_delay=.09
 elif not panel.is_empty() and next!=cursor and menu_delay<=0.:
  voice(&"tick",-18.)
  menu_delay=.057
 last_panel=panel
 cursor=next

func blend(key:StringName,level:float,dt:float)->void:
 var layer:AudioStreamPlayer=beds[key]
 var volume:float=lerpf(layer.volume_linear,level,1.-exp(-dt*(18. if dip>.4 else 3.)))
 if volume<.0002 and level==0.:
  if layer.playing: layer.stop()
  return
 layer.volume_linear=volume
 if not layer.playing: layer.play()

func update_pant()->void:
 if game.mfu_wounded() and game.world_running():
  if pant_id==AudioStreamPlaybackPolyphonic.INVALID_ID:
   pant_id=mixer.play_stream(PANT,fposmod(stage.clock,4.),-7.)
 elif pant_id!=AudioStreamPlaybackPolyphonic.INVALID_ID:
  mixer.stop_stream(pant_id)
  pant_id=AudioStreamPlaybackPolyphonic.INVALID_ID

func _process(dt:float)->void:
 update_pant()
 menu(dt)
 dip=maxf(0.,dip-dt*2.35)
 var gain:float=(1.-dip*.85)*(1. if game.world_running() or game.seated else .53)
 var weather:int=0 if game.panel=="bestiary" else stage.climate()
 var strength:float=stage.weather_strength
 var fire:float=1.-smoothstep(.85,5.1,absf(game.x-stage.fire_x))
 var wind:float=[0.,.031,.034,.108,.018,.026,.057,.014][weather]
 var ambient:=.074 if not game.tile or Game.Realm.Atlas.inn(game.tile) else .042 if game.tile>=Game.Realm.Atlas.FIRST_VAULT else .012
 blend(&"refuge",gain*ambient,dt)
 blend(&"fire",gain*.16*fire,dt)
 blend(&"rain",gain*.144*strength if weather==1 else 0.,dt)
 var gust:float=stage.atmosphere.gust(stage.clock)
 blend(&"gust",gain*wind*strength*(.54+.71*gust),dt)
 var cycle:=stage.atmosphere.thunder_cycle(stage.clock)
 if cycle!=storm_cycle and weather==1 and strength>.42: voice(&"thunder",-19.,rng.randf_range(.8,1.09))
 storm_cycle=cycle

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Audio=preload("res://scripts/combat_audio.gd")
const Arm=preload("res://scripts/origin_weapon.gd")

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var game:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.test_mode=true
 var music: AudioStreamPlayer = game.get_node("RefugeMusic")
 var track: AudioStreamWAV = music.stream as AudioStreamWAV
 assert(music.playing and track.loop_mode==AudioStreamWAV.LOOP_FORWARD)
 assert(track.loop_end==roundi(track.get_length()*track.mix_rate))
 assert(AudioServer.is_bus_mute(0))
 var sound:Audio=game.get_node("CombatAudio")
 if not sound.mixer: sound.start_audio()
 var count:=0
 for key:StringName in sound.samples:
  var clips:Array=sound.samples[key]
  for clip:AudioStreamOggVorbis in clips:
   assert(clip.get_length()>.1)
   assert(clip.loop==(key in Audio.BEDS))
   count+=1
  if clips.size()>1:
   var last:=sound.take(key)
   for i:int in range(10):
    var next:=sound.take(key)
    assert(next!=last)
    last=next
 for key:StringName in Audio.LEVELS: assert(sound.samples.has(key))
 var saved_female:bool=game.female
 var saved_hero:int=game.hero
 game.female=true
 var saved_panel:=game.panel
 var saved_life:=game.life
 game.hero=0
 game.panel=""
 game.life=floori(game.max_life*0.25)
 sound.update_pant()
 assert(sound.pant_id!=AudioStreamPlaybackPolyphonic.INVALID_ID)
 game.panel="pause"
 sound.update_pant()
 assert(sound.pant_id==AudioStreamPlaybackPolyphonic.INVALID_ID)
 game.panel=""
 game.life=1
 sound.update_pant()
 assert(sound.pant_id!=AudioStreamPlaybackPolyphonic.INVALID_ID)
 game.life=floori(game.max_life*0.25)+1
 sound.update_pant()
 assert(sound.pant_id==AudioStreamPlaybackPolyphonic.INVALID_ID)
 game.life=saved_life
 game.panel=saved_panel
 for hero_id:int in [0,1]:
  game.hero=hero_id
  for cue:StringName in [&"step",&"jump",&"land",&"roll"]:
   sound.previous.clear()
   game.combat_sound.emit(cue,1.)
   var expected:StringName=StringName("bare"+String(cue)) if hero_id==0 else cue
   assert(sound.previous.size()==1 and sound.previous.has(expected))
 game.hero=saved_hero
 game.female=saved_female
 var motions:Array[StringName]=[]
 var contacts:Array[StringName]=[]
 for arm:int in range(Audio.WEAPONS.size()):
  var motion:=sound.motion(arm,true)
  var contact:=sound.contact(arm,true)
  assert(sound.samples.has(motion) and sound.samples.has(contact))
  assert(sound.samples.has(Audio.WEAPONS[arm][Audio.GUARD]))
  assert(motion not in motions and contact not in contacts)
  motions.append(motion)
  contacts.append(contact)
 assert(sound.motion(Arm.PISTOL,false)==&"offhand")
 assert(sound.contact(Arm.PISTOL,false)==&"offhandhit")
 for hero:int in range(Game.WEAPONS.size()):
  game.hero=hero
  game.profile={}
  assert(sound.equipped()==Audio.HERO_ARM[hero])
 game.hero=0
 game.profile={"label":"Prueba","look":Game.BASE_LOOK.duplicate()}
 game.profile.look[Game.INITIAL_WEAPON_INDEX]=Arm.BOW
 game.spawn()
 game.x=-13.
 game.realm.update_window(game)
 game.side=1
 game.foes.clear()
 game.add_minion(7,0,-10.6)
 game.foes[0].arrival=0.
 game.foes[0].cool=5.
 sound.previous.clear()
 game.attack(false)
 assert(sound.previous.has(&"draw"))
 for i:int in range(28): game._physics_process(1./120.)
 assert(sound.previous.has(&"bow") and not sound.previous.has(&"arrow"))
 await create_timer(.12).timeout
 assert(sound.previous.has(&"arrow") and not sound.previous.has(&"slash"))
 game.combat_sound.emit(&"perfect",1.)
 assert(sound.dip==1. and sound.previous.has(&"perfect"))
 game.queue_free()
 await create_timer(.25).timeout
 print("PASS Audio, %d muestras, %d armas y desvío perfecto"%[count,motions.size()])
 quit()

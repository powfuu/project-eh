extends AudioStreamPlayer

# Síntesis mono al entrar en la escena. El contacto sólo dispara un clip en caché.
const RATE:=24000
const LENGTH:={&"swing":.23,&"shot":.31,&"hit":.25,&"heavy":.39,&"crush":.58,&"hurt":.35,
 &"guard":.18,&"warn":.17,&"break":.51,&"parry":.61,&"perfect":.93}
var clips:Dictionary[StringName,AudioStreamWAV]={}
var mixer:AudioStreamPlaybackPolyphonic
var tail:float=0.

func _ready()->void:
 set_process(false)
 if DisplayServer.get_name()=="headless": return
 for cue:StringName in LENGTH: clips[cue]=synthesize(cue)
 var bank:=AudioStreamPolyphonic.new()
 bank.polyphony=8
 stream=bank
 volume_db=-6.

func play_cue(cue:StringName,pitch:float)->void:
 if not clips.has(cue): return
 if not mixer:
  play()
  mixer=get_stream_playback() as AudioStreamPlaybackPolyphonic
  set_process(true)
 mixer.play_stream(clips[cue],0.,0.,pitch)
 tail=maxf(tail,LENGTH[cue]/pitch+.05)

func _process(dt:float)->void:
 tail-=dt
 if tail<=0.: release_audio()

func release_audio()->void:
 if mixer: mixer.stop()
 mixer=null
 stop()
 set_process(false)

func _exit_tree()->void:
 release_audio()

static func ring(t:float,hz:float,decay:float)->float:
 return sin(TAU*hz*t)*exp(-t*decay)

static func synthesize(cue:StringName)->AudioStreamWAV:
 var rng:=RandomNumberGenerator.new()
 rng.seed=2381
 var data:=PackedByteArray()
 var length:float=LENGTH[cue]
 var frames:int=ceili(length*RATE)
 data.resize(frames*2)
 var bass:float=0.
 var body:float=0.
 var heavy:bool=cue==&"heavy" or cue==&"crush"
 for i:int in range(frames):
  var t:float=float(i)/RATE
  var q:float=t/length
  var noise:float=rng.randf_range(-1.,1.)
  bass=lerpf(bass,noise,.046)
  body=lerpf(body,noise,.26)
  var hiss:float=noise-body
  var sample:float=0.
  match cue:
   &"shot":
    sample=.7*hiss*exp(-49.*t)+.38*ring(t,369.,28.)+.25*ring(t,741.,22.)
    sample+=.15*sin(TAU*t*(2150.-3350.*t))*exp(-17.*t)
   &"swing":
    var sweep:float=exp(-55.*(q-.35)**2)
    sample=(bass*.85+body*.42+hiss*.08)*sweep+.07*sin(TAU*t*(930.-1800.*t))*sweep
   &"guard",&"warn":
    var pitch:float=1280. if cue==&"warn" else 760.
    sample=.24*ring(t,pitch,24.)+.13*ring(t,pitch*2.39,29.)+hiss*.22*exp(-65.*t)
   &"parry",&"perfect":
    sample=(hiss*.74+body)*exp(-62.*t)+.44*ring(t,157.,36.)
    sample+=.33*ring(t,1174.,7.)+.24*ring(t,2761.,12.)+.12*ring(t,4122.,23.)
    if cue==&"perfect":
     var echo:float=maxf(0.,t-.047)
     sample+=.19*ring(echo,1760.,4.8)+.11*ring(echo,2349.,5.6)+.19*ring(t,98.,10.)
   &"break":
    sample=.58*body*exp(-16.*t)+.32*ring(t,318.,10.)
    for j:int in range(5):
     var shard:float=maxf(0.,t-.013*j*j)
     sample+=.21*ring(shard,2712.-321.*j,26.)
   _:
    var base:float=58. if heavy else 93.
    sample=.74*sin(TAU*(base*t+3.1*(1.-exp(-41.*t))))*exp(-t*(16. if heavy else 26.))
    sample+=1.36*body*exp(-t*34.)+hiss*.42*exp(-t*92.)
    if cue!=&"hurt": sample+=.24*ring(t,650.,38.)+.13*ring(t,1663.,36.)
    if cue==&"crush": sample+=.39*ring(t,46.,9.)+.16*ring(t,932.,9.)
  var fade:float=smoothstep(0.,.0009,t)*(1.-smoothstep(.72,1.,q))
  data.encode_s16(i*2,roundi(tanh(sample*1.35)*fade*31800.))
 var sound:=AudioStreamWAV.new()
 sound.format=AudioStreamWAV.FORMAT_16_BITS
 sound.mix_rate=RATE
 sound.data=data
 return sound

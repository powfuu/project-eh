extends RefCounted

# Sample at render time. Retarget from the current pose, even between frames.
class Slide:
 var origin:Rect2
 var target:Rect2
 var start:float
 var duration:float

 func sample(now:float)->Rect2:
  var left:float=clampf(1.-(now-start)/duration,0.,1.)
  var t:=left*left*left
  return Rect2(target.position.lerp(origin.position,t),target.size.lerp(origin.size,t))

var instant:bool=false
var time:float=0.
var slides:Dictionary[Variant,Slide]={}
var values:Dictionary={}
var starts:Dictionary={}
var press_time:float=-1.
var pointer:=Vector2.INF
var action:StringName=&""

func reset()->void:
 slides.clear()
 values.clear()
 starts.clear()
 press_time=-1.

func slide(key:Variant,target:Rect2,duration:float=.18,from_empty:bool=false)->Rect2:
 var track:Slide=slides.get(key)
 if track==null:
  if from_empty and target==Rect2(): return target
  track=Slide.new()
  track.origin=Rect2() if from_empty else target
  track.target=target
  track.start=time
  track.duration=duration
  slides[key]=track
 elif track.target!=target:
  track.origin=track.sample(time)
  track.target=target
  track.start=time
  track.duration=duration
 var result:=track.sample(time)
 if from_empty and target==Rect2() and time-track.start>=duration: slides.erase(key)
 return result

func weight(key:Variant,active:bool)->float:
 if instant: return float(active)
 return slide(key,Rect2(float(active),0,0,0),.14 if active else .22,true).position.x

func age(key:Variant,value:Variant)->float:
 if not values.has(key) or values[key]!=value:
  values[key]=value
  starts[key]=time
 return time-starts[key]

func reveal(key:Variant,value:Variant,seconds:float=.22)->float:
 if instant: return 1.0
 var t:=clampf(age(key,value)/seconds,0.,1.)
 return 1.-pow(1.-t,3)

func press(at:Vector2,binding:StringName)->void:
 pointer=at
 action=binding
 press_time=time

func pulse(rect:Rect2,binding:StringName=&"")->float:
 if time-press_time>=.24: return 0.
 if not rect.has_point(pointer) and (binding==&"" or binding!=action): return 0.
 return 1.-smoothstep(.025,.24,time-press_time)

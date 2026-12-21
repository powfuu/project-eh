extends SceneTree

const Motion=preload("res://scripts/ui_motion.gd")

func _init()->void:
 var a:=Rect2(87,192,90,90)
 var b:=Rect2(193,192,90,90)
 for hz:int in [30,60,120]:
  var ui:=Motion.new()
  assert(ui.slide(&"focus",a)==a)
  assert(ui.slide(&"focus",b)==a)
  for frame:int in range(1,hz/10+1):
   ui.time=float(frame)/hz
   ui.slide(&"focus",b)
  var mid:=ui.slide(&"focus",b)
  assert(mid.position.x>a.position.x and mid.position.x<b.position.x)
  assert(ui.slide(&"focus",a)==mid)
  ui.time+=.21
  assert(ui.slide(&"focus",a)==a)
  ui.press(a.get_center(),&"")
  assert(ui.pulse(a)==1. and ui.pulse(b)==0.)
  ui.press(Vector2.INF,&"confirm")
  assert(ui.pulse(a,&"confirm")==1. and ui.pulse(a,&"filter_prev")==0.)
  assert(ui.weight(a,true)==0.)
  ui.time+=.25
  assert(ui.pulse(a,&"confirm")==0. and ui.weight(a,false)==1.)
  ui.time+=.25
  assert(ui.weight(a,false)==0. and not ui.slides.has(a))
  ui.reset()
  assert(ui.slides.is_empty() and ui.slide(&"focus",b)==b)
 print("PASS UI, movimiento continuo, cambio de dirección, pulsación y foco a 30, 60 y 120 Hz")
 quit()

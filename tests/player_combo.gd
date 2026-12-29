extends SceneTree

const Game=preload("res://scripts/game.gd")

class Arena extends Game:
 func _ready()->void:
  test_mode=true
  set_physics_process(false)

var g:Arena
var failures:int=0

func _initialize()->void:
 call_deferred("run")

func check(ok:bool,what:String)->void:
 if not ok:
  failures+=1
  push_error(what)

func reset(face:int)->void:
 g.spawn()
 g.foes.clear()
 g.x=-13.
 g.side=face
 g.life=g.max_life

func run()->void:
 g=Arena.new()
 var stage:=Node.new()
 stage.name="Stage"
 g.add_child(stage)
 root.add_child(g)
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for face:int in [-1,1]:
   for i:int in range(3):
    reset(face)
    g.combo=i
    g.timers.chain=.5
    g.attack(false)
    var t:Vector3=Game.Combo.TIMES[i]
    var start:float=g.x
    var tag:String="%d Hz, lado %d, golpe %d"%[hz,face,i+1]
    g.perform_action(&"jump")
    check(not g.jump_pending and g.swing.is_attacking,"Bloqueo "+tag)
    var tick:int=0
    while tick*dt<Game.Combo.cancel_at(i)-.000001:
     tick+=1
     g._physics_process(dt)
     var age:float=tick*dt+.000001
     check(g.cut_active()==(age>=t.x and age<t.x+t.y),"Contacto "+tag+" paso "+str(tick))
     check(g.swing.can_cancel==(age>=Game.Combo.cancel_at(i)),"Cancelación "+tag)
    check((g.x-start)*face>0.,"Paso "+tag)
    g.dodge_roll()
    check(g.remaining("dash")>0. and g.swing.shape.disabled,"Rodar "+tag)
   reset(face)
   g.attack(false)
   for i:int in range(2):
    var earliest:int=ceili((.39 if i==0 else .43)*hz)
    var contact:int=ceili((.16 if i==0 else .20)*hz)
    for tick:int in range(earliest):
     g.request_attack(false)
     g._physics_process(dt)
     if tick+1<=contact: check(g.cut_active()==(tick+1==contact),"Inicio del corte %d a %d Hz"%[i+1,hz])
     if tick+1<earliest: check(g.combo==i+1,"Enlace anticipado a %d Hz"%hz)
    check(g.combo==i+2 and g.linked_phase>0.,"Enlace %d a %d Hz"%[i,hz])
   g.energy=g.effect(4)
   var restart:int=ceili(.66*hz)
   for tick:int in range(restart):
    g.request_attack(false)
    g._physics_process(dt)
    if tick+1<restart: check(g.combo==3,"Reinicio anticipado a %d Hz"%hz)
   check(g.combo==1 and g.swing.is_attacking,"Reinicio tras el remate a %d Hz"%hz)
   reset(face)
   g.add_minion(7,0,g.x+face*1.5)
   var victim:Dictionary=g.foes[0]
   victim.arrival=0.
   victim.stun=1.
   g.add_minion(7,0,g.x-face*3.)
   var other:Dictionary=g.foes[1]
   other.arrival=0.
   other.stun=1.
   g.attack(false)
   for tick:int in range(ceili(Game.Combo.TIMES[0].x*hz)): g._physics_process(dt)
   check(g.hits==1 and g.remaining("freeze")==0. and g.step_velocity*face<0.,"Rebote %d Hz"%hz)
   var other_time:float=other.stun
   var target_time:float=victim.stun
   g._physics_process(dt)
   check(is_equal_approx(other_time-other.stun,dt) and target_time-victim.stun<dt,"Pausa local %d Hz"%hz)
   for tick:int in range(hz): g._physics_process(dt)
   check(g.hits==1 and g.swing.shape.disabled,"Daño único %d Hz"%hz)
 g.free()
 print("Combo, contacto y cancelaciones · %d fallos"%failures)
 quit(int(failures>0))

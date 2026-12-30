extends SceneTree

const Sheets = preload("res://scripts/mfu_katana_sheets.gd")
const Game = Sheets.Game

class Arena extends Game:
 func _ready()->void:
  test_mode=true
  set_physics_process(false)

var failures:int=0

func _initialize()->void:
 run.call_deferred()

func check(ok:bool,label:String)->void:
 if not ok:
  failures+=1
  push_error(label)

func run()->void:
 var g:=Arena.new()
 var stage:=Node.new()
 stage.name="Stage"
 g.add_child(stage)
 root.add_child(g)
 g.select_starting_hero()
 g.profile={"look":g.night_look.duplicate(),"mfu_base":g.night_look.duplicate()}
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=Game.KATANA_ARM
 g.auto_move=0
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for side:int in [-1,1]:
   g.spawn()
   g.foes.clear()
   g.side=side
   g.axe_out=true
   var serial:int=g.serial
   g.request_attack(false)
   for step:int in 3:
    var ticks:int=ceili(Game.KATANA_LINK[step]*hz)
    for tick:int in ticks:
     if tick==ceili(.14*hz):
      g.request_attack(false)
      g.request_attack(true)
     g._physics_process(dt)
     if tick+1<ticks: check(g.serial==serial+step+1,"Enlace anticipado")
    check(g.serial==serial+step+2 and not g.strong and g.linked_phase>0.,"Enlace %d a %d Hz"%[step,hz])
   check(g.katana_fourth and g.remaining("chain")==0.,"Cuarto golpe")
   var active:bool=false
   for tick:int in hz:
    g._physics_process(dt)
    if g.cut_active():
     active=true
     check(Sheets.attack_frame(g,Sheets.COMBO_4,g.weapon_phase()) in Sheets.COMBO_4.get_meta("impact"),"Contacto del cuarto corte")
   check(active,"Ventana activa del cuarto corte")
   check(g.serial==serial+4 and g.remaining("attack")==0.,"Sin repetición automática")
   g.spawn()
   g.foes.clear()
   g.side=side
   g.request_attack(true)
   check(g.strong and is_equal_approx(g.duel.duration,.60),"Fuerte inmediato")
   var previous:int=-1
   for tick:int in ceili(.60*hz):
    var frame:int=Sheets.attack_frame(g,Sheets.HEAVY_SLASH,g.weapon_phase())
    check(frame>=previous,"La carga retrocede")
    previous=frame
    if tick==ceili(.50*hz): g.request_attack(false)
    g._physics_process(dt)
   for tick:int in ceili(.1*hz): g._physics_process(dt)
   check(not g.strong and g.combo==1 and g.remaining("attack")>0.,"Salida del fuerte")
   for heavy:bool in [false,true]:
    g.spawn()
    g.foes.clear()
    g.x=-13.
    g.side=side
    g.axe_out=true
    g.add_minion(7,0,g.x+side*1.72)
    var foe:Dictionary=g.foes[0]
    foe.arrival=0.
    foe.stun=5.
    foe.hp=500
    foe.max=500
    var damage_events:int=0
    g.request_attack(heavy)
    for tick:int in hz*2:
     if not heavy and g.combo_attack() and not g.katana_fourth and g.phase()>.4:
      g.request_attack(false)
     var hp:int=foe.hp
     g._physics_process(dt)
     if foe.hp<hp:
      damage_events+=1
      var pause:float=.05 if heavy or damage_events==4 else .025
      check(is_equal_approx(g.remaining("cut_hold"),pause),"Pausa de impacto de katana")
      check(is_equal_approx(foe.hit_hold,pause),"Pausa compartida con el rival")
      var sheet:Texture2D=Sheets.attack_sheet(g)
      check(Sheets.attack_frame(g,sheet,g.weapon_phase()) in sheet.get_meta("impact"),"Daño fuera del contacto")
    check(damage_events==(1 if heavy else 4),"Impactos %d a %d Hz, lado %d"%[damage_events,hz,side])
 g.free()
 quit(int(failures>0))

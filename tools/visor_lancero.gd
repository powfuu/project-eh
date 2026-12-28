extends SceneTree
## Visor del Lancero de ronda: el juego normal, con el Lancero en el patio repitiendo su
## repertorio en bucle (mismos golpes que tests/lancer.gd). No es una prueba: no termina solo.
## Ejecutar con ventana: godot --path . --script res://tools/visor_lancero.gd
## Espacio: golpe siguiente ya · P: pausa el bucle · Esc: salir.

const Game=preload("res://scripts/game.gd")
const T=Game.Tactics
const ID:=T.LANCER
const PAUSE:=1.4 # segundos de guardia entre golpes, para ver el reposo y la vigilancia

var game:Game
var kit:Array=[]
var next:=0
var wait:=PAUSE
var hold:=false

func _initialize()->void:
 call_deferred("start")

func start()->void:
 game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode=true # el visor nunca guarda: tu partida queda intacta
 kit=[T.PRIMARY[ID],T.SECONDARY[ID]]+T.EXTRA[ID]
 summon()
 print("Visor del Lancero: ",kit.size()," golpes en bucle. Espacio = siguiente, P = pausa, Esc = salir.")

## Lleva al protagonista al patio de práctica y pone al Lancero de rival, como la tecla T.
func summon()->void:
 if game.foes.is_empty(): game.add_creature(ID,0,Game.PRACTICE_WEST)
 game.set_rival(ID)
 game.x=Game.PRACTICE_EAST-1.0 # dentro del patio: el combate está activo
 var e:Dictionary=game.foes[0]
 e.arrival=0.
 e.x=game.x-2.2

func foe()->Dictionary:
 if game.foes.is_empty(): summon()
 return game.foes[0]

func strike()->void:
 var e:=foe()
 var move:int=kit[next%kit.size()]
 next+=1
 # A su alcance real, como en la prueba, para que el golpe se vea completo.
 var side:int=1 if game.x>e.x else -1
 e.side=side
 e.read.side=side
 e.x=game.x-side*(T.reach(move,ID)-.21)
 T.begin(e,ID,move,game.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 print("Golpe ",next," de ",kit.size(),": ",T.Move.keys()[move])
 wait=PAUSE

func _process(delta:float)->bool:
 if game==null: return false
 if Input.is_key_pressed(KEY_ESCAPE): return true
 game.timers.inv=5. # el protagonista no recibe daño mientras miras
 var e:=foe()
 e.hp=e.max # ni el Lancero muere si le pegas
 if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE) and wait<PAUSE-.3:
  strike()
  return false
 if Input.is_key_pressed(KEY_P) and wait<PAUSE-.3:
  hold=not hold
  wait=PAUSE
  print("Bucle ","en pausa" if hold else "en marcha")
 if e.clock<=0.:
  wait-=delta
  if wait<=0. and not hold: strike()
 return false

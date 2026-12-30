extends SceneTree

## Combate libre en el patio con vida, energía y resistencia normales.
## Tras las fichas del catálogo vienen los guardianes de las bóvedas.
## practice_next y practice_form recorren la lista. practice_kill repite
## el duelo desde el lado contrario. target_next muestra el contacto.
## Este visor nunca guarda progreso.
const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const T=Game.Tactics
const Lands=preload("res://scripts/territories.gd")
const BossDisplay=preload("res://scripts/boss_display.gd")
const SCENE=preload("res://scenes/EchoesOfDawn.tscn")

class Practice extends Node2D:
 var game:Game
 var stage:Stage
 var roster:Array[int]=[]
 var first_warden:int
 var opponent:Dictionary={}
 var index:int=0
 var facing:int=1
 var show_contact:bool=false
 var step:float=0.

 func _ready()->void:
  process_physics_priority=-1
  stage=game.pause_stage
  for rank:String in Game.RANKS+[Game.BOSS_RANK]:
   for id:int in Game.CREATURES.size():
    if Game.rank_for(id)==rank: roster.append(id)
  first_warden=roster.size()
  for room:Array in Lands.VAULTS: roster.append(room[4])

 func restart()->void:
  game.practice_id=roster[index]
  game.spawn()
  place_opponent()

 func place_opponent()->void:
  const CENTER:float=(Game.Atlas.WEST_EDGE+Game.PRACTICE_EXIT)*.5
  # Cada reinicio es un duelo independiente, sin arrastrar la barra anterior.
  if not stage.boss_display.target.is_empty(): stage.boss_display=BossDisplay.new()
  game.realm.hero_entry=game.realm.soul_clock-game.realm.FORM_SECONDS
  game.x=CENTER+2.35*facing
  game.side=-facing
  game.realm.update_window(game)
  var e:Dictionary=game.foes[0]
  opponent=e
  var label:String=tr(Game.CREATURES[game.practice_id][0])
  var rank:String=Game.rank_for(game.practice_id)
  if index>=first_warden:
   # Misma reserva que Realm.pack, sin registrar una victoria de campaña.
   e.warden=true
   e.max=roundi(e.max*1.65)
   e.hp=e.max
   e.lag=float(e.max)
   rank=Game.BOSS_RANK
   label+="  ·  "+tr(Lands.VAULTS[index-first_warden][0])
  e.x=CENTER-2.35*facing
  e.base=e.x
  e.side=facing
  e.read.side=facing
  e.arrival=0.
  game.cam=Vector2(CENTER,game.camera_height())
  game.lock_offset=(e.x-game.x)*.42
  game.toggle_target()
  game.notify("%s  ·  %s"%[label,rank])

 func _physics_process(dt:float)->void:
  if game.tile==0 and not game.foes.is_empty() and not is_same(game.foes[0],opponent) and game.practice_id==roster[index]:
   place_opponent()
  game.auto_move=int(Input.is_action_pressed(&"move_right"))-int(Input.is_action_pressed(&"move_left"))
  if show_contact:
   step=dt
   queue_redraw()

 func _unhandled_input(event:InputEvent)->void:
  if not game.panel.is_empty(): return
  if event.is_action_pressed(&"target_next"):
   get_viewport().set_input_as_handled()
   show_contact=not show_contact
   queue_redraw()
   return
  if event.is_action_pressed(&"practice_next"): index=(index+1)%roster.size()
  elif event.is_action_pressed(&"practice_form"): index=posmod(index-1,roster.size())
  elif event.is_action_pressed(&"practice_kill"): facing=-facing
  else: return
  get_viewport().set_input_as_handled()
  restart()

 # El patio tiene un único suelo. Muestrear la misma consulta de daño cada
 # dos centímetros conserva los huecos entre columnas y debajo de las garras.
 func covers(e:Dictionary,id:int,x:float,z:float,t:float)->bool:
  if id==T.HOMUNCULUS and not T.can_deflect(id,e.move):
   return T.hunt_zone(e.move,(x-e.x)*e.side,z,t,t-step/e.active)
  if T.projectile(e.move): return T.shot_contact(e,t,x,x,z,step)>=0.
  return T.in_arc(e,x,z,t)

 func band(e:Dictionary,id:int,t:float,low:float,high:float,ink:Color)->void:
  const SAMPLE:float=.02
  var origin:float=Game.Atlas.WEST_EDGE
  var count:int=ceili((Game.PRACTICE_EXIT-origin)/SAMPLE)
  var start:int=-1
  for i:int in range(count+1):
   var x:float=origin+i*SAMPLE
   if i<count and covers(e,id,x+SAMPLE*.5,low+.00001,t):
    if start<0: start=i
   elif start>=0:
    var box:=Rect2(stage.pos(origin+start*SAMPLE,high),Vector2(x-origin-start*SAMPLE,high-low)*stage.u)
    draw_rect(box,Color(ink,.12))
    draw_rect(box,ink,false,2.)
    start=-1

 func _draw()->void:
  if not show_contact or game.tile!=0 or not game.panel.is_empty() or game.foes.is_empty(): return
  var e:Dictionary=game.foes[0]
  if e.hp<=0 or e.arrival>0.: return
  var id:int=Game.creature_id(e)
  var direct:bool=T.direct_strike(id,e.move,e.get("warden",false))
  var warning:bool=e.clock<Game.CLAW_START
  if e.clock>0. and e.clock<=Game.CLAW_END and (direct or not warning) and (not e.spent or is_same(game.impact_source,e)):
   var active:float=(e.clock-Game.CLAW_START)/(Game.CLAW_END-Game.CLAW_START)
   if direct: active=maxf(0.,active-step/e.active)
   var z:float=T.strike_shape(id,e.move).y
   if id==T.ELDER_WOLF and e.move==T.Move.SIGIL: z=T.Magic.HEIGHT[e.spell]
   var ink:Color=Stage.GOLD if warning else Stage.BLOOD
   if id==T.HOMUNCULUS and e.move==T.Hunt.SCISSORS:
    band(e,id,active,0.,.19,ink)
    band(e,id,active,.19,z,ink)
   else: band(e,id,active,0.,z,ink)
  var anchor:Vector2=stage.pos(game.x,game.y)
  draw_circle(anchor,5.,Stage.IVORY)
  if game.remaining("attack")<=0. or game.duel.ranged: return
  # El arma del jugador mide hasta la superficie del cuerpo, no hasta el eje.
  var drop:float=game.duel.aerial_drop(game.strong) if game.duel.aerial else 0.
  var feet:float=game.height_above_foe(e)-e.lift
  var edge:float=e.x-Game.body_extent(e,game.side,feet-drop)*game.side
  var below:float=maxf(0.,feet-Game.creature_height(e)) if game.duel.aerial else 0.
  var reach:float=sqrt(maxf(0.,game.duel.reach**2-below**2))
  var ready:bool=game.cut_active()
  var tint:=Color(Stage.AQUA,1. if ready else .46)
  var end:Vector2=stage.pos(game.x+reach*game.side,game.y)
  draw_line(anchor,end,tint,4.)
  draw_line(end-Vector2(0,11),end+Vector2(0,11),tint,3.)
  var point:Vector2=stage.pos(edge,game.y)
  if ready and game.melee_connects(e): draw_circle(point,7.,tint)
  else: draw_circle(point,7.,tint,false,2.)

func _initialize()->void:
 call_deferred("start")

func start()->void:
 set_meta(&"new_game",true)
 var game:Game=SCENE.instantiate()
 root.add_child(game)
 game.test_mode=true
 var env:Timer=game.get_node_or_null("DevEnvironment")
 if env!=null: env.stop()
 game.dev_max_souls=false
 game.dev_infinite_roll=false
 game.dev_max_life=false
 game.dev_max_potions=false
 var practice:=Practice.new()
 practice.name="Practice"
 practice.game=game
 game.add_child(practice)
 practice.restart()

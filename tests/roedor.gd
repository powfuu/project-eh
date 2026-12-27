extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Game.Tactics
const ID=T.RODENT
const Move=T.Move

const RatSkin=preload("res://scripts/roedor_skin.gd")
var ribs:Array[int]=[]

# Comprobar la geometría visible desde la grupa hasta el hombro,
# incluyendo el borde inferior del vientre entre ambos pares de patas.
func check_body(skin:RatSkin)->void:
 if ribs.is_empty():
  for pt:Vector2 in [Vector2(720,240),Vector2(1300,240),Vector2(720,405),Vector2(1300,405),Vector2(1000,578),Vector2(1090,578)]:
   ribs.append(skin.pixels.find(pt))
   assert(ribs.back()>=0)
 for i:int in range(ribs.size()):
  var a:=ribs[i]
  for j:int in range(i+1,ribs.size()):
   var b:=ribs[j]
   var original:float=skin.pixels[a].distance_to(skin.pixels[b])
   var actual:float=skin.posed[a].distance_to(skin.posed[b])*RatSkin.SCALE
   assert(absf(original-actual)<.002,"Deformación entre %s y %s de %.4f px"%[skin.pixels[a],skin.pixels[b],actual-original])

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.get_node("RefugeMusic").stop()
 g.test_mode=true
 g.spawn()
 g.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=g.get_node("Stage")
 var m:=Motion.new()
 g.foes.clear()
 g.add_creature(ID,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 var highest:float=0.
 var lowest:float=-1.
 var planted:=0
 var previous:=Vector2.ZERO
 for i:int in range(390):
  var pace:float=0. if i<180 else (1.35 if i<280 else -1.35)
  e.x+=pace/60.
  Game.Gait.advance(e,ID,pace/60.,T.TEMPO[ID].x,Game.ENEMY_HEIGHT[0],1./60.)
  m.present(e,ID,i/60.)
  var skin:=stage.posed_rival(ID,m).roedor_skin
  check_body(skin)
  assert(skin.paws.size()==4 and skin.chin.y<0.)
  if i<180:
   highest=minf(highest,skin.eye.y)
   lowest=maxf(lowest,skin.eye.y)
   assert(absf(-skin.crown.y-Game.creature_height(e))<.055)
  var foot:Vector2=skin.paws[0]+Vector2.RIGHT*e.x
  if i>200 and i!=280 and absf(foot.y)<.00001 and absf(previous.y)<.00001:
   assert(absf(foot.x-previous.x)<.001)
   planted+=1
  previous=foot
 assert(lowest-highest>.015 and planted>28)
 print("PASS Reposo, escala y apoyo de la rata ",planted)
 for hz:int in [30,60,120,144]:
  check_turn(g,stage,hz)
  check_pursuit(g,hz)
  for move:int in T.BITE_SHAPE:
   for side:float in [-1.,1.]:
    for offset:float in [-.01,.01]:
     strike(g,stage,move,side,hz,offset)
  print("PASS Mordidas ",hz," Hz")
 g.queue_free()
 await process_frame
 await process_frame
 quit()

func check_pursuit(g:Game,hz:int)->void:
 var dt:=1./hz
 for target:float in [-17.48,-16.,-12.,-9.,-8.5,-8.01]:
  g.foes.clear()
  g.add_creature(ID,g.tile,-13.7)
  var e:Dictionary=g.foes[0]
  e.arrival=0.
  g.x=target
  g.life=g.max_life
  g.timers.clear()
  var limits:=Game.pursuit_bounds(e)
  # Dejar que la IA elija el ataque y haga todo el recorrido.
  for i:int in range(6*hz):
   g.elapsed+=dt
   g.update_enemy(e,dt)
   assert(e.x>=limits.x and e.x<=limits.y)
   assert(is_equal_approx(g.x,target))
   if g.life<g.max_life: break
   assert(e.clock<Game.CLAW_END,"Falló ante un blanco quieto en %.2f"%target)
  assert(g.life<g.max_life,"No se acercó al blanco en %.2f"%target)
 print("PASS Persecución autónoma en seis posiciones ",hz," Hz")

func check_turn(g:Game,stage:Stage,hz:int)->void:
 g.foes.clear()
 g.add_creature(ID,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 var m:=Motion.new()
 var dt:=1./hz
 var speed:float=T.TEMPO[ID].x
 var top:float=T.pursuit_speed(ID)
 for side:float in [1.,-1.,1.]:
  e.side=side
  var turning:bool=e.velocity*side<0.
  var peak:=0.
  var views:Array[int]=[]
  for i:int in range(hz):
   var before:float=e.velocity
   var dx:=Game.Gait.travel(e,ID,5.,speed,top,dt)
   assert(before*e.velocity>=0.)
   e.x+=dx
   Game.Gait.advance(e,ID,dx*side,speed,Game.ENEMY_HEIGHT[0],dt)
   m.present(e,ID,(i+1)*dt+(0. if not turning else (1. if side<0. else 2.)))
   var skin:=stage.posed_rival(ID,m).roedor_skin
   if m.pivot==0.: check_body(skin)
   peak=maxf(peak,m.pivot)
   var view:int=skin.views.find(skin.view)
   if views.is_empty() or views.back()!=view: views.append(view)
   if view==2: assert(absf(skin.posed[0].x)<.50)
   assert(skin.chin.y<0. and skin.eye.x>0.)
   if turning and i*dt>.26 and (i+1)*dt<.38: assert(m.pivot>0.)
   if i*dt>.405: assert(m.facing==side and m.pivot==0.)
  assert(not turning or peak>.9)
  if turning and hz>=60:
   assert(views==[-1,0,1,2,1,0,-1],"Secuencia de giro %s"%[views])
  elif turning: assert(2 in views)
  assert(is_equal_approx(e.velocity,side*top))
 print("PASS Frenada y giro en ambas direcciones ",hz," Hz")

func strike(g:Game,stage:Stage,move:int,side:float,hz:int,offset:float)->void:
 var dt:=1./hz
 g.foes.clear()
 g.impacts.clear()
 g.add_creature(ID,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 g.x=e.x+side*(T.reach(move,ID)+T.contact_margin(ID,move)+offset)
 g.life=g.max_life
 g.timers.clear()
 var m:=Motion.new()
 m.present(e,ID,0.)
 T.begin(e,ID,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 assert(T.can_deflect(ID,move))
 assert(not T.in_arc(e,e.x-.1*side,0.))
 assert(not T.in_arc(e,e.x+.8*side,T.BITE_SHAPE[move].y+.01))
 var contact:=false
 var widest:=0.
 var released:=false
 var peak:=0.
 var last:=PackedVector2Array()
 var last_x:float=e.x
 for i:int in range(1,3*hz):
  g.update_enemy(e,dt)
  m.present(e,ID,i*dt)
  var skin:=stage.posed_rival(ID,m).roedor_skin
  peak=maxf(peak,e.lift)
  if m.state==Motion.State.ATTACK:
   check_body(skin)
   # Separación firmada en el eje del hocico, independiente de la
   # inclinación del cráneo. Al cerrar, los incisivos se solapan.
   var gap:Vector2=(skin.lower_tooth-skin.tooth).rotated(-skin.skull.get_rotation())
   if m.bite_frame<23.:
    widest=maxf(widest,gap.y)
   elif m.bite_frame<=32.:
    assert(widest>.075,"Sin apertura antes de morder %d a %d Hz"%[move,hz])
    assert(gap.y<-.05 and absf(gap.x)<.035,"Incisivos separados %d en %.2f"%[move,m.bite_frame])
   elif gap.y>0.:
    released=true
   var supported:bool=e.lift>0.
   for j:int in range(4):
    if absf(skin.offsets[j].y)>.0001: continue
    supported=true
    if not last.is_empty() and absf(last[j].y)<.0001 and move!=Move.POUNCE:
     var slip:float=(e.x-last_x)*side+(skin.offsets[j].x-last[j].x)/skin.SCALE
     assert(absf(slip)<.001,"Patina %d pata %d en %.3f: %.3f"%[move,j,m.bite_frame,slip])
   assert(supported,"Sin apoyo %d %.3f"%[move,m.bite_frame])
   last=skin.offsets.duplicate()
   last_x=e.x
  if move==Move.POUNCE and e.lift>0.:
   assert(m.bite_frame>=12. and m.bite_frame<23.)
   if e.lift>.65: assert(skin.paws[0].y<0. and skin.paws[2].y<0.)
  if e.clock>0. and e.clock<Game.CLAW_START: assert(g.life==g.max_life)
  assert(skin.chin.y<=e.lift+.003,"Mandíbula bajo el suelo %d %.3f %.3f"%[move,m.frame,skin.chin.y])
  if e.spent and not contact:
   contact=true
   var margin:float=T.melee_limit(ID,move,0.)-skin.tooth.x
   assert(margin<.22 and margin>0.,"Alcance %d %.3f"%[move,margin])
   assert(e.lift<.001 and e.clock>=Game.CLAW_START and e.clock<Game.CLAW_END)
   assert(skin.flash>0. and skin.tooth==e._flow.edge)
   var before:=skin.posed.duplicate()
   m.present(e,ID,i*dt)
   stage.posed_rival(ID,m)
   assert(before==skin.posed)
   g.timers.clear()
  if e.clock==0.: break
 assert(released,"Falta soltar la mordida %d"%move)
 assert(e.clock==0. and contact==(offset<0.))
 assert(g.life==g.max_life-int(contact)*Game.ENEMY_POWER[0])
 assert(absf(peak-T.BITE_SHAPE[move].z)<.012)
 assert(g.impacts.traces.size()==1 and not g.impacts.traces[0].fractures)

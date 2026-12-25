extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Mind=Game.RivalMind
const Move=Tactics.Move
const DT:=1./60.
var game:Game=Game.new()
var foe:Dictionary
var warnings:int=0

func _init()->void:
 game.test_mode=true
 game.combat_sound.connect(func(cue:StringName,_pitch:float)->void:
  if cue==&"warn": warnings+=1)
 assert(Mind.TEMPER.size()==Tactics.Style.size() and Mind.AFTER.size()==Mind.Outcome.size())
 var opened:=Vector2i.ZERO
 var rivals:=Vector2i.ZERO
 for id:int in range(Game.CREATURES.size()):
  if id==Tactics.HOMUNCULUS: continue
  identity(id)
  answers(id)
  var caught:int=punishes(id)
  var grade:int=Game.GRADE[id/3]
  if grade<=1:
   opened.x+=caught
   rivals.x+=1
  elif grade>=6:
   opened.y+=caught
   rivals.y+=1
  duel(id)
 assert(1.5*opened.x/rivals.x<float(opened.y)/rivals.y)
 print("PASS Mente, respuestas, avisos y ritmo de 53 rivales")
 print("PASS Un señor castiga más errores que un peón")
 game.free()
 quit()

func reset(id:int,distance:float)->Mind:
 game.spawn()
 game.foes.clear()
 game.add_creature(id,game.tile,-13.6)
 foe=game.foes[0]
 foe.side=1.
 foe.arrival=0.
 foe.cool=1.
 game.x=foe.x+distance
 game.side=-1
 warnings=0
 game.update_enemy(foe,0.)
 foe.cool=0.
 return foe.mind

func identity(id:int)->void:
 var mind:=reset(id,2.4)
 assert(mind.id==id and mind.kit.size()==Tactics.EXTRA[id].size()+2)
 assert(mind.reaction>=Mind.REACTION and mind.reaction<=.27)
 # Una forma nueva de la misma familia no hereda la mente de la anterior.
 foe.form=(foe.form+1)%3
 game.update_enemy(foe,0.)
 var other:int=Game.creature_id(foe)
 if other!=Tactics.HOMUNCULUS: assert(foe.mind.id==other)

# Ninguna continuación sale de su repertorio, repite golpe ni queda corta.
func answers(id:int)->void:
 var mind:=reset(id,1.6)
 foe.step=3
 for move:int in mind.kit:
  foe.move=move
  for result:int in range(Mind.Outcome.size()):
   mind.outcome=result
   for far:float in [1.4,2.6,3.6]:
    var next:int=mind.respond(foe,far)
    if next==Mind.NONE: continue
    assert(next in mind.kit and next!=move and not Tactics.ranged(next))
    assert(far<=Tactics.reach(next,id))
    if Mind.closing(next): assert(far>=Mind.POINT_BLANK)

func punishes(id:int)->int:
 var count:int=0
 var mind:=reset(id,2.6)
 for attempt:int in range(60):
  mind.patience=9.
  mind.near_seen=0.
  mind.swing=attempt
  mind.open_swing=true
  mind.swing_seen=mind.reaction-.01
  assert(not mind.provoked(foe,2.6,false),"Reacciona antes de verlo %d"%id)
  mind.swing_seen=mind.reaction
  count+=int(mind.provoked(foe,2.6,false))
 # Los humildes también aprovechan alguno y ni los señores son infalibles.
 assert(count>8 and count<60,"Castigos %d de %d"%[count,id])
 return count

# Veinte segundos de combate real con un jugador que entra y sale.
func duel(id:int)->void:
 reset(id,3.)
 var step:int=0
 var waits:int=0
 var idle:float=0.
 for tick:int in range(1200):
  var toward:int=1 if foe.x>game.x else -1
  var far:float=absf(foe.x-game.x)
  game.energy=100.
  game.life=100
  game.auto_move=toward if far>2.2 else 0
  if game.remaining("dash")<=0.: game.side=toward
  if tick%97==0 and far<2.4: game.request_attack(false)
  if tick%211==0: game.dodge_roll()
  var life:int=game.life
  game._physics_process(DT)
  if foe.hp<=0:
   foe.hp=foe.max
   foe.fade=0.
   game.soul_flights.clear()
  idle=idle+DT if foe.clock<=0. and foe.stun<=0. else 0.
  assert(idle<4.,"Rival pasivo %d"%id)
  if foe.step!=step:
   step=foe.step
   warnings=0
   waits+=int(foe.mind.chain==0)
   assert(foe.wind>=Game.Duel.WARNING,"Golpe sin aviso %d"%id)
  if game.life<life: assert(warnings==1,"Daño sin aviso %d"%id)
 assert(step>=6 and waits>=2 and foe.history.size()>=3,"Rival %d, %d golpes, %d pausas, %s"%[id,step,waits,foe.history.keys()])

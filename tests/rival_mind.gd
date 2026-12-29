extends SceneTree

const Game=preload("res://scripts/game.gd")
const Tactics=Game.Tactics
const Mind=Game.RivalMind
const Motion=preload("res://scripts/rival_motion.gd")
const Move=Tactics.Move
const DT:=1./60.
var game:Game=Game.new()
var foe:Dictionary
var warnings:int=0

func _init()->void:
 game.test_mode=true
 game.combat_sound.connect(func(cue:StringName,_pitch:float)->void:
  if cue==&"warn": warnings+=1)
 assert(Mind.Concept.TABLE.size()==Game.CREATURES.size()-1 and Mind.AFTER.size()==Mind.Outcome.size())
 assert(Tactics.COMPASS.size()==Tactics.SHAPE.size())
 characters()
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
 signals()
 print("PASS Mente, respuestas, avisos y ritmo de %d rivales"%Mind.Concept.TABLE.size())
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
 foe.form=(foe.form+1)%Game.practice_count(foe.kind)
 game.update_enemy(foe,0.)
 var other:int=Game.creature_id(foe)
 if other==Tactics.HOMUNCULUS:
  assert(not foe.mind is Mind)
  foe.form=id%3
  game.update_enemy(foe,0.)
  other=id
 assert(foe.mind.id==other)

# No hay dos criaturas con el mismo carácter, la misma guardia o el mismo
# golpe, y ninguna serie pide un ataque que la criatura no conoce.
func characters()->void:
 var seen:Dictionary={}
 for id:int in range(Game.CREATURES.size()):
  if id==Tactics.HOMUNCULUS: continue
  var concept:Mind.Concept=Mind.Concept.of(id)
  var kit:Array=[Tactics.PRIMARY[id],Tactics.SECONDARY[id]]+Tactics.EXTRA[id]
  var traits:Array=[[&"temper",concept.temper]]
  # El Patriarca comparte la base animada del Lobo y tiene su propia IA.
  if Tactics.model_id(id)==id:
   traits.append([&"stance",concept.stance])
   traits.append([&"manner",concept.manner])
  else:
   assert(id==Tactics.ELDER_WOLF and Tactics.model_id(id)==Tactics.WOLF)
   assert(concept.stalk!=Mind.Concept.of(Tactics.WOLF).stalk and Move.SIGIL in kit)
  for trait_key:Array in traits:
   assert(not seen.has(trait_key),"%s repetido en %d"%[trait_key[0],id])
   seen[trait_key]=id
  assert(concept.temper.x<=concept.temper.y and concept.temper.z<=4. and concept.next.size()>=2)
  for from:int in concept.next:
   var to:int=concept.next[from]
   assert(from in kit and to in kit and from!=to and not Tactics.ranged(to),"Serie imposible en %d"%id)

# El arma avisa siempre con la misma antelación, y el amago nunca brilla.
# La guardia de cada criatura pesa poco, es finita y no cambia sin moverse.
func signals()->void:
 for id:int in range(Game.CREATURES.size()):
  if id==Tactics.HOMUNCULUS: continue
  reset(id,2.2)
  for move:int in [Tactics.PRIMARY[id],Tactics.SECONDARY[id]]:
   Tactics.begin(foe,id,move,game.x,1.)
   foe.bait=0.
   var cue:=Vector2.ZERO
   for step:int in range(1,200):
    foe.clock=Game.CLAW_START*step/200.
    var flare:float=Motion.warning(foe)
    if flare>cue.x: cue=Vector2(flare,foe.wind*(1.-step/200.))
   assert(cue.x>.95 and absf(cue.y-Motion.Smear.CUE)<.03,"Aviso a destiempo %d: %s"%[id,cue])
   foe.bait=.2
   foe.clock=Game.CLAW_START*(1.-Motion.Smear.CUE/foe.wind)
   assert(Motion.warning(foe)==0.,"El amago brilla %d"%id)
  var concept:Mind.Concept=Mind.Concept.of(id)
  for step:int in range(200):
   var pose:Vector4=concept.guard(1.,Vector4(sin(step*.3),0.,0.,0.),step*.1,step*.2,step/200.,1.)
   assert(pose.is_finite() and pose.length()<.22,"Guardia exagerada %d: %s"%[id,pose])
   assert(concept.strike(Move.CUT,47.*step/199.,step*.1).length()<.16)
  assert(concept.strike(Move.CUT,0.,0.).is_zero_approx() and concept.sigh(0.).is_zero_approx())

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
  game.energy=game.effect(4)
  game.life=game.max_life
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

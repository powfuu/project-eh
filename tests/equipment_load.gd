extends SceneTree

const Game = preload("res://scripts/game.gd")

func _init() -> void:
 for custom:bool in [false,true]:
  weapon_shop(custom)
 var g:Game=Game.new()
 var base:float=g.equipped_weight()
 g.owned["0/2/3"]=true
 assert(g.equipped_weight()==base)
 g.profile={"look":Game.BASE_LOOK.duplicate()}
 g.profile.look[32]=3
 g.moving=1
 g.grounded=true
 for frame:int in range(60): g.travel_step(1./60.)
 var walk:float=g.travel_step(1./60.)
 for hz:int in [30,60,120]:
  var distance:float=0.
  var dt:float=1./hz
  for tick:int in range(1,ceili(Game.ROLL_SECONDS*hz)):
   g.timers.dash=Game.ROLL_SECONDS-tick*dt
   distance+=g.travel_step(dt)
  assert(is_equal_approx(distance,Game.ROLL_DISTANCE*g.travel_factor()))
 g.timers.dash=Game.ROLL_SECONDS*.5
 var roll:float=g.travel_step(1./60.)
 var light:float=g.travel_factor()
 g.profile.look[32]=2
 assert(g.travel_factor()<light)
 assert(g.travel_step(1./60.)<roll)
 g.timers.dash=0.
 for frame:int in range(60): g.travel_step(1./60.)
 assert(g.travel_step(1./60.)<walk)
 var before:float=g.travel_factor()
 g.outfit["0/2"]=3
 assert(g.travel_factor()<before)
 var heavy:float=g.travel_factor()
 g.ranks[4]=10
 assert(g.travel_factor()>heavy)
 assert(Game.load_band(.3)==1 and Game.load_band(.7)==2 and Game.load_band(1.)==3)
 assert(Game.mobility(1.5)>0.)
 g.hero=1
 assert(is_equal_approx(g.equipped_weight(),25.))
 g.free()
 quit()

func weapon_shop(custom:bool)->void:
 var g:Game=Game.new()
 g.test_mode=true
 if custom: g.profile={"look":Game.BASE_LOOK.duplicate(),"label":"Test"}
 g.select_starting_hero()
 g.shop(0)
 g.choose(2)
 var start:int=g.combat_arm()
 g.souls=0
 g.choose(g.equipment_ids.find(Game.ARM_ENTRY+5))
 assert(g.combat_arm()==start and g.souls==0)
 g.souls=Game.ARM_PRICE*(Game.ARMS.size()-1)
 for arm:int in Game.ARM_ORDER:
  var entry:int=Game.ARM_ENTRY+arm
  var index:int=g.equipment_ids.find(entry)
  assert(index>=0)
  g.choose(index)
  assert(g.combat_arm()==arm and g.cost(entry)==0 and g.item(0,0)==2)
  assert(g.arm_points()==Game.ARM_POINTS[arm])
  assert(is_equal_approx(g.piece_weight(0,2),snappedf(Game.ARM_KG[arm]*.8,.1)))
 assert(g.souls==0)
 g.shop(0,true)
 for arm:int in Game.ARM_ORDER:
  var index:int=g.equipment_ids.find(Game.ARM_ENTRY+arm)
  assert(index>=Game.SLOTS.size())
  g.choose(index)
  assert(g.combat_arm()==arm and g.souls==0)
 g.select_starting_hero()
 assert(g.combat_arm()==Game.ARM_ORDER.back())
 g.souls=10000
 for slot:int in range(Game.SLOTS.size()):
  g.shop(slot)
  for variant:int in range(1,4): g.choose(variant)
 g.shop(0,true)
 assert(g.equipment_ids.size()==Game.SLOTS.size()+29)
 g.focus=0
 g.move_equipment(-1,0)
 assert(g.bag_scroll==g.last_bag_scroll() and g.bag_scroll>0)
 assert(g.focus==g.equipment_ids.size()-1)
 var last:int=g.equipment_ids[g.focus]-Game.ARM_ENTRY
 g.choose(g.focus)
 assert(g.combat_arm()==last)
 g.transform_into(1)
 g.shop(0)
 var selected:int=g.equipment_ids.find(Game.ARM_ENTRY+5)
 g.focus=selected
 assert(g.shop_hero()==0)
 g.choose(selected)
 assert(g.item(1,0)==0 and g.combat_arm()==-1)
 g.transform_into(0)
 assert(g.combat_arm()==5)
 g.free()

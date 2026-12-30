extends SceneTree

const Stage = preload("res://scripts/stage.gd")
const Game = Stage.Game
const Contact = Stage.Air.RainContact
const Backstep = preload("res://scripts/mfu_backstep.gd")

func _initialize() -> void:
 var game:Game=Game.new()
 game.hero=0
 game.female=true
 game.max_life=100
 for hp:int in [26,25,1,0,26]:
  game.life=hp
  assert(game.mfu_wounded()==(hp==25 or hp==1))
 game.life=25
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for duration:float in [Game.MFU_TROT_BRAKE_SECONDS,Game.MFU_SPRINT_BRAKE_SECONDS]:
   game.gait=1.
   game.moving=1
   assert(Stage.advance_wounded(game,2.,dt)==0.)
   game.gait=0.
   game.moving=0
   game.timers.mfu_brake=duration
   var entry:float=Stage.advance_wounded(game,0.,dt)
   assert(entry==dt)
   var previous:float=Stage.wounded_phase(0.)*64.
   assert(previous==8.)
   var speed:float=72.
   var elapsed:float=0.
   for tick:int in range(1,hz/6+1):
    elapsed=Stage.advance_wounded(game,elapsed,dt)
    var frame:float=Stage.wounded_phase(elapsed)*64.
    var rate:float=(frame-previous)*hz
    assert(rate>=24. and rate<speed)
    previous=frame
    speed=rate
   assert(is_equal_approx(previous,16.))
   game.timers.erase("mfu_brake")
   game.panel="pause"
   assert(Stage.advance_wounded(game,entry,dt)==entry)
   game.panel=""
   assert(Stage.advance_wounded(game,entry,dt)>entry)
 game.life=26
 assert(Stage.advance_wounded(game,1.,.016)==0.)
 check_backstep(game)
 check_backstep_mesh()
 for hz:int in [30,60,120]:
  var step:float=1./(hz*Game.MFU_BACKSTEP_SECONDS)
  var planted:Vector2=Backstep.foot(0.,Game.MFU_BACKSTEP_PIXELS)
  for i:int in range(1,floori(.46/step)+1):
   var phase:float=i*step
   var foot:Vector2=Backstep.foot(phase,Game.MFU_BACKSTEP_PIXELS)
   assert((foot-Vector2.RIGHT*phase*Game.MFU_BACKSTEP_PIXELS).is_equal_approx(planted))
  assert(Backstep.foot(.7,Game.MFU_BACKSTEP_PIXELS).y<planted.y)
  assert(Backstep.foot(1.,Game.MFU_BACKSTEP_PIXELS).is_equal_approx(planted))
 check_jump(game)
 check_action_returns(game)
 game.free()
 for frame:int in range(16,160):
  var seconds:float=Stage.WOUNDED_ENTRY+(frame-16+.5)/24.
  var index:int=floori(Stage.wounded_phase(seconds)*64.)
  assert(index==(frame if frame<64 else 16+(frame-16)%48))
 check_contacts(Stage.MfuPose.WOUNDED,64)
 check_contacts(Stage.MfuPose.WOUNDED_BACKSTEP,32)
 quit()

func check_action_returns(game:Game)->void:
 game.life=25
 game.focus_enemy={}
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for timer:String in ["dash","mfu_turn","platform_drop","stand",
    "guard_raise","riposte","attack","draw","heal","flinch"]:
   game.timers[timer]=.1
   var seconds:float=Stage.advance_wounded(game,2.,dt)
   assert(seconds==0.,timer)
   game.timers.erase(timer)
   assert(Stage.advance_wounded(game,seconds,dt)==dt)
  for timer:String in ["drop_recovery","stand","mfu_dash_pose"]:
   game.timers[timer]=.05
   var overlap:float=Stage.advance_wounded(game,0.,dt)
   assert(overlap>0.)
   game.timers.erase(timer)
   assert(Stage.advance_wounded(game,overlap,dt)>overlap)
  game.guarding=true
  assert(Stage.advance_wounded(game,2.,dt)==0.)
  game.guarding=false
  game.charge_held=true
  assert(Stage.advance_wounded(game,2.,dt)==0.)
  game.charge_held=false
  assert(Stage.advance_wounded(game,2.,dt,.5)==0.)
  game.timers.mfu_roll_rise=Game.MFU_ROLL_RISE_SECONDS
  var rise:float=Stage.advance_wounded(game,0.,dt)
  assert(floori(Stage.wounded_phase(rise)*64.)==8)
  while game.remaining("mfu_roll_rise")>0.:
   game.timers.mfu_roll_rise=maxf(0.,game.remaining("mfu_roll_rise")-dt)
   var next:float=Stage.advance_wounded(game,rise,dt)
   assert(next>rise)
   rise=next
  assert(floori(Stage.wounded_phase(rise)*64.) in [12,13])
  game.timers.erase("mfu_roll_rise")
  for direction:int in [-1,1]:
   game.focus_enemy={"x":game.x+direction}
   game.side=direction
   game.moving=-direction
   game.gait=1.
   var back:float=Stage.advance_wounded(game,0.,dt)
   game.moving=0
   game.gait=0.
   assert(Stage.wounded_phase(Stage.advance_wounded(game,back,dt))*64.>=16.)
   game.focus_enemy={}

func check_jump(game:Game)->void:
 game.gait=0.
 game.moving=0
 game.life=25
 assert(Stage.wounded_jump_frame(game,0.,0)==-1)
 for step:int in 4:
  assert(Stage.wounded_jump_frame(game,1.,step)==[13,10,-1,-1][step])
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  var seconds:float=1.
  var previous:int=-1
  for tick:int in range(ceili(Game.MFU_LAND_SECONDS*hz)+2):
   game.timers.land=maxf(0.,Game.MFU_LAND_SECONDS-tick*dt)
   seconds=Stage.advance_wounded(game,seconds,dt)
   var contact:int=Stage.wounded_contact_frame(game)
   if tick*30<hz*2:
    assert(contact==(36 if tick*30<hz else 37))
   else:
    assert(contact==-1)
    var frame:int=floori(Stage.wounded_phase(seconds)*64.)
    assert(frame>=previous and frame>=9)
    previous=frame
  assert(previous>=16)
 game.timers.erase("land")
 game.life=26
 assert(Stage.wounded_jump_frame(game,1.,0)==-1)

func check_backstep_mesh()->void:
 var motion:=Backstep.new()
 for wounded:bool in [false,true]:
  for tick:int in 128:
   var phase:float=tick/128.
   motion.sample(phase,Game.MFU_BACKSTEP_PIXELS,tick>>2,wounded)
   for i:int in range(0,motion.triangles.size(),3):
    var a:Vector2=motion.points[motion.triangles[i]]
    var b:Vector2=motion.points[motion.triangles[i+1]]
    var c:Vector2=motion.points[motion.triangles[i+2]]
    assert((b-a).cross(c-a)>0.)
   for leg:int in 2:
    var t:float=fposmod(phase+.5*leg,1.)
    if t>.46: continue
    var toe:int=(leg+1)*Backstep.EDGE.size()*2-1
    var expected:Vector2=Backstep.foot(t,Game.MFU_BACKSTEP_PIXELS)+(motion.grid[toe]-Backstep.ANKLE).rotated(-.17)
    assert((motion.torso*motion.points[toe]+Backstep.PIVOT).distance_to(expected)<.001)

func check_backstep(game:Game)->void:
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 game.profile={"look":look,"mfu_base":look.duplicate()}
 for direction:int in [-1,1]:
  for hp:int in [25,26]:
   game.life=hp
   game.side=direction
   game.focus_enemy={"x":game.x+direction*2.5}
   game.gait=1.
   game.moving=-direction
   game.pace=float(game.moving)
   game.stride=0.
   var dx:float=game.travel_step(1./60.)
   assert(is_equal_approx(game.stride,1.-absf(dx)/game.stride_length()))
   var cycle_seconds:float=Game.MFU_BACKSTEP_SECONDS/game.travel_factor()
   var cycle_pixels:float=-direction*dx*60.*cycle_seconds*469./Stage.SIZE[0]
   assert(is_equal_approx(cycle_pixels,360.))
   assert(is_equal_approx(1.-game.stride,1./(60.*cycle_seconds)))
   game.moving=direction
   game.pace=float(direction)
   var forward:float=game.travel_step(1./60.)
   assert(is_equal_approx(forward,direction*Game.WALK_SPEED*game.travel_factor()/60.))
   assert(is_equal_approx(absf(dx/forward),360.*Stage.SIZE[0]/(469.*.80*Game.WALK_SPEED)))

func check_contacts(pose:int,frames:int)->void:
 var contact:=Contact.new()
 var mask:=BitMap.new()
 mask.create_from_image_alpha(Stage.MFU_SHEETS[pose].get_image(),.5)
 var cell:=Vector2i(384,512)
 assert(mask.get_size()==cell*Contact.GRID[pose])
 for frame:int in frames:
  var start:=Vector2i(frame%8,frame/8)*cell
  var offset:int=(contact.starts[pose]+frame)*(Contact.SURFACE+Contact.OUTLETS)*2
  for point:Vector2 in Contact.trace(mask,Rect2i(start,cell)):
   assert(contact.table[offset]==roundi(point.x*255.) and contact.table[offset+1]==roundi(point.y*255.))
   offset+=2

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")

func _initialize()->void:
 call_deferred("run")

func check_entry(game:Game,stage:Stage)->void:
 game.foes.clear()
 game.open_wheel()
 game.choose(2)
 stage.advance_menu(.016)
 assert(not stage.menu_layer.use_parent_material)
 assert(stage.menu_layer.material==stage.book_ink and stage.book_ink!=stage.stage_ink)
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  game.dev_all_creatures=false
  for unknown:int in [4,1]:
   game.folio=unknown
   stage.advance_menu(dt)
   assert(stage.portrait_layer.visible and stage.portrait_layer.self_modulate==Color.BLACK)
  game.dev_all_creatures=true
  for id:int in [0,5,21,22,2,54,55]:
   game.dev_viewed_creatures[id]=true
   game.folio=id
   stage.advance_menu(dt)
   assert(stage.book_ash_age()>.82 and not stage.portrait_layer.visible)
   var mixed:bool=false
   for frame:int in range(hz):
    var before:float=stage.book_ash_age()
    stage.advance_menu(dt)
    assert(stage.book_ash_age()<=before)
    if stage.portrait_layer.visible and stage.book_ash_age()>0.: mixed=true
   assert(mixed and stage.book_ash_age()==0. and stage.portrait_layer.self_modulate.a==1.)
 var nav:=InputEventAction.new()
 nav.pressed=true
 game.folio=Game.BOOK_PAGE
 nav.action=&"ui_up"
 game._unhandled_input(nav)
 assert(game.folio==Game.BOOK_PAGE)
 game.folio=Game.BOOK_PAGE-1
 nav.action=&"ui_down"
 game._unhandled_input(nav)
 assert(game.filter_focused and game.folio==Game.BOOK_PAGE-1)
 nav.action=&"ui_right"
 var total:int=0
 for rank:String in Game.RANKS+[Game.BOSS_RANK]:
  game._unhandled_input(nav)
  stage.advance_menu(.016)
  assert(game.book_rank==rank and game.book_count()>0)
  for slot:int in range(game.book_count()):
   assert(Game.rank_for(game.book_id(slot))==rank)
   total+=1
 game._unhandled_input(nav)
 assert(game.book_rank.is_empty() and total==Game.CREATURES.size())
 nav.action=&"ui_up"
 game._unhandled_input(nav)
 assert(not game.filter_focused)
 game.folio=5
 game.turn_folio(-1)
 assert(game.folio==5)
 for first:int in [18,36,54]:
  game.turn_folio(1)
  assert(game.folio==first)
 game.folio=Game.CREATURES.size()-1
 game.turn_folio(1)
 assert(game.folio==Game.CREATURES.size()-1)
 for first:int in [36,18,0,0]:
  game.turn_folio(-1)
  assert(game.folio==first)
 game.close_pause_panel()
 stage.advance_menu(.016)
 assert(not stage.portrait_layer.visible)

func run()->void:
 set_meta(&"new_game",true)
 var game:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(game)
 game.test_mode=true
 game.set_physics_process(false)
 var stage:Stage=game.get_node("Stage")
 assert(stage.book_poses.size()==Game.CREATURES.size())
 check_entry(game,stage)
 var hom:=stage.book_poses[Game.Tactics.HOMUNCULUS]
 for tick:int in range(480):
  var time_s:=tick/60.
  hom.update(stage.book_rest,time_s,false)
  var eye:=hom.rig.homunculus_skin.eye
  hom.update(stage.book_rest,time_s,true)
  assert(eye.is_equal_approx(hom.rig.homunculus_skin.eye),"El ojo salta al abrir la ficha")
  var arm:=hom.rig.stride.upper_arm
  assert((arm.pose*arm.pivot).y-eye.y<.021,"El cuello se estira en el libro")
 for pose:Stage.BookPose in stage.book_poses:
  assert(pose.rig==stage.rival_parts(pose.id,Stage.Cel.REST)[0])
  if pose.id in [Game.Tactics.SENTINEL,Game.Tactics.WATCHMAN]:
   assert(pose.rig.guard_skin.veteran==(pose.id==Game.Tactics.SENTINEL))
   pose.update(stage.book_rest,1.,true)
   assert(pose.rig.guard_skin.tip.y<0.)
  elif pose.id==Game.Tactics.ELDER_WOLF:
   assert(pose.rig.wolf_skin.breed==pose.id)
  elif pose.id>=Stage.Crypt.FIRST:
   var mesh:=pose.rig.stride
   assert(mesh!=null and mesh.gauntlet!=null and mesh.striking_arm!=null)
   # Una coordenada dentro de la pieza puede caer en un píxel transparente.
   var mask:BitMap=stage.rival_masks[stage.idle_sheet(pose.id)]
   for pivot:Vector2 in [mesh.striking_arm.pivot,mesh.gauntlet.pivot,mesh.focus,Vector2(pose.rig.upper.x,pose.rig.upper.y)]:
    var pixel:Vector2=mesh.cell.position+(pivot-mesh.origin)*mesh.cell.size/mesh.size
    assert(mask.get_bitv(Vector2i(pixel.round())),"Anclaje fuera de la silueta %d en %s"%[pose.id,pixel])
   var point:Vector2=mesh.focus
   assert(Geometry2D.is_point_in_polygon(point,mesh.points.slice(mesh.gauntlet.start,mesh.gauntlet.end)),"Foco del arma %d"%pose.id)
  var slot:Rect2=Game.creature_slot(pose.id)
  var base:=Vector2(slot.get_center().x,slot.end.y-20.)
  assert(slot.size.x==slot.size.y)
  var last:=PackedVector2Array()
  for frame:int in range(24):
   # Volver a la cuadrícula tras pasar varios intervalos en primer plano.
   var time:float=frame/60.+(2.4 if frame>=12 else 0.)
   pose.update(stage.book_rest,time,false)
   assert(pose.layer.active)
   var thumb:Transform2D=stage.book_mount(pose.id,base,Stage.THUMB_UNIT)
   var portrait:Transform2D=stage.book_mount(pose.id,Stage.BOOK_BASE,Stage.BOOK_UNIT)
   if Game.Tactics.is_wolf(pose.id):
    for vertex:Vector2 in pose.rig.wolf_skin.posed:
     assert(slot.has_point(thumb*vertex),"Lobo fuera de la ficha %s"%vertex)
   elif pose.id==Game.Tactics.RODENT:
    for vertex:Vector2 in pose.rig.roedor_skin.posed:
     assert(slot.has_point(thumb*vertex))
   else:
    assert(is_equal_approx(portrait.y.y,Game.ENEMY_HEIGHT[pose.id/3]*Stage.BOOK_UNIT))
   assert(thumb.get_scale().is_equal_approx(portrait.get_scale()*.25))
   # Los voladores conservan su altura sobre la misma línea de apoyo.
   assert(is_equal_approx(thumb.origin.y+pose.motion.float_height*thumb.y.y,base.y))
   assert(is_equal_approx(portrait.origin.y+pose.motion.float_height*portrait.y.y,Stage.BOOK_BASE.y))
   var thumbnail:PackedVector2Array=pose.layer.posed.duplicate()
   assert(thumbnail!=last)
   pose.update(stage.book_rest,time,true)
   # El desfase al seleccionar debe ser inferior a un píxel de la miniatura.
   for i:int in range(thumbnail.size()):
    assert(slot.has_point(thumb*thumbnail[i]))
    assert(thumbnail[i].distance_to(pose.layer.posed[i])*thumb.y.y<1.)
   last=thumbnail
 print("PASS Pulverización, escala y continuidad de las 56 criaturas del bestiario")
 game.queue_free()
 await process_frame
 quit()

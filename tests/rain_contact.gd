extends SceneTree

const Contact:=preload("res://scripts/rain_contact.gd")
const Stage:=preload("res://scripts/stage.gd")
const Game:=preload("res://scripts/game.gd")

func _initialize()->void: run.call_deferred()

func run()->void:
 var contact:=Contact.new()
 assert(contact.table==Contact.measure(Stage.MFU_SHEETS),"Las láminas de MFU cambiaron: regenerar rain_table.gd")
 # Todas las poses reciben agua dentro de su celda.
 for pose:int in Contact.GRID.size():
  var grid:Vector2i=Contact.GRID[pose]
  var cell:Vector2=Stage.MFU_SHEETS[pose].get_size()/Vector2(grid)
  for frame:int in grid.x*grid.y:
   contact.figure(pose,frame,cell,Transform2D.IDENTITY,Transform2D.IDENTITY,Vector2.ZERO,Vector2.ZERO,false)
   assert(contact.surface.size()==Contact.SURFACE)
   for p:Vector2 in contact.surface+contact.outlets: assert(Rect2(Vector2.ZERO,cell).grow(1.).has_point(p))
 # Cada criatura conserva contactos finitos sobre su malla animada.
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.set_physics_process(false)
 g.get_node("RefugeMusic").stop()
 var stage:Stage=g.get_node("Stage")
 for id:int in Game.CREATURES.size():
  var e:Dictionary=g.foes[0].duplicate(true)
  e.kind=id/3
  e.form=id%3
  e.arrival=0.
  e.erase("_flow")
  for tick:int in 60:
   if tick==30: e.clock=Game.CLAW_START
   stage.choreography.present(e,id,tick/60.)
   var rig:Stage.RivalRig=stage.posed_rival(id,stage.choreography)
   contact.creature(rig,stage.rival_masks[rig.source],Transform2D.IDENTITY)
   assert(contact.surface.size()>=Contact.SURFACE/2,"Sin contactos: %d"%id)
   for p:Vector2 in contact.surface+contact.outlets: assert(p.is_finite() and p.length()<2.5,"Contacto fuera de la figura: %d"%id)
 g.queue_free()
 await process_frame
 await process_frame
 print("PASS Contactos de lluvia de MFU y criaturas")
 quit()

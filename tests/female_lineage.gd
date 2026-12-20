extends SceneTree

const Game=preload("res://scripts/game.gd")
const Portrait=preload("res://scripts/creator_front.gd")
const Lineage=preload("res://scripts/female_lineage.gd")
const Stage=preload("res://scripts/stage.gd")

func coverage(layer:Image,x:int,y:int)->float:
 return layer.get_pixelv(Vector2i(Lineage.ORIGIN)+Vector2i(x,y)).a

func check_ears()->void:
 # Sample the original helix, concha and lobe on the exposed scalp.
 # A gap at any of these landmarks reveals a second painted contour.
 var look:=Game.ICON_LOOK.duplicate()
 for ear:int in range(1,Game.VALUES[30].size()):
  look[30]=ear
  look[4]=8
  var front:=Lineage.render(look,false,1.)
  var profile:=Lineage.render(look,true,1.)
  for sign_x:int in [-1,1]:
   assert(coverage(front,sign_x*91,-9)>.95)
   assert(coverage(front,sign_x*91,16)>.95)
   assert(coverage(front,sign_x*80,34)>.95)
  assert(coverage(profile,-119,-9)>.95)
  assert(coverage(profile,-123,12)>.95)
  assert(coverage(profile,-108,37)>.95)
  # With long hair the inner edge belongs behind the original locks.
  look[4]=3
  var fringe:=Lineage.render(look,false,1.)
  var bob:=Lineage.render(look,true,1.)
  assert(coverage(front,80,4)>.95 and coverage(fringe,80,4)<.05)
  assert(coverage(profile,-94,6)>.95 and coverage(bob,-94,6)<.05)
  assert(coverage(fringe,105,4)>.95 and coverage(bob,-126,4)>.95)

func check_horns()->void:
 # Horns also work on the human preset without enabling ears or face marks.
 var look:=Game.ICON_LOOK.duplicate()
 for cut:int in [6,8]:
  look[4]=cut
  for side:bool in [false,true]:
   var shapes:=[]
   for style:int in range(1,Game.VALUES[31].size()):
    look[31]=style
    var layer:=Lineage.render(look,side,1.)
    var area:=layer.get_used_rect()
    assert(area.has_area() and area.position.x>0 and area.position.y>0)
    assert(area.end.x<layer.get_width() and area.end.y<Lineage.ORIGIN.y)
    assert((area.end.x<Lineage.ORIGIN.x)==side)
    assert(not shapes.has(area))
    shapes.append(area)

func check_teeth()->void:
 var look:=Game.ICON_LOOK.duplicate()
 for kind:int in [Lineage.GOBLIN,Lineage.DEMON,Lineage.ORC]:
  look[26]=kind
  Game.apply_lineage(look)
  look[30]=0
  look[31]=0
  for side:bool in [false,true]:
   look[10]=0
   var teeth:=Lineage.render(look,side,1.)
   look[10]=2
   var covered:=Lineage.render(look,side,1.)
   var lips:=Rect2i(Vector2i(Lineage.ORIGIN)+Vector2i(-30,54),Vector2i(60,24))
   assert(teeth.get_region(lips).get_used_rect().has_area())
   assert(not covered.get_region(lips).get_used_rect().has_area())

func _init()->void:
 check_ears()
 check_horns()
 check_teeth()
 var atlas:=preload("res://art/PerfilesAnime.png").get_image()
 var look:=Game.design_look(2,Game.ICON_LOOK)
 assert(Lineage.render(look,false,1.)==null)
 var human:=Portrait.figure_shape(look)
 var shapes:=[]
 for i:int in range(Game.VALUES[26].size()):
  look[26]=i
  Game.apply_lineage(look)
  var before:=look.duplicate()
  var bones:=Lineage.shape(look)
  assert(not shapes.has(bones))
  shapes.append(bones)
  if i: assert(Portrait.figure_shape(look)!=human)
  for hood:bool in [false,true]:
   var face:=Stage.compose_face(Vector3i(1,int(hood),0),look,atlas,null,null,null)
   var tile:Image=face[0]
   var area:Rect2=face[1]
   assert(tile.has_mipmaps() and area.has_point(Vector2(464,174)))
   assert(face[2]==Game.complexion(look))
   assert(tile.get_size()==Vector2i(area.size*face[3]))
  assert(look==before)
  if not i: continue
  for side:bool in [false,true]:
   var full:=Lineage.render(look,side,1.).get_used_rect()
   assert(full.position.x>0 and full.position.y>0)
   assert(full.end.x<544 and full.end.y<364)
   # Choosing human ears, no horns and a different dye should keep the face.
   var mixed:=look.duplicate()
   mixed[30]=0
   mixed[31]=0
   Game.set_skin(mixed,"ffcd98")
   var bare:=Lineage.render(mixed,side,1.).get_used_rect()
   assert(bare.has_area() and bare.size.x<full.size.x)
   assert(Lineage.shape(mixed)==bones)
   mixed[20]=100
   mixed[22]=0
   assert(Lineage.shape(mixed).z>bones.z and Lineage.shape(mixed).y<bones.y)
 print("PASS Seis linajes femeninos, perfiles con capucha y rasgos independientes")
 quit()

extends SceneTree

const Game=preload("res://scripts/game.gd")
const Portrait=preload("res://scripts/creator_front.gd")
const Lineage=preload("res://scripts/female_lineage.gd")
const Stage=preload("res://scripts/stage.gd")

func _init()->void:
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

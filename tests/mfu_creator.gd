extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Hair=preload("res://scripts/mfu_hair.gd")

func _initialize()->void:
 check_mark_bounds()
 var g:Game=Game.new()
 g.edit_profile()
 assert(g.beta_model(g.draft) and not g.arm_ready() and g.draft.label.is_empty())
 assert(g.creator_fields()==[0,Game.CLOTHING,4])
 for i:int in g.creator_tabs().size():
  assert(g.navigate_creator(Game.step_rect(i,g.creator_tabs().size()).get_center()))
  assert(g.page==g.creator_tabs()[i])
 g.select_page(0)
 assert(not g.creator_rect(0).intersects(g.creator_rect(1)))
 for row:int in 2:
  for direction:int in [-1,1]:
   assert(g.creator_rect(row).encloses(Game.style_arrow(g.creator_rect(row),direction)))
 for i:int in Game.DESIGN_NAMES.size():
  var tile:=Game.gallery_cell(0,i,true)
  assert(Game.gallery(0,true).encloses(tile))
  assert(not tile.intersects(Game.NEXT_BUTTON))
 g.row=1
 for outfit:int in 5:
  g.adjust_feature(1)
  assert(g.draft.look[Game.CLOTHING]==outfit)
 for style:int in Game.MFU_STYLES.size():
  g.apply_design(style)
  assert(g.selected_design()==style)
  assert(g.draft.mfu_hair==Game.MFU_STYLES[style])
 g.select_page(2)
 assert(g.creator_fields()==[4])
 for cut:int in Game.MFU_HAIR_COUNT:
  var before:int=g.draft.mfu_hair
  g.move_creator_row(1)
  assert(g.draft.mfu_hair==(before+6)%Game.MFU_HAIR_COUNT)
  g.move_creator_row(-1)
  assert(g.draft.mfu_hair==before)
  g.adjust_feature(1)
  assert(g.draft.mfu_hair==0 or Hair.texture(g.draft.mfu_hair)!=null)
 assert(Game.MFU_HAIR_COUNT==15+Hair.MIX.size())
 for cut:int in range(15,Game.MFU_HAIR_COUNT):
  var cell:Rect2=Game.gallery_cell(2,cut,true,true)
  assert(Game.gallery(2,true).encloses(cell))
  assert(cell.position.y>Game.step_rect(0,g.creator_tabs().size()).end.y and cell.end.y<Game.NEXT_BUTTON.position.y)
  g.draft.mfu_hair=cut
  var snapshot:=ConfigFile.new()
  snapshot.set_value("test","profile",g.draft)
  var loaded:=ConfigFile.new()
  assert(loaded.parse(snapshot.encode_to_text())==OK)
  var data:Dictionary=loaded.get_value("test","profile")
  Game.prepare_female(data)
  assert(data.mfu_hair==cut)
  assert(Stage.mfu_portrait(cut,0,data.look).get_used_rect().has_area())
 g.select_page(6)
 g.draft.look[31]=0
 assert(41 in g.creator_fields() and 42 not in g.creator_fields())
 g.row=g.creator_fields().find(31)
 g.adjust_feature(1)
 assert(42 in g.creator_fields())
 g.slide_value(42,1373.)
 g.adjust_feature(-1)
 assert(42 not in g.creator_fields())
 g.adjust_feature(1)
 assert(g.draft.look[42]==100)
 var legacy:Array=g.draft.look.slice(0,37)
 assert(Game.upgrade(legacy).slice(37)==[50,50,50,50,50,50,28])
 for tab:int in [1,2,3,5,6,8]:
  g.select_page(tab)
  for field:int in g.creator_fields():
   if not Game.LIMITS.has(field): continue
   g.row=g.creator_fields().find(field)
   g.slide_value(field,959.)
   assert(g.draft.look[field]==Game.LIMITS[field][0])
   g.slide_value(field,1373.)
   g.adjust_feature(-1)
   assert(g.draft.look[field]==Game.LIMITS[field][1]-1)
   assert(g.creator_rect(g.row).end.y<Game.NEXT_BUTTON.position.y)
 g.draft.look[25]=80
 g.draft.look[34]=1
 assert(Stage.mfu_accent(g.draft.look).a<0.)
 g.select_page(8)
 assert(43 in g.creator_fields())
 g.slide_value(43,959.+.7*414.)
 assert(g.draft.look[43]==70 and g.creator_rect(5).end.y<Game.NEXT_BUTTON.position.y)
 g.draft.look[34]=0
 assert(Stage.mfu_accent(g.draft.look).a>0. and 43 not in g.creator_fields())
 var original:Dictionary=g.draft.duplicate(true)
 for cut:int in Game.MFU_HAIR_COUNT:
  g.draft.mfu_hair=cut
  g.draft.look[1]=cut%4
  g.draft.look[13]=[148,175,200][cut%3]
  g.draft.look[14]=[0,42,100][cut%3]
  g.draft.look[15]=[0,37,100][(cut/3)%3]
  g.draft.look[Game.INITIAL_WEAPON_INDEX]=9
  g.draft.label="MFU"
  g.typing=true
  var expected:Dictionary=g.draft.duplicate(true)
  g.commit_profile()
  g.select_starting_hero()
  assert(g.profile==expected)
  g.edit_profile()
  assert(g.draft==expected)
  g.move_preview(.01,360.,0.)
  assert(is_equal_approx(g.preview_scale*Game.PREVIEW_HEIGHT,g.unit*Game.MFU_HEIGHT))
  g.move_preview(100.,360.,0.)
  assert(is_equal_approx(g.preview_scale*Game.PREVIEW_HEIGHT*g.draft.look[13]/175.,2700.))
 g.draft=original
 g.draft.mfu_hair=14
 g.draft.look[5]=-1-0x277b51
 for kind:int in Game.VALUES[26].size():
  g.draft.look[26]=kind
  g.lineage_changed()
  g.select_page(5)
  g.adjust_feature(1)
  assert(Game.complexion(g.draft.look)==Color(Game.SKIN_SWATCHES[g.draft.look[3]]))
  assert(g.beta_model(g.draft) and g.draft.mfu_hair==14)
  for side:bool in [false,true]:
   assert(Stage.mfu_detail(g.draft.look,side).get_used_rect().has_area())
 g.select_page(7)
 g.adjust_feature(1)
 g.draft.label=" Aurora "
 g.typing=true
 g.commit_profile()
 assert(g.playing_beta() and g.profile.label=="Aurora")
 var config:=ConfigFile.new()
 config.set_value("test","profile",g.profile)
 var saved:=ConfigFile.new()
 assert(saved.parse(config.encode_to_text())==OK)
 g.profile=saved.get_value("test","profile")
 g.select_starting_hero()
 g.edit_profile()
 assert(g.draft==g.profile and g.draft.mfu_hair==14 and g.draft.look[5]==-1-0x277b51)
 for i:int in 20:
  g.roll_look()
  assert(g.beta_model(g.draft) and g.arm_ready())
  assert(g.draft.mfu_hair>0 and g.draft.look[Game.CLOTHING] in range(5))
 g.select_page(0)
 g.adjust_feature(1)
 assert(not g.beta_model(g.draft))
 g.select_page(2)
 assert(g.creator_fields()==[4])
 for cut:int in Game.gallery_count(2):
  g.draft.look[4]=cut
  g.move_creator_row(-1)
  assert(g.draft.look[4]==(cut-6 if cut>=6 else (cut+6 if cut+6<Game.gallery_count(2) else cut)))
  g.move_creator_row(1)
  assert(g.draft.look[4]==cut)
 g.creator_step(1)
 assert(g.page==8 and g.creator_fields()==[5,34,33,25,12])
 g.select_page(0)
 g.adjust_feature(1)
 assert(g.beta_model(g.draft))
 var old:Dictionary={"look":Game.ICON_LOOK.duplicate()}
 Game.prepare_female(old)
 assert(old.mfu_hair==8)
 g.free()
 quit()

func check_mark_bounds()->void:
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 look[24]=100
 for mark:int in range(1,Game.VALUES[9].size()):
  look[9]=mark
  for side:bool in [false,true]:
   for direction:int in 2:
    look[35]=direction
    for height:int in [0,100]:
     look[39]=height
     for size:int in [0,100]:
      look[40]=size
      var mask:Image=Stage.mfu_detail(look,side)
      var bounds:=mask.get_used_rect()
      assert(bounds.has_area())
      for y:int in range(bounds.position.y,bounds.end.y):
       var h:int=y-236
       assert(h>=-76 and h<=94)
       for x:int in range(bounds.position.x,bounds.end.x):
        if mask.get_pixel(x,y).a==0.: continue
        var u:int=x-312
        if side: assert(u>=-21 and u<=24 and u+h<=111)
        else: assert(absi(u)<=70 and absi(u)+h<=97)

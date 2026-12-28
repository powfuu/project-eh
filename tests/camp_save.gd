extends SceneTree

class Probe extends "res://scripts/game.gd":
 var writes:int=0

 func save_progress()->Error:
  writes+=1
  return OK

func _initialize()->void:
 var game:Probe=Probe.new()
 game.test_mode=false
 game.tile=0
 game.sit_at_camp("0/0",game.x+5.0)
 assert(game.writes==0)
 game.finish_camp_walk()
 assert(game.writes==1 and game.seated and game.realm.home=="0/0")
 game.camp_menu()
 game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 assert(game.writes==1)
 game.free()
 quit(0)

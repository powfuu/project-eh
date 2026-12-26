extends RefCounted

const PATHS:Array[String]=["user://refugio.cfg","user://refugio_2.cfg","user://refugio_3.cfg"]
const LEGACY:String="user://ascension.cfg"

static func source(index:int)->String:
 if index==0 and not FileAccess.file_exists(PATHS[0]) and FileAccess.file_exists(LEGACY):
  return LEGACY
 return PATHS[index]

static func read(cfg:ConfigFile,index:int)->bool:
 var path:String=source(index)
 return FileAccess.file_exists(path) and cfg.load(path)==OK and cfg.has_section("vigilia")

static func free_index()->int:
 for i:int in PATHS.size():
  if not FileAccess.file_exists(source(i)): return i
 return -1

static func backup(index:int)->Error:
 var copy:String="user://refugio_%d_%d.cfg"%[index+1,Time.get_unix_time_from_system()]
 if FileAccess.file_exists(copy): return ERR_ALREADY_EXISTS
 return DirAccess.copy_absolute(source(index),copy)

# Retirar la ranura sin perder la última copia ni reactivar un guardado antiguo.
static func archive(index:int)->Error:
 var path:String=source(index)
 var suffix:String=".deleted_%d"%int(Time.get_unix_time_from_system()*1000)
 if FileAccess.file_exists(path+suffix): return ERR_ALREADY_EXISTS
 if index==0 and path!=LEGACY and FileAccess.file_exists(LEGACY):
  if FileAccess.file_exists(LEGACY+suffix): return ERR_ALREADY_EXISTS
  var result:Error=DirAccess.rename_absolute(LEGACY,LEGACY+suffix)
  if result!=OK: return result
 return DirAccess.rename_absolute(path,path+suffix)

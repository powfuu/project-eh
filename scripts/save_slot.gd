extends RefCounted

const SECTION:String="echoes_of_dawn"
const PATHS:Array[String]=["user://refugio.cfg","user://refugio_2.cfg","user://refugio_3.cfg"]
const LEGACY:String="user://ascension.cfg"

# Identificador binario de la carpeta de la primera versión.
static func legacy_folder()->String:
 return PackedByteArray([86,105,103,105,108,105,97]).get_string_from_ascii()

static func migrate()->Error:
 var marker:String="user://.slots_migrated"
 if FileAccess.file_exists(marker): return OK
 var old_dir:String=OS.get_user_data_dir().get_base_dir().path_join(legacy_folder())
 if not DirAccess.dir_exists_absolute(old_dir): return OK
 for target:String in [PATHS[0],PATHS[1],PATHS[2],LEGACY,"user://ajustes.cfg"]:
  var original:String=old_dir.path_join(target.get_file())
  if FileAccess.file_exists(target) or not FileAccess.file_exists(original): continue
  var temp:String=target+".migration"
  var result:Error=DirAccess.copy_absolute(original,temp)
  if result!=OK: return result
  result=DirAccess.rename_absolute(temp,target)
  if result!=OK: return result
 var done:FileAccess=FileAccess.open(marker,FileAccess.WRITE)
 if done==null: return FileAccess.get_open_error()
 done.close()
 return OK

static func source(index:int)->String:
 if index==0 and not FileAccess.file_exists(PATHS[0]) and FileAccess.file_exists(LEGACY):
  return LEGACY
 return PATHS[index]

static func read(cfg:ConfigFile,index:int)->bool:
 var path:String=source(index)
 if not FileAccess.file_exists(path) or cfg.load(path)!=OK: return false
 if cfg.has_section(SECTION): return true
 var old_section:String=legacy_folder().to_lower()
 if not cfg.has_section(old_section): return false
 for key:String in cfg.get_section_keys(old_section):
  cfg.set_value(SECTION,key,cfg.get_value(old_section,key))
 return true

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

extends RefCounted

const FILE: String = "user://ajustes.cfg"

static func apply_saved(window:Window)->void:
 var cfg:=ConfigFile.new()
 if cfg.load(FILE)!=OK: return
 AudioServer.set_bus_mute(0,cfg.get_value("audio","mute",AudioServer.is_bus_mute(0)))
 if cfg.has_section_key("video","fullscreen") and not window.is_embedded():
  window.mode=Window.MODE_FULLSCREEN if cfg.get_value("video","fullscreen") else Window.MODE_WINDOWED

static func sound_label()->String:
 return TranslationServer.translate("Activar sonido" if AudioServer.is_bus_mute(0) else "Desactivar sonido")

static func toggle_sound()->Error:
 var cfg:=ConfigFile.new()
 cfg.load(FILE)
 AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
 cfg.set_value("audio","mute",AudioServer.is_bus_mute(0))
 return cfg.save(FILE)

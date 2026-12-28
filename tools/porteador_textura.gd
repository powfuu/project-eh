extends SceneTree
## Genera el recurso de juego si falta o valida todos sus niveles sin sobrescribirlo.
## godot --headless --path . --script tools/porteador_textura.gd

const SOURCE: String="res://docs/enemigos/Porteador25_osario.png"
const OUT: String="res://art/conceptos/Porteador25_osario.res"

func _initialize()->void:
 var source:=Image.load_from_file(SOURCE)
 assert(source.get_size()==Vector2i(1254,1254) and source.get_format()==Image.FORMAT_RGBA8)
 source.fix_alpha_edges()
 var result:Error=source.generate_mipmaps()
 assert(result==OK)
 var mip:=Image.create_from_data(627,627,true,source.get_format(),source.get_data().slice(source.get_mipmap_offset(1)))
 assert(mip!=null and mip.has_mipmaps())
 if not FileAccess.file_exists(OUT):
  var skin:=ImageTexture.create_from_image(mip)
  skin.resource_name="Porteador febril"
  result=ResourceSaver.save(skin,OUT,ResourceSaver.FLAG_COMPRESS)
  assert(result==OK)
 var check:Texture2D=ResourceLoader.load(OUT,"",ResourceLoader.CACHE_MODE_IGNORE)
 if check==null or check.get_size()!=Vector2(mip.get_size()) or check.get_image().get_data()!=mip.get_data():
  push_error("La textura del Porteador difiere del dibujo aprobado o de sus niveles de detalle.")
  quit(1)
  return
 quit()

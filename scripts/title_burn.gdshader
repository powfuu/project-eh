shader_type canvas_item;
render_mode unshaded;
#include "res://scripts/title_burn.gdshaderinc"

void fragment() {
 COLOR = char_paper(COLOR, SCREEN_UV);
}

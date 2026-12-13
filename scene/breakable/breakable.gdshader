shader_type canvas_item;
render_mode unshaded;

global uniform sampler2D breakable_texture : hint_default_transparent;
instance uniform vec4 mask_color;
instance uniform float disintegration_pct = 0.0;

void fragment() {
	vec4 b_col = texture(breakable_texture, SCREEN_UV);
	vec4 col = texture(TEXTURE, UV);
	if (distance(b_col,mask_color) < .01)
	{
		col.a = col.a - disintegration_pct;
		COLOR = col;
	}
	else
	{
		COLOR = vec4(1,1,1,0);
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

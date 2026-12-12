shader_type canvas_item;

global uniform sampler2D breakable_texture;

void fragment() {
	vec4 b_col = texture(breakable_texture, SCREEN_UV);
	vec4 col = texture(TEXTURE, UV);
	if (b_col.a > 0.0)
	{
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

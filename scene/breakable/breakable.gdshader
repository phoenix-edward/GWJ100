shader_type canvas_item;
render_mode unshaded;

global uniform sampler2D breakable_texture : hint_default_transparent, filter_nearest;
instance uniform vec4 mask_color;
instance uniform float disintegration_pct = 0.0;

varying float node_rotation;

void vertex() {
	// Extract the rotation angle in radians from the 2D transformation matrix
	node_rotation = atan(MODEL_MATRIX[0][1], MODEL_MATRIX[0][0]);
}

vec2 rotate_vec2(vec2 v, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	mat2 rot = mat2(vec2(c, -s), vec2(s, c));
	return rot * v;
}

void fragment() {
	vec4 b_col = texture(breakable_texture, SCREEN_UV);
	vec4 col = texture(TEXTURE, UV);
	int pixel_check_radius = 5;
	bool empty_adjacent = false;
	
	for(int y = -pixel_check_radius; y < pixel_check_radius; y++)
	{
		for (int x = -pixel_check_radius; x < pixel_check_radius; x++)
		{
			if (length(vec2(float(x),float(y))) < 2.0)
			{
				continue;
			}
			
			vec4 empty_pix = textureLod(breakable_texture, SCREEN_UV + (vec2(float(x),float(y)) / vec2(1920,1080)),0);
			vec4 empty_pix_tex = texture(TEXTURE, UV + rotate_vec2(vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE, node_rotation));
			if (empty_pix.a == 0.0 && empty_pix_tex.a == 1.0)
			{
				empty_adjacent = true;
				break;
			}
		}
		if (empty_adjacent)
		{
			break;
		}
	}
	
	if (distance(b_col.rg,mask_color.rg) < .01)
	{
		col.a = col.a - disintegration_pct;
		
		if (empty_adjacent)
		{
			vec4 new_col = mix(col, vec4(0,0,0,1), .5);
			col.rgb = new_col.rgb;
		}
		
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

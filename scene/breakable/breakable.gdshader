shader_type canvas_item;
render_mode unshaded;

global uniform sampler2D breakable_texture : hint_default_transparent, filter_nearest;
instance uniform vec4 mask_color;
instance uniform float disintegration_pct = 0.0;

varying vec4 v_modulate;
varying float node_rotation;

void vertex() {
	v_modulate = COLOR;
	node_rotation = atan(MODEL_MATRIX[0][1], MODEL_MATRIX[0][0]);
}

float bayer4(vec2 p) {
	ivec2 ip = ivec2(mod(floor(p), 4.0));
	int i = ip.y * 4 + ip.x;
	const float m[16] = float[16](
		0.0/15.0,  8.0/15.0,  2.0/15.0, 10.0/15.0,
		12.0/15.0, 4.0/15.0, 14.0/15.0,  6.0/15.0,
		3.0/15.0, 11.0/15.0,  1.0/15.0,  9.0/15.0,
		15.0/15.0, 7.0/15.0, 13.0/15.0,  5.0/15.0
	);
	return m[i];
}

float hash12(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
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
		
		if (empty_adjacent)
		{
			vec4 new_col = mix(col, vec4(0,0,0,1), .5);
			col.rgb = new_col.rgb;
		}
		
		
		float edge_width = 0.64;
		float vertical_bias = 0.35;
		
		if (disintegration_pct >= 0.999) {
			discard;
		}
		if (col.a < 0.05) {
			discard;
		}
		if (disintegration_pct > 0.001) {
			vec2 px = floor(UV / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)));
			float base_n = bayer4(px) * 0.55 + hash12(floor(px * 0.5)) * 0.45;
			float v_grad = vertical_bias >= 0.0 ? (1.0 - UV.y) : UV.y;
			float n = mix(base_n, v_grad, abs(vertical_bias) * 0.35);
			float thr = disintegration_pct * (1.0 + edge_width);
			if (n < thr - edge_width) {
				discard;
			}
	}
	col.rgb *= v_modulate.rgb;
	col.a *= v_modulate.a;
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

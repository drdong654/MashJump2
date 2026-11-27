shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 blurred = textureLod(screen_texture, SCREEN_UV, 2.5);
	COLOR = vec4(mix(blurred.rgb, vec3(0.04, 0.03, 0.10), 0.48), 1.0);
}

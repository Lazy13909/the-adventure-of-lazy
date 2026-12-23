shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 5.0) = 2.5;
// The blurred picture is mixed with this color. Alpha = how much color.
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.45);

void fragment() {
	vec3 blurred = textureLod(screen_texture, SCREEN_UV, blur_amount).rgb;
	COLOR = vec4(mix(blurred, tint.rgb, tint.a), 1.0);
}

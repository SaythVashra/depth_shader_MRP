shader_type spatial;

render_mode unshaded, fog_disabled;

uniform sampler2D depth_texture : hint_depth_texture;
uniform float z_near = 0.05;
uniform float z_far = 30.0;

float lerp(float a, float b, float t) {
	return (1.0 - t) * a + b * t;
}

float inv_lerp(float a, float b, float v) {
	return (v - a) / (b - a);
}

float remap (float i_min, float i_max, float o_min, float o_max, float v) {
	float t = inv_lerp(i_min, i_max, v);
	return lerp(o_min, o_max, t);
}

void vertex() {
  	//POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);

	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;

	float linear_depth = -view.z;
	linear_depth = clamp(linear_depth / z_far, 0, 1);
	//linear_depth = remap(z_near, z_far, 0.0, 1.0, linear_depth);
	//linear_depth = z_near * z_far / (z_far - linear_depth * (z_near - z_far));

	ALBEDO = vec3(linear_depth);
}
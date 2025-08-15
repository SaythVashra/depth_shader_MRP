shader_type spatial;

uniform float z_near = 0.05;
uniform float z_far = 30.0;

varying vec4 world_position;

render_mode unshaded, cull_back, fog_disabled;

uniform sampler2D depth_texture : hint_depth_texture;

uniform sampler2D viewport_depth_texture : source_color, filter_nearest;
uniform mat4 camera_view_matrix;
uniform mat4 camera_projection_matrix;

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
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
    mat4 camera_view_project_matrix = camera_projection_matrix * camera_view_matrix;
	vec4 fragment_world_position = INV_VIEW_MATRIX * vec4(VERTEX, 1.0);
	
	vec4 fragment_view_pos = camera_view_matrix * world_position;
	fragment_view_pos.xyz /= fragment_view_pos.w;
	
	float fragment_linear_depth = -fragment_view_pos.z;
	fragment_linear_depth = clamp(fragment_linear_depth / z_far, 0, 1);
	
    vec4 camera_space_pos = camera_view_project_matrix * world_position;
	//camera_space_pos.z = 1. - camera_space_pos.z;
	
    vec3 shadow_uv = camera_space_pos.xyz / camera_space_pos.w;

    shadow_uv.xy = shadow_uv.xy * 0.5 + 0.5; // NDC to UV.
    shadow_uv.y = 1.0 - shadow_uv.y; // Invert Y axis.

    float shadow_map_depth = texture(viewport_depth_texture, shadow_uv.xy).r;
	
	vec3 green_color = vec3(0.0, 0.2, 0.025);
	
    if (shadow_map_depth < fragment_linear_depth) {
        discard;
		ALBEDO.rgb = green_color;
		//ALPHA = 0.25;
    } else {
        ALBEDO.rgb = green_color;
		//ALBEDO.rgb = vec3(shadow_map_depth);
		//ALBEDO.rgb = texture(viewport_depth_texture, UV).xxx;
    }
}
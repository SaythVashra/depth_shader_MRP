shader_type spatial;

uniform float z_near = 0.05;
uniform float z_far = 30.0;

varying vec3 world_position;

render_mode unshaded, cull_back;

uniform sampler2D depth_texture : hint_depth_texture;

uniform sampler2D viewport_depth_texture : source_color;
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
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    mat4 camera_view_project_matrix = camera_projection_matrix * camera_view_matrix;
	vec4 fragment_world_position = INV_VIEW_MATRIX * vec4(VERTEX, 1.0);
    vec4 camera_space_pos = camera_view_project_matrix * fragment_world_position;
    vec3 shadow_uv = camera_space_pos.xyz / camera_space_pos.w;

    vec4 camera_view_pos = camera_view_matrix * fragment_world_position;
    camera_view_pos.xyz /= camera_view_pos.w;

    float fragment_linear_depth = -camera_view_pos.z;
	//fragment_linear_depth = clamp(fragment_linear_depth / z_far, 0, 1);
    //fragment_linear_depth = remap(0., z_far, 0.0, 1.0, fragment_linear_depth);
    fragment_linear_depth =  z_near * z_far / (z_far - fragment_linear_depth * (z_near - z_far));

    shadow_uv.xyz = clamp(shadow_uv.xyz * 0.5 + 0.5, 0, 1); // NDC to UV.
    shadow_uv.y = 1.0 - shadow_uv.y; // Invert Y axis.

    highp float shadow_map_depth = texture(viewport_depth_texture, shadow_uv.xy).r;

    if (shadow_map_depth > fragment_linear_depth) {
        discard;
    } else {
        ALBEDO.rgb = vec3(fragment_linear_depth);
    }

	//ALBEDO.rgb = vec3(clamp(shadow_map_depth - fragment_linear_depth, 0, 1));
	//ALBEDO.rgb = texture(viewport_depth_texture, UV).xxx;
	//ALBEDO.rgb = vec3(UV.xy, fragment_linear_depth);
	//ALBEDO.rgb = fract(world_position).xyz;
}
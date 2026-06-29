shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

uniform vec2 player_pos = vec2(400.0, 300.0);

uniform float max_radius = 150.0;
uniform float frequency = 0.18;
uniform float speed = 8.0;
uniform float strength = 5.0;

uniform vec2 player_velocity = vec2(0.0);
uniform float wake_back_offset = 24.0;

void fragment() {
	
    vec2 pixel_pos = SCREEN_UV / SCREEN_PIXEL_SIZE;

    vec2 vel_dir = vec2(0.0);
	float vel_len = length(player_velocity);

	if (vel_len > 0.001) {
	    vel_dir = player_velocity / vel_len;
	}

	vec2 wake_center = player_pos - vel_dir * wake_back_offset;
	vec2 from_player = pixel_pos - wake_center;
	
    float d = length(from_player);

    vec2 dir = vec2(0.0);
    if (d > 0.001) {
        dir = from_player / d;
    }

    float outer_fade = 1.0 - smoothstep(max_radius * 0.45, max_radius, d);
    float inner_fade = smoothstep(8.0, 32.0, d);
    float fade = outer_fade * inner_fade;

    float wave = sin(d * frequency - TIME * speed);
    float offset_amount = wave * fade * strength;

    vec2 distorted_uv = SCREEN_UV + dir * offset_amount * SCREEN_PIXEL_SIZE;

    vec4 col = texture(screen_texture, distorted_uv);

    // Slight bright/dark shimmer so the ripple is visible even on flat colors.
    col.rgb += wave * fade * 0.035;

    COLOR = col;
}
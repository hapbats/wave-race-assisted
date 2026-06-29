shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform vec2 player_pos = vec2(400.0, 300.0);

uniform float max_radius = 80.0;
uniform float spacing = 12.0;
uniform float speed = 95.0;
uniform float thickness = 1.5;

uniform vec4 ripple_color : source_color = vec4(0.55, 0.85, 0.0, 0.15);

void fragment() {
    vec2 pixel_pos = FRAGCOORD.xy;

    float d = distance(pixel_pos, player_pos);

    float phase = mod(d - TIME * speed, spacing);
    float centered = abs(phase - spacing * 0.5);

    float ring = 1.0 - smoothstep(0.0, thickness, centered);

    float outer_fade = 1.0 - smoothstep(max_radius * 0.55, max_radius, d);
    float inner_fade = smoothstep(8.0, 28.0, d);
    float alpha = ring * outer_fade * inner_fade;

    COLOR = vec4(ripple_color.rgb, ripple_color.a * alpha);
}
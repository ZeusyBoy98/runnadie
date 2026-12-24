shader_type canvas_item;

uniform sampler2D noise;
uniform vec4 line_color : source_color = vec4(1.0);
uniform float hole_radius : hint_range(0.0, 1.0) = 0.34;
uniform float hole_smoothness : hint_range(0.0, 1.0) = 0.2;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 dir = UV - vec2(0.5);
	float dist = length(dir);
	
	float ring = 0.25 + 0.2 * fract(floor(TIME * 12.0) * 0.618);
	float n = texture(noise, vec2(0.5) + dir / max(dist, 0.001) * ring).r;
	float line = smoothstep(0.5, 0.7, n);
	float hole = smoothstep(hole_radius, hole_radius + hole_smoothness, dist);
	COLOR = vec4(line_color.rgb, line_color.a * line * hole * intensity);
}

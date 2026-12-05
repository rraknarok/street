shader_type canvas_item;
render_mode unshaded;

uniform float strength : hint_range(0.0, 1.0) = 0.8;

void fragment() {
	vec2 pixel = floor(UV * vec2(1440.0, 900.0));
	float grain = fract(sin(dot(mod(pixel, 251.0), vec2(12.9898, 78.233))) * 43758.5453);
	vec2 centered = UV * 2.0 - 1.0;
	float corners = smoothstep(0.63, 1.41, length(centered));
	vec3 pigment = mix(vec3(0.15, 0.17, 0.15), vec3(0.99, 0.90, 0.70), step(0.48, grain));
	pigment = mix(pigment, vec3(0.18, 0.19, 0.15), corners);
	COLOR = vec4(pigment, (abs(grain - 0.5) * 0.12 + corners * 0.17) * strength);
}

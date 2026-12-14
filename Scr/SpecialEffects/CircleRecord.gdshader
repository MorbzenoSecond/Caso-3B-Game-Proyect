shader_type canvas_item;

uniform float radius : hint_range(0.0,0.5) = 0.5;
uniform float smoothness : hint_range(0.0, 0.1) = 0.01;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered);
	float alpha = 1.0 - smoothstep(radius-smoothness, radius, dist);
	COLOR.a *= alpha;
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

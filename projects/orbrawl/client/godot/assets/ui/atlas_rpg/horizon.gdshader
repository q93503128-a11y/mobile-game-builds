shader_type canvas_item;

// Local coordinates keep the diagonal seam independent of the art's crop.
varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float distance_from_seam = local_pos.x + 0.22 * local_pos.y;
	COLOR.a *= smoothstep(22.0, 102.0, distance_from_seam);
}

shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
void fragment() {
	float rim = pow(1.0 - max(0.0, dot(NORMAL,VIEW)), 2.6);
	ALBEDO = vec3(0.1,0.86,1.0);
	ALPHA = 0.07 + 0.87*rim;
}

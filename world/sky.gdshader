shader_type sky;

uniform bool summer;
void sky() {
	float h = clamp(EYEDIR.y * 1.65 + 0.09, 0.0, 1.0);
	vec3 high = summer ? vec3(0.018, 0.37, 0.91) : vec3(0.031, 0.25, 0.81);
	vec3 low = summer ? vec3(0.76, 0.99, 0.95) : vec3(0.82, 0.94, 1.0);
	vec3 mid = summer ? vec3(0.055, 0.69, 0.98) : vec3(0.10, 0.58, 1.0);
	vec3 c = mix(low,mid,smoothstep(0.0,0.42,h));
	c = mix(c,high,smoothstep(0.25,1.0,h));
	float s = distance(EYEDIR,normalize(vec3(0.54,0.26,-1.0)));
	c += vec3(0.50,0.25,0.08)*exp(-6.0*s);
	COLOR = mix(c,vec3(1.0,1.0,0.86),1.0-smoothstep(0.070,0.074,s));
}

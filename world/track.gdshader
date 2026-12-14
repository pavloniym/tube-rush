shader_type spatial;
render_mode cull_disabled;
uniform bool summer;
uniform vec3 snow : source_color = vec3(0.83,0.934,1.0);
uniform vec3 ice : source_color = vec3(0.56,0.812,0.984);
uniform vec3 water : source_color = vec3(0.025,0.64,0.86);
uniform vec3 shallow : source_color = vec3(0.047,0.878,0.926);

float hash(vec2 p) {
	return fract(52.982 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

void fragment() {
	vec2 p = UV;
	float x = abs(p.x);
	float line = abs(x - 1.6);
	float side = smoothstep(4.10,5.25,x);
	float wobble = 0.5*sin(p.y*1.6 + p.x) + 0.22*sin(p.y*3.1);
	vec3 c;
	if (summer) {
		float t = TIME*1.6;
		float wave = sin(2.4*p.x + cos(p.y*0.68+t*0.37)) * sin(p.y*1.1 + t);
		c = mix(water,shallow,0.3 + 0.16*wave + side*0.5);
		vec2 q = vec2(p.x*1.3, (p.y+t)*0.43);
		q.y += sin(p.x*4.0+TIME)*0.12;
		float fleck = hash(floor(q));
		float l = length((fract(q)-0.5)*vec2(1.2,12.0));
		c = mix(c, vec3(0.65,0.98,1.0), (1.0-smoothstep(0.18,0.30,l))*step(0.57,fleck)*0.76);
		float foam = smoothstep(4.44,4.62,x+0.38*wobble+wave*0.09);
		c = mix(c,vec3(0.83,1.0,0.97),foam*0.93);
		c = mix(c,vec3(0.48,0.98,1.0),0.52*(1.0-smoothstep(0.03,0.085,line))*smoothstep(-0.4,0.1,cos(p.y*1.05)));
		ROUGHNESS = 0.38;
	} else {
		c = mix(snow,ice,0.09 + 0.045*sin(p.x*7.0 + wobble*0.14) + 0.1*cos(p.x*2.0) + side*0.58);
		float lane = abs(mod(p.x+1.6,3.2)-1.6);
		c = mix(c,ice, (1.0-smoothstep(0.0,0.06,abs(lane-0.64)))*0.25);
		c = mix(c,ice, (1.0-smoothstep(0.04,0.082,line))*smoothstep(-0.33,0.0,cos(p.y*1.1))*0.92);
		vec2 cell = vec2(p.x*3.2,p.y*1.1);
		float spark = hash(floor(cell));
		float dot_shape = length((fract(cell)-0.5)*vec2(1.0,1.6));
		c += step(0.83,spark)*(1.0-smoothstep(0.0,0.15,dot_shape))*0.24;
		ROUGHNESS = 0.94;
	}
	ALBEDO = c;
}

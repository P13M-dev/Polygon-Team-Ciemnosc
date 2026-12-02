shader_type canvas_item;
uniform float d=0.0;
uniform float d2=0.0;
uniform vec3 c: source_color;
float random (int a) {
    return fract(sin(dot(vec2(float(a)*1.4+0.5,float(a)*0.6),
                         vec2(12.9898,78.233)))*
        43758.5453123);
}

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uv2=vec2(0.5,0.5)+(5.0-d*4.0)*(UV-vec2(0.5,0.5));
	int c0=int(floor(UV.x*100.0));
	int c1=c0+1;
	float coof=fract(UV.x*100.0);
	float h=random(c0)*coof+random(c1)*(1.0-coof);
	if (d2*uv2.y<0.5+0.1*h){
		COLOR=texture(TEXTURE,uv2);
	}
	else{
		COLOR=vec4(c,texture(TEXTURE,uv2).a);
	}
	COLOR.a*=(1.0-d);
}

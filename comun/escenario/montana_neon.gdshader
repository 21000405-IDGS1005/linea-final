shader_type spatial;

uniform vec4 color_base : source_color = vec4(0.03, 0.035, 0.08, 1.0);
uniform vec4 color_borde : source_color = vec4(0.62, 0.3, 1.0, 1.0);
uniform float intensidad = 2.5;
uniform float potencia = 2.5;

void fragment() {
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), potencia);
	ALBEDO = color_base.rgb;
	ROUGHNESS = 0.8;
	EMISSION = color_borde.rgb * borde * intensidad;
}

shader_type spatial;

uniform vec4 color_fondo : source_color = vec4(0.02, 0.025, 0.06, 1.0);
uniform vec4 color_linea : source_color = vec4(0.0, 0.94, 1.0, 1.0);
uniform float tamano_celda = 6.0;
uniform float grosor_pixeles = 1.6;
uniform float intensidad = 3.0;

varying vec3 posicion_mundo;

void vertex() {
	posicion_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 celda = posicion_mundo.xz / tamano_celda;
	vec2 distancia = abs(fract(celda - 0.5) - 0.5) / (fwidth(celda) * grosor_pixeles);
	float linea = 1.0 - clamp(min(distancia.x, distancia.y), 0.0, 1.0);
	ALBEDO = color_fondo.rgb;
	METALLIC = 0.6;
	ROUGHNESS = 0.35;
	EMISSION = color_linea.rgb * linea * intensidad;
}

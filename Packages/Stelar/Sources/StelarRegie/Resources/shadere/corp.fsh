// Metal luminat: lumina lumii, două lumini apropiate, reflexia mediului și emisia proprie.
// a_p = cos, sin (rotire), albire, emisie; a_q = deplasarea reflexiei x, y, luminozitate, opacitate
// a_l1, a_l2 = poziția luminii în pagină, înălțime, cădere; a_c1, a_c2 = culoarea ei
void main() {
    vec4 c = texture2D(u_texture, v_tex_coord);
    vec3 m = texture2D(u_harta, v_tex_coord).rgb;
    vec2 q = m.xy * 2.0 - 1.004;
    vec3 n = normalize(vec3(q, sqrt(max(0.04, 1.0 - dot(q, q)))));
    float e = clamp((m.z - 0.51) * 2.04, 0.0, 1.0);
    float g = min(m.z * 2.04, 1.0) * (1.0 - step(0.503, m.z));
    vec2 w = vec2(n.x * a_p.x - n.y * a_p.y, n.x * a_p.y + n.y * a_p.x);
    float k = max(0.0, dot(vec3(w, n.z), u_soare.xyz));
    vec3 r = texture2D(u_mediu, clamp(w * 0.44 + 0.5 + a_q.xy, 0.01, 0.99)).rgb;
    float f = 1.0 - n.z;
    vec2 d1 = (a_l1.xy - v_tex_coord) * u_pagina;
    vec2 d2 = (a_l2.xy - v_tex_coord) * u_pagina;
    float s1 = 1.0 / (1.0 + dot(d1, d1) * a_l1.w);
    float s2 = 1.0 / (1.0 + dot(d2, d2) * a_l2.w);
    float i1 = max(0.0, dot(n, normalize(vec3(d1, a_l1.z))));
    float i2 = max(0.0, dot(n, normalize(vec3(d2, a_l2.z))));
    float h1 = i1 * i1; h1 = h1 * h1; h1 = h1 * h1;
    float h2 = i2 * i2; h2 = h2 * h2; h2 = h2 * h2;
    vec3 lum = u_ambient.rgb + u_culoare.rgb * k + a_c1.rgb * (i1 * s1) + a_c2.rgb * (i2 * s2);
    vec3 luc = r * (0.34 + 1.5 * f * f) * u_ambient.a + a_c1.rgb * (h1 * s1 * 0.8) + a_c2.rgb * (h2 * s2 * 0.8) + u_culoare.rgb * (pow(k, 18.0) * 0.5);
    vec3 o = (c.rgb * lum + luc * (g * c.a)) * a_q.z + c.rgb * (e * a_p.w);
    o = mix(o, vec3(c.a), a_p.z);
    gl_FragColor = vec4(o, c.a) * a_q.w;
}

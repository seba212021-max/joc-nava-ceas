// Metal luminat: lumina lumii, două lumini apropiate, reflexia mediului și emisia proprie.
// a_p = cos, sin (rotire), albire, emisie; a_q = deplasarea reflexiei x, y, luminozitate, opacitate
// a_c1.w = vopsea: 0 originală, 1 metal lichid, 2 culoare, de la 3 în sus auroră, cu faza ei 0…1; a_c2.w = culoarea, împachetată (r + 64 g + 4096 b), iar la auroră mijlocul cadrului
// a_l1, a_l2 = poziția luminii în pagină, înălțime, cădere; a_c1, a_c2 = culoarea ei
void main() {
    vec4 c = texture2D(u_texture, v_tex_coord);
    vec3 m = texture2D(u_harta, v_tex_coord).rgb;
    vec2 q = m.xy * 2.0 - 1.004;
    vec3 n = normalize(vec3(q, sqrt(max(0.04, 1.0 - dot(q, q)))));
    float e = clamp((m.z - 0.51) * 2.04, 0.0, 1.0);
    float g = min(m.z * 2.04, 1.0) * (1.0 - step(0.503, m.z));
    float v = min(a_c1.w, 1.0) * (1.0 - e);
    float l = v * step(a_c1.w, 1.5);
    vec3 t = vec3(mod(a_c2.w, 64.0), mod(floor(a_c2.w / 64.0), 64.0), floor(a_c2.w / 4096.0)) / 42.0;
    float h = step(2.5, a_c1.w);
    float j = (a_c1.w - 3.0) * 6.2831853;
    vec2 z = v_tex_coord * u_pagina - vec2(mod(a_c2.w, 256.0), floor(a_c2.w / 256.0)) * 4.0;
    float x = 0.5 + 0.5 * sin(z.y * 0.13 + z.x * 0.05 - j + 1.4 * sin(z.x * 0.10 + j));
    vec3 u = mix(mix(vec3(0.36, 1.10, 0.80), vec3(0.30, 0.74, 1.22), smoothstep(0.05, 0.55, x)), vec3(0.84, 0.54, 1.22), smoothstep(0.52, 0.98, x));
    t = mix(t, u, h);
    float y = dot(c.rgb, vec3(0.30, 0.59, 0.11));
    c.rgb = mix(c.rgb, t * mix(y * 1.18 + 0.03 * c.a, y * 0.55 + 0.05 * c.a, l), v * mix(0.86, 1.0, l));
    g = mix(g, 1.0, max(l, 0.72 * h * v));
    vec2 w = vec2(n.x * a_p.x - n.y * a_p.y, n.x * a_p.y + n.y * a_p.x);
    float k = max(0.0, dot(vec3(w, n.z), u_soare.xyz));
    vec3 r = texture2D(u_mediu, clamp(w * mix(0.44, 0.62, l) + 0.5 + a_q.xy * (1.0 + 3.0 * l), 0.01, 0.99)).rgb;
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
    vec3 luc = r * (0.34 + 0.62 * l + 1.5 * f * f) * u_ambient.a + a_c1.rgb * (h1 * s1 * 0.8) + a_c2.rgb * (h2 * s2 * 0.8) + u_culoare.rgb * (pow(k, 18.0) * 0.5);
    vec3 o = (c.rgb * lum + luc * (g * c.a)) * a_q.z + c.rgb * (e * a_p.w);
    o += u * (h * v * c.a * (0.05 + 0.16 * y));
    o = mix(o, vec3(c.a), a_p.z);
    gl_FragColor = vec4(o, c.a) * a_q.w;
}

// Fascicul de plasmă, strat aditiv. a_p = grosime 0…1, timp, intensitate, asprime; a_q = culoare, opacitate; opacitate 2 = flacără, cu vârful rupt în limbi
void main() {
    float x = (v_tex_coord.x * 2.0 - 1.0);
    float y = v_tex_coord.y;
    float gat = 0.34 + 0.66 * smoothstep(0.0, 0.20, y);
    float n1 = texture2D(u_texture, fract(vec2(x * 0.22 + 0.5, y * 1.1 - a_p.y * 2.7))).r - 0.5;
    float n2 = texture2D(u_texture, fract(vec2(x * 0.34 / gat + 0.2, y * 1.5 - a_p.y * 3.9))).g;
    float n3 = texture2D(u_texture, fract(vec2(x * 0.62 / gat + 0.7 + n1 * 0.10, y * 0.8 - a_p.y * 2.1))).r;
    float w = max(0.004, a_p.x * 0.46 * gat);
    float d = abs(x + n1 * 0.13 * a_p.w * a_p.x * gat) / w;
    float miez = exp(-d * d * 7.5);
    float corp = exp(-d * d * 1.7);
    float manta = exp(-d * d * 0.55);
    float vine = 1.0 - clamp(abs(n3 - 0.5) * 9.0, 0.0, 1.0);
    float fir = (n2 * n2 * 1.5 + vine * 0.85) * manta * a_p.w;
    float fer = 1.0 - x * x; fer = fer * fer;
    vec3 c = vec3(1.0) * (miez + vine * corp * 0.38) + a_q.rgb * (corp * 0.80 + fir * 0.75) + a_q.rgb * a_q.rgb * (manta * 0.55);
    float cap = smoothstep(0.0, 0.05, y);
    float limba = 1.0 - smoothstep(0.52, 0.86, y + abs(x) * 0.22 + (n2 - 0.4) * 0.55);
    float varf = mix(1.0, limba, step(1.5, a_q.a));
    gl_FragColor = vec4(c * a_p.z * cap * fer * varf * min(a_q.a, 1.0), 1.0);
}

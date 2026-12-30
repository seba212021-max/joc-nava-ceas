// Fascicul de plasmă, strat aditiv. a_p = grosime 0…1, timp, intensitate, asprime; a_q = culoare, opacitate
void main() {
    float x = (v_tex_coord.x * 2.0 - 1.0);
    float y = v_tex_coord.y;
    float n1 = texture2D(u_texture, fract(vec2(x * 0.22 + 0.5, y * 1.1 - a_p.y * 2.7))).r - 0.5;
    float n2 = texture2D(u_texture, fract(vec2(x * 0.5 + 0.2, y * 2.3 - a_p.y * 4.4))).g;
    float w = max(0.004, a_p.x * 0.40);
    float d = abs(x + n1 * 0.16 * a_p.w * a_p.x) / w;
    float miez = exp(-d * d * 1.7);
    float corp = exp(-d * d * 0.42);
    float halo = exp(-abs(x) / (w * 2.4 + 0.02)) * (1.0 - smoothstep(0.62, 1.0, abs(x)));
    float fir = pow(n2, 2.4) * corp * a_p.w;
    vec3 c = vec3(1.0) * miez + a_q.rgb * (corp * 0.72 + fir * 0.95 + halo * 0.42);
    float cap = smoothstep(0.0, 0.035, y);
    gl_FragColor = vec4(c * a_p.z * cap * a_q.a, 1.0);
}

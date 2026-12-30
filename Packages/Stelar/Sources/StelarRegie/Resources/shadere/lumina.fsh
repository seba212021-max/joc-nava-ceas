// Strat aditiv: alfa este mereu 1, ca rezultatul să fie același oricum ar aduna SpriteKit culorile.
void main() {
    gl_FragColor = vec4(texture2D(u_texture, v_tex_coord).rgb * v_color_mix.rgb, 1.0);
}

// "Punch" shader v2: an equalizer for the foggy laptop panel.
// Format follows Hyprland's example/screenShader.frag.
// Edit the KNOBS, save, then run:  panel-shader.sh reload
#version 300 es
precision mediump float;

in vec2 v_texcoord;                       // where on screen this pixel is
layout(location = 0) out vec4 fragColor;  // the colour we hand back
uniform sampler2D tex;                    // the finished screen image

// ===================== KNOBS =====================
// Neutral values (no change): points 0.0 / 1.0, everything else 1.0

const float BLACK_POINT = 0.32;  // raise (0.0-0.3) to turn dark greys into black
const float WHITE_POINT = 1.12;  // lower (0.7-1.0) to turn light greys into white
const float GAMMA       = 1.70;  // above 1 darkens midtones, below 1 brightens them
const float CONTRAST    = 1.00;  // brightness contrast only, so colours keep their hue
const float SATURATION  = 1.00;  // colour strength (1.0 = original colours)

// White balance: to remove a yellow cast, raise blue (or lower red + green)
const float RED_GAIN    = 1.00;
const float GREEN_GAIN  = 1.00;
const float BLUE_GAIN   = 1.10;
// =================================================

// How bright the eye sees red, green and blue (green brightest, blue darkest)
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

void main() {
    vec4 pix = texture(tex, v_texcoord);
    vec3 c = pix.rgb;

    // 1. Levels: stretch the range BLACK_POINT..WHITE_POINT to fill 0..1
    c = clamp((c - BLACK_POINT) / (WHITE_POINT - BLACK_POINT), 0.0, 1.0);

    // 2. Gamma: bend the midtones
    c = pow(c, vec3(GAMMA));

    // 3. White balance: scale each colour channel
    c *= vec3(RED_GAIN, GREEN_GAIN, BLUE_GAIN);

    // 4. Contrast on brightness only. Version 1 stretched red, green and blue
    //    separately, which pushed warm colours towards yellow. Here we stretch
    //    the brightness, then scale the colour to match, so the hue stays put.
    float y = dot(c, LUMA);
    float yNew = clamp((y - 0.5) * CONTRAST + 0.5, 0.0, 1.0);
    c *= (y > 0.0001) ? (yNew / y) : 0.0;

    // 5. Saturation: move away from (or towards) this pixel's grey
    float grey = dot(c, LUMA);
    c = mix(vec3(grey), c, SATURATION);

    fragColor = vec4(clamp(c, 0.0, 1.0), pix.a);
}

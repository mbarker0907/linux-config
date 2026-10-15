// "Punch" shader v4: an equalizer for the foggy laptop panel.
// Format follows Hyprland's example/screenShader.frag.
// Edit the KNOBS, save, then run:  ~/.config/hypr/shaders/panel-shader.sh reload
#version 300 es
precision highp float;

in vec2 v_texcoord;                       // where on screen this pixel is
layout(location = 0) out vec4 fragColor;  // the colour we hand back
uniform sampler2D tex;                    // the finished screen image

// ===================== KNOBS =====================
// Neutral values (no change): points 0.0 / 1.0, SHARPEN 0.0, everything else 1.0

const float BLACK_POINT = 0.27;  // raise (0.0-0.3) to turn dark greys into black
const float WHITE_POINT = .95;  // lower (0.7-1.0) to turn light greys into white
const float GAMMA       = 1.10;  // above 1 darkens midtones, below 1 brightens them
const float CONTRAST    = 1.00;  // brightness contrast only, so colours keep their hue
const float SATURATION  = 1.20;  // colour strength (1.0 = original colours)
const float PRESERVE_HUE = 0.6;  // levels + gamma on: 0.0 = each colour separately (old),
                                 // 1.0 = hue-safe, so dark colours keep their hue

// Sharpening (unsharp mask)
const float SHARPEN     = 0.8;  // strength: 0 = off; try 0.5-1.5 (too high = halos)
const float RADIUS      = 1.5;   // how far (in pixels) to look for edges: 1.0-3.0
                                 // bigger = works on soft, upscaled comic scans

// White balance: to remove a yellow cast, raise blue (or lower red + green)
const float RED_GAIN    = 0.95;
const float GREEN_GAIN  = 1.00;
const float BLUE_GAIN   = 1.00;
// =================================================

// How bright the eye sees red, green and blue (green brightest, blue darkest)
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

void main() {
    vec4 pix = texture(tex, v_texcoord);
    vec3 c = pix.rgb;

    // 0. Sharpen (unsharp mask): average 4 pixels around this one (a small
    //    blur), then push this pixel away from that average. Edges and ink
    //    lines get crisper; flat areas don't change.
    if (SHARPEN > 0.0) {
        vec2 px = RADIUS / vec2(textureSize(tex, 0));  // RADIUS pixels, in screen units
        vec3 blur = ( texture(tex, v_texcoord + vec2(px.x, 0.0)).rgb
                    + texture(tex, v_texcoord - vec2(px.x, 0.0)).rgb
                    + texture(tex, v_texcoord + vec2(0.0, px.y)).rgb
                    + texture(tex, v_texcoord - vec2(0.0, px.y)).rgb ) * 0.25;
        c = clamp(c + (c - blur) * SHARPEN, 0.0, 1.0);
    }

    // 1+2. Levels and gamma, done two ways and blended by PRESERVE_HUE.
    //  a) Per channel (the old way): red, green and blue are each stretched on
    //     their own. In a dark purple, blue can fall below BLACK_POINT and get
    //     cut to zero while red survives, so the purple turns red.
    vec3 perChannel = pow(clamp((c - BLACK_POINT) / (WHITE_POINT - BLACK_POINT), 0.0, 1.0),
                          vec3(GAMMA));
    //  b) Hue-safe: take the pixel's strongest channel (its "value"), apply
    //     levels and gamma to that one number, then scale red, green and blue
    //     by the same amount. Their mix (the hue) stays the same.
    float v = max(c.r, max(c.g, c.b));
    float vNew = pow(clamp((v - BLACK_POINT) / (WHITE_POINT - BLACK_POINT), 0.0, 1.0), GAMMA);
    vec3 hueSafe = (v > 0.0001) ? c * (vNew / v) : vec3(0.0);
    c = mix(perChannel, hueSafe, PRESERVE_HUE);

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

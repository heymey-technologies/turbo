// Android launcher icons from the HeyMey logo (BOLT-0135). Run: node tools/design/android-icons.mjs
// Legacy icons: the round logo (Icon-512.png). Adaptive icons (Android 8+): the full-bleed maskable logo as the
// foreground on a warm ivory background, so launchers can crop it to any shape.
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { createRequire } from "node:module";
const require = createRequire(import.meta.url);
const { PNG } = require("pngjs");

const RES = new URL("../../apps/mobile/android/app/src/main/res/", import.meta.url);
const ICONS = new URL("../../apps/mobile/web/icons/", import.meta.url);

function shrink(p, size) {
  const f = p.width / size;
  const out = new PNG({ width: size, height: size });
  for (let y = 0; y < size; y++)
    for (let x = 0; x < size; x++) {
      const sx0 = Math.floor(x * f), sx1 = Math.min(p.width, Math.ceil((x + 1) * f));
      const sy0 = Math.floor(y * f), sy1 = Math.min(p.height, Math.ceil((y + 1) * f));
      const acc = [0, 0, 0, 0];
      let n = 0;
      for (let sy = sy0; sy < sy1; sy++)
        for (let sx = sx0; sx < sx1; sx++) {
          const i = (sy * p.width + sx) * 4, a = p.data[i + 3];
          acc[0] += p.data[i] * a; acc[1] += p.data[i + 1] * a; acc[2] += p.data[i + 2] * a; acc[3] += a; n++;
        }
      const o = (y * size + x) * 4;
      for (let k = 0; k < 3; k++) out.data[o + k] = acc[3] ? Math.round(acc[k] / acc[3]) : 0;
      out.data[o + 3] = Math.round(acc[3] / n);
    }
  return out;
}

const round = PNG.sync.read(readFileSync(new URL("Icon-512.png", ICONS)));
const maskable = PNG.sync.read(readFileSync(new URL("Icon-maskable-512.png", ICONS)));
const sizes = { mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192 };
for (const [d, s] of Object.entries(sizes)) {
  const dir = new URL(`mipmap-${d}/`, RES);
  mkdirSync(dir, { recursive: true });
  writeFileSync(new URL("ic_launcher.png", dir), PNG.sync.write(shrink(round, s)));
  // Adaptive foreground is 108dp with a 72dp safe zone: 2.25x the legacy 48dp size.
  writeFileSync(new URL("ic_launcher_foreground.png", dir), PNG.sync.write(shrink(maskable, Math.round(s * 2.25))));
}
const any = new URL("mipmap-anydpi-v26/", RES);
mkdirSync(any, { recursive: true });
writeFileSync(
  new URL("ic_launcher.xml", any),
  `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
`,
);
writeFileSync(
  new URL("values/ic_launcher_background.xml", RES),
  `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#F7F4EE</color>
</resources>
`,
);
console.log("android icons written");

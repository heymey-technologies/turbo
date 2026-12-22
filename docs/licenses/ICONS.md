# Icon artwork licences (release 31)

Decision: the 3D look is drawn in code, not shipped as image files. `HmGlyph3d` layers a drop shadow, a
light-to-deep gradient body and a glossy highlight over a glyph from Flutter's Material Icons font. Added to the
APK: 0 bytes of new assets (the glyph font was already bundled; the painting is a few KB of Dart).

| Source | Licence | Used? | Why |
| --- | --- | --- | --- |
| Material Icons (Google) | Apache-2.0 | Yes, glyph outlines only | Already in the app. Commercial use allowed, no attribution on screen. |
| Microsoft Fluent Emoji 3D | MIT | No | Good 3D look, but full-colour PNG per icon (tens of KB each); about 45 files would pass 1 MB and could not follow our palette, light and dark. |
| Google Noto Emoji | Apache-2.0 | No | Flat emoji style, not the modern 3D look asked for. |
| Phosphor duotone | MIT | No | Duotone line icons, no depth. |
| Streamline free sets | Licence varies by pack and often needs attribution | No | Attribution terms rule it out. |

The licence texts above are stated from the published licences as known when this was written. They were not
re-downloaded in this build environment (no network use), so re-check the upstream LICENSE file before adding any
of those sets later.

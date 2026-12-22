# Cosmetics assets and licences

Release R31 added tiered frames, avatar backgrounds and the Pro and Sparks swipe screens. Everything is drawn in code
with `CustomPainter` and gradients, so no image, Rive, Lottie or font file was added and the APK size is unchanged.

| Item | Where | Source | Licence |
| --- | --- | --- | --- |
| Frame tiers (ring sweep, glow, travelling highlight, sparks) | `dart/hm_design/lib/src/widgets/avatar_decor.dart` | Written for HeyMey | HeyMey Technologies, internal |
| Avatar backgrounds (gradient, dots, waves, rays, grid, aurora) | same file | Written for HeyMey | HeyMey Technologies, internal |
| Snapping carousel | `dart/hm_design/lib/src/widgets/snap_carousel.dart` | Written for HeyMey, uses Flutter `PageView` | HeyMey Technologies, internal (Flutter is BSD-3-Clause) |
| Soft gem on plan cards | `dart/hm_features/lib/src/store/presentation/pricing/pro_plan_carousel.dart` | Written for HeyMey | HeyMey Technologies, internal |
| Seed names and colours for backgrounds and frames | `infra/supabase/sql/060_seed_cosmetics_r31.sql` | Written for HeyMey | HeyMey Technologies, internal |

If a later change adds a third-party asset (a Rive or Lottie file, a font, an icon pack), add a row here first with the
source link, the exact licence and the commit it was taken from. Permissive licences only (MIT, BSD, Apache-2.0, CC0,
CC-BY with credit). Never copy art from another app.

Firewall note: backgrounds and Pro frames are free to Pro learners and are never priced. The legendary frame is bought
with Sparks only. No game pays out any of these items.

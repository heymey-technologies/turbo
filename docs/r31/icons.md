# Icon set (R31)

Code: `dart/hm_design/lib/src/widgets/hm_icon.dart`. Licences: `docs/licenses/ICONS.md`.

- `HmIconName`: like, comment, repost, save, share, message, the reactions support, love, insightful, funny, sad,
  and the bottom bar names today, map, create, alerts, play. Each has `inactive` (flat, muted) and `active` (3D) glyphs.
- `HmIcon(name, active:, size:)`: passive picture. Put the spoken label on the control around it.
- `HmIconButton(name:, onTap:, active:, count:, label:, burst:)`: 48 dp target, label "Name, count", selected state.
  Turning active plays a 280 ms spring pop and a six-spark burst, with a selection haptic on tap. Calm Mode, Lite Mode,
  OS reduce-motion and the Exam Hall swap state with no animation and no sparks.
- `HmGlyph3d(icon:, color:)`: the layered 3D glyph, also used by the reaction picker and summary.
- `HmGroupTile(icon:, tint:, size:, label:)`: rounded-square gradient tile for group icons.

Applied to: post action bar (react, comment, repost, save, share), reaction picker and summary, top-bar chat icon,
and group avatars (`SquadIconAvatar` in picker, list, chat header, profile).

Group icons keep the 16 server keys in `SQUAD_ICONS`. Adding keys would change `defaultIconFor` for existing
groups (it indexes by list length) and needs a server change, so the set stays at 16 with new artwork.

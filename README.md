# Adharva's Tennis  (Godot 4.3 · Android)

A 3D tennis game vs the computer. Portrait mode, simple touch controls.

## Controls
- **Left side of screen:** touch and drag = run. While you swing, the direction you hold decides the shot
  (left/right = aim, forward = harder and deeper, back = soft and short).
- **Right side of screen:** tap = swing. Time it when the ball is close to you!
- **Serving:** tap once to toss the ball, tap again when it is high to hit it.
- Android back button returns to the menu.
- On a computer: arrow keys / WASD to move, Space to swing (or use the mouse as a finger).

Rules: real tennis scoring (15-30-40, deuce/advantage), two serves, faults, net, out, double bounce.
The menu lets you choose opponent level (Easy/Medium/Hard) and match length (1/3/5 games).

## Get the APK (GitHub Actions)
1. Create a new GitHub repo and push this whole folder to it (branch `main`).
2. Open the repo's **Actions** tab. The *Build Android APK* workflow runs on every push (or press *Run workflow*).
3. When it finishes, download the APK from either:
   - **Releases → "Latest build"** (easiest on a phone), or
   - the run page → **Artifacts → AdharvasTennis-apk** (zip).
4. On the phone allow "install unknown apps" for your browser/file manager and install it.

The APK is signed with `keystore/adharva-debug.keystore`, so new builds install *over* the old one.
This is fine for testing and sharing. For Google Play you will need your own release keystore kept private.

## Customising (where to change things)
| Want to change…                         | Edit                                    |
|-----------------------------------------|-----------------------------------------|
| Speeds, ball bounce, difficulty, colours, names, camera, match length | `scripts/config.gd` |
| App name, package id, version number    | `export_presets.cfg` (`package/name`, `package/unique_name`, `version/code`, `version/name`) and `project.godot` (`config/name`) |
| App icon + menu logo                    | `python3 tools/make_icons.py photo.jpg [face_x face_y]` or replace the PNGs in `icons/` and `icon.png` |
| Player look (body, racket)              | `scripts/character.gd`                  |
| Court, net, fences, sky                 | `scripts/court.gd`                      |
| Computer opponent behaviour             | `_update_ai` in `scripts/tennis_match.gd` |
| Shot aim / power / timing rules         | `_rally_hit` and `_do_serve` in `scripts/tennis_match.gd` |
| Menu screen                             | `scripts/menu.gd`                       |
| Sounds                                  | replace the WAV files in `audio/`       |

Tip: every time you raise `version/code` in `export_presets.cfg`, Android treats it as an update.

## Open in Godot
Install Godot 4.3, choose **Import**, and pick `project.godot`. Press F5 to play on your computer.
`tools/sim_test.tscn` is a headless self-test (a bot plays the CPU).

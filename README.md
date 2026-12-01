# KOSTASTROPHE

KOSTASTROPHE is an offline, single-player 2D physics stacking game built with Godot 4.6.3 and GDScript for a Computer Graphics course project. It is based on *pindahan anak kos*, the experience of moving out of student lodging in Indonesia. You load everyday belongings onto a parked pickup one piece at a time. The load tilts the bed, so choosing a landing spot means thinking about both the stack and the balance of the whole truck.

## Contents

- [Run the game](#run-the-game)
- [How to play](#how-to-play)
- [Game modes](#game-modes)
- [Cargo catalog](#cargo-catalog)
- [How the game works](#how-the-game-works)
- [Project structure](#project-structure)
- [Build and export](#build-and-export)
- [Verification and troubleshooting](#verification-and-troubleshooting)
- [Asset and engine licenses](#asset-and-engine-licenses)

## Run the game

The desktop releases include the Godot runtime. You can play them offline without installing the editor.

| Platform | Release | How to open it |
| --- | --- | --- |
| macOS, Apple Silicon and Intel | [Kostastrophe-macOS.zip](https://github.com/NafisNaufal/komputer-grafis/releases/latest/download/Kostastrophe-macOS.zip) | Extract the archive and open `KOSTASTROPHE.app`. |
| Windows x86-64 | [Kostastrophe.exe](https://github.com/NafisNaufal/komputer-grafis/releases/latest/download/Kostastrophe.exe) | Double-click the executable. |
| Linux x86-64 | [Kostastrophe.x86_64](https://github.com/NafisNaufal/komputer-grafis/releases/latest/download/Kostastrophe.x86_64) | Open a terminal in the download folder and run the commands below. |

```sh
chmod +x Kostastrophe.x86_64
./Kostastrophe.x86_64
```

On macOS, the release uses an ad hoc signature. If macOS blocks a trusted copy, try opening it once, then use **System Settings → Privacy & Security → Open Anyway**. [Godot’s macOS launch guide](https://docs.godotengine.org/en/4.6/tutorials/export/running_on_macos.html)

To run from source, open Godot 4.6.3, import [project.godot](project.godot) in the Project Manager, open the project, and press **F5**. The main scene is [main.tscn](main.tscn).

## How to play

1. Choose a mode on the main menu. The game starts in Bahasa Indonesia on a fresh profile. Use **Switch to English** or **Ganti ke Indonesia** to change the interface and cargo names.
2. Move and rotate the item above the truck. The dashed line is a visual guide for the drop. The **Up Next** panel shows the cargo that follows.
3. Drop the item and wait for it to count toward **Cargo Secured**. The next item then becomes available at the same horizontal aim position, with rotation reset.
4. Keep the load balanced. The **Pickup Tilt** gauge shows which way the bed leans. A low, wide base gives later items room to land. A heavy item close to the center changes the tilt less than the same item near the edge.
5. When a run ends, choose **Play again** to restart the same mode or **Main menu** to select a different one.

| Key | Action |
| --- | --- |
| **A / D** | Move the held item left or right. Hold the key to keep moving. |
| **Q / E** | Rotate the held item counterclockwise or clockwise. Hold the key to keep rotating. |
| **Space** | Drop the current item. One drop is processed at a time. |
| **Esc** | Pause or resume. Pause freezes cargo and stops the run and mode timers. |

## Game modes

| Mode | Goal | Item order | HUD status |
| --- | --- | --- | --- |
| **Endless Pindahan** | Secure as many items as possible before any cargo falls out of bounds. | Each set of 12 contains all cargo types in shuffled order. The next set is shuffled independently. | Best score for Endless, including the current score if it is higher. |
| **Challenge** | Secure all 12 items within 60 seconds. The final item must complete its scoring delay before time expires. | Fixed sequence, listed below. | Score out of 12 and seconds remaining. |
| **Chaos** | Secure as many items as possible while the pickup jolts. The first jolt happens at 9 seconds of active play. Later jolts alternate direction and get closer together. | Uses the same shuffled-set rules as Endless. | Seconds until the next jolt. |

Challenge order: cardboard box → mini fridge → suitcase → book stack → rice cooker → pillow → water jug → laundry basket → desk fan → bucket → folding stool → potted plant.

The game awards one point per secured item. Any dropped item, including one that already scored, can end the run if it leaves the play area. The results screen shows the final count and the best count saved for that mode. The highest Challenge score is 12.

## Cargo catalog

Sizes are width × height in game pixels. Mass and friction are the values passed to Godot. The collider matches the main filled outline of each piece. Decorative details are drawn over that outline.

| ID | Bahasa Indonesia | English | Size | Mass | Friction | Collider outline |
| --- | --- | --- | ---: | ---: | ---: | --- |
| 0 | Kardus | Cardboard box | 64 × 51 | 1.8 | 0.85 | Rectangle |
| 1 | Rice cooker | Rice cooker | 53 × 39 | 1.4 | 0.65 | Beveled polygon |
| 2 | Galon | Water jug | 42 × 62 | 2.8 | 0.48 | Narrow neck and sloped shoulders |
| 3 | Kipas | Desk fan | 51 × 58 | 1.2 | 0.58 | Rectangle |
| 4 | Kulkas mini | Mini fridge | 61 × 83 | 4.4 | 0.70 | Rectangle |
| 5 | Koper | Suitcase | 75 × 39 | 2.2 | 0.78 | Rectangle |
| 6 | Bantal | Pillow | 73 × 28 | 0.5 | 1.00 | Beveled polygon |
| 7 | Keranjang | Laundry basket | 66 × 45 | 1.1 | 0.72 | Trapezoid |
| 8 | Tumpukan buku | Book stack | 59 × 29 | 2.3 | 0.82 | Rectangle |
| 9 | Pot tanaman | Potted plant | 48 × 55 | 1.6 | 0.63 | Tapered polygon |
| 10 | Ember | Bucket | 51 × 43 | 0.9 | 0.61 | Trapezoid |
| 11 | Kursi lipat | Folding stool | 55 × 49 | 1.5 | 0.57 | Rectangle |

## How the game works

### From the menu to a result

The root script uses four states: **Menu**, **Play**, **Paused**, and **Result**. Choosing a mode clears the previous cargo, resets the camera, score, timers, and tilt, and loads the first two items. While playing, Godot processes rules in `_physics_process(delta)`. Pausing freezes the cargo bodies and skips those updates. A result freezes the final stack and saves the best score for that mode.

### Aiming, dropping, and scoring

1. **Aim.** The held item is drawn as a preview using its horizontal position, height, and rotation. Holding a movement key changes the position at up to 335 pixels per second, within 201 pixels of the bed center. Rotation changes at up to 2.65 radians per second. The dashed guide approximates the surface below the preview.
2. **Drop.** Pressing Space creates a `RigidBody2D` at the preview’s position and angle. Godot applies gravity and resolves contacts with the bed and other pieces. Each body uses a convex polygon collider, a per-item friction material, damping, and continuous collision detection via shape casting.
3. **Register contact.** The newly dropped body remains pending until it can score. The first contact with the bed or any other cargo triggers the landing signal, impact sound, particles, and a small camera shake. The contact also starts the scoring delay.
4. **Award the point.** After at least 0.47 seconds from the first contact, the pending item can score if its center is above the bed center plus 5 pixels. The final Challenge item uses a 1.5-second delay. This is a contact-and-position check, so a scored item can still slide later.
5. **Advance the queue.** The next item becomes the held preview. If the pile is high, the game raises the preview to 145 pixels above the highest tracked collider vertex and eases the camera upward. Repeat from aiming with the new item until the run ends.
6. **End conditions.** A cargo center with world `y > 669` or more than 447 pixels of horizontal distance from the bed center triggers a fall. Challenge also loses at 60 seconds of active play and wins when the 12th item scores. Each physics update checks for a fall and a Challenge timeout before awarding any new point.

### Pickup balance and Chaos jolts

The pickup uses an `AnimatableBody2D` with a 320 × 14 pixel bed collider and a friction value of 0.95. Its center stays at `(438, 554)` during play. Cargo is on collision layer 1 and the bed is on layer 2. The road, cab, tires, and scenery are drawn elements. The game detects falls using the world bounds described above.

Each physics step calculates an approximate load moment. For every released item that has made contact, it multiplies the item’s mass by its horizontal distance from the pivot, then adds the products. Distances have a sign, so weight on opposite sides can offset.

```text
moment = sum(mass × (cargo_x − bed_x))
target_tilt = clamp(moment × 0.00025, −0.15, +0.15)
```

A damped spring pulls the platform toward that target, with the actual rotation capped at ±0.23 radians (about 13°). This makes the pickup visibly respond to weight placement while Godot handles the cargo collisions on the rotating bed.

In Chaos, the first jolt occurs at 9 seconds. Each jolt adds a kick to the platform’s angular velocity and applies an upward and sideways impulse to cargo that has made contact. The sign of the sideways kick alternates. The time to the following jolt is `max(4.5, 8.0 − elapsed_seconds × 0.025)` seconds.

### Rendering and feedback

| Graphics concept | Where it appears |
| --- | --- |
| Translation and rotation | The aim preview and released cargo use the same 2D position and angle when dropped. The pickup rotates around its bed center. |
| Drawing primitives | Cargo, the pickup, and the sunset street are drawn using polygons, lines, rectangles, circles, and arcs. |
| Layering | A background `CanvasLayer` holds the street. The world contains the pickup, cargo, aim guide, and impact particles. A foreground `CanvasLayer` holds controls, score, and overlays. |
| Camera movement | `Camera2D` eases toward the new aim height as the pile grows. Impacts and Chaos jolts add a temporary decaying camera offset. The HUD stays fixed. |
| Particles and tweening | First contact draws a short burst of fading particles. A score increase scales the score label up, then tweens it back to normal size. |
| Audio | Four local WAV files provide feedback for dropping an item, first contact, a Chaos jolt, and a Challenge win. |

The game renders in a 1280 × 720 logical viewport. The default desktop window is 1152 × 648, scaled using Godot’s `canvas_items` stretch mode. It uses the GL Compatibility renderer.

### Local saves

Godot stores `user://kostastrophe.cfg` in the platform-specific game data directory. This file holds the interface language and one high score per mode. The game writes it when you switch language or reach a result. Active runs are session-only, so returning to the menu or closing the app discards the current stack.

## Project structure

| File or folder | Responsibility |
| --- | --- |
| [project.godot](project.godot) | Main scene, keyboard input actions, display configuration, and renderer settings. |
| [main.tscn](main.tscn) | Root scene that attaches the game controller. The controller builds the world and UI at runtime. |
| [scripts/game.gd](scripts/game.gd) | Mode rules, input, item queue, scoring, tilt, camera, visuals, sound playback, and local settings. |
| [scripts/cargo.gd](scripts/cargo.gd) | Cargo catalog, shared drawing and collision outlines, rigid body setup, and first-contact signal. |
| [scripts/pickup.gd](scripts/pickup.gd) | Pickup art and bed collider. |
| [scripts/street.gd](scripts/street.gd) | Street and skyline illustrated with Godot drawing commands. |
| [assets/](assets/) | App icon, four sound effects, and asset license. |
| [export_presets.cfg](export_presets.cfg) | Desktop export targets and destination paths. |
| [licenses/](licenses/) | Godot license and third-party notices. |
| `builds/` | Generated releases. If the folder is missing from a copy of the source, recreate it by exporting. |

## Build and export

1. Open the project in the standard Godot 4.6.3 editor. The project uses GDScript and comes with its assets.
2. Install the matching Godot 4.6.3 export templates using **Editor → Manage Export Templates**.
3. In **Project → Export**, select the **Windows**, **Linux**, or **macOS** preset and choose **Export Project**. Use a release export to distribute the game. Windows and Linux embed game data in the executable. The macOS preset produces a universal app inside a ZIP. [Godot export documentation](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_projects.html)

You can also run the following commands from the project root. Replace `godot` with the path to your editor executable if it is outside your `PATH`. On macOS the executable is inside `Godot.app/Contents/MacOS/`. [Godot command-line documentation](https://docs.godotengine.org/en/4.6/tutorials/editor/command_line_tutorial.html)

```sh
mkdir -p builds/windows builds/linux
touch builds/.gdignore
godot --headless --path . --import
godot --headless --path . --export-release "Windows" builds/windows/Kostastrophe.exe
godot --headless --path . --export-release "Linux" builds/linux/Kostastrophe.x86_64
godot --headless --path . --export-release "macOS" builds/Kostastrophe-macOS.zip
```

## Verification and troubleshooting

Gameplay verification on Apple Silicon covered the language toggle, a cargo drop and score, pause and resume, a fall, a complete 12-item Challenge run, a Challenge timeout, and a Chaos jolt. The exported macOS app launched on Apple Silicon and contains both Apple Silicon and Intel binaries. Linux x86-64 passed a headless startup check in a Linux container. The Windows x86-64 executable passed a headless startup check through Wine. Those last two checks cover startup. Graphical play on native Windows, native Intel macOS, and a Linux desktop remains unverified.

For a quick check on your own machine, launch the build, start Endless, move or rotate the first item, drop it onto the center, and wait for the score to increase. Pause with Esc, resume, then deliberately miss the bed to check the results screen. In Challenge and Chaos, verify that the timers stop during pause.

| Symptom | What to check |
| --- | --- |
| Space has no effect | Check whether the game is paused or the previous piece is still pending. Resume or wait until the next held item appears. |
| Linux reports `Permission denied` | Make the executable runnable with the `chmod` command in [Run the game](#run-the-game). |
| Godot reports missing export templates | Install templates for the exact version of the editor you are using. |
| A standalone build is missing | Use the corresponding preset in [Build and export](#build-and-export). |
| macOS blocks the app | Check the launch instructions in [Run the game](#run-the-game). |

## Asset and engine licenses

The original game illustrations and synthesized sound effects are dedicated under [CC0 1.0 Universal](assets/LICENSE.txt). Godot is supplied under its [MIT license](licenses/Godot-LICENSE.txt), with a separate [third-party notices file](licenses/Godot-COPYRIGHT.txt). The desktop export presets include both the asset and engine notices.

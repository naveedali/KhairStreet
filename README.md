# Khair Street

A gentle 2D game from Atfal Compass that teaches children sadaqah and helping others.
Walk down the street, notice who needs a hand, and choose the right way to help.

## Run it

1. Install [Godot 4.8](https://godotengine.org/download) (the standard build, not .NET).
2. Open Godot, choose **Import**, and pick this folder's `project.godot`. The first import takes a few seconds.
3. Press **F5**.

Walk with the on-screen arrows, by tapping the ground, or with the arrow keys.

## Tests

```sh
godot --headless --import                      # once, after cloning
godot --headless res://tests/test_runner.tscn  # exits with 1 if anything fails
```

## Where things are

| Path | What it holds |
|---|---|
| `data/khair_street.json` | The place: its width, houses, and who stands where |
| `data/strings.csv` | Every word on screen. Add a column to add a language |
| `assets/art/` | SVG art, imported at 3x so it stays sharp |
| `scenes/`, `scripts/` | Screens and their behaviour |
| `scripts/game.gd` | What the game remembers (autoloaded as `Game`) |

Fonts: Baloo Bhaijaan 2, under the SIL Open Font License (`assets/fonts/OFL.txt`).

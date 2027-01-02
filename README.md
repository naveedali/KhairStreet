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
| `data/world.json` | The places, in walking order |
| `data/khair_street.json`, `data/our_ground.json` | One place each: its width, buildings, and who or what stands where |
| `data/building.json` | Pieces for the garden and play area, their price and the bonus |
| `data/strings.csv` | Every word on screen. Add a column to add a language |
| `assets/art/` | SVG art, imported at 3x so it stays sharp |
| `scenes/`, `scripts/` | Screens and their behaviour |
| `scripts/game.gd` | What the game remembers (autoloaded as `Game`) |

Fonts: Baloo Bhaijaan 2, plus Noto Naskh Arabic cut down to honorifics such as ﷺ. Both use the SIL Open Font License
(see `assets/fonts/`).

## How a helping moment works

Each spot in `data/khair_street.json` lists its `choices` and the right `answer`. Prices are in `data/helps.json`.
A wrong choice costs nothing and shows a clue (`NEED_<ID>_NOT_<HELP>` in `strings.csv`). A right one lights that
spot's lantern and brightens the street. At least half of the street can always be helped with no coins.

The game never awards points for reward from Allah, and has no leaderboard. The hadith lines are paraphrased and
**must be checked by a scholar before release**.

Progress is saved on the device only, in `user://progress.json`. **Start over** on the title screen clears it, after asking
first. The button only shows when there is something to clear.

## Jobs

Cleaning the street pays 8 coins plus a community bonus of 5 (`data/street_cleaning.json`). New litter appears when the
coins are gone, or too few for something that is left, so there is always a way to earn more. One clean-up is always
enough to pay for every help on the street; a test fails if a price change ever breaks this.

## Stages

Each place in `data/world.json` is a stage, in order. A gate closes the way to the next one until everyone (or every plot)
in the last open stage is done. Finishing a stage shows a card that leads on to the next. Open stages stay open, so a child
can always walk back. To add a stage, add a place file and list it in `world.json`.

## Celebrations

Every kind act makes the hero jump with arms up, with a small pop of confetti. Finishing a place, a job, a garden or a
play area showers the screen, and a finished stage gets its own card, with its
lanterns lighting up one by one. They never block a tap, and walking ends them.

## Building on Our Ground

The garden and the play area have four spots each. A piece costs 2 coins, but every friend helped brings one for free.
Swapping a piece is always free, and filling the last spot pays a community bonus of 5. What a child builds stays, even
when a new day starts. New litter also appears after each evening.

To add a place, write its file in `data/`, list it in `data/world.json`, and add `PLACE_<ID>` to `strings.csv`.

## Test on an Android phone

1. In Godot, open **Editor > Manage Export Templates** and choose **Download and Install**.
2. Install Android Studio (it brings the Android SDK), then set the paths to **Java SDK** and **Android SDK** under
   **Editor Settings > Export > Android**. Godot creates its own debug key.
3. Turn on USB debugging on the phone, plug it in, and press the Android icon at the top right of the editor.

Or build a file to share: `godot --headless --export-debug Android build/khair-street.apk`

The app asks for no permissions, not even internet. Release signing keys must never be committed.

## Web build

`godot --headless --export-release Web build/web/index.html`, then serve `build/web` from any web server.

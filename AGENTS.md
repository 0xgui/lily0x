# Agent instructions: lily0x

QMK firmware for a Lily58 Pro split keyboard with two Pro Micro controllers. `readme.md` has the keymap, the
build setup and the flashing steps.

## Commands

```sh
make                # builds lily58_rev1_0xgui.hex at the root
make flash-left     # the user runs these, with USB in that half
make flash-right
```

The first build downloads the pinned QMK and LUFA sources into `.build/`. It needs the AVR toolchain, and the
Python environment described in the readme.

## Where things are

- `keyboards/lily58/keymaps/0xgui/`: the keymap. Almost every change belongs here.
- `scripts/prepare-qmk.sh` and `patches/`: which QMK version is used and how it is patched. Changing either
  makes the next build start again from the downloads.
- `.build/` is generated. Never edit it.

## Rules

- Never flash: it needs someone to press reset on the right half. Build, then give the user the command.
- When a key moves, update the readme's table and `imgs/keymap.svg`. The `.hex` is built, not committed.
- Controllers remember which half they are. Keep that working, with USB in either half.

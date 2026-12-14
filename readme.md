# lily0x

A custom Lily58 Pro with a QMK keymap for two Pro Micro controllers. Connect the halves with the TRRS cable and plug one USB-C data cable into either half. Each controller stores its physical side so the key positions stay the same when you move the USB cable.

Unplug USB power before connecting or disconnecting TRRS. See the [Lily58 Pro build guide](https://github.com/kata0510/Lily58/blob/master/Pro/Doc/buildguide_en.md) and [QMK split keyboard documentation](https://docs.qmk.fm/features/split_keyboard#handedness-by-eeprom).

![The assembled lily0x keyboard](imgs/key.jpg)

## Keymap

![Physical key positions for the Base, LOWER, and RAISE layers](imgs/keymap.svg)

Hold `LOWER` for symbols and F1–F12, or `RAISE` for navigation and media. Hold both and press Esc to enter the USB bootloader. The `FUNC` keycap is Right Alt and works as AltGr under US International.

<details>
<summary>Text key reference</summary>

The base layer is US QWERTY with a number row. Left Shift is beside `A`, and Left Ctrl is beside `Z`. The two inner keys above the thumbs are `[` and `]`.

| Left thumbs, outside to center | Right thumbs, center to outside |
| --- | --- |
| Alt · Super · `LOWER` · Space | Enter · `RAISE` · Backspace · Right Alt (`FUNC` cap) |

Hold a thumb layer while pressing the keys in the table. Release it to return to QWERTY.

| Hold | Physical keys | Output in the same order |
| --- | --- | --- |
| `LOWER` | `Tab Q W E R T` and `Y U I O P -` | F1 through F12 |
| `LOWER` | `A S D F G H J K L ; '` | `! @ # $ % ^ & * ( ) ~` |
| `LOWER` | `[ ]` | `{ }` |
| `LOWER` | `N M , . /` | `=`, `_`, `+`, backslash, pipe |
| `RAISE` | `H J K L` | Left, Down, Up, Right |
| `RAISE` | `Y U I O P -` | Home, Page Down, Page Up, End, Print Screen, Insert |
| `RAISE` | `6 7 8 9 0` and backtick | Previous, Play/Pause, Next, Mute, Volume Down, Volume Up |
| `RAISE` | Backspace, Tab | Delete, Caps Lock |

</details>

The OLED on the USB half shows the current layer and Caps Lock status. The other OLED shows the Lily58 logo.

## Build and flash

This checkout contains the Lily58 Rev1 and its AVR QMK build sources. Install GNU Make, the AVR toolchain (`avr-gcc`, `avr-libc`, and `avr-binutils`), and `avrdude`. Set up the QMK CLI with Python 3.11 and build the [0xgui keymap](keyboards/lily58/keymaps/0xgui/keymap.c).

```sh
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt 'qmk==1.1.5' 'milc==1.8.0'
make lily58/rev1:0xgui SKIP_GIT=yes
```

The build writes `lily58_rev1_0xgui.hex`.

For the initial installation, flash each controller with its matching target. Unplug USB before moving the cable. Connect USB directly to the half you are flashing. Double-tap that half's physical reset button when the command starts waiting for a serial port.

| Half connected to USB | Command |
| --- | --- |
| Left (`QWERT`) | `make lily58/rev1:0xgui:avrdude-split-left SKIP_GIT=yes` |
| Right (`YUIOP`) | `make lily58/rev1:0xgui:avrdude-split-right SKIP_GIT=yes` |

See [QMK's Caterina flashing instructions](https://docs.qmk.fm/flashing#caterina).

## Test either USB-C port

With TRRS connected, open a text editor. Press `Q`, `P`, `LOWER` + `N`, `RAISE` + `H`, then `X`. The text should read `qpx=`. Move the USB cable to the other half and repeat. This checks keys on both halves, the equals sign on `LOWER`, and the left arrow on `RAISE`. The test passed on Linux with USB-C connected to each half.

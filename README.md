# zmk

ZMK firmware for a Sofle with nice!nano v2 controllers, built with Nix
(zmk-nix).

## Usage

```sh
nix build          # result/zmk_left.uf2 and result/zmk_right.uf2
nix run .#flash    # flash a half (Linux)
nix run .#update   # update the ZMK revisions in west.yml and zephyrDepsHash
```

To flash, double-tap the reset button of a half, then run `nix run .#flash`. It
detects the bootloader drive and copies the right `.uf2`. Repeat for the other
half. CI also uploads both files as the `zmk_firmware` artifact of each run.

The keymap is in `config/sofle.keymap`, the enabled features (display, encoder,
ZMK Studio) in `config/sofle.conf`.

## Limitations

- `nix run .#flash` only works on Linux: zmk-nix finds the keyboard with
  `lsblk` and `findmnt`. On macOS, double-tap the reset button and copy the
  `.uf2` to the drive that mounts by hand.

# zmk

ZMK firmware for a Sofle with nice!nano v2 controllers, built with Nix
(zmk-nix).

## Usage

```sh
nix build          # result/zmk_left.uf2 and result/zmk_right.uf2
nix run .#update   # update the ZMK revisions in west.yml and zephyrDepsHash
```

To flash a half, double-tap its reset button and copy its `.uf2` to the drive
that mounts. CI also uploads both files as the `zmk_firmware` artifact of each
run.

The keymap is in `config/sofle.keymap`, the enabled features (display, encoder,
ZMK Studio) in `config/sofle.conf`.

## Limitations

- `nix run .#flash` only works on Linux: zmk-nix finds the keyboard with
  `lsblk` and `findmnt`. On macOS, copy the files by hand.
- `deps.yml` updates ZMK every week without the 7-day cooldown that
  Dependabot applies to the flake inputs: review its pull requests closely.

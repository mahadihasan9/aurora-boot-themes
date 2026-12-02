# Aurora Boot Themes

[![License: MIT](https://img.shields.io/badge/license-MIT-6FE3D0.svg)](LICENSE)
[![Platform: Linux](https://img.shields.io/badge/platform-Linux-6FE3D0.svg)](#requirements)
[![Ventoy: ready](https://img.shields.io/badge/Ventoy-ready-6FE3D0.svg)](https://www.ventoy.net/)
[![GNU: GRUB 2](https://img.shields.io/badge/GNU-GRUB%202-6FE3D0.svg)](https://www.gnu.org/software/grub/)
[![Designs: 35](https://img.shields.io/badge/designs-35-6FE3D0.svg)](#designs)

**Thirty-five anime-inspired boot designs for [Ventoy](https://www.ventoy.net/) and [GRUB 2](https://www.gnu.org/software/grub/).**
Every design shares the same midnight-glass layout, teal highlights and crisp
typography, but ships its own full-HD wallpaper and subtitle.

![Animated preview of every Aurora design](docs/slideshow.gif)

Each design is a self-contained theme folder, ready to copy to a Ventoy drive.
One small installer handles the GRUB menu on Linux Mint, Ubuntu, Debian and
their derivatives.

**Contents:** [Designs](#designs) · [GRUB install](#install-on-grub) ·
[Ventoy install](#install-on-ventoy) · [Safety](#safety) ·
[Customization](#customization) · [Troubleshooting](#troubleshooting)

## Highlights

- **35 complete designs**, one full-HD wallpaper each
- Ventoy-ready folders with fonts, icons and nine-slice images
- A safe GRUB installer that validates first, backs up, and rolls back on failure
- An optional random mode that shows a different design at every GRUB boot
- 42 icons for Linux distributions, Windows, BSD, recovery and diagnostic tools
- Four GRUB PF2 fonts, including a monospace console font
- Percent-based layout that fits 1024×768 and 1080p screens
- An animated GIF that previews the whole collection at a glance
- In the repository and on Ventoy, every design stays in its own folder

## Designs

<table>
  <tr>
    <td align="center"><img src="previews/aurora-lakeside.jpg" width="300" alt="Lakeside"><br><b>Lakeside</b><br><code>aurora-lakeside</code></td>
    <td align="center"><img src="previews/aurora-night-code.jpg" width="300" alt="Night Code"><br><b>Night Code</b><br><code>aurora-night-code</code></td>
    <td align="center"><img src="previews/aurora-guardian.jpg" width="300" alt="Guardian"><br><b>Guardian</b><br><code>aurora-guardian</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-starbound.jpg" width="300" alt="Starbound"><br><b>Starbound</b><br><code>aurora-starbound</code></td>
    <td align="center"><img src="previews/aurora-noir.jpg" width="300" alt="Noir"><br><b>Noir</b><br><code>aurora-noir</code></td>
    <td align="center"><img src="previews/aurora-city-lights.jpg" width="300" alt="City Lights"><br><b>City Lights</b><br><code>aurora-city-lights</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-onsen.jpg" width="300" alt="Onsen"><br><b>Onsen</b><br><code>aurora-onsen</code></td>
    <td align="center"><img src="previews/aurora-katana.jpg" width="300" alt="Katana"><br><b>Katana</b><br><code>aurora-katana</code></td>
    <td align="center"><img src="previews/aurora-sparks.jpg" width="300" alt="Sparks"><br><b>Sparks</b><br><code>aurora-sparks</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-dawnstreak.jpg" width="300" alt="Dawnstreak"><br><b>Dawnstreak</b><br><code>aurora-dawnstreak</code></td>
    <td align="center"><img src="previews/aurora-blossom.jpg" width="300" alt="Blossom"><br><b>Blossom</b><br><code>aurora-blossom</code></td>
    <td align="center"><img src="previews/aurora-chika.jpg" width="300" alt="Chika"><br><b>Chika</b><br><code>aurora-chika</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-chisa.jpg" width="300" alt="Chisa"><br><b>Chisa</b><br><code>aurora-chisa</code></td>
    <td align="center"><img src="previews/aurora-evanescia.jpg" width="300" alt="Evanescia"><br><b>Evanescia</b><br><code>aurora-evanescia</code></td>
    <td align="center"><img src="previews/aurora-firefly.jpg" width="300" alt="Firefly"><br><b>Firefly</b><br><code>aurora-firefly</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-neon-city.jpg" width="300" alt="Neon City"><br><b>Neon City</b><br><code>aurora-neon-city</code></td>
    <td align="center"><img src="previews/aurora-victory.jpg" width="300" alt="Victory"><br><b>Victory</b><br><code>aurora-victory</code></td>
    <td align="center"><img src="previews/aurora-victory-2.jpg" width="300" alt="Victory II"><br><b>Victory II</b><br><code>aurora-victory-2</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-miku.jpg" width="300" alt="Miku"><br><b>Miku</b><br><code>aurora-miku</code></td>
    <td align="center"><img src="previews/aurora-kizuna.jpg" width="300" alt="Kizuna"><br><b>Kizuna</b><br><code>aurora-kizuna</code></td>
    <td align="center"><img src="previews/aurora-crimson.jpg" width="300" alt="Crimson"><br><b>Crimson</b><br><code>aurora-crimson</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-enchant.jpg" width="300" alt="Enchant"><br><b>Enchant</b><br><code>aurora-enchant</code></td>
    <td align="center"><img src="previews/aurora-autumn.jpg" width="300" alt="Autumn"><br><b>Autumn</b><br><code>aurora-autumn</code></td>
    <td align="center"><img src="previews/aurora-raiden.jpg" width="300" alt="Raiden"><br><b>Raiden</b><br><code>aurora-raiden</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-rappa.jpg" width="300" alt="Rappa"><br><b>Rappa</b><br><code>aurora-rappa</code></td>
    <td align="center"><img src="previews/aurora-marina.jpg" width="300" alt="Marina"><br><b>Marina</b><br><code>aurora-marina</code></td>
    <td align="center"><img src="previews/aurora-graffiti.jpg" width="300" alt="Graffiti"><br><b>Graffiti</b><br><code>aurora-graffiti</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-fangyi.jpg" width="300" alt="Fangyi"><br><b>Fangyi</b><br><code>aurora-fangyi</code></td>
    <td align="center"><img src="previews/aurora-fangyi-2.jpg" width="300" alt="Fangyi II"><br><b>Fangyi II</b><br><code>aurora-fangyi-2</code></td>
    <td align="center"><img src="previews/aurora-azure.jpg" width="300" alt="Azure"><br><b>Azure</b><br><code>aurora-azure</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-nami.jpg" width="300" alt="Nami"><br><b>Nami</b><br><code>aurora-nami</code></td>
    <td align="center"><img src="previews/aurora-olive.jpg" width="300" alt="Olive"><br><b>Olive</b><br><code>aurora-olive</code></td>
    <td align="center"><img src="previews/aurora-momiji.jpg" width="300" alt="Momiji"><br><b>Momiji</b><br><code>aurora-momiji</code></td>
  </tr>
  <tr>
    <td align="center"><img src="previews/aurora-sailor.jpg" width="300" alt="Sailor"><br><b>Sailor</b><br><code>aurora-sailor</code></td>
    <td align="center"><img src="previews/aurora-lucia.jpg" width="300" alt="Lucia"><br><b>Lucia</b><br><code>aurora-lucia</code></td>
  </tr>
</table>

### All wallpapers

![All wallpapers](docs/wallpapers.jpg)

A static contact sheet of every rendered menu is also available in
[`docs/gallery.jpg`](docs/gallery.jpg).

## Requirements

- **Ventoy** 1.0.62 or newer for theme selection
- **GRUB 2** on Linux Mint, Ubuntu, Debian or a derivative
- `bash`, GNU coreutils and `sudo` for the GRUB installer
- `systemd`, `grub-editenv` and `grub-mkrelpath` for random mode
- A display mode of 1024×768 or higher. The layout is tuned for 1024×768;
  at 1080p it uses the same pixel sizes, so the text appears smaller

The themes themselves need no extra packages at boot time.

## Install on GRUB

The installer is only for the GRUB menu of the computer you are using. Run it
from the repository folder.

```bash
sudo ./install-grub.sh
```

It lists every design, plus a random option, and asks for a number. To skip
the menu:

```bash
sudo ./install-grub.sh aurora-lakeside
sudo ./install-grub.sh random
sudo ./install-grub.sh --list
```

`random` stores one copy of every design under
`/boot/grub/themes/aurora-pool/` (about 125 MB, checked before installing) and
enables the `aurora-random-theme` systemd unit. At each boot the unit picks a
design for the next boot and never picks the one that was just used, so two
consecutive boots always show different designs. The GRUB menu itself stays
static while it waits for input.

The unit also runs once during installation, so the first reboot already uses
a randomly picked design. If the unit cannot run, GRUB falls back to the design
stored in `/boot/grub/themes/aurora/`.

The installer:

1. Checks that GRUB, `/boot/grub`, `/etc/default/grub` and enough free space exist.
2. Validates the chosen theme's background, fonts, icons, slices, fonts named
   in the theme file, and the theme syntax.
3. Copies the theme to `/boot/grub/themes/aurora/`, or every design to
   `/boot/grub/themes/aurora-pool/` in random mode.
4. Backs up `/etc/default/grub` to `/var/backups/aurora-boot-themes/`.
5. Sets `GRUB_THEME`, `GRUB_TIMEOUT_STYLE=menu`, raises `GRUB_TIMEOUT` to 10
   only if it was `0`, and sets `GRUB_GFXMODE=1920x1080,auto` only if it was unset.
6. Runs `update-grub`.
7. Keeps the previous Aurora theme at `/boot/grub/themes/aurora.previous`.

If anything fails, the installer restores the previous theme and the previous
`/etc/default/grub`, then exits without forcing the installation.

### Remove from GRUB

```bash
sudo ./install-grub.sh --uninstall
```

This removes `/boot/grub/themes/aurora/` and the `GRUB_THEME` line that points
to it. Random mode is removed too: the design pool, the systemd unit, the
`39_aurora_random` hook and its GRUB environment entries. Timeout and
resolution settings are left as they are. If `update-grub` fails, the theme
folder, random rotation and configuration are restored.

## Install on Ventoy

There is deliberately **no Ventoy shell installer**. Ventoy already provides a
theme manager and VentoyPlugson, and a USB stick should not need root scripts.
Copying the folders and editing one JSON file is safer and works on every
operating system.

1. Copy every design you want to the USB drive:

   ```bash
   mkdir -p /media/$USER/Ventoy/ventoy/themes
   cp -r themes/aurora-* /media/$USER/Ventoy/ventoy/themes/
   ```

   The result looks like this:

   ```
   /media/$USER/Ventoy/ventoy/themes/
   ├── aurora-lakeside/
   ├── aurora-night-code/
   ├── aurora-guardian/
   ├── aurora-starbound/
   ├── aurora-noir/
   └── ... one folder per design
   ```

2. Add the theme files to `/media/$USER/Ventoy/ventoy/ventoy.json`. The file
   `ventoy.json.example` is a complete example:

   ```json
   {
     "theme": {
       "file": [
         "/ventoy/themes/aurora-lakeside/theme.txt",
         "/ventoy/themes/aurora-night-code/theme.txt",
         "/ventoy/themes/aurora-guardian/theme.txt",
         "/ventoy/themes/aurora-starbound/theme.txt",
         "/ventoy/themes/aurora-noir/theme.txt",
         "/ventoy/themes/aurora-city-lights/theme.txt",
         "/ventoy/themes/aurora-onsen/theme.txt",
         "/ventoy/themes/aurora-katana/theme.txt",
         "/ventoy/themes/aurora-sparks/theme.txt",
         "/ventoy/themes/aurora-dawnstreak/theme.txt",
         "/ventoy/themes/aurora-blossom/theme.txt",
         "/ventoy/themes/aurora-chika/theme.txt",
         "/ventoy/themes/aurora-chisa/theme.txt",
         "/ventoy/themes/aurora-evanescia/theme.txt",
         "/ventoy/themes/aurora-firefly/theme.txt",
         "/ventoy/themes/aurora-neon-city/theme.txt",
         "/ventoy/themes/aurora-victory/theme.txt",
         "/ventoy/themes/aurora-victory-2/theme.txt",
         "/ventoy/themes/aurora-miku/theme.txt",
         "/ventoy/themes/aurora-kizuna/theme.txt",
         "/ventoy/themes/aurora-crimson/theme.txt",
         "/ventoy/themes/aurora-enchant/theme.txt",
         "/ventoy/themes/aurora-autumn/theme.txt",
         "/ventoy/themes/aurora-raiden/theme.txt",
         "/ventoy/themes/aurora-rappa/theme.txt",
         "/ventoy/themes/aurora-marina/theme.txt",
         "/ventoy/themes/aurora-graffiti/theme.txt",
         "/ventoy/themes/aurora-fangyi/theme.txt",
         "/ventoy/themes/aurora-fangyi-2/theme.txt",
         "/ventoy/themes/aurora-azure/theme.txt",
         "/ventoy/themes/aurora-nami/theme.txt",
         "/ventoy/themes/aurora-olive/theme.txt",
         "/ventoy/themes/aurora-momiji/theme.txt",
         "/ventoy/themes/aurora-sailor/theme.txt",
         "/ventoy/themes/aurora-lucia/theme.txt"
       ],
       "fonts": [
         "/ventoy/themes/aurora-lakeside/aurora-bold-22.pf2",
         "/ventoy/themes/aurora-lakeside/aurora-bold-44.pf2",
         "/ventoy/themes/aurora-lakeside/aurora-mono-18.pf2",
         "/ventoy/themes/aurora-lakeside/aurora-regular-16.pf2"
       ]
     }
   }
   ```

   With `default_file` omitted, Ventoy randomly selects a design on every
   boot. To pin one design instead, set it to `1`–`35`; Ventoy counts the list
   from `1`.

   Ventoy does not scan the theme folder for fonts, so the `fonts` array is
   required. All designs ship identical font files; listing one design's
   fonts covers every design. If you copy only some designs, point those paths
   at a design you did copy. Icons and slices are loaded from the folder that
   contains the selected `theme.txt`.

   Leave `gfxmode` out to keep Ventoy's safe 1024×768 default. If every screen
   you use supports it, you can add `"gfxmode": "1920x1080"` or
   `"gfxmode": "max"`. A mode the machine cannot drive can drop Ventoy to text
   mode, where a graphical theme cannot appear.

3. Boot the USB drive. Press **F5 → Tools → Theme Select** to switch designs
   immediately. The choice is temporary; the next boot randomly selects a
   design from the list.

You can also open the same file with **VentoyPlugson**, which validates the
JSON before saving. The installer is not needed for Ventoy.

### Static menus, rotating designs

GRUB's theme engine supports a static `desktop-image` only, so the menu cannot
animate while it waits for input. Ventoy behaves the same way. To vary the
design, use Ventoy's `theme.file` array and omit `default_file` for a random
design on every boot, press **F5 → Tools → Theme Select** for an instant manual
switch, or run `sudo ./install-grub.sh random` on a GRUB system to rotate
designs between boots. The menu itself remains static until a design is loaded.

## Safety

The GRUB installer is written to stop instead of guessing:

- It aborts before changing anything if `/etc/default/grub` is missing,
  GRUB tools are missing, the disk is too full, or a theme file is incomplete.
- It aborts if `GRUB_TERMINAL` or `GRUB_TERMINAL_OUTPUT` is set to `console`,
  because a graphical theme cannot load in text mode. Nothing is changed.
- It refuses to overwrite `/boot/grub/themes/aurora` if that folder was not
  created by Aurora.
- It backs up the old configuration and keeps the previous theme.
- If `update-grub` fails, it restores the old theme and configuration.
- It never formats, partitions or edits other boot entries.

Backups are stored in `/var/backups/aurora-boot-themes/`. The active theme is
always `/boot/grub/themes/aurora/`, and the previous one is kept beside it as
`aurora.previous` until the next install.

## Customization

### Use another wallpaper

Replace `background.png` inside a design folder with your own 16:9 PNG, then
reinstall that design or copy the folder to Ventoy again. Keep the file name
`background.png`.

### Change the subtitle

Each design has two theme files:

- `theme.txt` — Ventoy edition, with `@VTOY_HOTKEY_TIP@` and `@VTOY_MEM_DISK@`
- `theme-grub.txt` — plain GRUB edition, with a static key legend

Change the `text = "..."` line under the `AURORA` title. The installer copies
`theme-grub.txt` as the installed `theme.txt`, so GRUB never shows Ventoy
placeholders.

### Change the colors

The palette is defined in both theme files:

| Purpose | Default |
| --- | --- |
| Desktop fallback | `#04070D` |
| Subtitle and accent | `#6FE3D0` |
| Selected item text | `#FFFFFF` |
| Normal item text | `#AFC6E0` |
| Title | `#EAF6FF` |
| Hint text | `#8FA8C8` |

### Add an icon for a new ISO

Icons live in `icons/`. Add a PNG and map the ISO file name to it in
`ventoy.json`:

```json
{ "key": "my-distro", "class": "my-icon" }
```

`key` matches the ISO file name and `class` is the icon file name without
`.png`. Ventoy's built-in classes (`vtoyiso`, `vtoywim`, `vtoyefi`, `vtoyimg`,
`vtoyvhd`, `vtoydir`) already have icons.

### Rebuild the assets

The `src/` folder contains the generators used for this repository:

```bash
python3 src/make_assets.py
python3 src/build_themes.py
```

`make_assets.py` rebuilds icons and nine-slice images into `assets/`.
`build_themes.py` copies the shared assets into every design, writes both theme
files, and regenerates `previews/`, the gallery, the wallpaper sheet and the
animated README preview.

Fonts can be rebuilt with `grub-mkfont`; the current files are:

```
aurora-bold-22.pf2
aurora-bold-44.pf2
aurora-regular-16.pf2
aurora-mono-18.pf2
```

## Project layout

```
aurora-boot-themes/
├── install-grub.sh              GRUB installer and uninstaller
├── themes/
│   └── aurora-*/                one self-contained folder per design
│       ├── theme.txt            Ventoy edition
│       ├── theme-grub.txt       GRUB edition
│       ├── background.png
│       ├── icons/
│       ├── item_*.png
│       ├── select_*.png
│       ├── terminal_box_*.png
│       └── *.pf2
├── assets/
│   ├── fonts/                   shared PF2 fonts
│   ├── icons/                   shared icon source
│   └── slices/                  shared nine-slice source
├── backgrounds/                 processed 1920×1080 wallpapers
├── previews/                    one preview per design
├── docs/                        gallery, wallpaper sheet and animated preview
├── src/                         asset and theme generators
├── ventoy.json.example          ready-to-copy Ventoy configuration
├── LICENSE                      MIT
└── LICENSE-DejaVu.txt           DejaVu font license
```

## Troubleshooting

**The installer stops with "GRUB is set to a text console".**
Remove `GRUB_TERMINAL=console` or `GRUB_TERMINAL_OUTPUT=console` from
`/etc/default/grub`, run `sudo update-grub`, then run the installer again.
A graphical theme cannot appear on a text console.

**The menu is skipped during boot.**
The installer sets `GRUB_TIMEOUT_STYLE=menu` and raises a zero timeout to 10
seconds. If you changed those values afterwards, set them again and run
`sudo update-grub`.

**GRUB prints "error: unrecognized number" and falls back to a text menu.**
GRUB's theme parser accepts whole percentages only. Replace values such as
`top = 7.5%` with `top = 8%` (or use pixels). The installer refuses themes that
contain fractional percentages, so an installed theme is never affected.

**A label shows empty boxes instead of characters.**
The PF2 fonts contain Latin text. Use ASCII in labels, or rebuild the fonts
with the missing glyphs using `grub-mkfont`.

**The theme is installed but the background is missing.**
Check that `/etc/default/grub` contains:

```
GRUB_THEME="/boot/grub/themes/aurora/theme.txt"
```

Then run `sudo update-grub`. The installer validates the background, fonts and
theme syntax before copying, so a missing file usually means the folder was
edited later.

**The installer says the folder was not created by Aurora.**
`/boot/grub/themes/aurora` already exists and does not belong to this project.
Move it away first. The installer will not delete it for you.

**A design looks cramped on a small screen.**
The layout is tuned for 1024×768; below that, labels can crowd each other. Use a
display mode of at least 1024×768. In `/etc/default/grub`, set
`GRUB_GFXMODE=1024x768,auto` (or higher) and run `sudo update-grub`. Ventoy
reads `gfxmode` from `ventoy.json`.

**Ventoy shows the theme, but the text uses a generic font.**
Add the theme's `.pf2` files to the `fonts` array in `ventoy.json`. Ventoy
loads only the fonts listed there, unlike the system GRUB menu, which loads the
fonts next to the installed theme automatically.

**Ventoy shows no theme.**
Check that every path in `theme.file` points to an existing `theme.txt` on the
Ventoy partition and that the JSON is valid. Ventoy 1.1.18 also offers
**F5 → Tools → Theme Select** to switch themes live. If Ventoy booted in text
mode (press F7 to toggle), GRUB themes cannot be drawn.

## License

The theme layout, installer and generated graphics are released under the
**MIT License** — see [LICENSE](LICENSE).

The DejaVu fonts are covered by their own permissive license, included in
[LICENSE-DejaVu.txt](LICENSE-DejaVu.txt).

The anime wallpapers are **not** covered by the MIT license. They are bundled
for personal use; the original artists retain their rights. If you republish
this repository, replace the files in `backgrounds/` and each design's
`background.png` with artwork you are allowed to share, or credit the original
creators.

## Credits

- Theme layout, scripts and generated assets: Mahdi Bin Iqbal
- Fonts: [DejaVu Fonts](https://dejavu-fonts.github.io/)
- Icons: drawn from scratch for this project
- Wallpaper artwork: original creators; bundled for personal use
- Built for [Ventoy](https://www.ventoy.net/) and
  [GRUB 2](https://www.gnu.org/software/grub/)

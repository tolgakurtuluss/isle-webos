# LEGO Island for LG webOS TVs

A webOS TV port of [isle-portable](https://github.com/isledecomp/isle-portable), the portable version of LEGO Island (1997) built from the [isledecomp](https://github.com/isledecomp/isle) decompilation. It runs natively on the TV's 32-bit ARM chip and draws with OpenGL ES 3 (falling back to ES 2).

**You need your own copy of LEGO Island 1.1 (English).** This package holds only the program. It contains no game data and never downloads any.

![The Information Center on an LG TV](docs/screenshots/info-center.png)

*The Information Center, running on an LG webOS 5 TV (0.0.2).*

> Status: 0.0.2, a test build. It starts from the TV's app list and plays on a webOS 5 TV (LG 50UN73006LA). Other webOS versions haven't been tried yet, so reports are welcome.

## Install

The `.ipk` is about 2 MB.

- **webOS Dev Manager** or **Homebrew Channel** (rooted TVs): install `com.tk.isle_<version>_arm.ipk` from the [releases](../../releases).
- **Developer Mode + ares CLI**: `ares-install --device <your tv> com.tk.isle_<version>_arm.ipk`

Then start **LEGO Island (port)** from the TV's app list.

## Game files

The game needs 46 files from the LEGO Island 1.1 (English) disc, about 550 MB in all: the `.SI` scripts under `Lego/Scripts` and the `.DTA` files plus `WORLD.WDB` under `DATA/disk/LEGO/data`. Put them on a USB drive in one of two ways:

1. **Folders:** copy the `Lego` and `DATA` folders from the disc (or the mounted ISO) to the USB drive, at the top or inside one or two folders, for example `USB:/LEGO Island/Lego` and `USB:/LEGO Island/DATA`. The game reads them straight from the drive.
2. **Disc image:** put the image itself (for example `LEGO_ISLANDI.ISO`, or the `.bin` of a `.bin/.cue` pair) at the top of the drive or in one folder. On first start the app unpacks it once, into its data folder on the TV, or next to the image when the TV has less than about 700 MB free. A progress screen shows while it works.

Folder and file names don't need to match in case. If nothing is found, the app says what it looked for.

## Controls

| | TV remote | Gamepad (isle-portable's own layout) |
|---|---|---|
| Point and click | Magic Remote pointer, OK | right stick, A or right trigger |
| Walk and drive | arrows | left stick or d-pad |
| Skip video, options menu | Back | Back / View |
| Pause | – | Start |

The package carries the community gamepad list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)), so DualSense, DualShock, Xbox, Switch Pro, Logitech and hundreds of other USB and Bluetooth pads are recognised. A pad that isn't in the list gets a common generic layout. To add your own mappings, put a `gamecontrollerdb.txt` in the data folder. The TV remote is not taken as a gamepad, and `isle-webos.log` names every pad, how it was recognised and the first 40 buttons pressed.

Not every control has been tried on the TV yet. A USB keyboard and mouse work too.

## Settings, saves and logs

Everything the app writes stays in `data/` inside its folder on the TV (`/media/developer/apps/usr/palm/applications/com.tk.isle/data`):

- `isle-webos.log`: start-up messages (TV model, memory, where the game files were found, renderer) and the game's own log; `isle-webos.prev.log` keeps the run before
- `isle.ini`: settings (the same keys as isle-portable)
- save games
- `game/`: the unpacked disc image, if you used one

## What the port changes

The changes are in [`patches/isle-webos.patch`](patches/isle-webos.patch), against isle-portable `76c622a`:

- `ISLE/platform/webos.cpp`: the webOS platform. Full screen, the data folder, Back acts as Escape, a text screen for errors instead of desktop message boxes.
- `ISLE/webos/webosfiles.cpp`: the log, finding the game files on USB, and a small ISO 9660 reader that unpacks `.iso` and raw `.bin` images.
- `ISLE/islemain.cpp`: ignores the JSON launch argument webOS passes (`{"@system_native_app":true,...}`).
- `miniwin/src/ddraw/ddraw.cpp`: on webOS the shell always shows the app full screen and SDL can't change that, so a failed `SDL_SetWindowFullscreen` is only a warning.
- `LEGO1/.../legovideomanager.cpp`: fails cleanly, instead of crashing, when no 3D device is found.

It ships [SDL3 for webOS](https://github.com/webosbrew/SDL-webOS/tree/webOS-3.4.x) by webosbrew in `lib/`. Native multiplayer (libwebsockets) and the config tool are left out.

## Building

```sh
scripts/build.sh
```

This downloads the [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4) webOS NDK, SDL3 for webOS and isle-portable at pinned commits, applies the patch and writes `dist/com.tk.isle_<version>_arm.ipk`. It needs git, curl, CMake 3.25+, Ninja, Python 3 and Node with npm.

On GitHub, every push builds the `.ipk` and checks it against library lists from real LG firmware (`compat/`). Raising the version in `webos/appinfo.json` on `main` publishes a release with the `.ipk` and a Homebrew Channel manifest; the notes come from [CHANGELOG.md](CHANGELOG.md).

## More screenshots

| | |
|---|---|
| ![The intro video](docs/screenshots/intro-video.png) | ![The revolving door](docs/screenshots/revolving-door.png) |

## License

isle-portable is [LGPL-3.0](LICENSE), and so are this port's changes. With isle-portable's extensions turned on (as here) the program also contains libweaver, which is GPL-3.0, so the `.ipk` as a whole is distributed under GPL-3.0 terms. Other parts: SDL3 (zlib), iniparser (MIT), miniaudio (public domain or MIT-0), libsmacker (LGPL-2.1). See [THIRD_PARTY.md](THIRD_PARTY.md); the full texts are in the app's `licenses/` folder.

LEGO and LEGO Island are trademarks of the LEGO Group. This port is not made, sponsored or endorsed by the LEGO Group or by the isledecomp project. The game data belongs to its owners and is not part of this repository.

# Changelog

## 0.0.3

- DualSense and other gamepads: the TV's SDL already recognised the DualSense, but it never loaded the community controller list, because the list's lines are marked for Linux and SDL on the TV calls its platform "webOS". The package now carries the community list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)) and the game loads it: Xbox, DualShock, DualSense, Switch Pro, Logitech and hundreds of other USB and Bluetooth pads.
- A pad that isn't in the list gets a common generic layout, so it still plays. A `gamecontrollerdb.txt` of your own in the data folder is loaded too.
- The TV remote and the TV's virtual pads are not taken as gamepads. Pads plugged in before the game starts are picked up even when a setup screen was showing.
- `isle-webos.log` names every pad, how it was recognised (known pad, generic layout or not used) and the first 40 gamepad buttons pressed.
- Not tried on the TV yet with real pads.

## 0.0.2

- Starts from the TV's app list: the JSON launch argument webOS passes is ignored instead of stopping the game with "Invalid argument(s)".
- No more "SetCooperativeLevel failed: Generic failure": SDL for webOS can't switch full screen (the shell already shows the app full screen), so that is now a warning.
- No crash when no 3D device is found; the game reports it and exits.
- The text screen for errors and unpacking no longer asks for full screen.
- Played on an LG webOS 5 TV.

## 0.0.1

- First test build: isle-portable for webOS with SDL3 for webOS, game files from USB folders or a disc image unpacked once, log file, Back as Escape.

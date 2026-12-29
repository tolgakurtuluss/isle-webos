# Changelog

## 0.0.2

- Starts from the TV's app list: the JSON launch argument webOS passes is ignored instead of stopping the game with "Invalid argument(s)".
- No more "SetCooperativeLevel failed: Generic failure": SDL for webOS can't switch full screen (the shell already shows the app full screen), so that is now a warning.
- No crash when no 3D device is found; the game reports it and exits.
- The text screen for errors and unpacking no longer asks for full screen.
- Played on an LG webOS 5 TV.

## 0.0.1

- First test build: isle-portable for webOS with SDL3 for webOS, game files from USB folders or a disc image unpacked once, log file, Back as Escape.

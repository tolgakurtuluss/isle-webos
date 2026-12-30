LEGO Island (isle-portable) for LG webOS TVs - unofficial test build 0.0.3

This package holds only the program. It contains NO game data.
You need your own copy of LEGO Island 1.1 (English).

Getting the game files onto the TV (pick one):
 1. Copy the "Lego" and "DATA" folders from your disc (or the mounted ISO)
    to a USB drive, at the top of the drive or inside one or two folders,
    for example  USB:/LEGO Island/Lego  and  USB:/LEGO Island/DATA .
    The game reads them straight from the USB drive (about 550 MB).
 2. Or put the disc image itself (for example LEGO_ISLANDI.ISO, or a .bin
    from a .bin/.cue pair) at the top of the USB drive or in one folder.
    On first start the app unpacks it once (about 550 MB) into the app's
    data folder on the TV, or next to the image if the TV is short on space.

Controls:
 - Magic Remote pointer: mouse. OK clicks.
 - Arrow keys: walk and drive.
 - Back: Escape (skip videos, open the options menu).
 - Gamepads work too: DualSense, DualShock, Xbox, Switch Pro, Logitech and
   hundreds of other USB and Bluetooth pads, from the community list packed
   with the app (gamecontrollerdb.txt). A pad that isn't in the list gets a
   generic layout. Your own gamecontrollerdb.txt in the data folder is loaded
   too. The log names each pad and how it was recognised.

Files the app writes, in <app folder>/data :
 - isle-webos.log (and isle-webos.prev.log from the run before)
 - isle.ini (settings), save games, game/ (unpacked disc image)

Sources and licenses: isle-portable is LGPL-3.0; with its extensions the
program also contains GPL-3.0 code (libweaver). SDL3 (zlib), iniparser (MIT),
miniaudio (public domain / MIT-0), libsmacker (LGPL-2.1). Full texts are in
the licenses folder. LEGO and LEGO Island are trademarks of the LEGO Group;
this port is not made or endorsed by the LEGO Group.

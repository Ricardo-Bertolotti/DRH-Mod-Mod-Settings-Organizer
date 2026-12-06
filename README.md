# Mod Settings Organizer

<!-- drh:show -->
The MODS page of the settings, tidy: a sort line on top, then every mod under its name, as big as the tabs' names, its options folded until you want them.

- Click a mod's name (or press select on a controller) to show its options, and again to hide them. The arrow on the right shows which: down when folded, up when open.
- Click the star before a name to make it a favorite (the star fills in): favorites stay on top.
- The first line sorts the rest: click **SORT A-Z** (arrow down) for **SORT Z-A** (arrow up) and back. Your choice and favorites are remembered.
- The scroll bar fits what is shown: no scrolling into empty space, and no bar when everything fits.
- Long names go on a second line instead of being cut.
- Works for every mod you install, with nothing to set up.
- What you open stays open while the settings are up, also when you switch tabs; the page starts folded the next time.
- On a controller: up and down go through the sort line, the names and the open options; left from a name goes to its star.
- The other tabs (Graphics, Audio, Controls...) are left as they are.
<!-- /drh:show -->

## How it works

When the settings show a tab, the mod looks at it once: on the MODS tab it reads the yellow headers the game drew over each mod's options, sorts them, and shows its own header in their place: the star, the name at the tabs' size and the fold arrow (the game's come back when you leave the tab). It finds the option rows through the menu navigation the game links for the controller, and while the page is shown it drives the scroll bar's art itself (arrows, track, handle), so the scrolling ends where the shown options end. It changes only the rows' place, whether they are shown, their up and down links, and what their focus scrolls. Nothing runs per frame and nothing is sent to the server; everything it holds is let go when the settings close. Your sort choice and favorites are kept in the mod's data folder (`prefs.json`): read when the MODS page is shown, let go when the settings close, written only when something changes.

It reads game internals (the settings rows, the scroll bar and the menu navigation), so it is `extends` and tested on DRH 20.

## Changelog

### 1.0.1

- Works on DRH 20: opening the MODS page no longer freezes the game.

## License

GPL-3.0, see [LICENSE](LICENSE).

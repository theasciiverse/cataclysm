# Changes from upstream

This is the Asciiverse packaging of [Cataclysm](https://github.com/Whales/Cataclysm),
Whales' post-apocalyptic roguelike (2010 to 2013), licensed under the
Creative Commons Attribution-ShareAlike 3.0 Unported License (`LICENSE`,
added by Whales on 2013-03-27). Its community fork became Cataclysm: Dark
Days Ahead; this is the original.

Upstream is the `upstream` remote. The `asciiverse` branch starts from
upstream's `master` at `f9b2b24` (2022-02-01, a README update; the last
code is `0062bb2` of 2013-01-17, "Last commit before I wipe my hard
drive"), with its full history.

## Making it build and run

`e722627`, one commit. Whales' last commit left work in progress, and the
2012 code predates 64-bit and today's compilers:

- `map.cpp`: an unfinished faster `map::sees()` ("WIP") broke off in the
  middle of a statement; removed. The working `map::sees()` after it is
  unchanged.
- `item.cpp`: `food->health` had been renamed `healthy` in `itype.h` but
  not here.
- `iuse.cpp`: the new vitamins item called `add_msg()` without `g->`.
- `calendar.h`, `calendar.cpp`: `calendar::operator=` takes a const
  reference, so `game_message` can be assigned again.
- `setvector.cpp`: string pointers were read through `va_arg` as `int`,
  which cuts them in half on 64-bit; the game crashed at start. They are
  read as `char *` now.
- Non-void functions that fell off their end return now
  (`mapbuffer::add_submap`, `pcomp`, `invert_color`,
  `game::pl_refill_vehicle`, `vehicle::fire_turret_internal`).
  `add_submap` smashed the stack on the first new game at `-O1` and up.

## Ours

- **Folders** (`main.cpp`): when the game's data is
  beside the program (an installed copy), it plays from the player's own
  folder: `$XDG_STATE_HOME/cataclysm` (usually `~/.local/state/cataclysm`),
  or `~/Library/Application Support/cataclysm` on macOS. The shipped data
  files (`motd`, `LAB_NOTES`, `NAMES_*`, `NPC_HINTS`) are copied there at
  every start; `options.txt`, `keymap.txt`, character templates and
  `save/` are the player's and are kept. Run from the source folder, it
  uses the current folder as before.
- `main.cpp`: no `system("clear")` at exit; ncurses restores the screen.
- `monster.cpp`: a debug view wrote up to 11 bytes into `char buff[2]`.
- **Windows in the console** (since v20130117-av.2, x64 and ARM64):
  upstream's Windows build draws in a window of its own
  (`catacurse.cpp`, GDI). The files that included it under `_WIN32` ask
  for it only under `CATA_WINCURSE` now, which is never defined, so
  Windows takes the `<curses.h>` path, built against PDCurses, which draws
  in the console as ncurses does in a terminal. No change on Linux or
  macOS. `posix_time.h` and `posix_time.cpp` define `timespec` and
  `nanosleep()` for 2012's MinGW only, not MinGW-w64, which has both.
  The folders above apply on Windows too: the player's folder is
  `%APPDATA%\cataclysm`, and the program's own folder comes from
  `_get_pgmptr()`.

Not added: session logging (the game has no single input point to hook;
left for a later release).

## Packaging (new files)

- `asciiverse/build.sh`: builds with upstream's Makefile, compiler, flags
  and curses from the environment.
- `asciiverse/package.sh`: the av archive: `cataclysm`, `data/` (the six
  read-only files), `LICENSE`, `README.txt`, `README.upstream`. Left out:
  `data/termfont` and `data/FONTDATA`, used only by upstream's own Windows
  window.
- `asciiverse/README.txt`: how to play it.
- `asciiverse/record.sh`: records `asciiverse/cataclysm.cast`, the 100x30
  catalog preview, with hub's castrec.
- `asciiverse/win-pdcurses.sh`: PDCurses 3.9 (public domain), pinned by
  its commit, for the Windows build, linked in statically.
- `.github/workflows/release.yml`: static musl Linux (x86-64, ARM64) in
  Alpine, macOS (x86-64, ARM64, both on the Intel runner with `-arch`),
  and Windows x64 and ARM64 in MSYS2 (UCRT64 gcc, CLANGARM64 clang),
  where `asciiverse/build.sh` compiles every source but `catacurse.cpp`
  itself and links PDCurses and winpthreads (`nanosleep()`) statically;
  `asciiverse/package.sh` zips `cataclysm.exe` there. On a pushed tag.
- `.gitignore`.

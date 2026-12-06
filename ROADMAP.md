# Roadmap

Where fast-track-emu is headed and in what order. The detailed, tickable task
list lives in [`TODO.md`](TODO.md); each milestone below names the `TODO.md`
sections it covers.

## Vision

EmuDeck's quality-of-life setup — emulators installed, sensible configs
applied, a library layout, and everything launchable from Steam — expressed
declaratively in Nix. Enable one option, switch, and the emulation setup is
reproducible across machines, with in-app config edits still preserved.

Longer term this repo becomes the framework's standalone **gaming flake**:
the gaming modules move here out of fast-track-nix so non-gamers don't carry
them, and the repo will likely be renamed to match.

## Where we are

**Prototype.** A Home Manager module (`ft.emulation`) exists: it installs the
EmuDeck emulator set as Flatpaks, seeds EmuDeck-derived configs once into
`<emulationPath>/.configs/`, and symlinks each emulator at them. It has never
been evaluated against a real system, has no lockfile, CI, or tests, and isn't
consumed by any other repo yet.

---

## Milestones

Each milestone ends with exit criteria; the next one starts when they hold.

### M0 — Foundation

Get the repo onto the same footing as fast-track-nix and settle the decisions
that everything else depends on.

- Packaging decision: Flatpak vs. nixpkgs, per emulator.
- Wiring decision: how consumers pull this flake in alongside fast-track-nix.
- Repo standards: `CLAUDE.md`, lockfile, formatter/linter config, CI,
  renovate, review automation, `feature → testing → main` branches.

*TODO.md:* Packaging decision · Repo standards · Framework fit

**Exit criteria:** both decisions recorded; CI green on `testing` running
`nix fmt`, `statix`, `trufflehog`, `nix flake check`.

### M1 — MVP: a working emulation setup

A consumer enables `ft.emulation`, switches, and launches ES-DE and every
emulator from Steam with EmuDeck's configs applied.

- Final emulator set (Ryujinx and DuckStation replaced), installed per the M0
  packaging decision.
- Config paths verified against real installs; per-system library layout.
- Steam shortcuts for ES-DE and each emulator via `ft.steamConfig`;
  Steam ROM Manager removed.
- Smoke test in `ft-testing`; README.

*TODO.md:* Module correctness · Steam integration · Testing & docs

**Exit criteria:** smoke test passes; a real machine switches cleanly and every
emulator launches from Steam with its seeded config.

### M2 — Per-game library in Steam

Every ROM shows up in Steam as its own entry, without hand-maintained lists.

- ROM-folder scraper that maps `roms/<system>/` to emulator launch commands
  and emits `nonSteamApps` entries (generated Nix file vs. activation-time:
  decided at the start of this milestone).
- Artwork lookup (SteamGridDB, key via sops); extension filters and multi-disc
  handling.

*TODO.md:* ROM scraping → per-game Steam shortcuts

**Exit criteria:** adding a ROM to a system folder and re-running the flow
yields a launchable Steam entry with artwork.

### M3 — Configurability & lifecycle

Make it comfortable for more than one consumer to live with long-term.

- Per-emulator toggles; configs, symlinks and shortcuts follow them.
- An upgrade/reset path so changes to bundled configs can reach existing
  installs.

*TODO.md:* Emulator selection · Config lifecycle

**Exit criteria:** a consumer can install a subset of emulators, and can pick
up updated bundled configs without hand-deleting directories.

### M4 — The gaming flake

Absorb the gaming modules from fast-track-nix and take the final name.

- Rename the repo.
- Move in the chosen gaming modules (`ft.gaming`, `ft.wine`, `ft.steamConfig`,
  `ft.frameShell`, maybe `ft.moonlight`) and their inputs; add NixOS module
  outputs.
- Consumers (ft-testing, ft-home, ft-template) switch to this flake for gaming.

*TODO.md:* Becoming the gaming flake

**Exit criteria:** fast-track-nix no longer contains the moved modules; the
moved VM tests pass against this flake; ft-home's gaming machines build.

### M5 — EmuDeck parity extras

- BIOS presence check per system.
- Save/state backup or sync (possibly via `ft.rclone`).
- Steam Input controller templates.

*TODO.md:* Quality of life (EmuDeck parity)

---

## Out of scope (for now)

- Darwin support (the framework's Darwin tree is still a stub).
- Bundling ROMs, BIOS files, or anything else that must be user-supplied.

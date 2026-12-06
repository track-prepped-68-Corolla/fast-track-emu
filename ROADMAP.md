# Roadmap

Status: **prototype**. The Home Manager module (`ft.emulation`) installs the
EmuDeck emulator set via Flatpak, seeds EmuDeck-derived configs into
`<emulationPath>/.configs/`, and symlinks each emulator at them. It has not yet
been evaluated against a real system, has no lockfile, and no tests.

Items are checkboxes so progress can be ticked off in PRs.

---

## MVP

Goal: a consumer can enable `ft.emulation`, switch, and launch ES-DE and every
emulator from Steam with EmuDeck's configs applied.

### Flake hygiene
- [ ] Commit a `flake.lock`.
- [ ] Drop the unused `self` binding in `outputs` (deadnix).
- [ ] Drop or wire up the unused `nixpkgs` / `home-manager` inputs; make
      `nix-flatpak` follow `nixpkgs`.
- [ ] Add CI running `treefmt`, `statix check .`, `trufflehog git .`, and
      `nix flake check`.

### Module correctness
- [ ] Remove `lib.mkDefault` from `services.flatpak.packages` — on a list it
      makes any consumer addition *replace* the emulator set instead of merging.
- [ ] Replace Ryujinx (`org.ryujinx.Ryujinx`). Candidate: the Ryubing fork's
      community Flatpak `io.github.ryubing.Ryujinx` (check it is still on
      Flathub). Port `configs/org.ryujinx.Ryujinx/` and the symlink/seed entries
      to the new app ID's sandbox path.
- [ ] Replace DuckStation (`org.duckstation.DuckStation`). Candidates: a
      RetroArch PS1 core (Beetle PSX HW or SwanStation, no extra Flatpak) or
      another standalone PS1 emulator. Remove `configs/duckstation/` and its
      `~/.local/share/duckstation` symlink; add core/config for the choice.
- [ ] Verify every config symlink target against the real Flatpak sandbox
      layout, especially: mGBA,
      PCSX2 `inis`, Vita3K and ES-DE (`~/.config/...`).
- [ ] Grant Flatpak filesystem access to `emulationPath` declaratively
      (nix-flatpak `overrides`) instead of relying on each app's manifest.
- [ ] Create EmuDeck's per-system layout (`roms/<system>/`, `bios/`,
      `saves/<emulator>/`, `storage/`) rather than only the top-level dirs.

### Steam integration (replaces Steam ROM Manager)
- [ ] Use the framework's `ft.steamConfig` (steam-config-nix) to declare
      `programs.steam.config.nonSteamApps` entries for ES-DE and each
      installed emulator, with SteamGridDB artwork.
- [ ] Remove `steam-rom-manager` from `home.packages` and delete
      `configs/steam-rom-manager/`.

### Framework fit
- [ ] Decide placement: stay a standalone flake consumed alongside
      fast-track-nix, or upstream as a framework HM module.
- [ ] Bring the module in line with fast-track-nix conventions (option docs,
      `mkDefault` only on scalars, no personal data).

### Testing & docs
- [ ] Smoke test in `ft-testing` (at minimum: HM activation evaluates, configs
      are seeded, symlinks resolve).
- [ ] README: what it installs, how to enable it, `emulationPath`, how to reset
      an emulator to defaults, NixOS prerequisite (`services.flatpak.enable`).

---

## Post-MVP

### ROM scraping → per-game Steam shortcuts
- [ ] Script that walks `roms/<system>/`, maps each system to its emulator +
      launch arguments, and emits one `nonSteamApps` entry per game.
      Open design question: generate a committed Nix file (keeps evaluation
      pure, re-run the script to refresh) vs. patching shortcuts at activation
      time.
- [ ] Artwork lookup per game (SteamGridDB API; needs a key via sops).
- [ ] Respect per-system extension filters and multi-disc (`.m3u`) handling.

### Emulator selection
- [ ] Per-emulator toggles (e.g. `ft.emulation.emulators.<name>.enable`) so
      consumers install only what they use; configs/symlinks/shortcuts follow
      the same toggles.

### Config lifecycle
- [ ] Seed-once means updates to `configs/` never reach existing installs.
      Add a reset/upgrade path (e.g. an `ft` recipe or versioned seed marker).

### Quality of life (EmuDeck parity)
- [ ] BIOS presence check per system.
- [ ] Save/state backup or sync (possibly via `ft.rclone`).
- [ ] Steam Input controller templates for emulators and ES-DE.

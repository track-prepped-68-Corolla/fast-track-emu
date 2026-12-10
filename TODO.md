# TODO

Status: **prototype**. The Home Manager module (`ft.emulation`) installs the
EmuDeck emulator set via Flatpak, seeds EmuDeck-derived configs into
`<emulationPath>/.configs/`, and symlinks each emulator at them. It has not yet
been evaluated against a real system, has no lockfile, and no tests.

Task checklist; tick items off in PRs. See `ROADMAP.md` for the milestones these sections roll up into.

---

## MVP

Goal: a consumer can enable `ft.emulation`, switch, and launch ES-DE and every
emulator from Steam with EmuDeck's configs applied.

### Packaging decision (do first — it changes every path below)
- [ ] Re-evaluate Flatpak vs. nixpkgs, per emulator. Criteria:
      - **nixpkgs:** pinned by `flake.lock`, rolled back with the generation,
        no `services.flatpak` prerequisite, configs live at plain XDG paths (no
        `~/.var/app` sandbox or filesystem overrides), follows the framework's
        nixpkgs pin.
      - **Flatpak:** upstream-built and often newer, matches EmuDeck's paths
        and bundled configs as-is, covers emulators nixpkgs lacks or lags on.
      - Check for each emulator: present in nixpkgs? how far behind upstream?
        any licensing/takedown risk (affects both channels)?
- [ ] Record the decision (all-nixpkgs, all-Flatpak, or mixed with a
      per-emulator reason) in the README.
- [ ] If any emulator moves to nixpkgs: drop its `~/.var/app/<id>` symlink
      target in favour of the XDG path, and drop `nix-flatpak` entirely if
      nothing is left on Flatpak.

### Repo standards (pulled from fast-track-nix / ft-testing)
- [ ] `CLAUDE.md` describing this repo's purpose, layout and hard rules,
      mirroring the framework's.
- [ ] Commit a `flake.lock`; drop the unused `self` binding and the unused
      `nixpkgs` / `home-manager` inputs (or wire them up); make any remaining
      inputs follow `nixpkgs`.
- [ ] `treefmt.toml` (nixfmt + `deadnix --edit`) and `statix.toml`, plus
      `formatter` and `devShells` outputs, same as fast-track-nix.
- [ ] CI (`.github/workflows/ci.yml`) modelled on fast-track-nix: actions
      pinned by commit SHA, Determinate Nix installer + magic-nix-cache,
      `nix fmt`, `statix check .`, `trufflehog`, `nix flake check`.
- [ ] `renovate.json` (github-actions manager, base branch `testing`) and the
      daily `nix-update.yml` input-update workflow.
- [ ] Review automation: `.coderabbit.yaml` and the `claude.yml` /
      `claude-review-on-coderabbit.yml` workflows.
- [ ] `.github/ISSUE_TEMPLATE/` (bug report, feature request),
      `.gitattributes`.
- [ ] Branch workflow `feature → testing → main`: create a `main` branch
      (only `testing` exists today) and protect both.
- [ ] Module conventions from fast-track-nix `CONTRIBUTING.md`: `cfg` binding,
      `mkDefault` on scalars only, `type` + `description` on every option, no
      personal data.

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
- [ ] Verify every config symlink target against the real install layout
      (sandbox or XDG, per the packaging decision), especially mGBA, PCSX2
      `inis`, Vita3K and ES-DE.
- [ ] For anything still on Flatpak: grant filesystem access to
      `emulationPath` declaratively (nix-flatpak `overrides`) instead of
      relying on each app's manifest.
- [ ] Create EmuDeck's per-system layout (`roms/<system>/`, `bios/`,
      `saves/<emulator>/`, `storage/`) rather than only the top-level dirs.

### Steam integration (replaces Steam ROM Manager)
- [ ] Use the framework's `ft.steamConfig` (steam-config-nix) to declare
      `programs.steam.config.nonSteamApps` entries for ES-DE and each
      installed emulator, with SteamGridDB artwork.
- [ ] Remove `steam-rom-manager` from `home.packages` and delete
      `configs/steam-rom-manager/`.

### Framework fit
- [ ] Wiring with fast-track-nix: how consumers pull this flake in (consumer
      opt-in vs. framework input). Tracked in the "Gaming Split" section of
      fast-track-nix's `Todo.md`; this repo follows that decision.

### Testing & docs
- [ ] Smoke test in `ft-testing` (at minimum: HM activation evaluates, configs
      are seeded, symlinks resolve).
- [ ] README: what it installs, how to enable it, `emulationPath`, how to reset
      an emulator to defaults, NixOS prerequisites (e.g. `services.flatpak.enable`, if Flatpak stays).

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

### Becoming the gaming flake
- [ ] Choose the final repo name and rename (GitHub redirects the old URL, but
      update flake input URLs in consumers).
- [ ] Take over the gaming modules split out of fast-track-nix (candidates:
      `ft.gaming`, `ft.wine`, `ft.steamConfig`, `ft.frameShell`, maybe
      `ft.moonlight`) with their inputs, keeping the `ft.*` option names.
- [ ] Add NixOS module outputs alongside `homeManagerModules` (most of those
      modules have a NixOS half).
- [ ] Point ft-testing's `wine` / `moonlight` / `steam-config` VM tests at
      this flake.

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

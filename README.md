# jnix

Third-party packages that nixpkgs lacks, built every day into the
[justanoobcoder](https://justanoobcoder.cachix.org) Cachix cache.

| Package        | Version        | Upstream                                                          | Updated by CI                        |
| -------------- | -------------- | ----------------------------------------------------------------- | ------------------------------------ |
| `clice`        | 1.2.0          | [clice-io/clice](https://github.com/clice-io/clice)               | yes                                  |
| `deckcraft`    | 0.21.0         | [storytold/deckcraft](https://github.com/storytold/deckcraft)     | yes                                  |
| `fcitx5-areca` | 8.3.39         | [xhkzeroone/ArecaIME](https://github.com/xhkzeroone/ArecaIME)     | yes                                  |
| `gridcraft`    | 0.20.0         | [storytold/gridcraft](https://github.com/storytold/gridcraft)     | yes                                  |
| `mailcraft`    | 0.19.0         | [UCSLabs/mailcraft](https://github.com/UCSLabs/mailcraft)         | yes                                  |
| `nimbra`       | 0.1.94         | [nimbra-mail/desktop](https://github.com/nimbra-mail/desktop)     | yes                                  |
| `pdfcraft`     | 0.23.2         | [storytold/pdfcraft](https://github.com/storytold/pdfcraft)       | yes                                  |
| `photocraft`   | 0.25.0         | [storytold/photocraft](https://github.com/storytold/photocraft)   | yes                                  |
| `pollen`       | afe11ac        | [noctalia-dev/pollen](https://github.com/noctalia-dev/pollen)     | yes, to the newest commit            |
| `rustidian`    | 0.1.17         | [MasihMoafi/rustidian](https://github.com/MasihMoafi/rustidian)   | yes                                  |
| `vectorcraft`  | 0.27.0         | [storytold/vectorcraft](https://github.com/storytold/vectorcraft) | yes                                  |
| `wordcraft`    | 0.22.0         | [storytold/wordcraft](https://github.com/storytold/wordcraft)     | yes                                  |
| `zalux`        | 1.6.1          | [todo-laterx/zalux-r](https://github.com/todo-laterx/zalux-r)     | yes                                  |

## How it is published

`.github/workflows/publish.yml` runs daily at 21:17 (Asia/Ho_Chi_Minh), on every push to `main`
that touches more than Markdown files, and by hand. A daily run first runs `scripts/update`: it
bumps nixpkgs, then Pollen, then each package with [nix-update](https://github.com/Mic92/nix-update), one
commit each. A bump that doesn't build is dropped and the run fails after publishing the
rest. The run then builds every package, pushes the closures to Cachix, pushes the bumps to
`main` and moves the `cachix` branch.

Follow the `cachix` branch, never `main`: it only points at commits whose builds are in the
cache.

## Using it

```nix
inputs.jnix.url = "github:justanoobcoder/jnix/cachix";
```

```nix
nix.settings = {
  substituters = [ "https://justanoobcoder.cachix.org" ];
  trusted-public-keys = [ "justanoobcoder.cachix.org-1:D2/vJZSn8o8Fpsxzbjc9tHo2/D1ejBUqc4r71UvDVyk=" ];
};
environment.systemPackages = [ inputs.jnix.packages.${pkgs.stdenv.hostPlatform.system}.mailcraft ];
```

The packages are built against jnix's own nixpkgs. A store path only matches the cache when
evaluated from that nixpkgs, so don't override `jnix`'s `nixpkgs` input. `fcitx5-areca` is a
plugin loaded into the system's fcitx5, so it must be built against the same nixpkgs as the
system: make the system's `nixpkgs` follow `jnix/nixpkgs` rather than the other way round.

## Adding a package

Add `packages/<name>/default.nix` as a flake-parts module setting `perSystem.packages.<name>`, and add the
name to `updatable` in `scripts/update` if nix-update can bump it. Add its row to the table above;
`scripts/update` rewrites the row's version cell with each bump.

`pollen` is not one package but the parts of the Pollen desktop: `pollen-desktop`, `pollen-session`,
`pollen-greeter`, `pollen-settings`, `pollen-calc`, `luciole`, `umbriel` and
`xdg-desktop-portal-umbriel`. They come from upstream's flake, the `pollen` input, with the patches in
`packages/pollen`. A commit that a patch no longer applies to fails its bump, and the run keeps the old
one until the patch is rebased. Upstream's NixOS module for the login screen is at
`inputs.jnix.inputs.pollen.nixosModules.pollen-login`; set its `package` to jnix's `pollen-greeter`.

An ArtCraft app from storytold is a `packages/<name>/default.nix` calling `packages/_craftapp` with its
name, version, hash and description; it repackages the prebuilt Linux release. The apps' text tools
look for fonts only under `/usr/share/fonts`, so on NixOS link that to the system fonts
(`fonts.fontDir.enable` and a tmpfiles `L+` rule to `/run/current-system/sw/share/X11/fonts`).

`nimbra` shows mail in its bundled WPE WebKit only when WebKit's sandbox programs are at the
paths it was built with, `/usr/bin/bwrap` and `/usr/bin/xdg-dbus-proxy`; otherwise it falls back
to its own plain reader and editor. On NixOS link them with tmpfiles `L+` rules to
`${pkgs.bubblewrap}/bin/bwrap` and `${pkgs.xdg-dbus-proxy}/bin/xdg-dbus-proxy`. Spell checking
reads Hunspell dictionaries from `/usr/share/hunspell`.

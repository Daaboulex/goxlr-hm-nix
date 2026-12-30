# Development

```bash
git clone https://github.com/Daaboulex/goxlr-hm-nix
cd goxlr-hm-nix
nix develop
nix fmt
nix flake check --no-build
```

`nix develop` enters the dev shell and installs the pre-commit hooks. `nix fmt`
formats the flake and the module. `nix flake check --no-build` evaluates the
checks without building them. This repository holds a module and no package.

## Checks

The flake declares four checks of its own:

- `module-eval` instantiates the Home Manager module with
  [every option set](../tests/every-option.nix), so an error that only shows
  once an option is used surfaces.
- `apply-commands-parse` runs the commands that configuration generates
  through the packaged `goxlr-client`, which refuses one it cannot parse. Where
  an option takes one of several names, one of them is tried.
- `power-actions-reach-the-daemon` runs the apply script twice. The real daemon,
  which finds no mixer in a build, has to understand the message; a stand-in
  that answers as a daemon with a mixer does has to receive every action.
- `export-fits-module` runs `export-config.sh` on
  [a made-up status](../tests/status.json) of a full GoXLR and evaluates what
  it prints through the module's options.

A new option is added to `tests/every-option.nix`.

The formatter, the lint hooks and the dev shell come from the `std` input,
`github:Daaboulex/nix-packaging-standard`.

CI is [.github/workflows/ci.yml](../.github/workflows/ci.yml). It runs that
standard's package workflow on a push to the main branch and on a pull
request.

## Updating

The module is original code, but every command it generates is one of
`goxlr-client`, and `export-config.sh` reads the status that client prints.
Both belong to the
[GoXLR Utility](https://github.com/GoXLR-on-Linux/goxlr-utility), which nixpkgs
packages as `goxlr-utility`.

This repository pins no version of it, so `.github/update.json` records an
upstream of type `none`. A new version arrives with nixpkgs, which follows
`nixos-unstable`:
[.github/workflows/maintenance.yml](../.github/workflows/maintenance.yml)
refreshes `flake.lock` on a schedule and builds the checks against it.
`apply-commands-parse` fails when the new client refuses one of the commands. A
status in a new shape goes unnoticed, because the status the export is checked
with is a file in this repository.

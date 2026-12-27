# Apex on NixOS

Apex is installed by its own installer, which downloads the program
into `~/.local/bin/apex`. That copy is a plain glibc Linux executable:
on a regular distribution the system loader at
`/lib64/ld-linux-x86-64.so.2` and the system library folders provide
everything it needs. NixOS keeps libraries in the Nix store instead,
so the copy only starts when something puts the right libraries in
front of it. This flake provides that, in two ways that cover
different ways of starting Apex:

- The NixOS module enables `nix-ld` with every library Apex loads
  (see `nix/libraries.nix`) and turns on `hardware.graphics`. The
  loader shim then also serves programs started from a menu or a
  service, which do not inherit a login shell's loader variables.
- `apex-fhs` is a small FHS environment holding the same libraries.
  `apex-nixos` finds the installed copy in the home folder and runs
  it inside that environment. Libraries the launcher opens by name
  after startup (the browser component, audio, graphics drivers of
  the window system libraries) are found there too, and processes the
  launcher starts itself run in the same environment.

## Install

With the NixOS module (recommended):

```nix
# flake.nix
inputs.apex.url = "github:LazySeldi/apex-nix";
# configuration.nix, inside the module list
imports = [ inputs.apex.nixosModules.default ];
programs.apex.enable = true;
```

Rebuild, sign out and back in, then run the Apex installer from
apexclient.org as usual. Afterwards start Apex from the menu or with
`apex-nixos` in a terminal.

Without changing the system, add this flake's packages to your own
profile instead:

```sh
nix profile install github:LazySeldi/apex-nix
```

That provides `apex-fhs`, `apex-nixos` and `apex` in your profile.
Start Apex with `apex-nixos`. The shell installer on NixOS also
offers to add an `apex-fhs` environment to your profile; that entry
is superseded by the one from this flake.

## Update

With the module, update the flake input in your system configuration
and rebuild:

```sh
cd /etc/nixos   # your configuration folder
nix flake update apex
sudo nixos-rebuild switch --flake .
```

With a profile install, refresh the packages from this flake:

```sh
nix profile upgrade apex-fhs apex-nixos apex
```

## Starting Apex

- Menu: the module installs an `apex.desktop` entry that runs
  `apex-nixos`. If an older entry in
  `~/.local/share/applications/apex.desktop` is present, it takes
  precedence over the system entry; remove that file once so the
  system entry is used.
- Terminal: run `apex-nixos`. Running the installed copy as `apex`
  directly also works with the module enabled, because the loader
  shim covers it; without the module it fails with a loader error
  naming a system library such as `libdbus-1.so.3`.
- One-off attempt without installing anything:
  `nix run github:LazySeldi/apex-nix -- ~/.local/bin/apex`

## Removal

Module: set `programs.apex.enable = false` and rebuild.
Profile: `nix profile remove apex-fhs apex-nixos apex`.

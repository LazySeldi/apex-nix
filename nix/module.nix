self:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.apex;
  wrapper = import ./wrapper.nix pkgs;

  # Menu entry for systems without an Apex entry of their own. It goes
  # through apex-nixos, which runs the installed copy inside the FHS
  # environment; see wrapper.nix. An entry the Apex installer wrote in
  # the user's data folder takes precedence over this one while it is
  # present.
  desktopEntry = pkgs.writeTextFile {
    name = "apex-desktop-entry";
    destination = "/share/applications/apex.desktop";
    text = ''
      [Desktop Entry]
      Type=Application
      Name=Apex
      GenericName=Roblox Client
      Comment=Roblox on Linux
      Exec=${wrapper.apex-nixos}/bin/apex-nixos %u
      Icon=apex
      Terminal=false
      StartupWMClass=apex
      Categories=Game;
      MimeType=x-scheme-handler/roblox-player;x-scheme-handler/roblox;x-scheme-handler/robloxmobile;
    '';
  };
in
{
  options.programs.apex = {
    enable = lib.mkEnableOption "the system libraries the prebuilt Apex executable needs";

    extraLibraries = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "More libraries to add when `apex --check-requirements` names one that is missing.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Programs started from a terminal, a menu, or a service with the
    # plain glibc interpreter find their libraries here. The loader
    # shim installed by nix-ld is given the library folder below even
    # when the session did not pass loader variables, so the installed
    # copy also starts outside a login shell.
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = import ./libraries.nix pkgs ++ cfg.extraLibraries;
    hardware.graphics.enable = true;

    # The same programs through the FHS environment, for the paths
    # where the plain interpreter route is not enough: libraries the
    # launcher opens by name after startup are looked up in the same
    # place. `apex-nixos` finds the installed copy in the home folder.
    environment.systemPackages = [
      wrapper.apex-fhs
      wrapper.apex-nixos
      wrapper.apex
      desktopEntry
    ];
  };
}

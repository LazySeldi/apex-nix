self: { config, lib, pkgs, ... }:
let
  cfg = config.programs.apex;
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
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = import ./libraries.nix pkgs ++ cfg.extraLibraries;
    hardware.graphics.enable = true;
  };
}

{
  description = "Run the prebuilt Apex executable on NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      libraries = import ./nix/libraries.nix pkgs;

      apex-fhs = pkgs.buildFHSEnv {
        name = "apex-fhs";
        targetPkgs = _: libraries;
        runScript = pkgs.writeShellScript "apex-fhs-run" ''
          for p in "$HOME/.nix-profile/bin/apex-fhs" "''${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/bin/apex-fhs"; do
            if [ -x "$p" ]; then
              export APEX_LAUNCH_PREFIX="$p"
              break
            fi
          done
          exec "$@"
        '';
      };
    in
    {
      nixosModules.default = import ./nix/module.nix self;
      nixosModules.apex = self.nixosModules.default;

      packages.${system} = {
        inherit apex-fhs;
        default = apex-fhs;
      };

      apps.${system}.default = {
        type = "app";
        program = "${apex-fhs}/bin/apex-fhs";
      };

      formatter.${system} = pkgs.nixfmt;
    };
}

{
  description = "Run the prebuilt Apex executable on NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      wrapper = import ./nix/wrapper.nix pkgs;
    in
    {
      nixosModules.default = import ./nix/module.nix self;
      nixosModules.apex = self.nixosModules.default;

      packages.${system} = {
        inherit (wrapper) apex-fhs apex-nixos apex;
        default = wrapper.apex-fhs;
      };

      apps.${system} = {
        default = {
          type = "app";
          program = "${wrapper.apex-fhs}/bin/apex-fhs";
        };
        apex-nixos = {
          type = "app";
          program = "${wrapper.apex-nixos}/bin/apex-nixos";
        };
      };

      formatter.${system} = pkgs.nixfmt;
    };
}

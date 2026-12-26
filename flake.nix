{
  description = "DevShell for Create Adventured Modpack";
  inputs = {
    my-nixpkgs.url = "github:evictedcucumber/nixpkgs";
    nixpkgs.follows = "my-nixpkgs/nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";

    packwiz = {
      url = "github:evictedcucumber/packwiz";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.my-nixpkgs.follows = "my-nixpkgs";
    };
  };
  outputs = {
    nixpkgs,
    my-nixpkgs,
    flake-utils,
    packwiz,
    ...
  }:
    flake-utils.lib.eachSystem ["x86_64-linux"] (system: let
      pkgs = import nixpkgs {
        inherit system;
        overlays = [my-nixpkgs.overlays.default];
      };
      packwiz-pkg = packwiz.packages.${system}.default;
    in {
      devShells.default = pkgs.mkShell {
        name = "create-adventured";
        packages = [
          packwiz-pkg
          pkgs.jdk21_headless
          pkgs.just
          pkgs.lefthook
          pkgs.shellcheck
        ];
        shellHook = "lefthook install >/dev/null";
      };
    });
}

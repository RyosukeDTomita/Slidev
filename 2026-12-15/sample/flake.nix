{
  description = "Parse, don't validate サンプル (ghc + regex-tdfa + sqlite-simple + hspec + QuickCheck + treefmt)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    # liquidhaskell は nixos-25.05 では broken 扱いのため unstable から取る
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      treefmt-nix,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      treefmtFor = pkgs: (treefmt-nix.lib.evalModule pkgs ./treefmt.nix).config.build.wrapper;
    in
    {
      formatter = forAllSystems treefmtFor;

      devShells = forAllSystems (
        pkgs:
        let
          # Liquid Haskell と同じ GHC を使うため、Haskell は両シェルとも unstable から取る
          upkgs = nixpkgs-unstable.legacyPackages.${pkgs.system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              (treefmtFor pkgs)
              (upkgs.haskellPackages.ghcWithPackages (ps: [
                ps.regex-tdfa
                ps.sqlite-simple
                ps.hspec
                ps.QuickCheck
              ]))
            ];
          };

          # Liquid Haskell (GHC プラグイン) + SMT ソルバー z3
          liquid = pkgs.mkShell {
            packages = [
              upkgs.z3
              (upkgs.haskellPackages.ghcWithPackages (ps: [
                ps.liquidhaskell
                ps.regex-tdfa
              ]))
            ];
          };
        }
      );
    };
}

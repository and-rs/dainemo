{
  description = "Dianemo development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = nixpkgs.lib.systems.flakeExposed;
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      formatter = forAllSystems (
        _: pkgs:
        pkgs.writeShellApplication {
          name = "dianemo-fmt";
          runtimeInputs = with pkgs; [
            treefmt
            nixfmt
            zig_0_16
          ];
          text = ''exec treefmt "$@"'';
        }
      );

      devShells = forAllSystems (
        _: pkgs: {
          default = pkgs.mkShell {
            nativeBuildInputs = with pkgs; [
              autoconf
              automake
              bison
              gnumake
              pkg-config
            ];
            buildInputs = with pkgs; [
              libevent
              ncurses
              libpng
              utf8proc
              zlib
            ];
            packages = with pkgs; [
              c3c
              clang-tools
              just
              nixfmt
              shellcheck
              shfmt
              treefmt
              zig_0_16
            ];

            shellHook = ''
              echo "dianemo: Zig $(zig version); C3 $(c3c --version | head -1)"
            '';
          };
        }
      );
    };
}

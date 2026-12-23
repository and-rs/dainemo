{
  description = "Dainemo development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = nixpkgs.lib.systems.flakeExposed;
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
      c3lsHashes = {
        x86_64-linux = "sha256-WZid6A3flKx+nNv28/ioKY1Qmcvysu1/La2sWHaBbYM=";
        aarch64-linux = "sha256-mc5SorTDX13RIK0JQmW0KTiFPyX/cm6UmrV+DWxcKis=";
        aarch64-darwin = "sha256-qIjpzPPmNhG43TAcbpySVm3QDheuP+6IwQBPypqqLY8=";
      };
      hasC3ls = system: builtins.hasAttr system c3lsHashes;
      c3ls =
        system: pkgs:
        pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
          pname = "c3ls";
          version = "1.4.17";
          src = pkgs.fetchurl {
            url = "https://github.com/c3lang/c3ls/releases/download/v${finalAttrs.version}/c3ls-${
              if pkgs.stdenv.hostPlatform.isDarwin then "macos" else "linux"
            }-${pkgs.stdenv.hostPlatform.parsed.cpu.name}.tar.gz";
            hash = c3lsHashes.${system};
          };
          sourceRoot = ".";
          installPhase = ''
            install -Dm755 c3ls "$out/bin/c3ls"
          '';
        });
      formatPackages =
        system: pkgs:
        (with pkgs; [
          treefmt
          clang-tools
          nixfmt
          ruff
          shfmt
          zig_0_16
        ])
        ++ pkgs.lib.optional (hasC3ls system) (c3ls system pkgs);
    in
    {
      packages = forAllSystems (system: pkgs: { inherit (pkgs) c3c; });

      formatter = forAllSystems (
        system: pkgs:
        pkgs.writeShellApplication {
          name = "dainemo-fmt";
          runtimeInputs = formatPackages system pkgs;
          text = ''
            ${pkgs.lib.optionalString (!hasC3ls system) "export TREEFMT_ALLOW_MISSING_FORMATTER=true"}
            exec treefmt "$@"
          '';
        }
      );

      devShells = forAllSystems (
        system: pkgs: {
          default = pkgs.mkShell {
            env = {
              DAINEMO_DEV_SHELL = "1";
            }
            // pkgs.lib.optionalAttrs (!hasC3ls system) {
              TREEFMT_ALLOW_MISSING_FORMATTER = "true";
            };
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
            packages =
              (with pkgs; [
                c3c
                just
                lefthook
                shellcheck
              ])
              ++ formatPackages system pkgs;

            shellHook = ''
              echo "dainemo: Zig $(zig version); C3 $(c3c --version | head -1)"
            '';
          };
        }
      );
    };
}

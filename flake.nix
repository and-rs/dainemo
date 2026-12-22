{
  description = "Development shell for building Dianemo from Git";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }: {
    devShells = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [ autoconf automake bison gnumake pkg-config ];
          buildInputs = with pkgs; [ libevent ncurses ];
        };
      });
  };
}

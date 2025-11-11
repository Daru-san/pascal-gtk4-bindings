{
  inputs = {
    utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:nixos/nixpkgs";
    pascal-tools.url = "sourcehut:~darumaka/nix-pascal-tools";
    gir-files = {
      url = "github:gtk-rs/gir-files";
      flake = false;
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      utils,
      pascal-tools,
      gir-files,
    }:
    utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;
        gtk-deps = [
          pkgs.gdk-pixbuf
          pkgs.gexiv2
          pkgs.glib
          pkgs.gobject-introspection
          pkgs.graphene
          pkgs.gtk4
          pkgs.harfbuzz
          pkgs.libadwaita
          pkgs.libpanel
          pkgs.libportal
          pkgs.libportal-gtk4
          pkgs.pango
          pkgs.librsvg
        ];
      in
      {
        packages = {
          default = pkgs.writeShellScriptBin "generate-gir-bindings" ''
            ${pkgs.nushell}/bin/nu .${./generate.nu}
          '';
        };
        devShell = pkgs.mkShell {
          buildInputs =
            (with pkgs; [
              fpc
            ])
            ++ [ pascal-tools.packages.${system}.gir2pas ]
            ++ [ self.packages.${system}.default ]
            ++ gtk-deps;

          GIR_PATH = gir-files;

          LD_LIBRARY_PATH = lib.makeLibraryPath gtk-deps;
        };
      }
    );
}

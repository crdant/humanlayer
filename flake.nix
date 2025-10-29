{
  description = "HumanLayer - Human-in-the-loop for AI agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-darwin" "aarch64-darwin" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Common function to build CodeLayer packages from DMG
        mkCodeLayerPackage = { pname, version, sha256, appName, binSuffix ? "" }:
          pkgs.stdenv.mkDerivation {
            inherit pname version;

            src = pkgs.fetchurl {
              url = "https://github.com/humanlayer/humanlayer/releases/download/${version}/${appName}-${version}.dmg";
              inherit sha256;
            };

            nativeBuildInputs = [ pkgs.undmg ];

            sourceRoot = "${appName}.app";

            installPhase = ''
              runHook preInstall

              mkdir -p $out/Applications
              mkdir -p $out/bin

              # Copy the .app bundle
              cp -R . $out/Applications/${appName}.app

              # Create CLI symlinks
              ln -s $out/Applications/${appName}.app/Contents/Resources/bin/humanlayer \
                $out/bin/humanlayer${binSuffix}
              ln -s $out/Applications/${appName}.app/Contents/Resources/bin/hld \
                $out/bin/hld${binSuffix}

              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "Desktop application for managing AI agent approvals";
              homepage = "https://humanlayer.dev";
              platforms = [ "x86_64-darwin" "aarch64-darwin" ];
              maintainers = [ ];
              license = licenses.unfree; # Update if you have a specific license
            };
          };
      in {
        packages = {
          # Stable version - updated by CI on stable releases
          codelayer = mkCodeLayerPackage {
            pname = "codelayer";
            version = "0.1.0-20251020-120000"; # CI will update this
            sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # CI will update this
            appName = "CodeLayer";
          };

          # Nightly version - updated by CI daily
          codelayer-nightly = mkCodeLayerPackage {
            pname = "codelayer-nightly";
            version = "0.1.0-20251020-120000-nightly"; # CI will update this
            sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # CI will update this
            appName = "CodeLayer-Nightly";
            binSuffix = "-nightly";
          };

          # Default to stable
          default = self.packages.${system}.codelayer;
        };

        # Development shell for contributors
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            go_1_24
            bun
            nodejs
            rustc
            cargo
          ];

          shellHook = ''
            echo "HumanLayer development environment"
            echo "Available commands:"
            echo "  make setup  - Setup the repository"
            echo "  make check  - Run checks"
            echo "  make test   - Run tests"
          '';
        };

        # Checks to ensure packages can be built
        checks = {
          codelayer-builds = self.packages.${system}.codelayer;
          codelayer-nightly-builds = self.packages.${system}.codelayer-nightly;
        };
      }
    );
}

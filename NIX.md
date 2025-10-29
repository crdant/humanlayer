# Nix Installation Guide

This guide explains how to install and use HumanLayer/CodeLayer via Nix packages.

## Prerequisites

You need to have Nix installed with flakes enabled. If you don't have Nix yet:

```bash
# Install Nix with flakes support (recommended)
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

## Quick Start

### Run CodeLayer Directly

```bash
# Run the latest stable release
nix run github:humanlayer/humanlayer

# Run the nightly build
nix run github:humanlayer/humanlayer#codelayer-nightly
```

### Install to Your Profile

```bash
# Install stable version
nix profile install github:humanlayer/humanlayer

# Install nightly version
nix profile install github:humanlayer/humanlayer#codelayer-nightly

# After installation, you can run:
humanlayer --help
hld --help
```

### Install with nix-darwin (macOS System Configuration)

Add to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    darwin.url = "github:lnl7/nix-darwin";
    humanlayer.url = "github:humanlayer/humanlayer";
  };

  outputs = { self, nixpkgs, darwin, humanlayer }: {
    darwinConfigurations = {
      my-machine = darwin.lib.darwinSystem {
        system = "aarch64-darwin"; # or "x86_64-darwin"
        modules = [
          {
            environment.systemPackages = [
              humanlayer.packages.aarch64-darwin.codelayer
              # Or use nightly:
              # humanlayer.packages.aarch64-darwin.codelayer-nightly
            ];
          }
        ];
      };
    };
  };
}
```

### Install with home-manager

Add to your `home.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    humanlayer.url = "github:humanlayer/humanlayer";
  };

  outputs = { self, nixpkgs, home-manager, humanlayer, ... }: {
    homeConfigurations = {
      "username@hostname" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.aarch64-darwin; # or x86_64-darwin
        modules = [
          {
            home.packages = [
              humanlayer.packages.aarch64-darwin.codelayer
            ];
          }
        ];
      };
    };
  };
}
```

## Package Variants

### `codelayer` (Stable)

The stable release track, updated on official releases.

- **App Name**: `CodeLayer.app`
- **CLI Commands**: `humanlayer`, `hld`
- **Database Path**: `~/.humanlayer/daemon.db`
- **Socket Path**: `~/.humanlayer/daemon.sock`
- **HTTP Port**: `7777`

```bash
nix profile install github:humanlayer/humanlayer
```

### `codelayer-nightly` (Nightly Builds)

The nightly build track, automatically updated daily.

- **App Name**: `CodeLayer-Nightly.app`
- **CLI Commands**: `humanlayer-nightly`, `hld-nightly`
- **Database Path**: `~/.humanlayer/daemon-nightly.db`
- **Socket Path**: `~/.humanlayer/daemon-nightly.sock`
- **HTTP Port**: `7778`

```bash
nix profile install github:humanlayer/humanlayer#codelayer-nightly
```

**Note**: Stable and nightly builds can be installed side-by-side without conflicts.

## Platform Support

Both packages support:
- **Apple Silicon** (aarch64-darwin) - M1, M2, M3, M4 Macs
- **Intel** (x86_64-darwin) - Intel Macs

## CLI Tools

Both the stable and nightly packages include CLI tools:

```bash
# Stable
humanlayer --help
hld --help

# Nightly
humanlayer-nightly --help
hld-nightly --help
```

These are automatically added to your PATH when installed.

## Development Shell

For contributors, a development shell is available with all necessary tools:

```bash
git clone https://github.com/humanlayer/humanlayer
cd humanlayer
nix develop

# Now you have access to:
# - Go 1.24
# - Bun
# - Node.js
# - Rust/Cargo
```

## Updating

### Update Your Installation

```bash
# Update all profile packages
nix profile upgrade '.*'

# Update specific package
nix profile upgrade humanlayer
```

### Update flake.lock (For Contributors)

```bash
# Update all inputs
nix flake update

# Update specific input
nix flake lock --update-input nixpkgs
```

## Uninstalling

```bash
# List installed packages
nix profile list

# Remove by package name
nix profile remove humanlayer

# Or remove by index number from list
nix profile remove 0
```

## Troubleshooting

### "Git tree is dirty" Warning

This warning appears when there are uncommitted changes in the repository. It's safe to ignore for most use cases.

### Build Failures

```bash
# Check if the package builds correctly
nix build github:humanlayer/humanlayer --print-build-logs

# For nightly
nix build github:humanlayer/humanlayer#codelayer-nightly --print-build-logs
```

### Cache Issues

```bash
# Clear the Nix store cache
nix store gc

# Force rebuild without cache
nix build github:humanlayer/humanlayer --rebuild
```

### "Cannot open .app" on macOS

The DMG files are ad-hoc signed to prevent the "damaged app" error. If you still encounter issues:

```bash
# Open from command line
open /Applications/CodeLayer.app

# Or for nightly
open /Applications/CodeLayer-Nightly.app
```

If macOS blocks the app:
1. Open System Settings → Privacy & Security
2. Scroll down to the Security section
3. Click "Open Anyway" next to the CodeLayer message

### Logs

- **Stable**: `~/Library/Logs/dev.humanlayer.wui/CodeLayer.log`
- **Nightly**: `~/Library/Logs/dev.humanlayer.wui.nightly/CodeLayer-Nightly.log`

## Comparison with Homebrew

| Feature | Homebrew | Nix |
|---------|----------|-----|
| **Installation** | `brew install --cask` | `nix profile install` |
| **Updates** | `brew upgrade` | `nix profile upgrade` |
| **Rollback** | Not supported | `nix profile rollback` |
| **Multiple Versions** | Not supported (except via cask variants) | Fully supported |
| **Reproducibility** | Best effort | Guaranteed via `flake.lock` |
| **Isolation** | System-level conflicts possible | Complete isolation |

## Additional Resources

- **Homepage**: https://humanlayer.dev
- **Documentation**: https://docs.humanlayer.dev
- **GitHub**: https://github.com/humanlayer/humanlayer
- **Nix Flakes Documentation**: https://nixos.wiki/wiki/Flakes

## Contributing

To update the Nix packages, see [CONTRIBUTING.md](./CONTRIBUTING.md) for information about:
- Local development with Nix
- Testing package definitions
- Submitting updates

## Support

- **GitHub Issues**: https://github.com/humanlayer/humanlayer/issues
- **Discord**: Join our community for support
- **Documentation**: https://docs.humanlayer.dev

## License

See [LICENSE](./LICENSE) for license information.

<div align="center">

<img alt="NixOS" src=".github/assets/nix-logo.png" width="100px"/>

# NIX DOTFILES

[![GitHub Repo stars](https://img.shields.io/github/stars/liqki/nix-config?style=for-the-badge&labelColor=1B2330&color=5277C3)](https://github.com/liqki/nix-config) [![Last commit](https://img.shields.io/github/last-commit/liqki/nix-config?style=for-the-badge&labelColor=1B2330&color=5277C3)](https://github.com/liqki/nix-config/commits/main) [![License](https://img.shields.io/static/v1.svg?&label=License&message=MIT&style=for-the-badge&labelColor=1B2330&color=5277C3)](https://github.com/liqki/nix-config/blob/main/LICENSE)

_Configuration files for my NixOS systems._

#

</div>

## Repository Structure

The configuration follows the [dendritic pattern](https://github.com/mightyiam/dendritic) and makes use of [flake-parts](https://flake.parts) and [import-tree](https://github.com/vic/import-tree) to auto-import all top-level modules under `modules/`. Home Manager and NixOS modules are grouped to form larger features that can be imported for individual hosts.

```
.github/
└─ assets/                  # assets for the readme
modules/
├─ flake/                   # flake modules
├─ home/                    # home manager modules
├─ hosts/                   # host configurations
└─ nixos/                   # nixos modules
flake.nix                   # flake entrypoint
```

## Secret Management

Secrets are managed using [sops-nix](https://github.com/mic92/sops-nix). Together with sensitive information that don't require encryption, the secrets are stored in a seperate `nix-private` repo. The repo exposes both Home Manager and NixOS modules and is imported using a flake.

## Credits

- [GaetanLepage/nix-config](https://github.com/GaetanLepage/nix-config) heavily inspired the structural setup and conversion to the dendritic pattern
- [Misterio77/nix-starter-configs](https://github.com/Misterio77/nix-starter-configs) served as my entrypoint to the nix ecosystem
- [Doc-Steve/dendritic-design-with-flake-parts](https://github.com/Doc-Steve/dendritic-design-with-flake-parts) helped me with my general understanding of flake-parts and the dendritic pattern
- [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) and [Sigmanificient/dotfiles](https://github.com/Sigmanificient/dotfiles) inspired the readme design

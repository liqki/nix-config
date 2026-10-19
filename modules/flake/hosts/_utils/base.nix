{ lib, inputs }:

let
  inherit (lib)
    mkOption
    types
    ;
in
{ config, name, ... }:
{
  options = {
    system = mkOption {
      type = types.str;
    };

    modules = mkOption {
      type = with types; listOf deferredModule;
      default = [ ];
    };

    primaryUser = mkOption {
      type = types.str;
      default = "leon";
    };

    fullName = mkOption {
      type = types.str;
      default = "Leon";
    };

    extraGroups = mkOption {
      type = with types; listOf str;
      default = [ ];
    };

    hashedPassword = mkOption {
      type = types.str;
    };

    sshKeys = mkOption {
      type = with types; listOf str;
      default = [ ];
    };

    sopsKey = mkOption {
      type = types.enum [
        "ssh"
        "age"
      ];
      default = "ssh";
      description = ''
        Identity source for sops-nix: "ssh" uses the SSH host key,
        while "age" uses a dedicated age key file.
      '';
    };

    specialArgs = mkOption {
      type = with types; attrsOf anything;
      default = { };
    };

    nixpkgs = mkOption {
      type = types.pathInStore;
    };

    pkgs = mkOption {
      type = types.pkgs;
    };

    # contains the final package for this configuration
    finalPackage = mkOption {
      type = types.package;
    };
  };

  config = {
    nixpkgs = inputs.nixpkgs;
    pkgs = import config.nixpkgs {
      inherit (config) system;
      config.allowUnfree = true;
    };
    specialArgs = {
      inherit inputs;
      private = inputs.nix-private.lib.private;
      nix-private = inputs.nix-private;
      inherit (config)
        primaryUser
        fullName
        extraGroups
        hashedPassword
        sshKeys
        sopsKey
        ;
    };
  };
}

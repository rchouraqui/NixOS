{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:

let
  htop = import ./htop.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  nginx = import ./nginx.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  jellyfin = import ./jellyfin.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  immich = import ./immich.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  nextcloud = import ./nextcloud.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  sso = import ./sso.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  vault = import ./vault.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  backup = import ./backup.nix {
    inherit
      inputs
      config
      pkgs
      lib
      ;
  };
  cfg = config.selfhost;

in
{
  imports = [
    htop
    nginx
    jellyfin
    immich
    nextcloud
    sso
    vault
    backup
  ];

  options.selfhost = {
    backup = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable S3 backups (restic) of the self-hosted services";
    };

    htop = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the htop";
    };
    nginx = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the nginx";
    };
    jellyfin = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the jellyfin";
    };
    immich = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the immich";
    };
    nextcloud = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the nextcloud";
    };
    sso = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the sso";
    };
    vault = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the vaultwarden";
    };
  };
}

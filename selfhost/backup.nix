{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.selfhost.backup;
  mediaDir = "/mnt/disks";
  nextcloudDataDir = "/mnt/nas/nextcloud";
  backupRoot = "/var/backup";
  enabled = {
    nextcloud = config.selfhost.nextcloud;
    vault = config.selfhost.vault;
    sso = config.selfhost.sso;
    jellyfin = config.selfhost.jellyfin;
  };
  arrApps = [
    "qbittorrent"
    "prowlarr"
    "radarr"
    "sonarr"
    "bazarr"
    "seerr"
  ];
in
{
  config = lib.mkIf cfg {
    age.secrets = {
      "restic-password" = {
        file = ../../secrets/restic-password.age;
        owner = "root";
        group = "root";
        mode = "0400";
      };

      "restic-s3-env" = {
        file = ../../secrets/restic-s3-env.age;
        owner = "root";
        group = "root";
        mode = "0400";
      };
    };

    systemd = {
      services.restic-backups-daily.unitConfig.RequiresMountsFor = [ mediaDir ];
      tmpfiles.rules = [
        "e /var/backup/postgresql - - - 3d"
      ];
    };

    services = {
      postgresqlBackup = lib.mkIf enabled.nextcloud {
        enable = true;
        location = "${backupRoot}/postgresql";
        databases = [ "nextcloud" ];
        startAt = "*-*-* 01:15:00";
      };

      vaultwarden.backupDir = lib.mkIf enabled.vault "${backupRoot}/vaultwarden";

      restic.backups.daily = {
        initialize = true;
        repository = "s3:https://s3.eu-west-par.io.cloud.ovh.net/homelab-backups-raccoon/backups";
        passwordFile = config.age.secrets."restic-password".path;
        environmentFile = config.age.secrets."restic-s3-env".path;

        paths =
          lib.optional enabled.nextcloud nextcloudDataDir
          ++ lib.optional enabled.nextcloud "${backupRoot}/postgresql"
          ++ lib.optional enabled.vault "${backupRoot}/vaultwarden"
          ++ lib.optional enabled.sso config.services.kanidm.server.settings.online_backup.path
          ++ lib.optionals enabled.jellyfin (
            [ "${mediaDir}/jellyfin" ] ++ map (app: "${mediaDir}/${app}/config") arrApps
          );

        exclude = [
          "**/*.log"
          "**/*.tmp"
          "**/cache/**"
          "**/lost+found/**"
          "**/tmp/**"
          "**/MediaCover/**"
          "${mediaDir}/jellyfin/cache"
          "${mediaDir}/jellyfin/metadata"
          "${mediaDir}/jellyfin/transcodes"
        ];

        timerConfig = {
          OnCalendar = "*-*-* 05:30:00";
          Persistent = true;
          RandomizedDelaySec = "1h";
        };

        pruneOpts = [
          "--keep-daily 3"
          "--keep-weekly 2"
          "--keep-monthly 3"
          "--prune"
          "--compression=auto"
        ];
      };
    };
  };
}

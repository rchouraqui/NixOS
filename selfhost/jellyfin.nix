{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.selfhost.jellyfin;
  data_dir = "/mnt/disks";
in
{
  config = lib.mkIf cfg {
    age.secrets."mullvad-wireguard-secret" = {
      file = ../secrets/mullvad-wireguard-secret.age;
      owner = "root";
      group = "root";
      mode = "0400";
    };
    virtualisation = {
      docker.enable = true;
      oci-containers = {
        backend = "docker";
        containers = {
          gluetun = {
            image = "qmcgaw/gluetun:latest";
            autoStart = true;
            extraOptions = [
              "--cap-add=NET_ADMIN"
              "--device=/dev/net/tun"
              "--dns=8.8.8.8"
              "--dns=1.1.1.1"
            ];
            environmentFiles = [
              config.age.secrets."mullvad-wireguard-secret".path
            ];
            environment = {
              VPN_SERVICE_PROVIDER = "mullvad";
              VPN_TYPE = "wireguard";
              BLOCK_MALICIOUS = "off";
              BLOCK_SURVEILLANCE = "off";
              BLOCK_ADS = "off";
              WIREGUARD_ADDRESSES = "10.68.237.139/32";
              SERVER_COUNTRIES = "Sweden";
              SERVER_CITIES = "Stockholm";
              SERVER_HOSTNAMES = "se-sto-wg-205";
              TZ = "Europe/Paris";
              DNS_ADDRESS = "10.64.0.1";
              DNS_KEEP_NAMESERVER = "off";
            };
            ports = [
              "8080:8080"
              "7878:7878"
              "8989:8989"
              "9696:9696"
              "5055:5055"
              "6767:6767"
            ];
          };
          qbittorrent = {
            image = "lscr.io/linuxserver/qbittorrent:latest";
            autoStart = true;
            dependsOn = [
              "gluetun"
            ];
            extraOptions = [
              "--network=container:gluetun"
            ];
            environment = {
              PUID = "1000";
              PGID = "992";
              WEBUI_PORT = "8080";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/qbittorrent/config:/config"
              "${data_dir}/downloads:/downloads"
            ];
          };
          radarr = {
            image = "lscr.io/linuxserver/radarr:latest";
            autoStart = true;
            dependsOn = [
              "gluetun"
            ];
            extraOptions = [
              "--network=container:gluetun"
            ];
            environment = {
              PUID = "1000";
              PGID = "992";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/radarr/config:/config"
              "${data_dir}/downloads:/downloads"
              "${data_dir}:/data"
            ];
          };
          sonarr = {
            image = "lscr.io/linuxserver/sonarr:latest";
            autoStart = true;
            dependsOn = [
              "gluetun"
            ];
            extraOptions = [
              "--network=container:gluetun"
            ];
            environment = {
              PUID = "1000";
              PGID = "992";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/sonarr/config:/config"
              "${data_dir}/downloads:/downloads"
              "${data_dir}:/data"
            ];
          };
          prowlarr = {
            image = "lscr.io/linuxserver/prowlarr:latest";
            autoStart = true;
            dependsOn = [
              "gluetun"
            ];
            extraOptions = [
              "--network=container:gluetun"
            ];
            environment = {
              PUID = "1000";
              PGID = "992";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/prowlarr/config:/config"
            ];
          };
          seerr = {
            image = "ghcr.io/seerr-team/seerr:latest";
            autoStart = true;
            dependsOn = [
              "gluetun"
            ];
            extraOptions = [
              "--init"
              "--security-opt=no-new-privileges"
              "--cap-drop=ALL"
              "--health-cmd=wget --no-verbose --tries=1 --spider http://localhost:5055/api/v1/settings/public || exit 1"
              "--health-start-period=20s"
              "--health-timeout=3s"
              "--health-interval=15s"
              "--health-retries=3"
              "--network=container:gluetun"
            ];
            environment = {
              LOG_LEVEL = "debug";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/seerr/config:/app/config"
            ];
          };
          bazarr = {
            image = "lscr.io/linuxserver/bazarr:latest";
            autoStart = true;
            dependsOn = [ "gluetun" ];
            extraOptions = [ "--network=container:gluetun" ];
            environment = {
              PUID = "1000";
              PGID = "992";
              TZ = "Europe/Paris";
            };
            volumes = [
              "${data_dir}/bazarr/config:/config"
              "${data_dir}:/data"
              "${data_dir}/downloads:/downloads"
            ];
          };
        };
      };
    };
    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          libvdpau-va-gl
          libva
          libva-utils
          vdpauinfo
          vpl-gpu-rt
          intel-compute-runtime
        ];
      };
    };

    environment = {
      systemPackages = with pkgs; [
        intel-media-driver
        libvdpau-va-gl
        libva
        libva-utils
        vdpauinfo
        jellyfin-ffmpeg
      ];
      sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
      };
    };

    hardware.enableRedistributableFirmware = true;

    boot.kernelParams = [ "i915.enable_guc=3" ];

    users = {
      groups.datausers = { };
      users = {
        jellyfin.extraGroups = [
          "datausers"
          "video"
          "render"
        ];
      };
    };

    services = {
      jellyfin = {
        enable = true;
        forceEncodingConfig = true;
        dataDir = "${data_dir}/jellyfin";
        cacheDir = "${data_dir}/jellyfin/cache";
        openFirewall = true;
        hardwareAcceleration = {
          enable = true;
          type = "qsv";
          device = "/dev/dri/by-path/pci-0000:03:00.0-render";
        };
        transcoding = {
          hardwareDecodingCodecs = {
            av1 = true;
            vp9 = true;
            vc1 = true;
            vp8 = true;
            hevc = true;
            h264 = true;
            mpeg2 = true;
            hevc10bit = true;
            hevcRExt12bit = true;
            hevcRExt10bit = true;
          };
          hardwareEncodingCodecs = {
            av1 = false;
            hevc = true;
          };
          enableHardwareEncoding = true;
          enableIntelLowPowerEncoding = true;
        };
      };

      nginx = {
        enable = true;
        virtualHosts = {
          "jellyfin.dprive.fr" = {
            useACMEHost = "jellyfin.dprive.fr";
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:8096";
              proxyWebsockets = true;
            };
          };
          "radarr.dprive.fr" = {
            useACMEHost = "radarr.dprive.fr";
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:7878";
              extraConfig = ''
                proxy_read_timeout 120s;
              '';
            };
          };
          "sonarr.dprive.fr" = {
            useACMEHost = "sonarr.dprive.fr";
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:8989";
              extraConfig = ''
                proxy_read_timeout 120s;
              '';
            };
          };
          "seerr.dprive.fr" = {
            useACMEHost = "seerr.dprive.fr";
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:5055";
            };
          };
        };
      };
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];

    systemd = {
      services = {
        jellyfin = {
          after = [
            "network-online.target"
          ];
          serviceConfig.ExecStartPre = [
            "+${pkgs.systemd}/bin/systemd-tmpfiles --create /etc/tmpfiles.d/graphics-driver.conf"
          ];
          unitConfig = {
            RequiresMountsFor = [
              "${data_dir}/movies"
              "${data_dir}/jellyfin/config"
              "${data_dir}/jellyfin/log"
            ];
          };
        };

        update-arr-containers = {
          script = ''
            containers=(gluetun qbittorrent prowlarr sonarr radarr seerr bazarr)

            for container in "''${containers[@]}"; do
              image=$(${pkgs.docker}/bin/docker inspect --format='{{.Config.Image}}' "$container")
              echo "Pulling $image..."
              ${pkgs.docker}/bin/docker pull "$image"
            done

            for container in "''${containers[@]}"; do
              echo "Restarting $container..."
              systemctl restart "docker-$container.service"
              sleep 2
            done
          '';
          serviceConfig.Type = "oneshot";
        };
      };

      timers.update-arr-containers = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "weekly";
          Persistent = true;
          RandomizedDelaySec = "5min";
        };
      };

      tmpfiles.rules = [
        "d ${data_dir} 2770 root datausers -"
        "d ${data_dir}/downloads 0770 jellyfin datausers -"
        "d ${data_dir}/downloads/radarr 0770 jellyfin datausers -"
        "d ${data_dir}/downloads/tv-sonarr 0770 jellyfin datausers -"
        "d ${data_dir}/seerr 0750 1000 1000 -"
        "d ${data_dir}/seerr/config 0750 1000 1000 -"
        "d ${data_dir}/bazarr 0750 1000 992 -"
        "d ${data_dir}/bazarr/config 0750 1000 992 -"
      ];
    };
  };
}

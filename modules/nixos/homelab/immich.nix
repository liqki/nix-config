{
  flake.modules.nixos.immich =
    {
      config,
      lib,
      pkgs,
      pkgsUnstable,
      ...
    }:

    let
      service = "immich";
      cfg = config.homelab.services.${service};
      baseDomain = config.homelab.services.caddy.domain;
      sudo = "/run/wrappers/bin/sudo";
      immichVersion = config.services.immich.package.version;
      postgresVersion = config.services.postgresql.package.version;
    in
    {
      options.homelab.services.${service} = {
        mediaDir = lib.mkOption {
          type = lib.types.path;
          default = "/var/lib/immich";
        };

        subdomain = lib.mkOption {
          type = lib.types.str;
          default = service;
        };

        uid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = null;
          description = "Optional fixed UID for the Immich service user.";
        };

        gid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = cfg.uid;
          description = "Optional fixed GID for the Immich service group.";
        };

        renderDevice = lib.mkOption {
          type = lib.types.str;
          default = "/dev/dri/renderD128";
        };
      };

      config = {
        sops.secrets = {
          "immich/oidc_client_id" = {
            owner = config.services.immich.user;
            group = config.services.immich.group;
          };
          "immich/oidc_client_secret" = {
            owner = config.services.immich.user;
            group = config.services.immich.group;
          };
        };

        # static ids are needed for bindmount permissions
        users = {
          users.${config.services.immich.user} = {
            extraGroups = [
              "video"
              "render"
            ];
          }
          // lib.optionalAttrs (cfg.uid != null) {
            uid = cfg.uid;
          };

          groups.${config.services.immich.group} = lib.mkIf (cfg.gid != null) {
            gid = cfg.gid;
          };
        };

        systemd.services."borgbackup-job-${config.networking.hostName}" = {
          serviceConfig.ReadWritePaths = [
            # required for the pg_dump
            config.homelab.services.immich.mediaDir
          ];
        };

        # TODO: `just check` is failing
        # TODO: check backups (`borg list`)
        homelab.services.borg = {
          paths = [ cfg.mediaDir ];

          preHook = ''
            # remove old immich db dumps
            ${sudo} ${pkgs.findutils}/bin/find ${cfg.mediaDir}/backups \
              -maxdepth 1 \
              -type f \
              -name 'immich-db-backup-*.sql' \
              -delete

            ${sudo} -n -u ${config.services.immich.user} \
              ${config.services.postgresql.package}/bin/pg_dump \
              --username=${config.services.immich.user} \
              ${config.services.immich.database.name} \
              --clean \
              --if-exists \
              --file="${cfg.mediaDir}/backups/immich-db-backup-$(date +%Y%m%dT%H%M%S)-v${immichVersion}-pg${postgresVersion}.sql"
          '';
        };

        services.immich = {
          enable = true;
          package = pkgsUnstable.immich;
          group = service;
          port = 2283;
          mediaLocation = "${cfg.mediaDir}";
          accelerationDevices = [ cfg.renderDevice ];

          database = {
            enable = true;
            createDB = true;
          };
          redis.enable = true;

          settings = {
            backup = {
              database = {
                cronExpression = "0 02 * * *";
                # db is dumped manually during borg backup
                enabled = false;
                keepLastAmount = 5;
              };
            };

            ffmpeg = {
              accel = "qsv";
              accelDecode = true;
              acceptedAudioCodecs = [
                "aac"
                "mp3"
                "opus"
              ];
              acceptedContainers = [
                "mov"
                "ogg"
                "webm"
              ];
              acceptedVideoCodecs = [ "h264" ];
              bframes = -1;
              cqMode = "auto";
              crf = 23;
              gopSize = 0;
              maxBitrate = "0";
              preferredHwDevice = cfg.renderDevice;
              preset = "ultrafast";
              refs = 0;
              targetAudioCodec = "aac";
              targetResolution = "720";
              targetVideoCodec = "h264";
              temporalAQ = false;
              threads = 0;
              tonemap = "hable";
              transcode = "required";
              twoPass = false;
            };

            image = {
              colorspace = "p3";
              extractEmbedded = false;
              fullsize = {
                enabled = false;
                format = "jpeg";
                quality = 80;
              };
              preview = {
                format = "jpeg";
                quality = 80;
                size = 1440;
              };
              thumbnail = {
                format = "webp";
                quality = 80;
                size = 250;
              };
            };

            job = {
              backgroundTask = {
                concurrency = 5;
              };
              faceDetection = {
                concurrency = 2;
              };
              library = {
                concurrency = 5;
              };
              metadataExtraction = {
                concurrency = 5;
              };
              migration = {
                concurrency = 5;
              };
              notifications = {
                concurrency = 5;
              };
              ocr = {
                concurrency = 1;
              };
              search = {
                concurrency = 5;
              };
              sidecar = {
                concurrency = 5;
              };
              smartSearch = {
                concurrency = 2;
              };
              thumbnailGeneration = {
                concurrency = 3;
              };
              videoConversion = {
                concurrency = 1;
              };
            };

            library = {
              scan = {
                cronExpression = "0 0 * * *";
                enabled = true;
              };
              watch = {
                enabled = false;
              };
            };

            logging = {
              enabled = true;
              level = "warn";
            };

            machineLearning = {
              availabilityChecks = {
                enabled = true;
                interval = 30000;
                timeout = 2000;
              };
              clip = {
                enabled = true;
                modelName = "ViT-B-32__openai";
              };
              duplicateDetection = {
                enabled = true;
                maxDistance = 0.01;
              };
              enabled = true;
              facialRecognition = {
                enabled = true;
                maxDistance = 0.5;
                minFaces = 3;
                minScore = 0.7;
                modelName = "buffalo_l";
              };
              ocr = {
                enabled = true;
                maxResolution = 736;
                minDetectionScore = 0.5;
                minRecognitionScore = 0.8;
                modelName = "PP-OCRv5_mobile";
              };
              urls = [ "http://localhost:3003" ];
            };

            map = {
              darkStyle = "https://tiles.immich.cloud/v1/style/dark.json";
              enabled = true;
              lightStyle = "https://tiles.immich.cloud/v1/style/light.json";
            };

            metadata = {
              faces = {
                import = false;
              };
            };

            newVersionCheck = {
              enabled = false;
            };

            nightlyTasks = {
              clusterNewFaces = true;
              databaseCleanup = true;
              generateMemories = true;
              missingThumbnails = true;
              startTime = "00:00";
              syncQuotaUsage = true;
            };

            notifications = {
              smtp = {
                enabled = false;
                from = "";
                replyTo = "";
                transport = {
                  host = "";
                  ignoreCert = false;
                  password = "";
                  port = 587;
                  secure = false;
                  username = "";
                };
              };
            };

            oauth = {
              enabled = true;
              autoLaunch = true;
              autoRegister = true;
              buttonText = "Pocket ID";
              clientId._secret = config.sops.secrets."immich/oidc_client_id".path;
              clientSecret._secret = config.sops.secrets."immich/oidc_client_secret".path;
              defaultStorageQuota = null;
              issuerUrl = "https://${config.homelab.services.pocket-id.subdomain}.${baseDomain}/.well-known/openid-configuration";
              mobileOverrideEnabled = false;
              mobileRedirectUri = "";
              profileSigningAlgorithm = "none";
              roleClaim = "immich_role";
              scope = "openid email profile";
              signingAlgorithm = "RS256";
              storageLabelClaim = "preferred_username";
              storageQuotaClaim = "immich_quota";
              timeout = 30000;
              tokenEndpointAuthMethod = "client_secret_post";
            };

            passwordLogin = {
              enabled = false;
            };

            reverseGeocoding = {
              enabled = true;
            };

            server = {
              externalDomain = "";
              loginPageMessage = "";
              publicUsers = true;
            };

            storageTemplate = {
              enabled = true;
              hashVerificationEnabled = true;
              template = "{{y}}/{{MM}}/{{filename}}";
            };

            templates = {
              email = {
                albumInviteTemplate = "";
                albumUpdateTemplate = "";
                welcomeTemplate = "";
              };
            };

            theme = {
              customCss = "";
            };

            trash = {
              days = 30;
              enabled = true;
            };

            user = {
              deleteDelay = 7;
            };
          };
        };

        services.caddy.virtualHosts."${cfg.subdomain}.${baseDomain}" = {
          useACMEHost = baseDomain;
          extraConfig = ''
            reverse_proxy http://${config.services.immich.host}:${toString config.services.immich.port}
          '';
        };
      };
    };
}

{
  flake.modules.nixos.borg =
    {
      config,
      lib,
      pkgsUnstable,
      primaryUser,
      private,
      ...
    }:

    let
      inherit (lib) mkOption types;

      service = "borg";
      cfg = config.homelab.services.${service};

      commonExcludes = [
        ".cache"
      ];
    in
    {
      options.homelab.services.${service} = {
        paths = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Paths included in the host's Borg backup.";
        };

        timer = mkOption {
          # empty list disables the timer
          type = types.either types.str (types.listOf types.str);
          default = "03:00";
          description = "Systemd timer schedule for the Borg backup job. See systemd.timer(5) for details.";
        };

        backupUser = mkOption {
          type = types.str;
          default = primaryUser;
          description = "User to run the Borg backup job as.";
        };

        extraExcludes = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Additional Borg exclude patterns.";
        };

        preHook = mkOption {
          type = types.lines;
          default = "";
          description = "Shell commands to run before creating the Borg archive.";
        };

        postHook = mkOption {
          type = types.lines;
          default = "";
          description = "Shell commands to run when the Borg job exits.";
        };
      };

      config = {
        sops.secrets = {
          "borg/passphrase" = {
            owner = cfg.backupUser;
            mode = "0400";
          };

          "borg/ssh_private_key" = {
            owner = cfg.backupUser;
            mode = "0400";
          };

          "ntfy/access_token" = {
            owner = cfg.backupUser;
            mode = "0400";
          };
        };

        # allow read access to the service paths
        systemd.services."borgbackup-job-${config.networking.hostName}" = {
          serviceConfig.AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
        };

        services.borgbackup.package = pkgsUnstable.borgbackup;

        services.borgbackup.jobs.${config.networking.hostName} = {
          archiveBaseName = config.networking.hostName;
          dateFormat = "+%Y-%m-%d-%H%M";

          encryption = {
            mode = "repokey-blake2";
            passCommand = "cat ${config.sops.secrets."borg/passphrase".path}";
          };

          environment.BORG_RSH = "ssh -i ${
            config.sops.secrets."borg/ssh_private_key".path
          } -o StrictHostKeyChecking=accept-new";

          repo = "ssh://${private.borg.user}@${private.borg.host}/home/${private.borg.user}/backup/${config.networking.hostName}";

          compression = "zstd,3";
          startAt = cfg.timer;
          user = cfg.backupUser;
          extraCreateArgs = "--stats";

          paths = cfg.paths;

          exclude = commonExcludes ++ cfg.extraExcludes;

          preHook = cfg.preHook;

          postHook = ''
            if ! ( ${cfg.postHook} ); then
              echo "A custom Borg postHook failed." >&2
            fi

            if [ "$exitStatus" -eq 0 ]; then
              title="Backup job ${config.networking.hostName} finished successfully"
              message="The backups were successfully synced to the remote host."
              tag="green_circle"
              priority="low"
            else
              title="Backup job ${config.networking.hostName} finished with errors"
              message="The execution of borg create and/or prune finished with errors."
              tag="red_circle"
              priority="urgent"
            fi

            ${pkgsUnstable.curl}/bin/curl \
              --silent --show-error --fail \
              --connect-timeout 10 \
              --max-time 20 \
              -H "Title: $title" \
              -H "Tags: $tag" \
              -H "Priority: $priority" \
              -d "$message" \
              -u :$(cat ${config.sops.secrets."ntfy/access_token".path}) \
              ${private.ntfy.backupUrl} \
              || echo "Failed to send Borg notification via ntfy." >&2
          '';

          prune.keep = {
            daily = 3;
            weekly = 4;
            monthly = 3;
          };
        };
      };
    };
}

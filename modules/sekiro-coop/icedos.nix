{ icedosLib, lib, ... }:

{
  options.icedos.applications.sekiro-coop =
    let
      inherit (lib) importTOML;
      inherit ((importTOML ./config.toml).icedos.applications.sekiro-coop)
        baseDir
        protonPath
        ;

      inherit (icedosLib) mkStrOption;
    in
    {
      baseDir = mkStrOption { default = baseDir; };
      protonPath = mkStrOption { default = protonPath; };
    };

  outputs.nixosModules =
    { ... }:
    [
      (
        {
          config,
          pkgs,
          ...
        }:
        let
          inherit (config.icedos.applications.sekiro-coop) baseDir protonPath;

          sekiroCoop = pkgs.writeShellApplication {
            name = "sekiro-coop";

            runtimeInputs = [
              pkgs.coreutils
              pkgs.umu-launcher
            ];

            text = ''
              # Launch a modded Sekiro Co-op instance. `host` runs the local
              # player's session; `join` is the instance streamed by Sunshine.
              set -euo pipefail

              baseDir=${lib.escapeShellArg baseDir}

              case "''${1:-}" in
                host)
                  playDir="host"
                  prefixDir="prefix-host"
                  logDir="logs-host"
                  gameId="umu-fauguscoophost"
                  ;;
                join)
                  playDir="join"
                  prefixDir="prefix-join"
                  logDir="logs-join"
                  gameId="umu-fauguscoopjoin"
                  ;;
                *)
                  echo "usage: sekiro-coop {host|join}" >&2
                  exit 2
                  ;;
              esac

              mkdir -p "$baseDir/$prefixDir" "$baseDir/$logDir"
              cd "$baseDir/$playDir"

              export GAMEID="$gameId"
              export WINEPREFIX="$baseDir/$prefixDir"
              export PROTONPATH=${lib.escapeShellArg protonPath}
              export PROTON_LOG=1
              export PROTON_LOG_DIR="$baseDir/$logDir"
              export PROTON_PREFER_SDL=1

              exec umu-run coop_sekiro_launcher.exe
            '';
          };

          desktopItem = pkgs.makeDesktopItem {
            name = "sekiro-coop-host";
            desktopName = "Sekiro Co-op (Host)";
            comment = "Launch Sekiro Co-op as the local host";
            exec = "${lib.getExe sekiroCoop} host";
            icon = "applications-games";
            terminal = false;
            type = "Application";
            categories = [ "Game" ];
          };
        in
        {
          environment.systemPackages = [
            sekiroCoop
            desktopItem
          ];
        }
      )
    ];
}

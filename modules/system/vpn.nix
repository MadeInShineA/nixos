{
  flake.modules.nixos.vpn =
    { config, ... }:
    {
      services.tailscale.enable = true;

      # Mullvad needs systemd-resolved
      services.resolved.enable = true;
      services.mullvad-vpn = {
        enable = true;
        gui.enable = true;
      };

      systemd.services.mullvad-autoconnect = {
        description = "Enable Mullvad auto-connect";
        after = [ "mullvad-daemon.service" ];
        requires = [ "mullvad-daemon.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        # The daemon's RPC socket appears shortly after the unit counts as started.
        # Wait for it so the first attempt succeeds and the switch doesn't fail.
        script = ''
          mullvad=${config.services.mullvad-vpn.package}/bin/mullvad
          for _ in $(seq 30); do
            $mullvad status >/dev/null 2>&1 && break
            sleep 1
          done
          $mullvad auto-connect set on
        '';
      };
    };
}

# Laptop host: picks the system aspects it wants, plus laptop-only settings.
{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      nixos.laptop
      ./_hardware-configuration.nix
    ];
  };

  # Shared by every laptop host (laptop, laptop-ssd); hardware is added per host
  flake.modules.nixos.laptop =
    { pkgs, lib, ... }:
    {
      imports = with nixos; [
        # System
        nix
        locale
        networking
        vpn
        adguardhome
        audio
        bluetooth
        power
        virtualisation
        appimage
        fonts
        keyring
        hyphanet
        freenet

        # Desktop
        niri
        noctalia
        foot
        cosmic

        # Development
        embedded

        # Apps
        browsers
        ai
        gaming

        # Users
        madeinshinea
      ];

      networking.hostName = lib.mkDefault "laptop";

      # Bootloader
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Ignore finger touch on the touchscreen (ELAN9008) but keep the pen.
      # Both share one digitizer, so unbinding the driver would kill the pen too;
      # instead libinput ignores only the touch device (the pen is "... Stylus").
      services.udev.extraRules = ''
         SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="ELAN9008:00 04F3:2E36", ENV{LIBINPUT_IGNORE_DEVICE}="1"
        #'';

      system.stateVersion = "26.11";
    };
}

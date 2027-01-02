{
  pkgs,
  ...
}:
{
  imports = [
    # Presets
    ../../shared/hosts/desktop/configuration.nix
  ];

  modules.system = {
    general = {
      nvidia = false;
      monitors = [
        {
          name = "DP-3";
          resolution = "3440x1440";
          refreshRate = "144";
          scale = "1";
          position = "0x0";
          vrr = true;
        }
        {
          name = "HDMI-A-1";
          resolution = "1920x1080";
          refreshRate = "60";
          scale = "1";
          position = "3440x0";
          transform = "0";
          vrr = false;
        }
      ];
    };
  };

  services.tailscale = {
    enable = true;
  };

  # now-playing overlay: shared/users/lk/obs-now-playing (Browser Source on :8765)
  programs.obs-studio.enable = true;

  environment.systemPackages = with pkgs; [
    renoise
    supercollider
    r2modman
    # kicad
    # audacity

    wireguard-tools
  ];

  networking.firewall.checkReversePath = false;

  # Let Docker containers reach dev servers on the host (snowglobe's nginx proxies
  # *.app.<globe> to host.docker.internal:<port>). Docker bridges only, not the LAN.
  networking.firewall.interfaces."br-+".allowedTCPPorts = [
    3000
    3100
  ];
  networking.firewall.interfaces."docker0".allowedTCPPorts = [
    3000
    3100
  ];

  # Bootloader stuff
  boot.loader = {
    grub = {
      enable = true;
      device = "/dev/nvme0n1";
      useOSProber = true;
    };
  };

  system.stateVersion = "23.11";
}

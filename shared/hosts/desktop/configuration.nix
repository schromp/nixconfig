{
  inputs,
  pkgs,
  config,
  ...
}:
let
  sysConfig = config;
in
{
  imports = [
    ../../users/lk

    ./sops.nix
    ./nix.nix
    ./packages.nix
    ./pipewire.nix
    ./cosmic.nix
    # ./veshell.nix
    ./openssh.nix
  ];

  # SHELL:
  users.users.root.initialPassword = "1234";

  users.defaultUserShell = pkgs.zsh;
  environment.shells = with pkgs; [ zsh ];

  # HOMEMANAGER
  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit inputs sysConfig;
    };
  };

  services = {
    gnome.evolution-data-server.enable = true;
    dbus = {
      enable = true;
      packages = with pkgs; [
        dconf
        udisks2
      ];
    };
    # displayManager = {
    #   enable = true;
    #   sddm = {
    #     enable = true;
    #     wayland.enable = true;
    #   };
    # };
    flatpak.enable = true;
    resolved = {
      enable = true;
      settings.Resolve = {
        FallbackDNS = [
          "1.1.1.1"
          "8.8.8.8"
        ];
        DNSSEC = "false";
      };
    };
    netbird = {
      enable = false;
      ui.enable = true;
      clients.echsenclub = {
        ui.enable = true;
        port = 51820;
        config = {
          ManagementURL = {
            Scheme = "https";
            Host = "netbird.echsen.club:443";
          };
          AdminURL = {
            Scheme = "https";
            Host = "netbird.echsen.club:443";
          };
        };
        environment = {
          NB_MANAGEMENT_URL = "https://netbird.echsen.club:443";
        };
      };
    };
  };

  modules.local.system = {
    compositor = "niri";
  };

  modules.system = {
    general = {
      configPath = "/home/lk/repos/nixconfig";
    };
  };

  # PROGRAMS
  programs = {
    dconf.enable = true;
    zsh.enable = true;
    nix-ld.enable = true;
    fish.enable = true;
    nh = {
      enable = true;
      flake = "/home/lk/repos/nixconfig";
    };
  };

  # PACKAGES

  # SERVICES
  services = {
    udev = {
      enable = true;
      packages = [
        # pkgs.platformio-core.udev
        pkgs.openocd
      ];
    };

    udisks2.enable = true;
    printing = {
      enable = true;
    };
    avahi = {
      # Scans for printers on the network
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    gvfs.enable = true;
  };

  security.polkit.enable = true;

  security.rtkit.enable = true;
  security.pam.sshAgentAuth.enable = true;

  # TIMEZONE
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_DK.UTF-8";
  time.hardwareClockInLocalTime = true;

  # FONTS
  fonts = {
    packages = with pkgs; [
      nerd-fonts.hurmit
      nerd-fonts.proggy-clean-tt
      nerd-fonts.fira-code
      nerd-fonts.iosevka
      nerd-fonts.monaspace
      nerd-fonts.caskaydia-cove
      nerd-fonts.departure-mono
      rubik
    ];
    enableDefaultPackages = true;
  };

  # NETWORKING
  networking = {
    firewall.trustedInterfaces = [
      "br-+"
      "docker0"
    ];

    networkmanager.enable = true;
  };

  # HARDWARE
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          AutoEnable = true;
          # This is the key fix for Magic Trackpads
          UserspaceHID = true;
          # Optional: Shows battery percentage in your desktop environment
          Experimental = true;
        };
      };
      input = {
        General = {
          UserspaceHID = true;
        };
      };
    };
    opentabletdriver = {
      enable = true;
      daemon.enable = true;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        libva-vdpau-driver
        libvdpau-va-gl
      ];
      # package = inputs.nixpkgs-25-05.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mesa;
      # package32 =
      #   inputs.nixpkgs-25-05.legacyPackages.${pkgs.stdenv.hostPlatform.system}.pkgsi686Linux.mesa;
    };
    # pulseaudio.support32Bit = true;
  };

  virtualisation.docker.enable = true;

  # Rootless podman for distrobox. Not docker: lk is in the docker group, so a box
  # reaching the docker socket (the host / is mounted at /run/host) would be root here.
  virtualisation.podman.enable = true;
  environment.sessionVariables.DBX_CONTAINER_MANAGER = "podman";

  # OBS VIRTUAL CAMERA
  # boot.extraModulePackages = with config.boot.kernelPackages; [
  #   v4l2loopback
  # ];
  # boot.extraModprobeConfig = ''
  #   options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
  # '';

  boot.supportedFilesystems = [ "ntfs" ];
}

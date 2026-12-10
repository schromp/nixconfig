{ inputs, pkgs, ... }:
{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    # inputs.dms.homeModules.niri
  ];

  # Dependencies for the Quick Capture plugin (hthienloc/dms-plugins).
  # The DMS `plugins` option only links plugin sources, it does not install deps.
  home.packages = with pkgs; [
    gpu-screen-recorder
    wf-recorder
    ffmpeg
    imagemagick
    img2pdf
    tesseract
    zbar
    wl-clipboard
  ];

  programs.dank-material-shell = {
    enable = true;

    systemd = {
      enable = true;
    };

    enableSystemMonitoring = true; # System monitoring widgets (dgop)
    enableVPN = true; # VPN management widget
    enableDynamicTheming = true; # Wallpaper-based theming (matugen)
    enableAudioWavelength = true; # Audio visualizer (cava)
    enableCalendarEvents = true; # Calendar integration (khal)
    # niri = {
    #   enableSpawn = true;
    #   includes = {
    #     override = true;
    #   };
    # };
  };
}

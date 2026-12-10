# Now-playing overlay for OBS: add a Browser Source pointed at http://127.0.0.1:8765
# (480x128 card + 24px padding -> 528x176). Reads MPRIS, like the DMS media widget.
{
  config,
  pkgs,
  ...
}:
let
  port = 8765;
  # served straight from the repo, so editing the overlay only needs a Browser Source refresh
  webDir = "${config.home.flakePath}/shared/users/lk/obs-now-playing/web";

  obs-now-playing = pkgs.writers.writePython3Bin "obs-now-playing" {
    flakeIgnore = [ "E501" ];
  } (builtins.readFile ./server.py);
in
{
  home.packages = [ obs-now-playing ];

  systemd.user.services.obs-now-playing = {
    Unit = {
      Description = "Now-playing overlay server for OBS";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Environment = [
        "NP_PORT=${toString port}"
        "NP_WEB_DIR=${webDir}"
        "NP_PLAYERCTL=${pkgs.playerctl}/bin/playerctl"
        "NP_FONT_TEXT=${pkgs.roboto-flex}/share/fonts/truetype/RobotoFlex[GRAD,XOPQ,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght].ttf"
        "NP_FONT_ICONS=${pkgs.material-symbols}/share/fonts/truetype/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf"
      ];
      ExecStart = "${obs-now-playing}/bin/obs-now-playing";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}

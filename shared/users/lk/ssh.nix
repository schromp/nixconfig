{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "*" = {
        forwardAgent = true;
      };
      "github.com" = {
        hostname = "github.com";
        identityFile = "~/.ssh/github";
      };
      "linode" = {
        hostname = "194.233.162.214";
        identityFile = "~/.ssh/linode";
      };
      "git.uni-due.de" = {
        identityFile = "~/.ssh/gitlab-uni-due";
      };
      "git.ude-syssec.de" = {
        hostname = "git.ude-syssec.de";
        identityFile = "~/.ssh/gitlab-syssec";
      };
      "knot.echsen.club" = {
        hostname = "knot.echsen.club";
        identityFile = "~/.ssh/tangled";
        identitiesOnly = true;
      };
      "knot.colibri.social" = {
        user = "schro.mp";
        identityFile = "~/.ssh/tangled";
        port = 2222;
        identitiesOnly = true;
      };
      "tangled.org" = {
        hostname = "tangled.org";
        identityFile = "~/.ssh/tangled";
        identitiesOnly = true;
      };
      "cloudy" = {
        hostname = "157.180.37.119";
        port = 2200;
        identityFile = "~/.ssh/hetzner-cloudy";
      };
      "doorman" = {
        hostname = "195.201.96.101";
        identityFile = "~/.ssh/hetzner-cloudy";
      };
      "sparrow" = {
        hostname = "192.168.178.2";
        identityFile = "~/.ssh/hetzner-cloudy";
      };
      "quiescent" = {
        user = "root";
        hostname = "192.168.178.3";
        identityFile = "~/.ssh/hetzner-cloudy";
      };
      "hermes" = {
        user = "root";
        hostname = "192.168.178.2";
        identityFile = "~/.ssh/hetzner-cloudy";
        # data.proxyJump = "root@sparrow.internal.echsen.club";
      };
      "colibri-spindle" = {
        user = "spindle";
        hostname = "100.81.48.111";
        # identityFile = "~/.ssh/colibri_spindle";
      };
    };
  };
}

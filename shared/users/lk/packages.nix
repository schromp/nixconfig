{ pkgs, inputs, ... }:
with pkgs;
[

  # cli
  tldr
  unzip
  helix
  lazygit
  unrar
  kubectl
  kubernetes-helm
  helmfile
  bitwarden-cli
  jujutsu
  lazyjj
  lazysql
  gh
  gcx
  inputs.tg.packages.${pkgs.stdenv.hostPlatform.system}.tg # tangled cli
  (callPackage ../../../packages/clickhousectl.nix { }) # for the ClickHouse infra-* agent skills
  tangled-cli

  # applications
  spotify
  # electron 43.8.7 breaks the renderer (webFrame defineProperty TypeError); drop once nixpkgs electron is fixed
  obsidian
  signal-desktop
  nomacs
  krita
  pureref
  inkscape
  loupe # image viewer
  celluloid # video player
  evince # pdf
  vlc
  thunderbird
  heroic
  libation # audible stuff
  orca-slicer
  discord
  blockbench
  gnome-calendar
  libreoffice
  qpwgraph
  openlinkhub
  openrgb
  gimp
  nautilus
  chromium
  trezor-suite
  inputs.colibri.packages.${pkgs.stdenv.hostPlatform.system}.default
  (inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.languid-desktop.override {
    serviceUrl = "https://languid.echsen.club";
  })
  solidcraft

  zed-editor
  claude-code
  claude-agent-acp
  codex
  codex-acp
  opencode
  # opencode-desktop
  inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.paseo-desktop

  # (vesktop.override { withSystemVencord = false; })
]

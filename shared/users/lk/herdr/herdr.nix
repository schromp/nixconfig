{
  config,
  pkgs,
  inputs,
  ...
}:
let
  llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages = [
    llm-agents.herdr
    llm-agents.herdr-app
    # the app's wrapper only puts herdr-core on its own PATH; remote (ssh) connections
    # look it up via `command -v herdr-core` in the login shell
    llm-agents.herdr-core
  ];

  xdg.configFile."herdr-app".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.flakePath}/shared/users/lk/herdr/herdr-app";
}

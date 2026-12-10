{
  inputs,
  config,
  ...
}:
let
  zenConfigPath = "${config.home.homeDirectory}/.zen";
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
    # or inputs.zen-browser.homeModules.twilight
    # or inputs.zen-browser.homeModules.twilight-official
  ];

  programs.zen-browser = {
    enable = true;
    configPath = zenConfigPath;

    profiles.default = {
      id = 0;
      path = "default";
      isDefault = true;

      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      };

      # userChrome = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dms/zen.css";
    };
  };
}

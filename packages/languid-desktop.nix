# Languid desktop: the native (GPUI) client for languid.ai. Not in nixpkgs. Upstream only
# ships a bare Linux binary, so build from source. GPUI 0.3 needs Rust >= 1.100 (it uses
# `drop_guard`), newer than nixpkgs has, so the toolchain comes from rust-overlay; once
# nixpkgs has 1.100, `rustPlatform` from nixpkgs works and rust-overlay can go.
{
  lib,
  fetchgit,
  makeRustPlatform,
  rust-bin,
  pkg-config,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  dbus,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  vulkan-loader,
  wayland,
  # The Languid service to sign in to (sets LANGUID_URL; an env var at run time still wins).
  # null keeps the app's default, https://languid.ai.
  serviceUrl ? null,
}:
let
  version = "0.0.12";
  # The version upstream's rust-toolchain.toml asks for.
  rust = rust-bin.stable."1.100.1".minimal;
  rustPlatform = makeRustPlatform {
    cargo = rust;
    rustc = rust;
  };
  # GPUI loads these with dlopen, so they need to be on the library path at run time.
  runtimeLibs = [
    libGL
    libx11
    libxcb
    libxkbcommon
    vulkan-loader
    wayland
  ];
in
rustPlatform.buildRustPackage {
  pname = "languid-desktop";
  inherit version;

  # The whole monorepo: the app embeds fonts from ../src/fonts.
  src = fetchgit {
    url = "https://tangled.org/cameron.stream/languid";
    tag = "desktop-v${version}";
    hash = "sha256-ygbqBXe18jGtxcnlvd53qUzcAHGOAa4/74rQSsSMe/Y=";
  };
  sourceRoot = "languid/desktop";

  cargoHash = "sha256-mG53YMY5wcHVRTxuYvqnkJkHmMOCkT1BXt3X7lCDs7A=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = runtimeLibs ++ [
    alsa-lib
    dbus
    fontconfig
    freetype
    libxcursor
    libxi
    libxrandr
  ];

  # The tests that matter need a graphical session and the mock service.
  doCheck = false;

  desktopItems = [
    (makeDesktopItem {
      name = "languid-desktop";
      desktopName = "Languid";
      comment = "Native desktop client for Languid agents";
      exec = "languid-desktop";
      icon = "languid-desktop";
      # The Wayland app_id / X11 class the app sets on its windows.
      startupWMClass = "ai.languid.desktop";
      categories = [
        "Network"
        "Chat"
      ];
    })
  ];

  postInstall = ''
    install -Dm644 assets/icon-1024.png $out/share/icons/hicolor/1024x1024/apps/languid-desktop.png
    install -Dm644 assets/icon-1024.png $out/share/pixmaps/languid-desktop.png
  '';

  postFixup = ''
    wrapProgram $out/bin/languid-desktop \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      ${lib.optionalString (serviceUrl != null) "--set-default LANGUID_URL ${lib.escapeShellArg serviceUrl}"}
  '';

  meta = {
    description = "Native desktop client for Languid, an agent platform on the AT Protocol";
    homepage = "https://languid.ai";
    changelog = "https://tangled.org/cameron.stream/languid/blob/desktop-v${version}/desktop/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "languid-desktop";
    platforms = lib.platforms.linux;
  };
}

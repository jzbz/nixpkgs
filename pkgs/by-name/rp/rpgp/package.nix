{
  lib,
  rustPlatform,
  fetchFromGitHub,
  capnproto,
  makeWrapper,
  pkg-config,
  nix-update-script,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  sqlite,
  vulkan-loader,
  wayland,
}:

let
  runtimeLibs = [
    fontconfig
    libGL
    libx11
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    vulkan-loader
    wayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpgp";
  version = "0.1.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jzbz";
    repo = "rpgp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IlRScA6KKSMjyAlPjUC29GS+N9qYCql2XWdwIhRdw4Q=";
  };

  cargoHash = "sha256-8MNtlPEgg5DOri/OmXUZleT5qWiagQJY2B8gAtciVas=";

  cargoBuildFlags = [
    "-p"
    "rpgp-gui"
  ];

  nativeBuildInputs = [
    capnproto
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    freetype
    sqlite
  ]
  ++ runtimeLibs;

  postInstall = ''
    install -Dm644 crates/rpgp-gui/desktop/app.rpgp.rPGP.desktop \
      $out/share/applications/app.rpgp.rPGP.desktop
    install -Dm644 crates/rpgp-gui/desktop/app.rpgp.rPGP.metainfo.xml \
      $out/share/metainfo/app.rpgp.rPGP.metainfo.xml
    for size in 64 128 256; do
      install -Dm644 "crates/rpgp-gui/desktop/app.rpgp.rPGP-''${size}.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/app.rpgp.rPGP.png"
    done
    install -Dm644 crates/rpgp-gui/desktop/app.rpgp.rPGP.svg \
      $out/share/icons/hicolor/scalable/apps/app.rpgp.rPGP.svg
  '';

  postFixup = ''
    wrapProgram $out/bin/rpgp \
      --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OpenPGP certificate manager built with Rust, Sequoia, and Slint";
    homepage = "https://rpgp.app/";
    changelog = "https://github.com/jzbz/rpgp/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jzbz ];
    mainProgram = "rpgp";
    platforms = lib.platforms.linux;
  };
})

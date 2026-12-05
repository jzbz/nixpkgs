{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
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
  pname = "azzurro";
  version = "0.4.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jzbz";
    repo = "azzurro";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5ewb4p3KWNxzSO6P3rqWMJMi7/AkxSTd8IE3DisDy3w=";
  };

  cargoHash = "sha256-JvblVF9sJu9H+3VW55xqHP9Naja7qAu9e1Wk2+X+Eks=";

  cargoBuildFlags = [
    "-p"
    "azzurro-gui"
  ];

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    freetype
  ]
  ++ runtimeLibs;

  # reqwest's client builder needs a CA bundle; cacert's setup hook exports one.
  nativeCheckInputs = [ cacert ];

  postInstall = ''
    install -Dm644 crates/azzurro-gui/desktop/blue.azzurro.Azzurro.desktop \
      $out/share/applications/blue.azzurro.Azzurro.desktop
    install -Dm644 crates/azzurro-gui/desktop/blue.azzurro.Azzurro.metainfo.xml \
      $out/share/metainfo/blue.azzurro.Azzurro.metainfo.xml
    for size in 64 128 256; do
      install -Dm644 "crates/azzurro-gui/desktop/blue.azzurro.Azzurro-''${size}.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/blue.azzurro.Azzurro.png"
    done
    install -Dm644 crates/azzurro-gui/desktop/blue.azzurro.Azzurro.svg \
      $out/share/icons/hicolor/scalable/apps/blue.azzurro.Azzurro.svg
  '';

  postFixup = ''
    wrapProgram $out/bin/azzurro \
      --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source controller for BluOS players";
    homepage = "https://azzurro.blue/";
    changelog = "https://github.com/jzbz/azzurro/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jzbz ];
    mainProgram = "azzurro";
    platforms = lib.platforms.linux;
  };
})

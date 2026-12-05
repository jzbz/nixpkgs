{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  makeWrapper,
  pkg-config,
  procps,
  tzdata,
  versionCheckHook,
  nix-update-script,
  deno,
  ffmpeg,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  mpv-unwrapped,
  wayland,
  yt-dlp,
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
    mpv-unwrapped
    wayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "patina";
  version = "0.2.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jzbz";
    repo = "patina";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8Hw1hcMfQA9aiMLUO5KgHpB+bMwcIn6K9a9B6zY/7f0=";
  };

  cargoHash = "sha256-jF1J26zVVdueefedwSb6X57qHFlysRJXcFRU37wpReg=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    freetype
  ]
  ++ runtimeLibs;

  nativeCheckInputs = [
    cacert
    procps
    tzdata
  ];

  # cacert's setup hook exports a CA bundle for the Jellyfin TLS tests, the
  # history tests need a time zone database, and the download tests use ps.
  preCheck = ''
    export TZDIR="${tzdata}/share/zoneinfo"
  '';

  postInstall = ''
    install -Dm644 packaging/linux/video.patina.Patina.desktop \
      $out/share/applications/video.patina.Patina.desktop
    install -Dm644 packaging/linux/video.patina.Patina.metainfo.xml \
      $out/share/metainfo/video.patina.Patina.metainfo.xml
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 "packaging/icons/patina-''${size}.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/video.patina.Patina.png"
    done
    install -Dm644 ui/icons/patina.svg \
      $out/share/icons/hicolor/scalable/apps/video.patina.Patina.svg
  '';

  postFixup = ''
    wrapProgram $out/bin/patina \
      --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      --suffix PATH : ${
        lib.makeBinPath [
          deno
          ffmpeg
          yt-dlp
        ]
      }
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Media player powered by mpv, with Jellyfin and YouTube clients";
    homepage = "https://patina.video/";
    changelog = "https://github.com/jzbz/patina/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jzbz ];
    mainProgram = "patina";
    platforms = lib.platforms.linux;
  };
})

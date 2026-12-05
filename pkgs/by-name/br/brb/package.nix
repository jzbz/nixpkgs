{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  versionCheckHook,
  nix-update-script,
  age,
  bashNonInteractive,
  coreutils,
  findutils,
  gawk,
  gnugrep,
  gnused,
  gzip,
  par2cmdline,
  squashfsTools,
  xorriso,
}:

buildGoModule (finalAttrs: {
  pname = "brb";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jzbz";
    repo = "brb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TJwhLAghkgiA1D2EmZGYlY6GIWu2TcEuLLSYhRSjX3c=";
  };

  modRoot = "go";
  vendorHash = "sha256-kDudHPQzQDrPugGcR1ibor3LmbGJH5Y88SoqASchw4E=";

  env.CGO_ENABLED = 0;

  nativeBuildInputs = [ makeWrapper ];

  # For patchShebangs on brb.sh.
  buildInputs = [ bashNonInteractive ];

  nativeCheckInputs = [
    par2cmdline
    squashfsTools
    xorriso
  ];

  checkFlags =
    let
      # The build sandbox maps / and /proc to the overflow uid, not root.
      skippedTests = [
        "TestFileOwnerReadsTheUid"
        "TestSecureDirRefusesForeignDirectoryBeforeChmod"
      ];
    in
    [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

  postInstall = ''
    wrapProgram $out/bin/brb \
      --prefix PATH : ${
        lib.makeBinPath [
          par2cmdline
          squashfsTools
          xorriso
        ]
      }

    # brb.sh names itself after $0, which a makeWrapper wrapper would turn
    # into .brb.sh-wrapped, so its tools are put on PATH inside the script.
    install -Dm755 $src/brb.sh $out/bin/brb.sh
    sed -i '2i export PATH="${
      lib.makeBinPath [
        age
        coreutils
        findutils
        gawk
        gnugrep
        gnused
        gzip
        par2cmdline
        squashfsTools
      ]
    }''${PATH:+:$PATH}"' $out/bin/brb.sh
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Independent, mountable, encrypted Blu-ray backup discs";
    homepage = "https://brb.plus/";
    changelog = "https://github.com/jzbz/brb/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jzbz ];
    mainProgram = "brb";
    platforms = lib.platforms.linux;
  };
})

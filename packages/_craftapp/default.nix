# An ArtCraft app (storytold/<pname>), or one that releases the same way (<owner>/<pname>), from its
# prebuilt Linux release. The apps are pure Rust, but building them from source would mean one cargo
# build per app on every bump; the release tarball already holds bin/ and share/ (desktop file,
# icons, MIME types).
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  dbus,
  libGL,
  vulkan-loader,
  wayland,
  libxkbcommon,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  owner ? "storytold",
  pname,
  version,
  hash,
  description,
}:

stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/${owner}/${pname}/releases/download/v${version}/${pname}-${version}-linux-x86_64.tar.gz";
    inherit hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
  ];
  # dlopen()ed at run time, so autoPatchelf can't see them in NEEDED.
  runtimeDependencies = [
    dbus.lib
    libGL
    vulkan-loader
    wayland
    libxkbcommon
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin share $out/
    runHook postInstall
  '';

  # Some apps check their graphics libraries with `ldconfig -p`, which can't see the RUNPATH, and
  # refuse to start although the libraries load fine.
  postFixup = ''
    wrapProgram $out/bin/${pname} --set-default ${lib.toUpper pname}_SKIP_LIB_CHECK 1
  '';

  meta = {
    inherit description;
    homepage = "https://github.com/${owner}/${pname}";
    changelog = "https://github.com/${owner}/${pname}/releases/tag/v${version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}

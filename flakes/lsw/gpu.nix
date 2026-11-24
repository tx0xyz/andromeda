{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  patchelf,
  zstd,
  qt6,
  vulkan-loader,
  libglvnd,
  virtiofsd,
  libvirt,
  p7zip,
  sdl3,
  capstone,
  cyrus_sasl,
  dtc,
  elfutils,
  fmt,
  fuse3,
  glib,
  gnutls,
  hivex,
  keyutils,
  libaio,
  libbpf,
  libcbor,
  libdrm,
  libisofs,
  libjpeg_turbo,
  libpng,
  libseccomp,
  libslirp,
  liburing,
  libusb1,
  libvncserver,
  libxkbcommon,
  lzo,
  numactl,
  ocl-icd,
  pam,
  pipewire,
  pixman,
  snappy,
  spdlog,
  spirv-tools,
  systemdLibs,
  wayland,
  wimlib,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lsw-gpu";
  version = "0.3.5";

  src = fetchurl {
    url = "https://github.com/acceleration3/linux-subsystem-windows/releases/download/v${finalAttrs.version}/lsw-${finalAttrs.version}-x86_64.tar.zst";
    hash = "sha256-ng2/tFk/eKhS8w2ySDLfsklAlkNDJOfDT0fMK6nGFt4=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    patchelf
    qt6.wrapQtAppsHook
    zstd
  ];

  buildInputs = [
    capstone
    cyrus_sasl
    dtc
    elfutils
    fmt
    fuse3
    glib
    gnutls
    hivex
    keyutils
    libaio
    libbpf
    libcbor
    libdrm
    libglvnd
    libisofs
    (libjpeg_turbo.override { enableJpeg8 = true; })
    libpng
    libseccomp
    libslirp
    liburing
    libusb1
    libvirt
    libvncserver
    libxkbcommon
    lzo
    numactl
    ocl-icd
    pam
    pipewire
    pixman
    qt6.qtbase
    qt6.qtwayland
    snappy
    spdlog
    spirv-tools
    stdenv.cc.cc.lib
    systemdLibs
    vulkan-loader
    wayland
    wimlib
    zlib
    zstd
  ];

  sourceRoot = "usr";
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -a bin lib share "$out/"

    test -x "$out/lib/lsw/accel-virt/qemu/qemu-system-x86_64"
    test -f "$out/lib/lsw/accel-virt/qemu/libav_executor.so"
    test -f "$out/lib/lsw/accel-virt/d3d/libvkd3d-proton-d3d12.so"
    test -f "$out/share/lsw/guest/av-drivers/provision.ps1"
    runHook postInstall
  '';

  preFixup = ''
    patchelf --replace-needed libSPIRV-Tools.so libSPIRV-Tools-shared.so \
      "$out/lib/lsw/accel-virt/qemu/libav_executor.so"
    addAutoPatchelfSearchPath "$out/lib/lsw/accel-virt/d3d"
    addAutoPatchelfSearchPath "$out/lib/lsw/accel-virt/qemu"
  '';

  postFixup = ''
    # DXVK loads libSDL3.so.0 at runtime for its SDL3 WSI.
    wrapProgram "$out/bin/lsw-qemu-system-x86_64" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ sdl3 ]} \
      --suffix XDG_DATA_DIRS : /run/opengl-driver/share
  '';

  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        libvirt
        p7zip
        virtiofsd
      ]
    }"
    "--suffix XDG_DATA_DIRS : /run/opengl-driver/share"
  ];

  meta = {
    description = "Linux Subsystem for Windows with the upstream accel-virt GPU stack";
    homepage = "https://github.com/acceleration3/linux-subsystem-windows";
    license = lib.licenses.asl20;
    mainProgram = "lsw-manager";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

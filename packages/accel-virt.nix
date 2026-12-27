# Standalone accel-virt paravirtualized GPU stack (without LSW manager/remotewin).
# Builds libav_device.a, libav_executor.so, and av-renderer from source, extracts
# the prebuilt host D3D runtime (DXVK/vkd3d-proton) and Windows guest WDDM drivers
# from the pinned LSW release, and exposes `passthru.qemu`: a patched qemu_kvm
# with SPICE + OpenGL, GTK + OpenGL, USB redirection, PipeWire audio, and
# virtio-gpu-av-pci.
{
  lib,
  fetchFromGitHub,
  fetchurl,
  llvmPackages,
  autoPatchelfHook,
  cmake,
  makeBinaryWrapper,
  ninja,
  zstd,
  libglvnd,
  ocl-icd,
  qemu_kvm,
  sdl3,
  spirv-headers,
  spirv-tools,
  vulkan-headers,
  vulkan-loader,
}:
let
  accelVirtSrc = fetchFromGitHub {
    owner = "acceleration3";
    repo = "accel-virt";
    rev = "67522c530cebaee220a7f6faac88be53b916aa88";
    hash = "sha256-TcIiUPG3dZqdRGN0vO5rrGQNSvqQMeHg33MpP+dGG+c=";
  };

  dxvkSrc = fetchFromGitHub {
    owner = "acceleration3";
    repo = "dxvk";
    rev = "97ced7817d006c95aca008ec46464808df4bfa5a";
    hash = "sha256-XjNwphEvEAxTcD+DOl2a4TaCWrwdcxj/1nEbU8OEPvY=";
  };

  mingwDirectxHeaders = fetchFromGitHub {
    owner = "Joshua-Ashton";
    repo = "mingw-directx-headers";
    rev = "9df86f2341616ef1888ae59919feaa6d4fad693d";
    hash = "sha256-vpwP1gTM7JafC4+sKrI+8UI87u/YIU49gQ9hCx5xzbc=";
  };

  vulkanHeadersTar = fetchurl {
    url = "https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/v1.4.309.tar.gz";
    hash = "sha256-Q3klraFg2G7XY9Kdy5MYwbsNAk196vd7x8FwuOtrbxA=";
  };

  openclHeadersTar = fetchurl {
    url = "https://github.com/KhronosGroup/OpenCL-Headers/archive/refs/tags/v2024.10.24.tar.gz";
    hash = "sha256-FZ8qVQWSuuSYWf7oPTcqzRUjKP35XA3Ni5QJ+PrV25M=";
  };

  lswRelease = fetchurl {
    url = "https://github.com/acceleration3/linux-subsystem-windows/releases/download/v0.3.5/lsw-0.3.5-x86_64.tar.zst";
    hash = "sha256-ng2/tFk/eKhS8w2ySDLfsklAlkNDJOfDT0fMK6nGFt4=";
  };
in
llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "accel-virt";
  version = "0.3.5-unstable-67522c5";

  src = accelVirtSrc;

  hardeningDisable = [ "all" ];
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    cmake
    llvmPackages.lld
    llvmPackages.llvm
    makeBinaryWrapper
    ninja
    zstd
  ];

  buildInputs = [
    libglvnd
    ocl-icd
    spirv-headers
    spirv-tools
    (lib.getLib spirv-tools)
    llvmPackages.stdenv.cc.cc.lib
    vulkan-loader
  ];

  postPatch = ''
    # Avoid build breaks on newer Clang warning diagnostics.
    substituteInPlace CMakeLists.txt --replace-fail "-Werror" ""
  '';

  preConfigure = ''
        # Populate pinned Khronos headers expected by CMakeLists.txt.
        mkdir -p third_party/khronos/include/vulkan third_party/khronos/include/vk_video third_party/khronos/include/CL
        tar -xzf ${vulkanHeadersTar} --strip-components=1 -C "$TMPDIR" --wildcards \
          '*/include/vulkan/*' \
          '*/include/vk_video/*'
        cp -a "$TMPDIR/include/vulkan/." third_party/khronos/include/vulkan/
        cp -a "$TMPDIR/include/vk_video/." third_party/khronos/include/vk_video/

        tar -xzf ${openclHeadersTar} --strip-components=2 -C third_party/khronos/include/CL --wildcards '*/CL/*'

        # DXVK native DirectX/Windows headers used by av_core and av_device.
        mkdir -p third_party/dxvk/include/native/directx
        cp -a ${mingwDirectxHeaders}/. third_party/dxvk/include/native/directx/
        cp -a ${dxvkSrc}/include/native/windows third_party/dxvk/include/native/

        # Satisfy CMake's Windows kit version check without building guest PE targets.
        mkdir -p "$TMPDIR/dummy-wdk/include/km" "$TMPDIR/dummy-wdk/include/um" "$TMPDIR/dummy-wdk/lib/x64"
        cat > "$TMPDIR/dummy-wdk/VERSION" <<'EOF'
    Microsoft.Windows.WDK.x64 10.0.26100.6584
    Microsoft.Windows.SDK.CPP 10.0.26100.9169
    headers km shared um-closure-4 umddi-4
    EOF
        : > "$TMPDIR/dummy-wdk/overlay.yaml"
        : > "$TMPDIR/dummy-wdk/include/km/ntddk.h"
        : > "$TMPDIR/dummy-wdk/include/um/Windows.h"
        : > "$TMPDIR/dummy-wdk/lib/x64/ntoskrnl.lib"

        cmakeFlagsArray+=("-DAV_WINDOWS_KIT_DIR=$TMPDIR/dummy-wdk")
  '';

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DCMAKE_CXX_COMPILER_AR=${llvmPackages.llvm}/bin/llvm-ar"
    "-DCMAKE_CXX_COMPILER_RANLIB=${llvmPackages.llvm}/bin/llvm-ranlib"
    "-DAV_QEMU=ON"
    "-DAV_SANITIZE=OFF"
    "-DAV_COVERAGE=OFF"
    "-DAV_FUZZ=OFF"
    "-DAV_CHECKED=OFF"
    "-DAV_SPIRV_TOOLS_LIBRARY=${lib.getLib spirv-tools}/lib/libSPIRV-Tools-shared.so"
  ];

  ninjaFlags = [
    "av_device"
    "av_executor"
    "av-renderer"
  ];

  installPhase = ''
        runHook preInstall

        mkdir -p "$out/bin" "$out/include/accel-virt" "$out/lib/accel-virt" "$out/lib/pkgconfig" "$out/share/accel-virt"

        cp -a libav_device.a "$out/lib/accel-virt/libav_device.a"
        cp -a libav_executor.so "$out/lib/accel-virt/libav_executor.so"
        install -m 0755 av-renderer "$out/bin/av-renderer"
        cp -a ../src/device/abi/*.h "$out/include/accel-virt/"

        cat > "$out/lib/pkgconfig/av_device.pc" <<EOF
    prefix=$out
    includedir=$out/include/accel-virt
    libdir=$out/lib/accel-virt

    Name: av_device
    Description: accel-virt virtio-gpu-av device core, behind the C ABI in av_device.h
    Version: 0.1.0
    Cflags: -I$out/include/accel-virt
    Libs: $out/lib/accel-virt/libav_device.a -lstdc++
    EOF

        # Extract only the prebuilt host D3D runtime and Windows guest WDDM driver tree.
        mkdir -p "$TMPDIR/lsw-extract"
        tar --zstd -xf ${lswRelease} -C "$TMPDIR/lsw-extract" \
          usr/lib/lsw/accel-virt/d3d \
          usr/share/lsw/guest/av-drivers
        cp -a "$TMPDIR/lsw-extract/usr/lib/lsw/accel-virt/d3d" "$out/lib/accel-virt/d3d"
        cp -a "$TMPDIR/lsw-extract/usr/share/lsw/guest/av-drivers" "$out/share/accel-virt/av-drivers"

        test -f "$out/lib/accel-virt/libav_device.a"
        test -f "$out/lib/accel-virt/libav_executor.so"
        test -x "$out/bin/av-renderer"
        test -f "$out/lib/accel-virt/d3d/libvkd3d-proton-d3d12.so"
        test -f "$out/lib/accel-virt/d3d/libdxvk_d3d11.so"
        test -f "$out/share/accel-virt/av-drivers/package/avgpu.sys"
        test -f "$out/share/accel-virt/av-drivers/provision.ps1"

        runHook postInstall
  '';

  preFixup = ''
    # libdxvk_d3d11.so depends on libdxvk_dxgi.so.0 in the same directory.
    addAutoPatchelfSearchPath "$out/lib/accel-virt/d3d"
  '';

  postFixup = ''
    # DXVK loads libSDL3.so.0 at runtime for its SDL3 WSI.
    wrapProgram "$out/bin/av-renderer" \
      --set-default AV_D3D_PATH "$out/lib/accel-virt/d3d" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ sdl3 ]}" \
      --suffix XDG_DATA_DIRS : /run/opengl-driver/share
  '';

  passthru.qemu =
    (qemu_kvm.override {
      hostCpuTargets = [ "x86_64-softmmu" ];
      enableDocs = false;
    }).overrideAttrs
      (old: {
        separateDebugInfo = false;

        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ makeBinaryWrapper ];

        buildInputs = (old.buildInputs or [ ]) ++ [
          finalAttrs.finalPackage
          vulkan-headers
          vulkan-loader
        ];

        postPatch = (old.postPatch or "") + ''
          patch -p1 < ${accelVirtSrc}/src/device/qemu/qemu-build.patch
          install -m 0644 ${accelVirtSrc}/src/device/qemu/virtio-gpu-av.h include/hw/virtio/virtio-gpu-av.h
          for file in virtio-gpu-av.c virtio-gpu-av-host.c virtio-gpu-av-renderer.c virtio-gpu-pci-av.c; do
            install -m 0644 "${accelVirtSrc}/src/device/qemu/$file" "hw/display/$file"
          done
          patch -p1 < ${./accel-virt-spice-gl-block.patch}
        '';

        configureFlags = (old.configureFlags or [ ]) ++ [ "-Dav=enabled" ];

        postFixup = (old.postFixup or "") + ''
          wrapProgram "$out/bin/qemu-system-x86_64" \
            --set-default AV_D3D_PATH "${finalAttrs.finalPackage}/lib/accel-virt/d3d" \
            --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ sdl3 ]}" \
            --suffix XDG_DATA_DIRS : /run/opengl-driver/share
        '';
      });

  meta = {
    description = "Standalone accel-virt paravirtualized GPU stack for Windows VMs";
    homepage = "https://github.com/acceleration3/accel-virt";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [
      lib.sourceTypes.fromSource
      lib.sourceTypes.binaryNativeCode
    ];
  };
})

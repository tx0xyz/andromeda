{
  description = "Linux Subsystem for Windows (LSW) with accel-virt GPU support";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    upstream = {
      url = "git+https://github.com/acceleration3/linux-subsystem-windows.git?ref=master&submodules=1";
      flake = false;
    };
    vulkanHeaders = {
      url = "github:KhronosGroup/Vulkan-Headers/v1.4.357";
      flake = false;
    };
    vulkanLoader = {
      url = "github:KhronosGroup/Vulkan-Loader/v1.4.357";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      upstream,
      vulkanHeaders,
      vulkanLoader,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      version = "unstable-${upstream.shortRev or "master"}";

      # Resolve CMake dependencies from the Nix store in both builds.
      common = {
        inherit version;
        src = upstream;
        postPatch = ''
          sed -i '/^FetchContent_Declare(nlohmann_json$/,/^FetchContent_MakeAvailable(nlohmann_json)$/c\find_package(nlohmann_json REQUIRED CONFIG)' \
            cmake/LSWDependencies.cmake
        '';
        cmakeFlags = [
          "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
          "-DLSW_BUILD_ACCEL_VIRT=OFF"
        ];
        installPhase = ''
          runHook preInstall
          cmake --install . --component lsw
          runHook postInstall
        '';
      };

      spdlogSource =
        pkgs.runCommand "spdlog-source-1.15.0"
          {
            archive = pkgs.fetchurl {
              url = "https://github.com/gabime/spdlog/archive/refs/tags/v1.15.0.tar.gz";
              sha256 = "9962648c9b4f1a7bbc76fd8d9172555bad1871fdb14ff4f842ef87949682caa5";
            };
          }
          ''
            mkdir -p "$out"
            tar -xzf "$archive" --strip-components=1 -C "$out"
          '';

      guest =
        crossPkgs: buildAgent:
        crossPkgs.stdenv.mkDerivation (
          common
          // {
            pname = if buildAgent then "lsw-guest-x64" else "lsw-guest-x86";
            strictDeps = true;
            nativeBuildInputs = with crossPkgs.buildPackages; [
              cmake
              ninja
            ];
            buildInputs = [ crossPkgs.nlohmann_json ];
            cmakeFlags = common.cmakeFlags ++ [
              "-DCMAKE_SYSTEM_NAME=Windows"
              "-DCMAKE_RC_COMPILER=${crossPkgs.stdenv.cc.targetPrefix}windres"
              "-DLSW_BUILD_MANAGER=OFF"
              "-DLSW_BUILD_TESTS=OFF"
              "-DLSW_BUILD_AGENT=${if buildAgent then "ON" else "OFF"}"
              "-DLSW_BUILD_REMOTEWIN=${if buildAgent then "ON" else "OFF"}"
              "-DFETCHCONTENT_SOURCE_DIR_VULKANHEADERS=${vulkanHeaders}"
              "-DFETCHCONTENT_SOURCE_DIR_VULKANLOADER=${vulkanLoader}"
              "-DFETCHCONTENT_SOURCE_DIR_SPDLOG=${spdlogSource}"
            ];
            preConfigure = ''
              cmakeFlagsArray+=(
                "-DCMAKE_EXE_LINKER_FLAGS_INIT=-static -static-libgcc -static-libstdc++ -mconsole -Wl,-Bstatic,--whole-archive -lwinpthread -Wl,--no-whole-archive"
                "-DCMAKE_SHARED_LINKER_FLAGS_INIT=-static-libgcc -static-libstdc++ -Wl,-Bstatic,--whole-archive -lwinpthread -Wl,--no-whole-archive"
              )
            '';
          }
        );

      guest64 = guest pkgs.pkgsCross.mingw-msvcrt-x86_64 true;
      guest32 = guest pkgs.pkgsCross.mingw-msvcrt-i686 false;

      lswGpu = pkgs.callPackage ./gpu.nix { };

      lsw = pkgs.stdenv.mkDerivation (
        common
        // {
          pname = "lsw";
          nativeBuildInputs = with pkgs; [
            cmake
            ninja
            pkg-config
            qt6.wrapQtAppsHook
            wayland-scanner
          ];
          buildInputs = with pkgs; [
            hivex
            libdrm
            libisofs
            libvirt
            libvncserver
            libxcb
            libxkbcommon
            nlohmann_json
            qt6.qtbase
            qt6.qtwayland
            spdlog
            systemdLibs
            vulkan-headers
            vulkan-loader
            wayland
            wayland-protocols
            wimlib
            zlib
          ];
          cmakeFlags = common.cmakeFlags ++ [
            "-DLSW_BUILD_AGENT=OFF"
            "-DLSW_BUILD_REMOTEWIN=ON"
          ];
          doCheck = true;
          checkPhase = ''
            runHook preCheck
            ctest --output-on-failure
            runHook postCheck
          '';
          postInstall = ''
            mkdir -p "$out/share/lsw/guest"
            cp -r --no-preserve=mode ${guest64}/share/lsw/guest/. "$out/share/lsw/guest/"
            cp -r --no-preserve=mode ${guest32}/share/lsw/guest/. "$out/share/lsw/guest/"
            install -Dm644 ../LICENSE "$out/share/licenses/lsw/LICENSE"
          '';
          qtWrapperArgs = [
            "--prefix PATH : ${
              pkgs.lib.makeBinPath (
                with pkgs;
                [
                  libvirt
                  p7zip
                  qemu
                  virtiofsd
                ]
              )
            }"
          ];
          meta = {
            description = "Linux Subsystem for Windows manager and guest components";
            homepage = "https://github.com/acceleration3/linux-subsystem-windows";
            license = pkgs.lib.licenses.asl20;
            mainProgram = "lsw-manager";
            platforms = [ system ];
          };
        }
      );
    in
    {
      packages.${system} = {
        lsw = lswGpu;
        lsw-gpu = lswGpu;
        lsw-master = lsw;
        default = lswGpu;
      };

      apps.${system}.default = {
        type = "app";
        program = "${lswGpu}/bin/lsw-manager";
      };
    };
}

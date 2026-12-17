# Bambu Studio + Snapmaker Orca as upstream-provided AppImages, rewrapped via
# appimageTools so they run on NixOS with the right libs.
# Update via the scripts under scripts/update-{bambu-studio,snapmaker-orca}.sh.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.workstation.mavnezz.printers3d;

  mkSlicer = { pname, version, desktopName, src }: let
    unwrapped = pkgs.appimageTools.wrapType2 {
      inherit pname version src;
      extraPkgs = p: with p; [
        webkitgtk_4_1 glib glib-networking gtk3 libsoup_3
        openssl cacert curl nss nspr
      ];
    };
    extracted = pkgs.appimageTools.extract { inherit pname version src; };
    wrapper = pkgs.writeShellScriptBin pname ''
      export SSL_CERT_FILE="${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
      export GIO_EXTRA_MODULES="${pkgs.glib-networking}/lib/gio/modules"
      exec ${unwrapped}/bin/${pname} "$@"
    '';
    desktopItem = pkgs.makeDesktopItem {
      name = pname;
      inherit desktopName;
      exec = "${pname} %F";
      icon = pname;
      categories = [ "Graphics" "3DGraphics" ];
      mimeTypes = [ "model/3mf" "model/stl" "model/obj" "application/vnd.ms-3mfdocument" ];
    };
  in pkgs.symlinkJoin {
    name = "${pname}-${version}";
    paths = [ wrapper desktopItem ];
    postBuild = ''
      for f in "${extracted}"/*.png "${extracted}"/*.svg \
               "${extracted}"/usr/share/icons/hicolor/256x256/apps/*.png; do
        if [ -f "$f" ]; then
          ext="''${f##*.}"
          install -Dm644 "$f" "$out/share/icons/hicolor/256x256/apps/${pname}.$ext"
          break
        fi
      done
    '';
  };

  bambu-studio = mkSlicer {
    pname = "bambu-studio";
    version = "2.6.0";
    desktopName = "Bambu Studio";
    src = pkgs.fetchurl {
      url = "https://github.com/bambulab/BambuStudio/releases/download/v02.06.00.51/BambuStudio_ubuntu-24.04-v02.06.00.51-20260417160415.AppImage";
      sha256 = "0d7pg2lpzgkdw6kbn0q1bybjcya4in3b15z35c07f5bvy9wqz1q9";
    };
  };

  # Upstream alternates between a bare .AppImage asset and a zipped one
  # (Snapmaker_Orca_Linux_ubuntu_*.zip, as in v2.3.3) - unwrap only the zip case,
  # since update-snapmaker-orca.sh accepts either asset.
  snapmaker-orca = let
    url = "https://github.com/Snapmaker/OrcaSlicer/releases/download/v2.5.0-alpha/Snapmaker_Orca_linux_x86_x64_AppImage_Ubuntu2404_v2.5.0-alpha.AppImage";
    fetched = pkgs.fetchurl {
      inherit url;
      sha256 = "0kbjc2qxbpmzg1ggsgzc1z9lb78gcfakwvkz1lg20c0h35v5fg2z";
    };
  in mkSlicer {
    pname = "snapmaker-orca";
    version = "2.5.0-alpha";
    desktopName = "Snapmaker Orca";
    src =
      if lib.hasSuffix ".zip" url then
        pkgs.runCommand "snapmaker-orca.AppImage" { nativeBuildInputs = [ pkgs.unzip ]; } ''
          unzip -p ${fetched} '*.AppImage' > $out
        ''
      else
        fetched;
  };
in
{
  options.workstation.mavnezz.printers3d.enable =
    lib.mkEnableOption "Bambu Studio + Snapmaker Orca for 3D printing";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ bambu-studio snapmaker-orca ];
    xdg.mime.enable = true;
  };
}

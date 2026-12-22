# Browsers: Google Chrome, set as the default browser, plus Ladybird (alpha)
# as the upstream AppImage, rewrapped via appimageTools so it runs on NixOS.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.workstation.mavnezz.browsers;

  # Version and sha256 of the Linux x86_64 AppImage come from
  # https://download.ladybird.org/releases.json
  ladybird = let
    pname = "ladybird";
    version = "2026.50.2";
    src = pkgs.fetchurl {
      url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-x86_64.AppImage";
      sha256 = "beaef05c8bfb3317b489185598f3c584f5d04f4176f06e341ef5fcd2af71348b";
    };
    extracted = pkgs.appimageTools.extract { inherit pname version src; };
  in pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm644 ${extracted}/usr/share/applications/org.ladybird.Ladybird.desktop \
        -t $out/share/applications
      install -Dm644 ${extracted}/usr/share/icons/hicolor/scalable/apps/org.ladybird.Ladybird.svg \
        -t $out/share/icons/hicolor/scalable/apps
    '';
  };
in
{
  options.workstation.mavnezz.browsers.enable =
    lib.mkEnableOption "Web browsers (Google Chrome, set as default, and Ladybird)";

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "google-chrome"
    ];

    environment.systemPackages = [ pkgs.google-chrome ladybird ];

    # System-wide default (/etc/xdg/mimeapps.list); ~/.config/mimeapps.list
    # stays writable and still wins for any key it sets.
    xdg.mime.defaultApplications = lib.genAttrs [
      "text/html"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ] (_: "google-chrome.desktop");
  };
}

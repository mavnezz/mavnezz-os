# Open-source, clean-room office/creative apps written in pure Rust.
#
# The storytold "Craft" suite and SolidCraft live in nixpkgs-unstable (not yet
# in 26.05 stable), so those come from the pkgs-unstable input, forwarded via
# specialArgs by the flake. MailCraft is not in nixpkgs, so it is repackaged
# from its release tarball in pkgs/mailcraft.
{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  cfg = config.workstation.mavnezz.craftApps;
in
{
  options.workstation.mavnezz.craftApps.enable =
    lib.mkEnableOption "Craft office suite, PhotoCraft, SolidCraft and MailCraft";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = (with pkgs-unstable; [
      wordcraft # Word
      gridcraft # Excel
      deckcraft # PowerPoint
      pdfcraft # PDF reader/editor
      photocraft # Photoshop
      solidcraft # Parametric 3D CAD (Fusion/SolidWorks-like)
    ]) ++ [
      # Email client with calendar and contacts (beta).
      (pkgs.callPackage ../../pkgs/mailcraft/package.nix { })
    ];
  };
}

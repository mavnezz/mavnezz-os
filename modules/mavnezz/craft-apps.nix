# Open-source, clean-room office/creative apps written in pure Rust.
#
# The storytold "Craft" suite lives in nixpkgs-unstable (not yet in 26.05
# stable), so those come from the pkgs-unstable input. SolidCraft is not in
# nixpkgs at all but ships its own flake, consumed via the solidcraft input.
# Both are forwarded via specialArgs by the flake. MailCraft has neither, so it
# is repackaged from its release tarball in pkgs/mailcraft.
{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  inputs,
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
    ]) ++ [
      # Parametric 3D CAD (Fusion/SolidWorks-like), built from its own flake.
      # Disabled until a prebuilt package exists (see the solidcraft input in flake.nix).
      # inputs.solidcraft.packages.${pkgs.stdenv.hostPlatform.system}.default
      # Email client with calendar and contacts (beta).
      (pkgs.callPackage ../../pkgs/mailcraft/package.nix { })
    ];
  };
}

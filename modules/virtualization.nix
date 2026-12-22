{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.workstation.virtualization;
in
{
  options.workstation.virtualization.enable = lib.mkEnableOption "Enable virtualization support for libvirt qemu/kvm";

  config = lib.mkIf cfg.enable {

    programs.virt-manager.enable = true;
    virtualisation = {
      libvirtd = {
        enable = true;
        allowedBridges = [ "virbr0" "br0" ];
        qemu.swtpm.enable = true;
      };
      spiceUSBRedirection.enable = true;
      docker = {
        enable = true;
        package = pkgs.docker_29;
      };
    };

    # nixpkgs' libvirtd module always puts cloud-hypervisor on virtchd's PATH,
    # and cloud-hypervisor 53.1 is marked insecure (GHSA-v7p5-939x-236r).
    # Only QEMU/KVM is used here, so mask the Cloud Hypervisor daemon instead
    # of permitting the insecure package. Drop this once nixpkgs ships a fix.
    systemd.services.virtchd.enable = false;

    services = {
      qemuGuest.enable = true;
      spice-vdagentd.enable = true;
    };
  };
}

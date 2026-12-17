# Note that baseline packages are now in ./packages.nix, and nested into the workstation.baseline module
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.workstation.baseline;
in
{
  options.workstation.baseline.enable = lib.mkEnableOption "Baseline workstation configuration";

  config = lib.mkIf cfg.enable {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    nixpkgs.config.allowUnfree = true;

    boot = {
      loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };
      kernelPackages = pkgs.linuxPackages_latest;
      kernelModules = [ "uvcvideo" ];

      # Pulls exfatprogs into system.fsPackages, which is what feeds the
      # systemd PATH udisks2 reads its mkfs.* helpers from - putting the
      # package in environment.systemPackages alone would not let GNOME Disks
      # offer exFAT. The kernel driver is in-tree since 5.7.
      supportedFilesystems.exfat = true;
    };

    hardware.enableAllFirmware = true;

    networking.networkmanager.enable = true;
    # Ship nm-connection-editor (VPN import GUI) but strip the nm-applet
    # XDG autostart — the tray applet stalls on DBus GetAll and takes
    # Noctalia's Wayland loop down with it on VPN state changes.
    environment.systemPackages = [
      (pkgs.networkmanagerapplet.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -f $out/etc/xdg/autostart/nm-applet.desktop
        '';
      }))
    ];

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

    time.timeZone = "Europe/Berlin";

    i18n.defaultLocale = "de_DE.UTF-8";
    i18n.supportedLocales = [
      "de_DE.UTF-8/UTF-8"
      "en_GB.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
    ];
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
    console = {
      font = "Lat2-Terminus16";
      keyMap = "de";
    };

    users.users.sirjuls44 = {
      isNormalUser = true;
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "networkmanager"
        "input"
        "sound"
        "video"
        "audio"
        "libvirtd"
        "docker"
      ];
    };

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Experimental = true;
          FastConnectable = false;
        };
        Policy = {
          AutoEnable = true;
        };
      };
    };

    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        inter
      ];
      fontconfig = {
        enable = true;
        defaultFonts = {
          sansSerif = [
            "Inter"
            "Noto Sans"
          ];
          serif = [ "Noto Serif" ];
          monospace = [ "JetBrainsMono Nerd Font" ];
        };
      };
      fontDir.enable = true;
    };

    programs.dconf.enable = true;

    # Partition/format GUI. Talks to udisks2 over D-Bus and authorises each
    # operation through polkit, so the GUI itself stays unprivileged.
    programs.gnome-disks.enable = true;

    programs.zsh.enable = true;
    environment.pathsToLink = [ "/share/zsh" ];

    services = {
      tailscale.enable = true;
      pcscd.enable = true; # yubikey dep
      libinput.enable = true;
      upower.enable = true;
      power-profiles-daemon.enable = true;
      udisks2.enable = true; # gnome-disks backend
      # USB drives: cap their share of the write-back cache at 64 MiB. By default
      # ~3.5 GB of a copy can sit in RAM, so the file manager reports it done long
      # before the stick has it and ejecting then blocks on the flush.
      # strict_limit applies the cap at once, not only past the global threshold.
      udev.extraRules = ''
        ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", ENV{ID_BUS}=="usb", ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="67108864"
      '';
      pipewire = {
        enable = true;
        pulse.enable = true;
        alsa.enable = true;
      };
    };
    security.rtkit.enable = true;
    
    xdg.portal.enable = true;
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    system.stateVersion = lib.mkDefault "25.11";
  };
}

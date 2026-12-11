# VSCodium with the user's regular extension set. Gated by
# workstation.mavnezz.dev.enable on the system side; this home-manager
# bit is imported from flake.nix per device.
{ pkgs, ... }: {
  programs.vscodium = {
    enable = true;
    package = pkgs.vscodium;
    profiles = {
      default = {
        # Shared with the official VS Code build (see home/vscode-extensions.nix
        # and modules/mavnezz/dev.nix) so both editors carry the same set.
        extensions = import ./vscode-extensions.nix pkgs;

        userSettings = {
          # No claudeProcessWrapper: the extension runs its bundled `claude`
          # through nix-ld (modules/mavnezz/dev.nix), so CLI and extension
          # versions always match.

          # Skip the welcome/getting-started page on startup.
          "workbench.startupEditor" = "none";
          "workbench.welcomePage.walkthroughs.openOnInstall" = false;
        };
      };
    };
  };
}

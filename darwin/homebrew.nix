{ host, lib, ... }:
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # MUST stay "none". "zap" would uninstall the ~25 apps in /Applications
      # that this repo does not declare (Office, Xcode, Adobe, Steam, ...).
      cleanup = "none";
    };

    taps = [
      "nikitabobko/tap"
    ];

    brews = [
      # macOS-specific cleanup utility, not packaged in nixpkgs.
      "mole"
    ];

    casks = [
      # Dev & windowing
      "ghostty"
      "visual-studio-code"
      "dbeaver-community"
      "orbstack"
      "nikitabobko/tap/aerospace"
      # Cask name is "hiddenbar", not "hidden-bar". Note this installs the
      # GitHub release; the source machine's copy came from the App Store.
      "hiddenbar"

      # Networking & media
      "tailscale-app"
      "vlc"

      # Fonts
      "font-jetbrains-mono"
      "font-meslo-lg-nerd-font"

      # AI CLIs
      "codex"
      "claude-code"

      # AI desktop apps & comms
      "claude"
      "chatgpt"
      "slack"
      "telegram"
      "discord"
      "whatsapp"
    ] ++ lib.optionals (host.system == "aarch64-darwin") [
      "herdr-app"
      "vorssaint" # Requires macOS 14 or later.
    ];

    masApps = { };
  };
}

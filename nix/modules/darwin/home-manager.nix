{
  config,
  pkgs,
  lib,
  home-manager,
  ...
}:

let
  user = "balling";
in
# Define the content of your file as a derivation
{
  imports = [
    ./dock
  ];

  # It me
  users.users.${user} = {
    name = "${user}";
    home = "/Users/${user}";
    isHidden = false;
    shell = pkgs.zsh;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    # Casks (GUI) applications
    casks = pkgs.callPackage ./casks.nix { };
    # Brews (CLI) applications not available in nixpkgs
    brews = [
      "java11"
      "pygments"
      # "shopify-cli"
      # "sketchybar"
      #"borders"
      # "avr-gcc@14"
      # "avrdude"
      "r"
      # "mutagen"
      # For tauri
      # "xcodegen"
      # "cocoapods"

      "mole" # Storage cleaner
      "libusb"
    ];

    onActivation = {
      # cleanup = "zap";
      upgrade = true;
      autoUpdate = true;

    };

    masApps = {
      # "Spark Desktop" = 6445813049;
      # "Microsoft Word" = 462054704;
      # "Microsoft Excel" = 462058435;
      # "Microsoft PowerPoint" = 462062816;
    };
  };

  # Enable home-manager
  home-manager = {
    useGlobalPkgs = true;
    users.${user} =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      {
        programs = { } // import ../shared/home-manager.nix { inherit config pkgs lib; };

        home = {
          enableNixpkgsReleaseCheck = false;
          packages = pkgs.callPackage ./packages.nix { };
          file = {
            ".config/scripts" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/scripts";
              recursive = true;
            };
            ".config/nvim" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/nvim";
              recursive = true;
            };
            ".config/yazi" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/yazi";
              recursive = true;
            };
            ".config/sketchybar" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/sketchybar";
              recursive = true;
            };
            ".config/Aerospace/aerospace.toml" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/Aerospace/aerospace.toml";
            };
            ".config/wezterm/wezterm.lua" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/wezterm/wezterm.lua";
            };
            ".config/kanata/config.kbd" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/kanata/config.kbd";
            };
            ".config/ghostty/config" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/ghostty/config";
            };
            ".config/sioyek" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/sioyek";
              recursive = true;
            };
            ".config/neovide/config.toml" = {
              enable = true;
              source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/dotfiles/neovide/config.toml";
            };
          };
          stateVersion = "25.05";
        };

        manual.manpages.enable = false;

        # Copy .app bundles instead of symlinking them so Spotlight and Alfred index them
        targets.darwin.copyApps.enable = true;
        targets.darwin.linkApps.enable = false;
      };
  };

  # Fully declarative dock using the latest from Nix Store
  local.dock.enable = true;
  local.dock.entries = [
    { path = "/Applications/WezTerm.app/"; }
    { path = "/Applications/Neovide.app/"; }
    { path = "/Applications/Brave\ Browser.app/"; }
    { path = "/System/Applications/Messages.app/"; }
    { path = "/Applications/Mail.app/"; }
    # { path = "/Applications/Zen.app/"; }
    {
      path = "${config.users.users.${user}.home}/.local/share/";
      section = "others";
      options = "--sort name --view grid --display folder";
    }
    {
      path = "${config.users.users.${user}.home}/Downloads/";
      section = "others";
      options = "--sort name --view grid --display stack";
    }
  ];
}

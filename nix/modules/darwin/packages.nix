{ pkgs }:

with pkgs;
let
  shared-packages = import ../shared/packages.nix { inherit pkgs; };
in
shared-packages
++ [
  dockutil

  # PDF viewer (the Homebrew cask is disabled: fails Gatekeeper).
  # nixpkgs puts the default configs in Contents/MacOS, but the macOS build
  # reads them from Contents/Resources, so no default keybindings load.
  (sioyek.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      app=$out/Applications/sioyek.app/Contents
      mkdir -p $app/Resources
      cp -r $app/MacOS/shaders $app/MacOS/{prefs,keys}.config $app/MacOS/tutorial.pdf $app/Resources/
    '';
  }))
]

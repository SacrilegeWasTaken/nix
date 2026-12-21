# Homebrew taps, casks, and App Store applications.
{ config, lib, ... }:

let
  olovebarCask = "olovebar@1.1.0-stable";
  previousOlovebarCask = "olovebar@1.0.0";
  brew = lib.escapeShellArg "${config.homebrew.prefix}/bin/brew";
  brewAsUser = "sudo --user=${lib.escapeShellArg config.homebrew.user} --set-home env HOMEBREW_NO_AUTO_UPDATE=1 ${brew}";
in
{
  # Both casks install OLoveBar.app. Bundle installs before cleanup, so remove
  # the old cask without zapping its data after the new download is available.
  system.activationScripts.homebrew.text = lib.mkOrder 750 ''
    if [ -x ${brew} ] && ${brewAsUser} list --cask --versions ${previousOlovebarCask} >/dev/null; then
      ${brewAsUser} fetch --cask ${olovebarCask}
      ${brewAsUser} uninstall --cask ${previousOlovebarCask}
    fi
  '';

  homebrew = {
    enable = true;
    greedyCasks = true;
    taps = [
      "homebrew/homebrew-core"
      "homebrew/homebrew-cask"
      {
        name = "nikitabobko/tap";
        clone_target = "https://github.com/nikitabobko/homebrew-tap.git";
        trusted = true;
      }
      {
        name = "sacrilegewastaken/homebrew-tap";
        trusted = true;
      }
    ];
    brews = [
      "bazel-remote"
      "dotslash"
      "mas"
      "mole"
      "sapling"
      # From Homebrew rather than nixpkgs: the nixpkgs build is not in the
      # binary cache for aarch64-darwin, so every bump means compiling mise
      # from source, while homebrew-core ships an arm64 bottle.
      "mise"
      "swiftformat"
      "xcodes"
    ];
    casks = [
      "zen"
      # Raycast's release server rejects downloads from this network (HTTP 403),
      # so a greedy upgrade fails the whole bundle. The app updates itself
      # (auto_updates), so let brew skip its upgrades.
      { name = "raycast"; greedy = false; }
      "orbstack"
      "aerospace"
      olovebarCask
    ];
    masApps = {
      # "Amphetamine" = 937984704;
      # "Xcode" = 497799835;
      # "Keynote" = 409183694;
      # "Pages" = 409201541;
      # "v2RayTun" = 6476628951;
    };
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
  };
}
